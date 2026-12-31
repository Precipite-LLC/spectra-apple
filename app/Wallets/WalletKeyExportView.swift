import SpectraCore
import SwiftUI

extension WalletKeyKind {
    var title: String {
        switch self {
        case .privateKey: AppLocalization.string("Private Key")
        case .moneroSpendKey: AppLocalization.string("Spend Key")
        case .moneroViewKey: AppLocalization.string("View Key")
        case .accountPublicKey: AppLocalization.string("Account Public Key")
        case .zcashViewingKey: AppLocalization.string("Viewing Key")
        }
    }

    var subtitle: String {
        switch self {
        case .privateKey: AppLocalization.string("Signs for this wallet in any wallet that imports it.")
        case .moneroSpendKey: AppLocalization.string("With the view key and the address, restores this wallet.")
        case .moneroViewKey: AppLocalization.string("With the address, shows this wallet's funds without spending them.")
        case .accountPublicKey: AppLocalization.string("Watches every address of this account without spending.")
        case .zcashViewingKey: AppLocalization.string("Shows this account's shielded and transparent funds, received and sent, without spending them.")
        }
    }

    /// Whether the key can sign: shown covered under a `ScamWarning`, never as a QR.
    var spends: Bool { self == .privateKey || self == .moneroSpendKey }
}

/// A wallet's keys, as other wallets import them. Core lists what this
/// wallet can export and writes each in its network's encoding; every export
/// is shown after device authentication, only on a screen still on show
/// (`SecretRevealState`), and a copy stays on this device for a minute.
struct WalletKeyExportView: View {
    let store: AppState
    let wallet: WalletState
    @Environment(\.scenePhase) private var scenePhase
    /// `nil` until core has listed them, or while that read failed.
    @State private var kinds: [WalletKeyKind]?
    @State private var listingError: String?
    @State private var password = ""
    @State private var reveal = SecretRevealState<WalletKeyExport>()

    private var needsPassword: Bool { wallet.signing.requiresPassword }

    var body: some View {
        SpectraForm {
            if let listingError {
                Section {
                    Text(listingError).foregroundStyle(.red)
                    Button(AppLocalization.string("Retry")) { Task { await loadKinds() } }
                }
            }
            Section {
                ForEach(kinds ?? [], id: \.self) { kind in
                    Button {
                        Task { await export(kind) }
                    } label: {
                        VStack(alignment: .leading, spacing: SpectraLayout.Space.xxs) {
                            Text(kind.title).foregroundStyle(Color.primary)
                            Text(kind.subtitle).font(.footnote).foregroundStyle(.secondary)
                        }
                    }.formRowButtonStyle().disabled(reveal.isRevealing || (needsPassword && password.isEmpty))
                }
            } footer: {
                Text(AppLocalization.string("Anyone with a private or spend key controls this wallet's funds; anyone with a view or account key sees all of its activity."))
            }
            if needsPassword {
                Section {
                    SecureField(AppLocalization.string("Wallet Password"), text: $password)
                        .textInputAutocapitalization(.never).autocorrectionDisabled().privacySensitive()
                }
            }
            if let error = reveal.errorMessage {
                Section { Text(error).foregroundStyle(.red) }
            }
        }
        .navigationTitle(WalletAction.exportKeys.title).inlineNavigationTitle()
        .task { await loadKinds() }
        .onChange(of: scenePhase) { _, phase in
            reveal.setSceneIsActive(phase == .active)
            // Native authentication may briefly make the scene inactive.
            // Leaving the app invalidates the request as well as what it shows.
            if phase == .background {
                password = ""
                reveal.invalidate()
            }
        }
        .onChange(of: store.wallet(for: wallet.id) != nil) { _, walletStillExists in
            if !walletStillExists { reveal.invalidate() }
        }
        .onAppear { reveal.activate(sceneIsActive: scenePhase == .active) }
        .onDisappear {
            password = ""
            reveal.deactivate()
        }
        .pageSheet(isPresented: $reveal.isShowingSecret, onDismiss: { reveal.clearSecret() }) {
            if let export = reveal.revealed {
                WalletKeyRevealSheet(export: export) { reveal.isShowingSecret = false }
            }
        }
    }

    private func loadKinds() async {
        listingError = nil
        do {
            kinds = try await store.bridge.ready().walletKeyExports(walletId: wallet.id)
        } catch {
            kinds = nil
            listingError = userErrorMessage(error)
        }
    }

    private func export(_ kind: WalletKeyKind) async {
        let supplied = needsPassword ? password : nil
        let result = await reveal.reveal(canPresent: {
            store.wallet(for: wallet.id) != nil
        }, operation: {
            try await store.exportWalletKey(for: wallet, kind: kind, password: supplied)
        })
        if result == true { password = "" }
    }
}

/// A revealed key, wherever one is: behind the secret shield, copied to this
/// device alone for a minute, and gone when the sheet is.
struct WalletKeyRevealSheet: View {
    let export: WalletKeyExport
    let done: () -> Void
    @State private var didCopy = false

    var body: some View {
        NavigationStack {
            ScrollView(showsIndicators: false) {
                VStack(alignment: .leading, spacing: SpectraLayout.Space.m) {
                    if export.kind.spends { ScamWarning(secret: .key) }
                    Text(AppLocalization.string(export.format.note)).font(.subheadline).foregroundStyle(.secondary)
                    if export.kind.spends {
                        CoveredSecret { value }
                    } else {
                        QRCodeImage(address: export.value).frame(maxWidth: 220).frame(maxWidth: .infinity)
                            .padding(SpectraLayout.Space.m).background(Color.white, in: .rect(cornerRadius: SpectraLayout.Radius.inner))
                        value
                    }
                    Text(AppLocalization.string("A copied key stays on this device and leaves the clipboard after a minute."))
                        .font(.footnote).foregroundStyle(.secondary)
                }.secretShield().padding(SpectraLayout.Space.l).spectraBubbleFill().spectraCardFill().padding(SpectraLayout.Space.l)
            }
            .navigationTitle(export.kind.title).inlineNavigationTitle()
            .toolbar {
                ToolbarItem(placement: .confirmationAction) {
                    Button(AppLocalization.string("Done"), action: done)
                }
            }
        }
    }

    @ViewBuilder
    private var value: some View {
        Text(verbatim: breakableAnywhere(export.value)).font(.body.monospaced()).privacySensitive()
            .padding(SpectraLayout.Space.m).frame(maxWidth: .infinity, alignment: .leading)
            .spectraInputFieldStyle(cornerRadius: SpectraLayout.Radius.inner)
        Button {
            copySecretToPasteboard(export.value)
            didCopy = true
        } label: {
            Label(AppLocalization.string(didCopy ? "Copied" : "Copy"), systemImage: didCopy ? "checkmark" : "doc.on.doc")
                .font(.subheadline.weight(.semibold))
        }.spectraCardButton()
    }
}
