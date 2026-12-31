import Foundation
import SpectraCore
import SwiftUI

/// One page of wallet setup. The network and the method were chosen before
/// the form opened; the form lives in the `@Bindable` draft, and the store
/// supplies app-wide state and performs the import.
struct SetupView: View {
    private let store: AppState
    @Bindable var draft: WalletImportDraft
    /// The page this screen shows. Each page is its own pushed screen, so the
    /// system back button and the swipe step back one page at a time.
    private let setupPage: WalletSetupPage
    @State private var nextPage: WalletSetupPage?
    @State private var isEditingWatchedAddresses = false
    /// The name core gives a wallet whose name is left blank, shown where the
    /// name is typed.
    @State private var defaultWalletName: String?
    init(store: AppState, draft: WalletImportDraft, page: WalletSetupPage? = nil) {
        self.store = store
        self.draft = draft
        setupPage = page ?? draft.setupFlow.pages.first ?? .walletName
    }
    private var isEditingWallet: Bool { draft.isEditingWallet }
    private var pageTitle: String { setupPage.title(mode: draft.mode) }
    private var nextPageInFlow: WalletSetupPage? { draft.setupFlow.next(after: setupPage) }
    /// Whether this page's part of the form is complete enough to leave it.
    /// Pages before it were complete when they were left.
    private var isPageComplete: Bool {
        switch setupPage {
        case .seedPhrase: draft.isSecretComplete
        case .backupVerification: draft.isBackupVerificationComplete
        case .watchAddresses: store.canImportWallet
        case .walletName:
            store.canImportWallet && (!draft.mode.takesWalletPassword || draft.walletPasswordValidationError == nil)
        }
    }
    private var isPrimaryActionEnabled: Bool {
        guard !store.walletImport.isBusy, isPageComplete else { return false }
        return nextPageInFlow != nil || store.canImportWallet
    }
    /// "Next" while the flow has pages left, and what the submit does on the
    /// last one.
    private var primaryActionTitle: String {
        switch nextPageInFlow {
        case .backupVerification: return AppLocalization.string("import_flow.continue_to_backup_verification")
        case .some: return AppLocalization.string("Next")
        case nil: break
        }
        switch draft.mode {
        case .edit: return AppLocalization.string("import_flow.save_wallet")
        case .setup(.createPhrase): return AppLocalization.string("import_flow.create_wallet")
        case .setup(.watchAddresses), .setup(.watchAccountXpub), .setup(.watchViewKey), .setup(.watchMultisig):
            return AppLocalization.string("import_flow.watch_addresses")
        case .setup: return AppLocalization.string("import_flow.import_wallet")
        }
    }
    /// One field, which is its card, under its title and over what it says
    /// of itself.
    private func fieldCard<Field: View>(
        _ title: String? = nil, note: String? = nil, noteColor: Color = .secondary, @ViewBuilder field: () -> Field
    ) -> some View {
        VStack(alignment: .leading, spacing: SpectraLayout.Space.s) {
            if let title { SpectraSectionHeader(title: title) }
            field()
                .foregroundStyle(Color.primary)
                .padding(SpectraLayout.cardPadding)
                .frame(maxWidth: .infinity, alignment: .leading)
                .spectraCardFill()
            if let note, !note.isEmpty { fieldNote(note, color: noteColor) }
        }
    }
    private func fieldNote(_ text: String, color: Color = .secondary) -> some View {
        Text(text).font(.footnote).foregroundStyle(color)
            .fixedSize(horizontal: false, vertical: true)
            .padding(.horizontal, SpectraLayout.rowHorizontal)
    }
    private var walletPasswordStepSection: some View {
        VStack(alignment: .leading, spacing: SpectraLayout.Space.s) {
            SpectraSectionHeader(title: AppLocalization.string("import_flow.wallet_password_optional"))
            SpectraCardRows {
                SecureField(AppLocalization.string("import_flow.wallet_password_field"), text: $draft.walletPassword)
                    .textInputAutocapitalization(.never).autocorrectionDisabled().spectraRowPadding()
                SecureField(
                    AppLocalization.string("import_flow.wallet_password_confirmation_field"), text: $draft.walletPasswordConfirmation)
                    .textInputAutocapitalization(.never).autocorrectionDisabled().spectraRowPadding()
            }
            .foregroundStyle(Color.primary)
            if let walletPasswordValidationError = draft.walletPasswordValidationError {
                fieldNote(walletPasswordValidationError, color: .red)
            } else if draft.walletPasswordInput?.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty == false {
                fieldNote(AppLocalization.string("import_flow.wallet_password_success"), color: .green)
            } else {
                fieldNote(AppLocalization.string("import_flow.wallet_password_subtitle"))
            }
        }
    }
    private func watchedAddressValidationMessage(
        entries: [String], assetDisplayName: String, validator: (String) -> Bool
    ) -> (message: String, color: Color) {
        let localizedAssetName = assetDisplayName
        // Nothing typed yet: the page and the field already say what goes here.
        if entries.isEmpty { return ("", Color.secondary) }
        if !entries.allSatisfy(validator) {
            return (AppLocalization.format("Every line must contain a valid %@ address.", localizedAssetName), .red.opacity(0.9))
        }
        let count = entries.count
        return (
            AppLocalization.format("%lld valid %@ addresses ready to import.", count: count, count, localizedAssetName),
            .green.opacity(0.9)
        )
    }
    /// The network this wallet is added on, chosen before the form, and how
    /// far through the form this page is. What the page asks for is its title.
    @ViewBuilder
    private var setupHeader: some View {
        if !isEditingWallet, let chain = draft.chain, let entry = chain.entry {
            HStack(spacing: SpectraLayout.Space.s) {
                CoinBadge(artworkName: entry.artworkName, fallbackText: entry.coinSymbol, color: entry.color.color, size: SpectraLayout.Badge.inline, kind: .chain)
                Text(chain.displayName).font(.headline).foregroundStyle(.secondary)
                Spacer(minLength: SpectraLayout.Space.s)
                stepIndicator
            }
            .padding(.horizontal, SpectraLayout.Space.xs)
        }
    }
    /// "Step 2 of 3", with a segment per page: where this page sits in the flow.
    @ViewBuilder
    private var stepIndicator: some View {
        let pages = draft.setupFlow.pages
        if pages.count > 1, let index = draft.setupFlow.index(of: setupPage) {
            HStack(spacing: SpectraLayout.Space.xs) {
                ForEach(pages.indices, id: \.self) { position in
                    Capsule().fill(position <= index ? AnyShapeStyle(.tint) : AnyShapeStyle(SpectraLayout.insetFill))
                        .frame(width: 18, height: 4)
                }
            }
            .accessibilityElement(children: .ignore)
            .accessibilityLabel(AppLocalization.format("Step %lld of %lld", index + 1, pages.count))
        }
    }
    /// Single rendering entry point for the page body: a switch over
    /// `setupPage` makes the page → content map structural.
    @ViewBuilder
    private var pageContent: some View {
        switch setupPage {
        case .watchAddresses:
            watchPageContent
        case .seedPhrase:
            WalletSecretStep(store: store, draft: draft, showsBackupVerification: false)
        case .backupVerification:
            WalletSecretStep(store: store, draft: draft, showsBackupVerification: true)
        case .walletName:
            walletNamePageContent
        }
    }
    /// A watch import's one field: addresses on the network, each judged by
    /// core's watch-only rule, or the account public key that stands in for
    /// the whole account.
    @ViewBuilder
    private var watchPageContent: some View {
        if let chain = draft.chain {
            switch draft.method {
            case .watchAccountXpub:
                // A network whose accounts are descriptors also watches one
                // key's output descriptor.
                let formats = walletSetupDescriptor(chain: chain).options
                    .first { $0.method == .watchAccountXpub }?.formats ?? []
                fieldCard(
                    AppLocalization.string("Account Public Key"),
                    note: formats.contains(where: { $0.format == .accountDescriptor })
                        ? formats.map { AppLocalization.string($0.note) }.joined(separator: " · ") : nil
                ) {
                    keyField(
                        chain.accountKeyPrefixes.map { "\($0)…" }.joined(separator: " / "),
                        text: $draft.accountXpubInput, lines: 1...6)
                }
            case .watchMultisig:
                fieldCard(
                    AppLocalization.string("Multisig Policy"),
                    note: AppLocalization.string("Spectra watches the account and builds its transactions for its signers to sign.")
                ) {
                    keyField(
                        walletSetupDescriptor(chain: chain).options.first { $0.method == .watchMultisig }?
                            .formats.first.map { AppLocalization.string($0.note) } ?? "",
                        text: $draft.descriptorInput, lines: 4...10)
                }
            case .watchViewKey:
                // Monero's key comes with the wallet's address; a Zcash
                // viewing key names its own addresses.
                let takesAddress = draft.viewKeyTakesAddress
                if takesAddress {
                    fieldCard(AppLocalization.string("Primary Address")) {
                        keyField(chain.displayName, text: $draft.watchOnlyInput, lines: 1...4)
                    }
                }
                fieldCard(
                    AppLocalization.string(takesAddress ? "Private View Key" : "Viewing Key"),
                    note: AppLocalization.string(takesAddress
                        ? "A view key shows what the wallet receives, not what it spends: its balance does not drop when it pays from another device."
                        : "A viewing key shows what the account receives and spends, shielded and transparent, and cannot spend it.")
                ) {
                    keyField(
                        draft.viewKeyFormats.first { $0.format != .address }.map { AppLocalization.string($0.note) } ?? "",
                        text: $draft.viewKeyInput, lines: 1...6)
                }
            default:
                let validation = watchedAddressValidationMessage(
                    entries: draft.watchOnlyEntries,
                    assetDisplayName: chain.displayName,
                    validator: { isValidWatchOnlyAddress(chain: chain, address: $0) }
                )
                fieldCard(note: validation.message, noteColor: validation.color) {
                    AddressInput(
                        text: $draft.watchOnlyInput, isFocused: $isEditingWatchedAddresses,
                        prompt: AppLocalization.string("One address per line"), allowsNewlines: true)
                        .frame(minHeight: 88, alignment: .topLeading)
                }
            }
            if draft.method == .watchViewKey { RestoreHeightCard(draft: draft) }
            WalletAddressPreviewCard(store: store, draft: draft)
        }
    }
    /// A key or descriptor, shown whole as it wraps.
    private func keyField(_ prompt: String, text: Binding<String>, lines: ClosedRange<Int>) -> some View {
        TextField(prompt, text: text, axis: .vertical).lineLimit(lines)
            .textInputAutocapitalization(.never).autocorrectionDisabled()
            .font(.system(.footnote, design: .monospaced))
    }
    /// The name first — the page is named for it — then the password a
    /// secret may be sealed under, then what the wallet will do and whom it
    /// asks, while the endpoints can still change.
    @ViewBuilder
    private var walletNamePageContent: some View {
        fieldCard {
            HStack(spacing: SpectraLayout.Space.s) {
                TextField(
                    isEditingWallet
                        ? AppLocalization.string("import_flow.wallet_name")
                        : (defaultWalletName ?? AppLocalization.string("import_flow.wallet_name")),
                    text: $draft.walletName
                )
                .textInputAutocapitalization(.words).autocorrectionDisabled().foregroundStyle(Color.primary)
                .accessibilityLabel(AppLocalization.string("import_flow.wallet_name"))
                if !draft.walletName.isEmpty {
                    Button { draft.walletName = "" } label: {
                        Image(systemName: "xmark.circle.fill").font(.body.weight(.semibold))
                            .foregroundStyle(.secondary)
                    }.buttonStyle(.plain).accessibilityLabel(AppLocalization.string("Clear wallet name"))
                }
            }
        }
        if draft.mode.takesWalletPassword { walletPasswordStepSection }
        if !isEditingWallet, let chain = draft.chain {
            WalletSetupSummaryCard(store: store, chain: chain)
        }
    }
    @ViewBuilder
    private var importStatusSection: some View {
        if let importError = store.walletImport.error {
            Text(importError).font(.footnote).foregroundStyle(.red.opacity(0.9))
        }
        if store.walletImport.isBusy {
            HStack(spacing: SpectraLayout.Space.s) {
                SpectraLoadingGlyph(size: 22, tint: .accentColor)
                Text(AppLocalization.string("import_flow.initializing_wallet_connections")).font(.footnote).foregroundStyle(.secondary)
            }.frame(maxWidth: .infinity, alignment: .leading)
        }
    }
    private func performPrimaryAction() {
        // Linear advance. `nil` from `next` means we're on the last page —
        // submit instead of routing.
        if let next = nextPageInFlow {
            // Backup verification checks a challenge drawn as it is entered.
            if next == .backupVerification { draft.prepareBackupVerificationChallenge() }
            nextPage = next
            return
        }
        let session = store.walletImport.id
        Task {
            guard store.walletImport.id == session else { return }
            await store.importWallet()
        }
    }
    var body: some View {
        ZStack {
            SpectraBackdrop().ignoresSafeArea()
            ScrollViewReader { proxy in
                ScrollView(showsIndicators: false) {
                    VStack(alignment: .leading, spacing: SpectraLayout.sectionSpacing) {
                        setupHeader
                        pageContent
                        importStatusSection
                    }
                    .spectraScreenPadding()
                    .scrollsToKeyboardAnchor(proxy)
                }
                .scrollBounceBehavior(.basedOnSize)
            }
        }
        .navigationTitle(pageTitle).inlineNavigationTitle()
        .pageBottomBar { setupBottomActionBar }
        .hidesTabBar()
        .navigationDestination(item: $nextPage) { page in
            SetupView(store: store, draft: draft, page: page)
        }
        .task(id: setupPage) {
            guard setupPage == .walletName, !isEditingWallet else { return }
            defaultWalletName = try? await store.bridge.ready().defaultWalletName()
        }
    }
    private var setupBottomActionBar: some View {
        SpectraBottomActionBar {
            Button(action: performPrimaryAction) {
                Text(primaryActionTitle)
                    .font(.body.weight(.semibold))
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, SpectraLayout.Space.s)
            }.floatingButtonStyle().controlSize(.large).disabled(!isPrimaryActionEnabled)
        }
    }
}
