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
    let firstActivityDateText: String
    @Environment(\.scenePhase) private var scenePhase
    @State private var seedReveal = SecretRevealState<String>()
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
        Form {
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
                            Text(displayedWallet.name).foregroundStyle(.secondary).lineLimit(1)
                            Image(systemName: "chevron.right").font(.footnote.weight(.semibold)).foregroundStyle(.tertiary)
                        }
                    }
                }
            }
            if offers(.revealPhrase) {
                Section {
                    if requiresSeedPhrasePassword {
                        SecureField(AppLocalization.string("Wallet Password"), text: $seedReveal.passwordInput)
                            .textInputAutocapitalization(.never).autocorrectionDisabled().privacySensitive()
                    }
                    Button {
                        spectraHaptic(.medium)
                        let password = requiresSeedPhrasePassword ? seedReveal.passwordInput : nil
                        Task { await revealSeedPhrase(password: password) }
                    } label: {
                        Label(
                            seedReveal.isRevealing
                                ? AppLocalization.format("Checking %@…", DeviceBiometry.current.name)
                                : AppLocalization.string("Show Seed Phrase"),
                            systemImage: requiresSeedPhrasePassword ? "lock.shield" : DeviceBiometry.current.symbol
                        )
                    }.disabled(
                        seedReveal.isRevealing || !displayedWallet.signing.hasSeedPhrase
                            || (requiresSeedPhrasePassword
                                && seedReveal.passwordInput.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty))
                } header: {
                    Text(AppLocalization.string("Security"))
                } footer: {
                    if requiresSeedPhrasePassword {
                        Text(AppLocalization.format("seedReveal.password_hint_format", DeviceBiometry.current.name))
                    }
                }
            }
            if offers(.exportKeys) {
                Section {
                    NavigationLink {
                        WalletKeyExportView(store: store, wallet: displayedWallet)
                    } label: {
                        Label(WalletAction.exportKeys.title, systemImage: WalletAction.exportKeys.systemImage)
                    }
                } footer: {
                    Text(note(.exportKeys))
                }
            }
            if offers(.addToNetwork) {
                Section {
                    NavigationLink {
                        WalletCopyView(store: store, wallet: displayedWallet)
                    } label: {
                        Label(WalletAction.addToNetwork.title, systemImage: WalletAction.addToNetwork.systemImage)
                    }
                } footer: {
                    Text(note(.addToNetwork))
                }
            }
            Section(AppLocalization.string("Details")) {
                SpectraValueRow(label: AppLocalization.string("Wallet ID"), value: wallet.id).textSelection(.enabled)
                if let derivationPathsText {
                    SpectraValueRow(label: AppLocalization.string("Derivation Path"), value: derivationPathsText).textSelection(.enabled)
                }
                SpectraValueRow(label: AppLocalization.string("First Activity"), value: firstActivityDateText).textSelection(.enabled)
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
            AppLocalization.string("Cannot Reveal Seed Phrase"),
            isPresented: .isPresent($seedReveal.errorMessage)
        ) {
            Button(AppLocalization.string("OK"), role: .cancel) {}
        } message: {
            Text(seedReveal.errorMessage ?? AppLocalization.string("Something went wrong. Try again."))
        }.onChange(of: (store.wallet(for: wallet.id) != nil)) { _, walletStillExists in
            if !walletStillExists {
                isShowingDeleteWalletAlert = false
                seedReveal.invalidate()
            }
        }.onChange(of: scenePhase) { _, newPhase in
            seedReveal.setSceneIsActive(newPhase == .active)
            // Native authentication may briefly make the scene inactive.
            // Leaving the app invalidates the request as well as its presentation.
            if newPhase == .background { seedReveal.invalidate() }
        }
        .onAppear { seedReveal.activate(sceneIsActive: scenePhase == .active) }
        .onDisappear { seedReveal.deactivate() }
        .pageSheet(
            isPresented: $seedReveal.isShowingSecret,
            onDismiss: {
                seedReveal.clearSecret()
            }
        ) {
            SeedPhraseRevealSheet(phrase: seedReveal.revealed ?? "", done: { seedReveal.isShowingSecret = false }) {
                EmptyView()
            }
        }
    }
    private func revealSeedPhrase(password: String? = nil) async {
        let result = await seedReveal.reveal(canPresent: {
            store.wallet(for: wallet.id) != nil
        }, operation: {
            try await store.revealSeedPhrase(for: wallet, password: password)
        })
        if let result { spectraNotificationHaptic(result ? .success : .error) }
    }
}

/// A revealed phrase, wherever one is: its words behind the secret shield,
/// gone when the sheet is.
struct SeedPhraseRevealSheet<Notes: View>: View {
    let phrase: String
    let done: () -> Void
    /// What else restoring the wallet takes, beside its words.
    @ViewBuilder let notes: () -> Notes

    var body: some View {
        NavigationStack {
            ScrollView(showsIndicators: false) {
                VStack(alignment: .leading, spacing: SpectraLayout.Space.m) {
                    Text(
                        AppLocalization.string(
                            "Write this down and keep it offline. Anyone with this phrase can control your funds.")
                    ).font(.subheadline).foregroundStyle(.secondary)
                    // Numbered as it was shown when created, so it is copied
                    // down in order. No Copy: Add to Another Network takes a
                    // phrase to another network without the clipboard.
                    SeedPhraseWordGrid(words: phrase.split(whereSeparator: \.isWhitespace).map(String.init))
                    notes()
                }.secretShield().padding(SpectraLayout.Space.l).spectraBubbleFill().spectraCardFill()
                    .padding(SpectraLayout.Space.l)
            }.navigationTitle(AppLocalization.string("Seed Phrase")).inlineNavigationTitle().toolbar {
                ToolbarItem(placement: .confirmationAction) {
                    Button(AppLocalization.string("Done"), action: done)
                }
            }
        }
    }
}
