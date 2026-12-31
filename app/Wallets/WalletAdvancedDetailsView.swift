import SpectraCore
import SwiftUI

/// The wallet's name, recovery phrase, identifiers and deletion.
///
/// Revealing the phrase and deleting the wallet are rare, and one is sensitive
/// and the other irreversible, so each is a row a level down, and the details
/// page is only what the wallet holds.
struct WalletAdvancedDetailsView: View {
    let store: AppState
    let wallet: WalletState
    /// What core offers for managing the wallet, in its order.
    let manageOffers: [WalletActionOffer]
    let derivationPathsText: String?
    let firstActivityDateText: String?
    @Environment(\.scenePhase) private var scenePhase
    @State private var recovery = SecretRevealState<RevealedRecovery>()
    /// What was last asked for, which the row checking and an error name.
    @State private var asked = RecoverySecret.phrase
    @State private var isShowingDeleteWalletAlert: Bool = false
    private var displayedWallet: WalletState {
        store.wallet(for: wallet.id) ?? wallet
    }
    private func offers(_ action: WalletAction) -> Bool { manageOffers.contains { $0.action == action } }
    private func note(_ action: WalletAction) -> String {
        AppLocalization.string(manageOffers.first { $0.action == action }?.note ?? "")
    }
    private var isWatchOnly: Bool { displayedWallet.signing.isWatchOnly }
    private var isPrivateKeyWallet: Bool { displayedWallet.signing.isPrivateKey }
    private var requiresSeedPhrasePassword: Bool { displayedWallet.signing.requiresPassword }
    private var deleteWalletMessage: String {
        if isWatchOnly {
            return AppLocalization.string("You can't recover this wallet after deletion unless you still have this address.")
        }
        if isPrivateKeyWallet {
            return AppLocalization.string("Please keep this private key because you can't recover this wallet after deletion.")
        }
        return AppLocalization.string("Please take note of your seed phrase because you can't recover this wallet after deletion.")
    }
    var body: some View {
        SpectraForm {
            if offers(.rename) {
                Section {
                    Button {
                        spectraHaptic(.light)
                        store.beginEditingWallet(displayedWallet)
                    } label: {
                        HStack(spacing: SpectraLayout.Space.s) {
                            Text(AppLocalization.string("Name")).foregroundStyle(Color.primary)
                            Spacer(minLength: SpectraLayout.Space.s)
                            // Concrete label colours: a button's hierarchical
                            // styles derive from its tint, which drew the name orange.
                            Text(displayedWallet.name).foregroundStyle(Color.secondary).lineLimit(1)
                            Image(systemName: "chevron.right").font(.footnote.weight(.semibold))
                                .foregroundStyle(Color.secondary.opacity(0.6))
                        }
                    }.formRowButtonStyle()
                }
            }
            if offers(.revealPhrase) || offers(.exportKeys) || offers(.addToNetwork) {
                Section {
                    if offers(.revealPhrase) {
                        if requiresSeedPhrasePassword {
                            SecureField(AppLocalization.string("Wallet Password"), text: $recovery.passwordInput)
                                .textInputAutocapitalization(.never).autocorrectionDisabled().privacySensitive()
                        }
                        revealButton(.phrase, title: WalletAction.revealPhrase.title)
                        if offers(.revealPassphrase) {
                            revealButton(.passphrase, title: WalletAction.revealPassphrase.title)
                        }
                    }
                    if offers(.exportKeys) {
                        NavigationLink {
                            WalletKeyExportView(store: store, wallet: displayedWallet)
                        } label: {
                            Label(WalletAction.exportKeys.title, systemImage: WalletAction.exportKeys.systemImage)
                        }.accessibilityHint(note(.exportKeys))
                    }
                    if offers(.addToNetwork) {
                        NavigationLink {
                            WalletCopyView(store: store, wallet: displayedWallet)
                        } label: {
                            Label(WalletAction.addToNetwork.title, systemImage: WalletAction.addToNetwork.systemImage)
                        }.accessibilityHint(note(.addToNetwork))
                    }
                } header: {
                    Text(AppLocalization.string("Security"))
                } footer: {
                    if requiresSeedPhrasePassword || offers(.revealPassphrase) {
                        VStack(alignment: .leading, spacing: SpectraLayout.Space.s) {
                            if requiresSeedPhrasePassword {
                                Text(AppLocalization.format("seedReveal.password_hint_format", DeviceBiometry.current.name))
                            }
                            if offers(.revealPassphrase) { Text(note(.revealPassphrase)) }
                        }
                    }
                }
            }
            // A private key has no path, and whoever declined the terms is
            // shown no activity: no heading over nothing.
            if derivationPathsText != nil || firstActivityDateText != nil {
                Section(AppLocalization.string("Details")) {
                    if let derivationPathsText {
                        SpectraValueRow(label: AppLocalization.string("Derivation Path"), value: derivationPathsText)
                            .textSelection(.enabled)
                    }
                    if let firstActivityDateText {
                        SpectraValueRow(label: AppLocalization.string("First Activity"), value: firstActivityDateText)
                            .textSelection(.enabled)
                    }
                }
            }
            if offers(.delete) {
                Section {
                    Button(role: .destructive) {
                        spectraHaptic(.medium)
                        isShowingDeleteWalletAlert = true
                    } label: {
                        Label(AppLocalization.string("Delete Wallet"), systemImage: "trash").foregroundStyle(.red)
                    }
                }
            }
        }.navigationTitle(AppLocalization.string("Manage Wallet")).inlineNavigationTitle()
        .navigationDestination(
            isPresented: Binding(
                get: { store.walletImport.isPresented && store.walletImport.editingWalletId == wallet.id },
                set: { isPresented in
                    if !isPresented { store.walletImport.isPresented = false }
                }
            )
        ) {
            SetupView(store: store, draft: store.walletImport.draft)
        }.alert(AppLocalization.string("Delete Wallet?"), isPresented: $isShowingDeleteWalletAlert) {
            Button(AppLocalization.string("Delete"), role: .destructive) {
                Task { await store.deleteWallet(wallet) }
            }
            Button(AppLocalization.string("Cancel"), role: .cancel) {
                isShowingDeleteWalletAlert = false
            }
        } message: {
            Text(deleteWalletMessage)
        }.alert(
            AppLocalization.string(asked == .phrase ? "Cannot Reveal Seed Phrase" : "Cannot Reveal Passphrase"),
            isPresented: .isPresent($recovery.errorMessage)
        ) {
            Button(AppLocalization.string("OK"), role: .cancel) {}
        } message: {
            Text(recovery.errorMessage ?? AppLocalization.string("Something went wrong. Try again."))
        }.onChange(of: (store.wallet(for: wallet.id) != nil)) { _, walletStillExists in
            if !walletStillExists {
                isShowingDeleteWalletAlert = false
                recovery.invalidate()
            }
        }.onChange(of: scenePhase) { _, newPhase in
            recovery.setSceneIsActive(newPhase == .active)
            // Native authentication may briefly make the scene inactive.
            // Leaving the app invalidates the request as well as its presentation.
            if newPhase == .background { recovery.invalidate() }
        }
        .onAppear { recovery.activate(sceneIsActive: scenePhase == .active) }
        .onDisappear { recovery.deactivate() }
        .pageSheet(
            isPresented: $recovery.isShowingSecret,
            onDismiss: {
                recovery.clearSecret()
            }
        ) {
            if let revealed = recovery.revealed {
                RecoveryRevealSheet(revealed: revealed, done: { recovery.isShowingSecret = false }) { EmptyView() }
            }
        }
    }
    private func revealButton(_ secret: RecoverySecret, title: String) -> some View {
        SecretRevealButton(
            title: title, isRevealing: recovery.isRevealing && asked == secret, needsPassword: requiresSeedPhrasePassword
        ) {
            asked = secret
            let password = requiresSeedPhrasePassword ? recovery.passwordInput : nil
            Task { await reveal(secret, password: password) }
        }.disabled(
            recovery.isRevealing || !displayedWallet.signing.hasSeedPhrase
                || (requiresSeedPhrasePassword
                    && recovery.passwordInput.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty))
    }
    private func reveal(_ secret: RecoverySecret, password: String?) async {
        let result = await recovery.reveal(canPresent: {
            store.wallet(for: wallet.id) != nil
        }, operation: {
            try await store.reveal(secret, walletId: wallet.id, name: wallet.name, password: password)
        })
        if let result { spectraNotificationHaptic(result ? .success : .error) }
    }
}
