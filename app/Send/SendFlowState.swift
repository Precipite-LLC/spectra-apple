import Foundation
import SpectraCore

/// A recipient and the known address it was made to look like.
struct Lookalike: Equatable {
    let destination: String
    let known: KnownAddress
}

/// The send composer: its form, its preview and the send it stages.
///
/// Transient native flow state; persisted domain data remains in core, which
/// resolves the recipient, quotes, builds, signs and broadcasts. Every
/// request the composer makes starts here, when what it depends on changes
/// while the composer is on screen, and only its latest answer is adopted.
/// What only the wallet projection knows — the selected holding, whether a
/// wallet signs with a password, what a completed send sets off — `AppState`
/// supplies.
@MainActor
@Observable
final class SendFlowState {
    @ObservationIgnored let bridge: WalletServiceBridge // Service identity is not view state.
    /// The holding the composer has selected, as the wallet projection has it
    /// now. `AppState` supplies it; requests read it when they start and
    /// when they land.
    @ObservationIgnored var selectedHolding: @MainActor () -> AssetHolding? = { nil }
    /// Chosen coins belong to the wallet they were chosen from, so another
    /// wallet clears them.
    var walletId: String = "" {
        didSet {
            guard walletId != oldValue else { return }
            utxoCoins = []
            recipientChanged()
        }
    }
    /// A memo and a send's options belong to the network they were typed
    /// for, so another holding clears them.
    var holdingKey: String = "" {
        didSet {
            guard holdingKey != oldValue else { return }
            clearMemo()
            clearSendOptions()
            scannedPayment = nil
            recipientChanged()
        }
    }
    var amount: String = "" {
        didSet { if amount != oldValue { schedulePreview() } }
    }
    var address: String = "" {
        didSet {
            guard address != oldValue else { return }
            scannedPayment = nil
            recipientChanged()
        }
    }
    /// The destination tag or memo for the recipient, where the network
    /// takes one. The quote prices it, so a change to the memo core reads
    /// quotes the form again.
    var memoKind: PaymentMemoKind? = nil {
        didSet { if memoKind != oldValue, !memoText.isEmpty { schedulePreview() } }
    }
    var memoText: String = "" {
        didSet { if memoText != oldValue { schedulePreview() } }
    }
    /// A Bitcoin send's fee rate in sat/vB as typed; empty for the
    /// network's current rate.
    var utxoFeeRate: String = ""
    /// The coins a Bitcoin send spends, all of them; empty lets the wallet
    /// choose.
    var utxoCoins: [CoinOutpoint] = []
    /// The recipients a Bitcoin or Monero send pays after the first, in
    /// order.
    var furtherRecipients: [SendPaymentDraft] = []
    /// A Monero send's fee priority; Normal is the one its quote prices.
    var feePriority: FeePriority = .normal
    /// What the last scanned code asked for, kept for as long as the holding
    /// and the recipient are the ones it was read for, whichever wallet pays:
    /// a memo it locks and its expiry go with it.
    private(set) var scannedPayment: ScannedPayment?
    /// Core's check of the recipient, from the newest quote.
    var recipientCheck: RecipientCheck?
    /// What core's recipient check says deserves a second look: an address
    /// this wallet has never sent to, one with no history on chain.
    var destinationWarnings: [String] = []
    var destinationInfoMessage: String? = nil
    /// Why core turned the recipient as typed down.
    private(set) var recipientProblem: SendRecipientProblem?
    private(set) var isResolvingRecipient = false
    /// The recipient is checked inside the preview request.
    var isCheckingDestination: Bool {
        isPreparingPreview && !address.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty
    }
    var isShowingHighRiskConfirmation: Bool = false
    var verificationNotice: String? = nil
    var verificationNoticeIsWarning: Bool = false
    var isPreparingReplacement: Bool = false
    var isPreparingPreview: Bool = false
    /// Why the last quote failed. Separate from `session.error`, which is the
    /// build's, the signature's or the broadcast's: a quote that did not land
    /// leaves the fee unknown, and no build goes ahead without one.
    var previewError: String? = nil
    /// The form the last quote answered. A quote is current only while the
    /// form still reads the same.
    var quotedInput: SendPreviewInputSnapshot?
    let session: SendSession
    /// Every send core has stored, and those it cannot read: what the first
    /// page offers to resume, and what keeps Send open with no wallet to send
    /// from.
    var storedSends = StoredSends(sends: [], unreadable: [])
    let previewStore = SendPreviewStore()
    /// An override turned on starts from the quote's own terms: an edit of
    /// what the network asks, not a blank field that reads as an error the
    /// moment it appears.
    var useCustomEvmFees: Bool = false {
        didSet {
            guard useCustomEvmFees != oldValue else { return }
            schedulePreview()
            guard useCustomEvmFees, let terms = quotedEvmTerms,
                  customEvmMaxFeeGwei.isEmpty, customEvmPriorityFeeGwei.isEmpty else { return }
            customEvmMaxFeeGwei = AmountPresentation.decimalFieldText(terms.maxFeePerGasGwei)
            customEvmPriorityFeeGwei = AmountPresentation.decimalFieldText(terms.maxPriorityFeePerGasGwei)
        }
    }
    var customEvmMaxFeeGwei: String = "" {
        didSet { if customEvmMaxFeeGwei != oldValue { schedulePreview() } }
    }
    var customEvmPriorityFeeGwei: String = "" {
        didSet { if customEvmPriorityFeeGwei != oldValue { schedulePreview() } }
    }
    var evmManualNonceEnabled: Bool = false {
        didSet {
            guard evmManualNonceEnabled != oldValue else { return }
            schedulePreview()
            guard evmManualNonceEnabled, let terms = quotedEvmTerms, evmManualNonce.isEmpty else { return }
            evmManualNonce = String(terms.nonce)
        }
    }
    var evmManualNonce: String = "" {
        didSet { if evmManualNonce != oldValue { schedulePreview() } }
    }
    /// The last quote's EVM terms, when it was an EVM quote.
    var quotedEvmTerms: EvmFeeTerms? {
        guard case .evm(let terms)? = previewStore.quote?.preview.terms else { return nil }
        return terms
    }
    @ObservationIgnored var previewRequestId = UUID() // Reject every completion of a superseded preview.
    @ObservationIgnored private var previewTask: Task<Void, Never>?
    @ObservationIgnored private var recipientTask: Task<Void, Never>?
    @ObservationIgnored private var progressTask: Task<Void, Never>?
    var isPresented: Bool = false {
        didSet {
            guard isPresented != oldValue else { return }
            if isPresented { recipientChanged() } else { resetComposer() }
        }
    }
    /// The tab whose stack the composer is pushed on: the one it was opened
    /// from, so Back returns to the page that opened it.
    var presentingTab: MainAppTab = .home
    /// The page of that tab the composer was pushed over, by its id; `nil`
    /// for the tab's first page.
    var presentingPage: String?

    init(bridge: WalletServiceBridge) {
        self.bridge = bridge
        session = SendSession(bridge: bridge)
    }

    func clearVerificationNotice() {
        verificationNotice = nil
        verificationNoticeIsWarning = false
    }

    /// Let the staged send go. The form stays, and is quoted again: the
    /// quote the send was built from may be stale by now.
    func invalidateSession() {
        session.reset()
        progressTask?.cancel()
        previewRequestId = UUID()
        quotedInput = nil
        isPreparingPreview = false
        isPreparingReplacement = false
        isShowingHighRiskConfirmation = false
        clearVerificationNotice()
        schedulePreview()
    }

    /// Drop the last quote. A quote already scheduled still goes ahead: the
    /// form it reads is the one now on screen.
    func clearPreview() {
        previewRequestId = UUID()
        previewStore.reset()
        quotedInput = nil
        previewError = nil
        isPreparingPreview = false
        isShowingHighRiskConfirmation = false
    }

    /// The recipient beside the address it was made to look like, while core
    /// says it was.
    var lookalike: Lookalike? {
        guard let known = recipientCheck?.lookalike else { return nil }
        return Lookalike(destination: currentRecipient?.address ?? address, known: known)
    }
    /// The pair the user says they compared group by group: another
    /// recipient, or another address it looks like, is compared anew.
    private var comparedLookalike: Lookalike?
    var hasComparedLookalike: Bool {
        get { lookalike != nil && comparedLookalike == lookalike }
        set { comparedLookalike = newValue ? lookalike : nil }
    }

    /// The build waits until the user says they compared the two.
    var lookalikeAwaitsComparison: Bool { lookalike != nil && !hasComparedLookalike }

    /// Pay the address the recipient only looks like, as if it had been typed.
    func useKnownAddress(_ known: KnownAddress) { address = known.address }

    /// Whether the user is asked, before the build, if someone is telling
    /// them to send: a first payment of a large share of the holding, or any
    /// first payment while the screen is shared or recorded.
    func asksAboutPressure(isScreenCaptured: Bool) -> Bool {
        guard let recipientCheck else { return false }
        return recipientCheck.largeFirstPayment != nil || (recipientCheck.isNewToWallet && isScreenCaptured)
    }

    func clearDestinationCheck() {
        recipientCheck = nil
        destinationWarnings = []
        destinationInfoMessage = nil
    }

    func clearEvmOverrides() {
        useCustomEvmFees = false
        customEvmMaxFeeGwei = ""
        customEvmPriorityFeeGwei = ""
        evmManualNonceEnabled = false
        evmManualNonce = ""
    }

    func clearMemo() {
        memoKind = nil
        memoText = ""
    }

    func clearSendOptions() {
        utxoFeeRate = ""
        utxoCoins = []
        furtherRecipients = []
        feePriority = .normal
    }

    func resetComposer() {
        recipientTask?.cancel()
        progressTask?.cancel()
        invalidateSession()
        clearPreview()
        amount = ""
        address = ""
        clearMemo()
        clearSendOptions()
        clearDestinationCheck()
        clearEvmOverrides()
        clearRecipientResolution()
        scannedPayment = nil
        comparedLookalike = nil
    }

    /// The memo as core reads it: none until something is typed.
    var paymentMemo: PaymentMemo? {
        guard let memoKind, !memoText.isEmpty else { return nil }
        return PaymentMemo(kind: memoKind, value: memoText)
    }

    /// What a send of `holding` may say beyond its recipient and amount:
    /// core's answer for its network, and only for the network's own coin.
    static func optionsOffered(_ holding: AssetHolding?) -> SendOptionsOffered {
        guard let holding, holding.isNativeCoin else {
            return SendOptionsOffered(feeRate: false, feePriority: false, coins: false, furtherRecipients: false)
        }
        return sendOptionsOffered(chain: holding.chainId)
    }

    /// The options as core reads them, for a send of `holding`: each one its
    /// network offers, `nil` where it offers none. The fee rate is the
    /// network's while the field is empty, and the priority Normal's. A
    /// recipient row left blank names no recipient and is dropped; any other
    /// goes as typed, for core to judge.
    func sendOptions(for holding: AssetHolding?) -> SendOptions? {
        let offered = Self.optionsOffered(holding)
        guard offered.feeRate || offered.feePriority || offered.coins || offered.furtherRecipients else { return nil }
        let feeRate = AmountPresentation.canonicalDecimalInput(utxoFeeRate)
        return SendOptions(
            feeRate: offered.feeRate && !feeRate.isEmpty ? feeRate : nil,
            feePriority: offered.feePriority && feePriority != .normal ? feePriority : nil,
            coins: offered.coins ? utxoCoins : [],
            additionalPayments: offered.furtherRecipients ? furtherRecipients.map {
                SendPayment(address: $0.address.trimmingCharacters(in: .whitespacesAndNewlines),
                            amount: AmountPresentation.canonicalDecimalInput($0.amount))
            }.filter { !$0.address.isEmpty || !$0.amount.isEmpty } : [])
    }

    /// Whether the send says more than the quote priced: a fee rate or
    /// priority, chosen coins or a further recipient, which only the built
    /// transaction's review prices.
    var optionsChangeTheQuote: Bool {
        guard let options = sendOptions(for: selectedHolding()) else { return false }
        return options.feeRate != nil || options.feePriority != nil || !options.coins.isEmpty
            || !options.additionalPayments.isEmpty
    }

    /// Dismissing resets the composer; one that is not on screen is reset here.
    func close() {
        if isPresented { isPresented = false } else { resetComposer() }
    }

    func reset() {
        close()
        walletId = ""
        holdingKey = ""
        storedSends = StoredSends(sends: [], unreadable: [])
    }

    // MARK: - The recipient

    /// The wallet, holding and address core's resolution answers for.
    private struct RecipientKey: Equatable {
        let walletId: String
        let holdingKey: String
        let address: String
    }

    private var recipientKey: RecipientKey {
        RecipientKey(walletId: walletId, holdingKey: holdingKey, address: address)
    }

    /// Core's resolution and the form it answered, as one observed value:
    /// a view that asked for the recipient while it was unresolved — the
    /// composer's Next button — is told when the answer lands.
    private struct ResolvedRecipient: Equatable {
        let key: RecipientKey
        let resolution: SendDestinationResolution
    }

    private var resolvedRecipient: ResolvedRecipient?

    /// Core's resolution of the recipient, if it answered for the field as
    /// it reads now.
    var currentRecipient: SendDestinationResolution? {
        guard let resolvedRecipient, resolvedRecipient.key == recipientKey else { return nil }
        return resolvedRecipient.resolution
    }

    private func clearRecipientResolution() {
        resolvedRecipient = nil
        recipientProblem = nil
        isResolvingRecipient = false
    }

    /// The wallet, holding or address changed: ask core about the recipient
    /// once typing pauses, and quote the form again. What the last check said
    /// was of another recipient.
    private func recipientChanged() {
        clearDestinationCheck()
        scheduleRecipientResolution()
        schedulePreview()
    }

    /// Ask core again, as when a failure to reach the network may since
    /// have passed.
    func retryRecipientResolution() { scheduleRecipientResolution() }

    /// Read a scanned code — a bare address or a payment URI — against the
    /// network and the asset being sent, and fill in the amount and memo it
    /// asks for, and the recipients a ZIP-321 code pays after the first,
    /// which replace the ones typed. Returns the address in core's stored
    /// form. Without an asset there is nothing to judge the code against; an
    /// answer for an asset the composer has since moved off fills in nothing.
    func applyScannedPayment(_ payload: String) async throws -> String {
        guard let coin = selectedHolding() else {
            throw DisplayedError(AppLocalization.string(
                "The scanned QR code does not contain a valid address for the selected asset."))
        }
        do {
            let payment = try await bridge.ready().readScannedPayment(
                chain: coin.chainId, tokenContract: coin.contractAddress, payload: payload)
            guard isPresented, selectedHolding()?.id == coin.id else { throw CancellationError() }
            address = payment.address
            if let amount = payment.amount { self.amount = AmountPresentation.decimalFieldText(amount) }
            if let memo = payment.memo {
                memoKind = memo.kind
                memoText = memo.value
            }
            if !payment.furtherPayments.isEmpty {
                furtherRecipients = payment.furtherPayments.map {
                    SendPaymentDraft(address: $0.address, amount: AmountPresentation.decimalFieldText($0.amount))
                }
            }
            scannedPayment = payment
            return payment.address
        } catch {
            if !(error is CancellationError) { scannedPayment = nil }
            throw error
        }
    }

    private func scheduleRecipientResolution() {
        recipientTask?.cancel()
        clearRecipientResolution()
        let key = recipientKey
        guard isPresented, let chain = selectedHolding()?.chainId,
              !address.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty else { return }
        recipientTask = Task { [weak self] in
            // Typing is not checking: the answer comes once typing pauses,
            // not on every keystroke.
            try? await Task.sleep(for: .milliseconds(350))
            guard let self, !Task.isCancelled, recipientKey == key else { return }
            isResolvingRecipient = true
            defer { if recipientKey == key { isResolvingRecipient = false } }
            do {
                let resolution = try await bridge.ready().resolveSendDestination(chainId: chain, input: key.address)
                guard !Task.isCancelled, recipientKey == key else { return }
                resolvedRecipient = ResolvedRecipient(key: key, resolution: resolution)
            } catch {
                guard !Task.isCancelled, recipientKey == key else { return }
                recipientProblem = SendRecipientProblem(error)
            }
        }
    }

    // MARK: - The quote

    /// Quote the form once editing pauses. A newer edit cancels the wait,
    /// and the request it starts supersedes any still in flight.
    func schedulePreview() {
        previewTask?.cancel()
        quotedInput = nil
        guard isPresented, session.artifact == nil else { return }
        previewTask = Task { [weak self] in
            try? await Task.sleep(for: .milliseconds(350))
            guard let self, !Task.isCancelled, session.artifact == nil else { return }
            await refreshPreview()
        }
    }

    /// Whether the last quote answers the form as it reads now.
    var quoteIsCurrent: Bool { quotedInput != nil && quotedInput == previewInput }

    // MARK: - The staged send

    /// Read core's answer for the staged send again once it was submitted:
    /// its history record moves while the artifact does not.
    func refreshProgress() {
        guard session.artifact?.attempts.isEmpty == false else { return }
        progressTask?.cancel()
        progressTask = Task { [weak self] in await self?.session.refresh() }
    }

    // MARK: - The form as core reads it

    /// The amount field as core reads it.
    var amountInput: String { AmountPresentation.canonicalDecimalInput(amount) }

    private var parsedCustomEvmFees: Result<EvmCustomFeeConfiguration, Error>? {
        // The toggle is cleared outside the EVM family; only EVM preview and
        // submit paths read these fees.
        guard useCustomEvmFees else { return nil }
        return Result {
            try parseEvmCustomFees(
                maxFeeGweiRaw: AmountPresentation.canonicalDecimalInput(customEvmMaxFeeGwei),
                priorityFeeGweiRaw: AmountPresentation.canonicalDecimalInput(customEvmPriorityFeeGwei))
        }
    }
    var customEvmFeeValidationError: String? {
        guard case .failure(let error)? = parsedCustomEvmFees else { return nil }
        switch error {
        case EvmCustomFeeError.InvalidMaxFee: return AppLocalization.string("Enter a valid Max Fee in gwei.")
        case EvmCustomFeeError.InvalidPriorityFee: return AppLocalization.string("Enter a valid Priority Fee in gwei.")
        case EvmCustomFeeError.MaxBelowPriority: return AppLocalization.string("Max Fee must be greater than or equal to Priority Fee.")
        default: return userErrorMessage(error)
        }
    }
    func customEvmFeeConfiguration() -> EvmCustomFeeConfiguration? {
        guard case .success(let fees)? = parsedCustomEvmFees else { return nil }
        return fees
    }
    var evmNonceValidationError: String? {
        do {
            _ = try explicitEvmNonce()
            return nil
        } catch EvmNonceError.Empty {
            return AppLocalization.string("Enter a nonce value for manual nonce mode.")
        } catch EvmNonceError.InvalidInteger {
            return AppLocalization.string("Nonce must be a non-negative integer.")
        } catch EvmNonceError.TooLarge {
            return AppLocalization.string("Nonce value is too large.")
        } catch {
            return userErrorMessage(error)
        }
    }
    func explicitEvmNonce() throws -> Int? {
        guard evmManualNonceEnabled else { return nil }
        return Int(try parseEvmNonce(raw: evmManualNonce))
    }
}

extension StoredSends {
    var isEmpty: Bool { sends.isEmpty && unreadable.isEmpty }
}

/// Why core turned the recipient down, in its words, and whether asking again
/// could change the answer: only a failure to reach or read the network can,
/// so only that offers Retry.
struct SendRecipientProblem: Equatable {
    let message: String
    let canRetry: Bool

    @MainActor
    init(_ error: Error) {
        message = userErrorMessage(error)
        switch error as? SpectraBridgeError {
        case .some(.Network), .some(.Decode): canRetry = true
        default: canRetry = false
        }
    }
}

/// One further recipient of a Bitcoin or transparent Zcash send, as typed
/// or scanned.
struct SendPaymentDraft: Identifiable, Equatable {
    let id = UUID()
    var address = ""
    var amount = ""
}
