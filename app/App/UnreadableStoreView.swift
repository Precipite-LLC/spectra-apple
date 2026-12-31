import SpectraCore
import SwiftUI

/// The store holds data this build cannot read. Nothing else can run, so
/// this is the whole app until the data is discarded: the wallets the data
/// still names, each with the way to its phrase or key, and then the reset.
struct UnreadableStoreView: View {
    let store: AppState
    @State private var state: UnreadableStoreState

    init(store: AppState) {
        self.store = store
        _state = State(initialValue: UnreadableStoreState(
            read: { try await store.bridge.unreadableStore() },
            discard: { await store.discardUnreadableStore(acceptUnlisted: $0) }))
    }

    var body: some View {
        NavigationStack {
            SpectraList {
                Section {
                    VStack(spacing: SpectraLayout.Space.m) {
                        Image(systemName: "exclamationmark.triangle.fill").font(.system(size: 40, weight: .semibold))
                            .foregroundStyle(.spectraWarning)
                        Text(AppLocalization.string("content.unreadable.title")).font(.title3.weight(.semibold))
                        Text(AppLocalization.string("content.unreadable.detail")).font(.subheadline)
                            .foregroundStyle(.secondary)
                    }.multilineTextAlignment(.center).frame(maxWidth: .infinity)
                }
                if let listed = state.listed {
                    wallets(listed)
                    reset
                } else if let error = state.error {
                    WalletToolErrorSection(message: error)
                    Section { Button(AppLocalization.string("Retry")) { Task { await state.load() } } }
                } else {
                    WalletToolLoadingSection()
                }
            }
        }
        .task { await state.load() }
    }

    @ViewBuilder
    private func wallets(_ listed: UnreadableStore) -> some View {
        if !listed.wallets.isEmpty {
            Section(AppLocalization.string("Wallets")) {
                ForEach(listed.wallets, id: \.id) { wallet in
                    NavigationLink {
                        UnreadableWalletView(store: store, wallet: wallet)
                    } label: {
                        row(wallet)
                    }
                }
            }
        } else if listed.complete {
            WalletToolEmptySection(message: AppLocalization.string("content.unreadable.empty"))
        }
        if !listed.complete {
            Section {
                Label(AppLocalization.string("content.unreadable.unlisted"), systemImage: "exclamationmark.triangle")
                    .foregroundStyle(Color.spectraWarning)
            }
        }
    }

    private func row(_ wallet: UnreadableWallet) -> some View {
        VStack(alignment: .leading, spacing: SpectraLayout.Space.xs) {
            Text(verbatim: wallet.displayName).font(.subheadline.weight(.semibold))
            fact(AppLocalization.string("Network"), Text(verbatim: wallet.networkName).font(.footnote))
            fact(AppLocalization.string("Address"), Text(wallet.addressText).font(.caption.monospaced()))
            if let path = wallet.pathText {
                fact(AppLocalization.string("Derivation Path"), Text(verbatim: path).font(.caption.monospaced()))
            }
        }
    }

    private func fact(_ label: String, _ value: Text) -> some View {
        HStack(spacing: SpectraLayout.Space.s) {
            Text(label).font(.footnote).foregroundStyle(.secondary)
            value.lineLimit(1).truncationMode(.middle)
        }
    }

    private var reset: some View {
        Section {
            Button(role: .destructive) {
                state.question = .reset
            } label: {
                Label(AppLocalization.string("content.unreadable.reset"), systemImage: "trash").foregroundStyle(.red)
            }
            .disabled(state.isDiscarding)
            .confirmationDialog(
                AppLocalization.string("content.unreadable.confirm"), isPresented: asks(.reset), titleVisibility: .visible
            ) { answer(.reset) }
            .confirmationDialog(
                AppLocalization.string("content.unreadable.confirmUnlisted"), isPresented: asks(.unlisted),
                titleVisibility: .visible
            ) { answer(.unlisted) }
            if let error = state.error { Text(error).font(.footnote).foregroundStyle(.red) }
        }
    }

    private func answer(_ question: UnreadableStoreState.Question) -> some View {
        Button(AppLocalization.string("content.unreadable.reset"), role: .destructive) {
            Task { await state.confirm(question) }
        }
    }

    /// Whether `question` is the one on screen. Its dialog closing leaves
    /// alone the question that followed it.
    private func asks(_ question: UnreadableStoreState.Question) -> Binding<Bool> {
        Binding(
            get: { state.question == question },
            set: { if !$0, state.question == question { state.question = nil } })
    }
}

/// One wallet of a store that does not open: what the store still says of it,
/// and its phrase or key, shown as `WalletAdvancedDetailsView` and
/// `WalletKeyExportView` show an open wallet's.
private struct UnreadableWalletView: View {
    private enum Secret { case recovery(RevealedRecovery), key(WalletKeyExport) }

    let store: AppState
    let wallet: UnreadableWallet
    @Environment(\.scenePhase) private var scenePhase
    @State private var reveal = SecretRevealState<Secret>()
    /// What was last asked for, which the row checking names.
    @State private var asked = RecoverySecret.phrase

    private var needsPassword: Bool { wallet.signing.requiresPassword }

    var body: some View {
        SpectraForm {
            Section {
                SpectraValueRow(label: AppLocalization.string("Network"), value: wallet.networkName)
                VStack(alignment: .leading, spacing: SpectraLayout.Space.xs) {
                    Text(AppLocalization.string("Address")).font(.subheadline).foregroundStyle(.secondary)
                    Text(wallet.addressText).font(.callout.monospaced()).textSelection(.enabled)
                }
                UnreadableWalletNotes(wallet: wallet)
                SpectraValueRow(label: AppLocalization.string("Wallet ID"), value: wallet.id).textSelection(.enabled)
            } footer: {
                if wallet.signing.isWatchOnly, wallet.address != nil {
                    Text(AppLocalization.string(
                        "You can't recover this wallet after deletion unless you still have this address."))
                }
            }
            if !wallet.signing.isWatchOnly { secret }
            if let error = reveal.errorMessage {
                Section { Text(error).foregroundStyle(.red) }
            }
        }
        .navigationTitle(wallet.displayName).inlineNavigationTitle()
        .onChange(of: scenePhase) { _, phase in
            reveal.setSceneIsActive(phase == .active)
            // Native authentication may briefly make the scene inactive.
            // Leaving the app invalidates the request as well as what it shows.
            if phase == .background { reveal.invalidate() }
        }
        .onAppear { reveal.activate(sceneIsActive: scenePhase == .active) }
        .onDisappear { reveal.deactivate() }
        .pageSheet(isPresented: $reveal.isShowingSecret, onDismiss: { reveal.clearSecret() }) {
            switch reveal.revealed {
            case .recovery(let revealed)?:
                RecoveryRevealSheet(revealed: revealed, done: { reveal.isShowingSecret = false }) {
                    UnreadableWalletNotes(wallet: wallet)
                }
            case .key(let export)?:
                WalletKeyRevealSheet(export: export) { reveal.isShowingSecret = false }
            case nil: EmptyView()
            }
        }
    }

    private var secret: some View {
        Section {
            if needsPassword {
                SecureField(AppLocalization.string("Wallet Password"), text: $reveal.passwordInput)
                    .textInputAutocapitalization(.never).autocorrectionDisabled().privacySensitive()
            }
            if wallet.signing.hasSeedPhrase {
                revealButton(.phrase, title: WalletAction.revealPhrase.title)
                if wallet.hasPassphrase {
                    revealButton(.passphrase, title: WalletAction.revealPassphrase.title)
                }
            } else {
                revealButton(.phrase, title: AppLocalization.string("Show Private Key"))
            }
        } header: {
            Text(AppLocalization.string("Security"))
        } footer: {
            VStack(alignment: .leading, spacing: SpectraLayout.Space.s) {
                if !wallet.signing.hasSeedPhrase {
                    Text(AppLocalization.string("Anyone with a private or spend key controls this wallet's funds; anyone with a view or account key sees all of its activity."))
                } else if needsPassword {
                    Text(AppLocalization.format("seedReveal.password_hint_format", DeviceBiometry.current.name))
                }
                if wallet.hasPassphrase { Text(RevealedRecovery.passphraseNote) }
            }
        }
    }

    private func revealButton(_ secret: RecoverySecret, title: String) -> some View {
        SecretRevealButton(
            title: title, isRevealing: reveal.isRevealing && asked == secret, needsPassword: needsPassword
        ) {
            asked = secret
            let password = needsPassword ? reveal.passwordInput : nil
            Task { await revealSecret(secret, password: password) }
        }.disabled(
            reveal.isRevealing
                || (needsPassword && reveal.passwordInput.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty))
    }

    private func revealSecret(_ secret: RecoverySecret, password: String?) async {
        let result = await reveal.reveal(canPresent: { store.storeStatus == .unreadable }, operation: {
            if wallet.signing.hasSeedPhrase {
                return .recovery(try await store.reveal(
                    secret, walletId: wallet.id, name: wallet.displayName, password: password))
            }
            return .key(try await store.exportUnreadableWalletKey(
                walletId: wallet.id, name: wallet.displayName, password: password))
        })
        if let result { spectraNotificationHaptic(result ? .success : .error) }
    }
}

/// The path the wallet's phrase restores it on, or that the path is lost. On
/// the wallet's page and beside what is revealed.
private struct UnreadableWalletNotes: View {
    let wallet: UnreadableWallet

    var body: some View {
        if let path = wallet.pathText {
            SpectraValueRow(label: AppLocalization.string("Derivation Path"), value: path).textSelection(.enabled)
        }
        if wallet.hasLostPath { RecoveryWarning(message: AppLocalization.string("content.unreadable.pathLost")) }
    }
}

private extension UnreadableWallet {
    var displayName: String { name ?? AppLocalization.string("Unknown") }
    var networkName: String { chainId?.displayName ?? AppLocalization.string("Unknown") }

    /// Its address as a person reads one; as it is stored where the network
    /// it is on is not known.
    var addressText: AttributedString {
        guard let address else { return AttributedString(AppLocalization.string("Unknown")) }
        return chainId.map { readableAddress(address, chain: $0) } ?? groupedAddress(address)
    }

    /// `nil` for a wallet that has none.
    var pathText: String? { derivationPath ?? (hasLostPath ? AppLocalization.string("Unknown") : nil) }

    /// A phrase whose wallet's row is lost, and the path with it. A row that
    /// reads and names no path is of a wallet that derives without one, and a
    /// row that reads names its network.
    var hasLostPath: Bool { signing.hasSeedPhrase && derivationPath == nil && chainId == nil }
}
