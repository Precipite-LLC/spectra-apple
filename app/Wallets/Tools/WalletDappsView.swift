import SpectraCore
import SwiftUI

/// A wallet's dapps: opening a site in Spectra's browser, which injects
/// core's provider for the wallet's network into it, and the sites core has
/// connected to the wallet, each opened again or disconnected here.
struct WalletDappsView: View {
    let store: AppState
    let wallet: WalletState
    @State private var address = ""
    /// Why the last address, or connected site, opened nothing.
    @State private var addressError: String?
    @State private var connections: [DappConnection]?
    @State private var error: String?
    @State private var browsing: DappBrowserSession?
    /// The wallet's DRep key; core refuses a wallet that holds none, as any
    /// but a Cardano phrase wallet does.
    @State private var drep: CardanoDrepKey?

    var body: some View {
        SpectraForm {
            Section {
                TextField(AppLocalization.string("Open a Dapp"), text: $address, prompt: Text(verbatim: "https://"))
                    .labelsHidden()
                    .textInputAutocapitalization(.never).autocorrectionDisabled().keyboardType(.URL)
                    .onSubmit(openAddress)
                if let addressError {
                    Label(addressError, systemImage: "exclamationmark.triangle.fill").foregroundStyle(.red)
                }
                Button(AppLocalization.string("Open"), action: openAddress)
                    .disabled(address.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty)
            } header: {
                Text(AppLocalization.string("Open a Dapp"))
            } footer: {
                Text(AppLocalization.string(
                    "A site you connect can read this wallet's addresses and balance. Spectra asks you before it signs anything."))
            }
            Section(AppLocalization.string("Connected Sites")) {
                if let connections {
                    if connections.isEmpty {
                        Text(AppLocalization.string("No connected sites.")).foregroundStyle(.secondary)
                    }
                    ForEach(connections, id: \.origin) { connection in
                        HStack {
                            Button {
                                if let url = URL(string: connection.origin) { open(url) }
                            } label: {
                                VStack(alignment: .leading, spacing: SpectraLayout.Space.xxs) {
                                    Text(verbatim: connection.origin).lineLimit(1).truncationMode(.middle)
                                    if connection.extensions.contains(95) {
                                        Text(AppLocalization.string("Governance (CIP-95)"))
                                            .font(.footnote).foregroundStyle(.secondary)
                                    }
                                    if let genesis = connection.genesisWallet {
                                        Text(AppLocalization.format("Babylon Genesis wallet: %@", genesis))
                                            .font(.footnote).foregroundStyle(.secondary)
                                    }
                                }
                            }
                            Spacer()
                            Button(AppLocalization.string("Disconnect"), role: .destructive) {
                                Task { await disconnect(connection) }
                            }.font(.footnote.weight(.semibold))
                        }.buttonStyle(.borderless)
                    }
                } else if error == nil {
                    ProgressView().frame(maxWidth: .infinity)
                }
                if let error {
                    Label(error, systemImage: "exclamationmark.triangle.fill").foregroundStyle(.red)
                }
            }
            if let drep {
                Section {
                    CopyButton(value: drep.drepId, padded: false) {
                        Text(verbatim: breakableAnywhere(drep.drepId)).font(.footnote.monospaced())
                            .foregroundStyle(Color.primary)
                    }
                    LabeledContent(AppLocalization.string("Older Form")) {
                        Text(verbatim: drep.cip105Id).font(.footnote.monospaced()).lineLimit(1)
                            .truncationMode(.middle).textSelection(.enabled)
                    }
                } header: {
                    Text(AppLocalization.string("Your DRep ID"))
                } footer: {
                    Text(AppLocalization.string("Others delegate their votes to this ID once you register it as a DRep on a governance site."))
                }
            }
        }
        .navigationTitle(WalletAction.dapps.title).inlineNavigationTitle()
        .pageRefreshable { await load() }
        .task { await load() }
        .onChange(of: address) { _, _ in addressError = nil }
        .onChange(of: store.tor.status) { _, _ in closeUnlessBrowserOpens() }
        .fullPageCover(item: $browsing, onDismiss: { Task { await load() } }) { session in
            DappBrowserView(store: store, wallet: wallet, session: session)
        }
    }

    private func openAddress() {
        guard let url = dappPageURL(address) else {
            addressError = AppLocalization.string("Enter an https address.")
            return
        }
        open(url)
    }

    /// Open `url`, unless core keeps the browser shut: a page's WebRTC can
    /// reach the network outside Tor, so while Tor is on no site opens.
    private func open(_ url: URL) {
        guard dappBrowserOpens() else {
            addressError = AppLocalization.string(
                "Dapps don't open while Tor is on, since a dapp could reveal your IP address outside Tor.")
            return
        }
        addressError = nil
        browsing = DappBrowserSession(url: url, walletId: wallet.id, chain: wallet.chainId, bridge: store.bridge)
    }

    /// Tor turning on closes an open browser at once. Core sets its policy
    /// before it publishes the status, so the status change is when to ask.
    private func closeUnlessBrowserOpens() {
        guard let browsing, !dappBrowserOpens() else { return }
        browsing.close()
        self.browsing = nil
    }

    private func load() async {
        if drep == nil {
            drep = try? await store.bridge.ready().cardanoDrepKey(walletId: wallet.id)
        }
        do {
            connections = try await store.bridge.ready().dappConnections(walletId: wallet.id)
            error = nil
        } catch {
            self.error = userErrorMessage(error)
        }
    }

    private func disconnect(_ connection: DappConnection) async {
        var failure: String?
        do {
            try await store.bridge.ready().disconnectDapp(walletId: wallet.id, origin: connection.origin)
        } catch {
            failure = userErrorMessage(error)
        }
        await load()
        if let failure { error = failure }
    }
}

/// The https page an address names: a bare host is given `https://`, and an
/// address with another scheme, or with a user or password before its host,
/// names none.
func dappPageURL(_ address: String) -> URL? {
    let address = address.trimmingCharacters(in: .whitespacesAndNewlines)
    guard let components = URLComponents(string: address.contains("://") ? address : "https://\(address)"),
          components.scheme?.lowercased() == "https", let host = components.host, !host.isEmpty,
          components.user == nil, components.password == nil
    else { return nil }
    return components.url
}
