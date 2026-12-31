import SpectraCore
import SwiftUI

/// The whole app until the terms of use are accepted: a welcome, and one
/// statement to tick, whose link opens the terms on the website. Core keeps
/// which version was accepted and when, and says whether to ask
/// (`AppState.asksForTerms`).
struct TermsAcceptanceView: View {
    let store: AppState
    @State private var agrees = false
    @State private var isAccepting = false
    @State private var error: String?

    /// Where the website has the terms, in the app's language where it has them.
    static var termsURL: URL? { URL(string: AppLocalization.string("terms.url")) }

    /// The statement, the terms' name in it their link.
    static var agreement: AttributedString {
        let name = AppLocalization.string("Terms of Use")
        var text = AttributedString(AppLocalization.format("terms.agree", name))
        if let range = text.range(of: name, options: .backwards) {
            text[range].link = termsURL
            text[range].underlineStyle = .single
        }
        return text
    }

    /// A user who does not accept still leaves with what they own.
    var exportableWallets: [WalletState] { store.wallets.filter { !$0.signing.isWatchOnly } }

    var body: some View {
        NavigationStack {
            ZStack {
                SpectraBackdrop().ignoresSafeArea()
                GeometryReader { screen in
                    ScrollView(showsIndicators: false) {
                        VStack(spacing: SpectraLayout.Space.l) {
                            SpectraLogo(size: 96)
                            VStack(spacing: SpectraLayout.Space.s) {
                                Text(AppLocalization.string("terms.welcome")).font(.largeTitle.weight(.bold))
                                    .accessibilityAddTraits(.isHeader)
                                Text(AppLocalization.string("terms.tagline")).foregroundStyle(.secondary)
                            }
                            .multilineTextAlignment(.center)
                        }
                        .frame(maxWidth: .infinity).spectraScreenPadding()
                        .frame(minHeight: screen.size.height)
                    }
                    .scrollBounceBehavior(.basedOnSize)
                }
            }
            .pageBottomBar {
                VStack(spacing: SpectraLayout.Space.s) {
                    VStack(alignment: .leading, spacing: SpectraLayout.Space.s) {
                        if let error {
                            Label(error, systemImage: "exclamationmark.triangle.fill").foregroundStyle(.red)
                        }
                        agreementRow
                    }
                    .font(.subheadline)
                    .padding(.horizontal, SpectraLayout.Space.xl)
                    .frame(maxWidth: SpectraLayout.pageMaxWidth, alignment: .leading)
                    SpectraBottomActionBar {
                        Button { Task { await accept() } } label: {
                            Text(AppLocalization.string("Continue")).font(.headline)
                                .frame(maxWidth: .infinity, minHeight: 46)
                        }
                        .floatingButtonStyle()
                        .disabled(!agrees || isAccepting)
                    }
                    if !exportableWallets.isEmpty {
                        NavigationLink(AppLocalization.string("terms.decline")) {
                            DeclinedTermsExportView(store: store, wallets: exportableWallets)
                        }
                        .font(.footnote).foregroundStyle(.secondary).buttonStyle(.plain)
                        .padding(.bottom, SpectraLayout.Space.s)
                    }
                }
            }
        }
    }

    /// A tap anywhere on the row but the link ticks it.
    private var agreementRow: some View {
        HStack(spacing: SpectraLayout.Space.s) {
            Button(action: toggle) {
                Image(systemName: agrees ? "checkmark.circle.fill" : "circle").font(.title3)
                    .foregroundStyle(agrees ? Color.accentColor : Color.secondary)
                    .frame(width: 32, height: 44).contentShape(Rectangle())
            }
            .buttonStyle(.plain)
            .accessibilityLabel(Text(Self.agreement))
            .accessibilityAddTraits(agrees ? .isSelected : [])
            Text(Self.agreement).fixedSize(horizontal: false, vertical: true)
            Spacer(minLength: 0)
        }
        .contentShape(Rectangle())
        .onTapGesture(perform: toggle)
    }

    private func toggle() {
        spectraHaptic(.light)
        agrees.toggle()
    }

    private func accept() async {
        isAccepting = true
        defer { isAccepting = false }
        do {
            // The tabs take this page's place once core has committed it.
            try await store.stateCommands.apply(.acceptTerms)
        } catch {
            self.error = userErrorMessage(error)
        }
    }
}

/// The way out for a user who does not accept: each wallet with a phrase or a
/// key, leading to the page that shows them, with nothing else it offers.
private struct DeclinedTermsExportView: View {
    let store: AppState
    let wallets: [WalletState]

    var body: some View {
        SpectraList {
            ForEach(wallets) { wallet in
                NavigationLink {
                    DeclinedTermsWalletView(store: store, wallet: wallet)
                } label: {
                    VStack(alignment: .leading, spacing: SpectraLayout.Space.xxs) {
                        Text(verbatim: wallet.name)
                        Text(verbatim: wallet.chainId.displayName).font(.footnote).foregroundStyle(.secondary)
                    }
                }
            }
        }
        .navigationTitle(AppLocalization.string("Wallets")).inlineNavigationTitle()
    }
}

private struct DeclinedTermsWalletView: View {
    let store: AppState
    let wallet: WalletState
    @State private var offers: [WalletActionOffer] = []
    @State private var error: String?

    var body: some View {
        WalletAdvancedDetailsView(
            store: store, wallet: wallet, manageOffers: offers,
            derivationPathsText: wallet.derivationPathsText, firstActivityDateText: nil)
        .safeAreaInset(edge: .top) {
            if let error { Text(error).font(.subheadline).foregroundStyle(.red).padding(SpectraLayout.Space.m) }
        }
        .task {
            do {
                let summary = try await store.bridge.ready().walletActions(walletId: wallet.id)
                let shown: Set<WalletAction> = [.revealPhrase, .revealPassphrase, .exportKeys]
                offers = summary.actions(in: .manage).filter { shown.contains($0.action) }
            } catch {
                self.error = userErrorMessage(error)
            }
        }
    }
}
