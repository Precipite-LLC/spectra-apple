import SpectraCore
import SwiftUI

/// One wallet's staking: its positions, and staking from it. A wallet's page
/// opens it where core offers staking for the wallet's network; there is no
/// other way in.
struct WalletStakingView: View {
    let chain: Chain
    let walletId: String
    @Bindable var store: AppState
    @State private var staking: StakingState
    @State private var showsValidators = false
    @State private var confirmsSigning = false
    @State private var confirmsBroadcast = false

    init(store: AppState, wallet: WalletState) {
        chain = wallet.chainId
        walletId = wallet.id
        self.store = store
        _staking = State(wrappedValue: StakingState(chain: wallet.chainId, bridge: store.bridge))
    }

    private var wallet: WalletState? { store.wallet(for: staking.walletId) }
    /// The wallet's balance of the network's coin, as its rows show it.
    private var availableToStake: String? {
        guard let coin = store.availableSendCoins(for: staking.walletId).first(where: \.isNativeCoin) else { return nil }
        return store.amounts.formattedAssetAmount(coin.amount, symbol: coin.symbol, deploymentId: coin.id)
    }
    private var requiresPassword: Bool { wallet?.signing.requiresPassword ?? true }
    private var canSign: Bool { wallet?.signing.isWatchOnly == false }
    /// Whether the passwords head the page: a review signs with them, and
    /// some networks' positions are read with the wallet's. Otherwise they
    /// are the stake form's last rows.
    private var asksPasswordsFirst: Bool {
        staking.session.progress != nil || staking.rules.positionsRequireAuthorization
    }
    /// The wallets that can register a stake of this network: the user's
    /// signing wallets on the network the rules name.
    private var registrationWallets: [WalletState] {
        guard let network = staking.rules.registrationWalletChain else { return [] }
        return store.wallets.filter { $0.chainId == network && !$0.signing.isWatchOnly }
    }
    private var registeringWallet: WalletState? { staking.registeringWalletId.flatMap(store.wallet(for:)) }
    /// Whether a registering wallet's password is asked for: core's answer for
    /// the stake under review, else what the wallet chosen for the next needs.
    private var registrationRequiresPassword: Bool {
        if let progress = staking.session.progress { return progress.needsRegistrationPassword }
        return staking.registeringWalletId != nil && (registeringWallet?.signing.requiresPassword ?? true)
    }

    var body: some View {
        ScrollView(showsIndicators: false) {
            VStack(alignment: .leading, spacing: SpectraLayout.sectionSpacing) {
                if wallet?.signing.isWatchOnly == true {
                    Text(AppLocalization.string("staking.watch_only")).font(.footnote).foregroundStyle(.secondary)
                        .padding(.horizontal, SpectraLayout.rowHorizontal)
                }
                if asksPasswordsFirst { passwords }
                if !staking.walletId.isEmpty {
                    if let progress = staking.session.progress {
                        StakingTransactionView(
                            store: store, staking: staking, progress: progress,
                            registrationRequiresPassword: registrationRequiresPassword,
                            confirmsSigning: $confirmsSigning, confirmsBroadcast: $confirmsBroadcast)
                    } else {
                        StakingPositionsView(
                            staking: staking, canSign: canSign,
                            requiresPassword: requiresPassword, hidesBalances: store.preferences.hideBalances)
                        if canSign { preparation }
                        savedTransactions
                        if let entry = CoreReferenceTables.stakingEntry(for: chain) { mechanics(entry) }
                        if !staking.rules.positionsRequireAuthorization {
                            StakingMissingPositionView(staking: staking)
                        }
                    }
                }
            }.spectraScreenPadding()
        }
        .scrollDismissesKeyboard(.interactively)
        .stakingRefreshable(staking)
        .background(SpectraBackdrop().ignoresSafeArea())
        .navigationTitle(AppLocalization.string("Staking")).inlineNavigationTitle()
        .clearNavigationBar()
        .task { staking.selectWallet(walletId) }
        .task(id: staking.listAction) { await staking.loadValidators() }
        .task(id: staking.walletId) { await staking.loadWalletData() }
        .task(id: "saved:\(staking.session.id):\(staking.session.artifact?.revision ?? 0)") {
            await staking.loadSavedArtifacts()
        }
        .task(id: staking.request?.id) {
            if let id = staking.request?.id { await staking.perform(id, store: store) }
        }
        .task(id: "\(staking.session.artifact?.id ?? ""):\(store.transactionRevision)") {
            await staking.session.refresh()
        }
        // Covered by the validator list is not left: what was typed stays.
        .onDisappear { if !showsValidators { staking.cancel() } }
        .navigationDestination(isPresented: $showsValidators) {
            StakingValidatorPicker(
                validators: staking.validators, isLoading: staking.isLoading,
                selected: $staking.validatorId)
        }
        // The page's password signs: Sign Transaction waits for it.
        .alert(AppLocalization.string("Sign this transaction?"), isPresented: $confirmsSigning) {
            Button(AppLocalization.string("Cancel"), role: .cancel) {}
            Button(AppLocalization.string("Sign Transaction"), role: .destructive) { staking.begin(.sign) }
        } message: {
            if let artifact = staking.session.artifact, let intent = artifact.staking {
                let action = [intent.action.localizedTitle, intent.validatorId.flatMap(staking.validatorName)]
                    .compactMap { $0 }.joined(separator: " · ")
                Text(verbatim: sendSigningConfirmationMessage(artifact: artifact, amounts: store.amounts, action: action))
            }
        }
        .confirmationDialog(
            AppLocalization.string("Broadcast Transaction"), isPresented: $confirmsBroadcast,
            titleVisibility: .visible
        ) {
            Button(AppLocalization.string("Broadcast Transaction"), role: .destructive) {
                staking.begin(.broadcast)
            }
        } message: {
            Text(AppLocalization.string("staking.broadcast_confirmation"))
        }
    }

    /// The passwords the page's steps need, each typed once: the wallet's
    /// own, and the registering wallet's, which has its own.
    @ViewBuilder private var passwords: some View {
        if needsPasswords {
            VStack(alignment: .leading, spacing: SpectraLayout.Space.s) {
                SpectraCardRows { passwordRows }
                footnote(AppLocalization.string("staking.password_once"))
            }
        }
    }
    private var needsPasswords: Bool {
        (requiresPassword && wallet?.signing.isWatchOnly != true)
            || (registrationRequiresPassword && staking.registeringWalletId != nil)
    }
    @ViewBuilder private var passwordRows: some View {
        if requiresPassword, wallet?.signing.isWatchOnly != true {
            SecureField(AppLocalization.string("Wallet Password"), text: $staking.password)
                .textContentType(.password).spectraRowPadding()
        }
        if registrationRequiresPassword, let registering = staking.registeringWalletId {
            SecureField(
                AppLocalization.format(
                    "staking.registration_password_format", store.wallet(for: registering)?.name ?? registering),
                text: $staking.registrationPassword
            )
            .textContentType(.password).spectraRowPadding()
        }
    }

    /// The wallet that registers a stake on another network, chosen from
    /// the user's own.
    @ViewBuilder private var registrationWalletRow: some View {
        if let network = staking.rules.registrationWalletChain {
            if registrationWallets.isEmpty {
                Text(AppLocalization.format("staking.registration_wallet_missing_format", network.displayName))
                    .spectraRowPadding()
            } else {
                HStack(spacing: SpectraLayout.Space.s) {
                    Text(AppLocalization.string("staking.registration_wallet"))
                    Spacer(minLength: SpectraLayout.Space.s)
                    Picker(AppLocalization.string("staking.registration_wallet"), selection: $staking.registrationWalletId) {
                        Text(AppLocalization.string("staking.choose_registration_wallet")).tag("")
                        ForEach(registrationWallets, id: \.id) { wallet in
                            Text(verbatim: wallet.name).tag(wallet.id)
                        }
                    }
                    .rowMenuPickerStyle()
                    .accessibilityIdentifier("staking.registrationWallet")
                }
                .spectraRowPadding()
            }
        }
    }

    /// What staking on this network is, after what there is to do.
    private func mechanics(_ entry: StakingChainEntry) -> some View {
        SpectraCardRows {
            SpectraValueRow(
                label: AppLocalization.string("Minimum Stake"), value: AppLocalization.string(entry.minimumStake)
            ).spectraRowPadding()
            SpectraValueRow(
                label: AppLocalization.string("Unbonding"), value: AppLocalization.string(entry.unbondingPeriod)
            ).spectraRowPadding()
            DisclosureGroup(AppLocalization.string("How it works")) {
                VStack(alignment: .leading, spacing: SpectraLayout.Space.s) {
                    Text(AppLocalization.string(entry.shortMechanic))
                    Text(AppLocalization.string(entry.explanation)).foregroundStyle(.secondary)
                }
                .font(.subheadline)
                .padding(.horizontal, SpectraLayout.Space.xs)
                .padding(.bottom, SpectraLayout.Space.s)
            }
            .disclosureGroupStyle(.spectra)
            .padding(.horizontal, SpectraLayout.Space.m)
        }
    }

    /// The action being prepared: a stake, or what a position's button chose.
    private var preparation: some View {
        VStack(alignment: .leading, spacing: SpectraLayout.Space.s) {
            HStack(alignment: .firstTextBaseline) {
                SpectraSectionHeader(title: staking.action.localizedTitle)
                if staking.positionId != nil {
                    Button(AppLocalization.string("staking.new_stake")) { staking.startStake() }
                        .font(.subheadline.weight(.semibold))
                        .padding(.trailing, SpectraLayout.rowHorizontal)
                }
            }
            SpectraCardRows {
                if let position = staking.positionId {
                    Text(verbatim: position).font(.footnote.monospaced()).foregroundStyle(.secondary)
                        .lineLimit(1).truncationMode(.middle).textSelection(.enabled)
                        .spectraRowPadding()
                }
                if staking.rules.validatorRequired { validatorRow }
                if staking.rules.amountAllowed { amountRow }
                registrationWalletRow
                if staking.rules.lockupRequired {
                    fieldRow(AppLocalization.string("staking.dissolve_delay")) {
                        TextField(AppLocalization.string("staking.dissolve_delay"), text: $staking.lockupSeconds, prompt: Text(verbatim: "0"))
                            .keyboardType(.numberPad)
                    }
                }
                if !asksPasswordsFirst { passwordRows }
            }
            ForEach(formNotes, id: \.self) { footnote($0) }
            if let error = staking.stepError {
                StakingErrorText(message: error).padding(.horizontal, SpectraLayout.rowHorizontal)
            }
            Button {
                staking.begin(.build)
            } label: {
                if staking.isBusy {
                    ProgressView()
                } else {
                    Text(AppLocalization.string("Review"))
                }
            }
            .spectraPrimaryButton()
            .disabled(
                !canSign || (requiresPassword && staking.password.isEmpty)
                    || (staking.rules.validatorRequired && staking.validatorId.isEmpty)
                    || (staking.rules.amountRequired && staking.amount.isEmpty)
                    || (staking.rules.registrationWalletChain != nil && staking.registrationWalletId.isEmpty))
            .accessibilityIdentifier("staking.build")
            .padding(.top, SpectraLayout.Space.s)
        }.disabled(staking.isBusy)
    }

    /// Opens the list, whose search also takes an identifier it lacks.
    /// Pushed once the list is read: covering this page cancels its read,
    /// which would leave the list empty.
    private var validatorRow: some View {
        let votes = staking.action == .delegateVote
        return Button { showsValidators = true } label: {
            HStack(spacing: SpectraLayout.Space.m) {
                Text(AppLocalization.string(votes ? "staking.vote_delegate" : "staking.validator")).foregroundStyle(Color.primary)
                Spacer(minLength: SpectraLayout.Space.m)
                if staking.isLoading {
                    ProgressView()
                } else {
                    Text(staking.validatorId.isEmpty
                        ? AppLocalization.string("Choose")
                        : staking.validatorName(staking.validatorId) ?? staking.validatorId)
                        .foregroundStyle(.secondary).lineLimit(1).truncationMode(.middle)
                    Image(systemName: "chevron.right").font(.footnote.weight(.semibold)).foregroundStyle(.tertiary)
                }
            }.spectraRowPadding()
        }
        .buttonStyle(.plain).disabled(staking.isLoading)
        .accessibilityIdentifier("staking.validator")
    }

    /// What there is to stake is under the card. No Max: what a stake must
    /// leave for its fee and the network's reserve differs by network, and
    /// core does not yet answer it, so the figure is the user's.
    private var amountRow: some View {
        fieldRow(AppLocalization.string(staking.rules.amountRequired ? "Amount" : "staking.optional_amount")) {
            TextField(AppLocalization.string("Amount"), text: $staking.amount, prompt: Text(verbatim: "0"))
                .keyboardType(.decimalPad)
            Text(verbatim: chain.coinSymbol).foregroundStyle(.secondary)
        }
    }

    /// A field at the end of its row, after its label.
    private func fieldRow<Field: View>(_ label: String, @ViewBuilder field: () -> Field) -> some View {
        HStack(spacing: SpectraLayout.Space.s) {
            Text(label).layoutPriority(1)
            Spacer(minLength: SpectraLayout.Space.s)
            field().multilineTextAlignment(.trailing)
        }.spectraRowPadding()
    }

    /// The form's footer: what is left to stake, then what a field means.
    private var formNotes: [String] {
        var notes: [String] = []
        if staking.action == .stake, let available = availableToStake, !store.preferences.hideBalances {
            notes.append(AppLocalization.format("Available: %@", available))
        }
        if staking.rules.amountAllowed, !staking.rules.amountRequired {
            notes.append(AppLocalization.string("staking.full_withdrawal"))
        }
        if let network = staking.rules.registrationWalletChain {
            notes.append(AppLocalization.format("staking.registration_wallet_help_format", network.displayName))
        }
        if staking.rules.lockupRequired { notes.append(AppLocalization.string("staking.dissolve_delay_help")) }
        return notes
    }

    private func footnote(_ text: String) -> some View {
        Text(text).font(.footnote).foregroundStyle(.secondary)
            .fixedSize(horizontal: false, vertical: true)
            .padding(.horizontal, SpectraLayout.rowHorizontal)
    }

    @ViewBuilder private var savedTransactions: some View {
        if !staking.savedArtifacts.isEmpty {
            SpectraRowGroup(
                title: AppLocalization.string("staking.saved_transactions"), data: staking.savedArtifacts
            ) { saved in
                Button {
                    staking.begin(.resume(saved.id))
                } label: {
                    VStack(alignment: .leading, spacing: SpectraLayout.Space.xs) {
                        Text(saved.staking?.action.localizedTitle ?? AppLocalization.string("Staking")).font(
                            .subheadline.weight(.semibold))
                        Text(verbatim: AmountPresentation.exactAmount(saved.amount, symbol: saved.symbol)).font(.footnote).foregroundStyle(
                            .secondary)
                        Text(AppLocalization.string(saved.stage == .prepared ? "Awaiting signing" : "Signed"))
                            .font(.footnote).foregroundStyle(.secondary)
                    }.frame(maxWidth: .infinity, alignment: .leading).spectraRowPadding()
                }.buttonStyle(.plain).disabled(staking.isBusy)
            }
        }
    }
}
