import SpectraCore
import SwiftUI
import WebKit

/// The dapp browser, over the Dapps page: one site in a web view, the host
/// as its title, and the sheets core's approvals ask for. Closing it declines
/// whatever is still waiting.
struct DappBrowserView: View {
    let store: AppState
    let wallet: WalletState
    let session: DappBrowserSession
    @Environment(\.dismiss) private var dismiss

    var body: some View {
        NavigationStack {
            DappWebView(webView: session.webView)
                .ignoresSafeArea(edges: .bottom)
                .navigationTitle(session.host).inlineNavigationTitle()
                .toolbar {
                    ToolbarItem(placement: .cancellationAction) {
                        Button(AppLocalization.string("Done")) { dismiss() }
                    }
                    ToolbarItemGroup(placement: .barTrailing) {
                        Button(AppLocalization.string("Back"), systemImage: "chevron.backward") {
                            session.webView.goBack()
                        }.disabled(!session.canGoBack)
                        Button(AppLocalization.string("Forward"), systemImage: "chevron.forward") {
                            session.webView.goForward()
                        }.disabled(!session.canGoForward)
                        Button(AppLocalization.string("Reload"), systemImage: "arrow.clockwise") {
                            session.webView.reload()
                        }
                    }
                }
        }
        .pageSheet(item: approval) { pending in
            NavigationStack {
                DappApprovalView(store: store, wallet: wallet, state: session.state, pending: pending)
            }.id(pending.id)
        }
        .onDisappear { session.close() }
    }

    /// The request on screen. Dismissing its sheet declines it.
    private var approval: Binding<DappPendingApproval?> {
        Binding(
            get: { session.state.approvals.first },
            set: { shown in
                if shown == nil, let pending = session.state.approvals.first { session.state.decline(pending) }
            })
    }
}

/// One visit to the dapp browser: its web view, with core's provider for the
/// wallet's network in each page's main frame, and the state behind its
/// approvals. Made once, when a site is opened, and closed with the browser.
@MainActor @Observable
final class DappBrowserSession: Identifiable {
    /// The message handler core's provider scripts post each call to.
    static let messageHandler = "spectraDapp"

    let state: DappBrowserState
    @ObservationIgnored let webView: WKWebView
    @ObservationIgnored private let handler: DappScriptHandler
    @ObservationIgnored private var observations: [NSKeyValueObservation] = []
    /// The host of the page on screen.
    private(set) var host: String
    private(set) var canGoBack = false
    private(set) var canGoForward = false
    @ObservationIgnored private var isClosed = false

    init(url: URL, walletId: String, chain: Chain, bridge: WalletServiceBridge) {
        state = DappBrowserState(walletId: walletId, bridge: bridge)
        handler = DappScriptHandler(state: state)
        host = url.host(percentEncoded: false) ?? url.absoluteString
        let configuration = WKWebViewConfiguration()
        // Nothing a site stores outlives the visit; a connection is core's.
        configuration.websiteDataStore = .nonPersistent()
        // A network whose wallets connect to no dapps has no provider, and a
        // page then reaches nothing.
        if let provider = dappProviderScript(chain: chain) {
            let content = configuration.userContentController
            content.addUserScript(WKUserScript(
                source: provider, injectionTime: .atDocumentStart, forMainFrameOnly: true, in: .page))
            content.addScriptMessageHandler(handler, contentWorld: .page, name: Self.messageHandler)
        }
        webView = WKWebView(frame: .zero, configuration: configuration)
        webView.uiDelegate = handler
        // WebKit reports these on the main thread.
        observations = [
            webView.observe(\.canGoBack, options: [.initial, .new]) { [weak self] webView, _ in
                MainActor.assumeIsolated { self?.canGoBack = webView.canGoBack }
            },
            webView.observe(\.canGoForward, options: [.initial, .new]) { [weak self] webView, _ in
                MainActor.assumeIsolated { self?.canGoForward = webView.canGoForward }
            },
            webView.observe(\.url, options: [.new]) { [weak self] webView, _ in
                MainActor.assumeIsolated {
                    if let host = webView.url?.host(percentEncoded: false) { self?.host = host }
                }
            },
        ]
        webView.load(URLRequest(url: url))
    }

    /// Stop the page and take the provider's handler away; what the page
    /// still waits on is declined. The page's document goes too, so none of
    /// its scripts runs on while the browser leaves the screen.
    func close() {
        guard !isClosed else { return }
        isClosed = true
        observations.removeAll()
        webView.stopLoading()
        webView.configuration.userContentController.removeAllScriptMessageHandlers()
        webView.configuration.userContentController.removeAllUserScripts()
        webView.loadHTMLString("", baseURL: nil)
        state.close()
    }
}

/// An origin as core takes it: `scheme://host`, with `:port` where the
/// frame's port is not its scheme's default, which WebKit reports as 0.
func dappOrigin(scheme: String, host: String, port: Int) -> String {
    port == 0 ? "\(scheme)://\(host)" : "\(scheme)://\(host):\(port)"
}

/// The provider's `spectraDapp` handler, and the web view's UI delegate.
/// A web view's content controller keeps its handlers and the session keeps
/// the web view, so the handler holds the browser state weakly: the session
/// going frees all three.
@MainActor
private final class DappScriptHandler: NSObject, WKScriptMessageHandlerWithReply, WKUIDelegate {
    weak var state: DappBrowserState?

    init(state: DappBrowserState) {
        self.state = state
    }

    func userContentController(
        _ userContentController: WKUserContentController, didReceive message: WKScriptMessage,
        replyHandler: @escaping @MainActor @Sendable (Any?, String?) -> Void
    ) {
        // Only the page reaches the wallet, never a frame inside it, which
        // can be any site's. The origin is the one WebKit reports for the
        // frame, never one the page states.
        guard message.frameInfo.isMainFrame, let request = message.body as? String, let state else {
            replyHandler(nil, "Only the page's main frame reaches the wallet")
            return
        }
        let frame = message.frameInfo.securityOrigin
        let origin = dappOrigin(scheme: frame.protocol, host: frame.host, port: frame.port)
        Task {
            await state.receive(request: request, origin: origin) { replyHandler($0, $1) }
        }
    }

    /// A link the page opens in a new window opens here, where the wallet is.
    func webView(
        _ webView: WKWebView, createWebViewWith configuration: WKWebViewConfiguration,
        for navigationAction: WKNavigationAction, windowFeatures: WKWindowFeatures
    ) -> WKWebView? {
        if navigationAction.targetFrame == nil { webView.load(navigationAction.request) }
        return nil
    }
}

#if os(macOS)
    private struct DappWebView: NSViewRepresentable {
        let webView: WKWebView
        func makeNSView(context: Context) -> WKWebView { webView }
        func updateNSView(_ webView: WKWebView, context: Context) {}
    }
#else
    private struct DappWebView: UIViewRepresentable {
        let webView: WKWebView
        func makeUIView(context: Context) -> WKWebView { webView }
        func updateUIView(_ webView: WKWebView, context: Context) {}
    }
#endif
