import Foundation
import SpectraCore
import SwiftUI
extension AppState {
    /// Open the composer on `walletId`, or on the first wallet that can send,
    /// and on `holdingKey` when that wallet can send it. With no wallet to
    /// send from it opens on the stored sends alone. `page` is the page that
    /// pushes it, and that Back returns to.
    func beginSend(walletId: String? = nil, holdingKey: String? = nil, over page: String? = nil) {
        guard canBeginSend else { return }
        let wallets = sendEnabledWallets
        let wallet = wallets.first(where: { $0.id == walletId }) ?? wallets.first
        sendFlow.walletId = wallet?.id ?? ""
        let coins = availableSendCoins(for: sendFlow.walletId)
        sendFlow.holdingKey = coins.first(where: { $0.id == holdingKey })?.id ?? coins.first?.id ?? ""
        sendFlow.resetComposer()
        syncSendAssetSelection()
        presentSendFlow(over: page)
    }
    /// Push the composer on the tab the user is on — Home and History each
    /// have it as a destination; Settings has none, so it opens on Home.
    private func presentSendFlow(over page: String? = nil) {
        if selectedMainTab == .settings { selectedMainTab = .home }
        sendFlow.presentingTab = selectedMainTab
        sendFlow.presentingPage = page
        sendFlow.isPresented = true
    }
    func syncSendAssetSelection() {
        let availableHoldingKeys = availableSendCoins(for: sendFlow.walletId).map(\.id)
        if !availableHoldingKeys.contains(sendFlow.holdingKey) { sendFlow.holdingKey = availableHoldingKeys.first ?? "" }
        // Keep EIP-1559 fees and manual nonce when switching within the EVM
        // family; clear them when leaving it.
        if selectedSendCoin?.chainId.isEVM != true {
            sendFlow.clearEvmOverrides()
        }
        sendFlow.invalidateSession()
        sendFlow.clearPreview()
        sendFlow.clearDestinationCheck()
    }
    func cancelSend() { sendFlow.close() }
    var selectedSendCoin: AssetHolding? {
        availableSendCoins(for: sendFlow.walletId).first(where: { $0.id == sendFlow.holdingKey })
    }
    var sendAmountDecimals: UInt32? {
        guard let coin = selectedSendCoin else { return nil }
        return assetPrecision?.byDeploymentId[coin.id]
    }
    var sendAmountIsValid: Bool {
        guard let decimals = sendAmountDecimals else { return false }
        return isValidAmountInput(text: sendFlow.amountInput, maxDecimals: decimals)
    }
    /// The quote core made for the selected holding, if it is current.
    var sendQuote: OwnedSendPreview? {
        guard let coin = selectedSendCoin else { return nil }
        return sendFlow.previewStore.quote(walletId: sendFlow.walletId, coin: coin)
    }
    /// The quote for the amount on screen. A quote for another amount — the
    /// provisional one core makes before an amount is typed, or one still in
    /// flight — says nothing about this one.
    var sendQuoteForEnteredAmount: OwnedSendPreview? {
        guard let quote = sendQuote,
              quote.amount == sendFlow.amountInput else { return nil }
        return quote
    }
    /// Why the entered amount cannot be sent, from core's quote for it: more
    /// than the balance, or too little left for the fee.
    var sendAmountRefusal: String? {
        sendQuoteForEnteredAmount?.amountRefusal?.localizedText
    }
    func sendShortcutAmount(percentage: UInt32) -> String? {
        guard !sendFlow.isPreparingPreview else { return nil }
        return sendQuote?.shortcuts[percentage]
    }
    func sendPreview(for coin: AssetHolding) -> SendPreview? {
        sendFlow.previewStore.quote(walletId: sendFlow.walletId, coin: coin)?.preview
    }
    var sendAddressBookEntries: [AddressBookEntry] {
        guard let selectedSendCoin else { return [] }
        return addressBook.entries.filter { $0.chainId == selectedSendCoin.chainId }
    }
    func selectedWalletForSend() -> WalletState? { wallet(for: sendFlow.walletId) }
    /// Whether the composer is pushed on `tab`'s stack, over `page`.
    func sendFlowBinding(on tab: MainAppTab, over page: String? = nil) -> Binding<Bool> {
        Binding(
            get: {
                self.sendFlow.isPresented && self.sendFlow.presentingTab == tab && self.sendFlow.presentingPage == page
            },
            set: { self.sendFlow.isPresented = $0 })
    }
    func replaceableSend(forTransaction transactionId: String) -> ReplaceableSend? {
        replaceableSends.first { $0.transactionId == transactionId }
    }
    func openReplacementComposer(for transactionId: String, cancel: Bool) async -> String? {
        guard let pending = replaceableSend(forTransaction: transactionId) else {
            let message = AppLocalization.string(
                "This transaction is no longer pending, so replacement and cancel are unavailable.")
            sendFlow.session.error = message
            return message
        }
        presentSendFlow()
        await prepareReplacementContext(pending: pending, cancel: cancel)
        return sendFlow.session.error
    }
    func prepareReplacementContext(pending: ReplaceableSend, cancel: Bool) async {
        sendFlow.invalidateSession()
        let session = sendFlow.session.id
        sendFlow.isPreparingReplacement = true
        defer { if sendFlow.session.id == session { sendFlow.isPreparingReplacement = false } }
        do {
            let draft = try await self.bridge.ready().replacementDraft(
                transactionId: pending.transactionId, cancel: cancel)
            guard sendFlow.session.isCurrent(session) else { return }
            sendFlow.walletId = draft.walletId
            sendFlow.holdingKey = draft.holdingKey
            sendFlow.address = draft.destination
            sendFlow.amount = draft.amount
            sendFlow.evmManualNonceEnabled = true
            sendFlow.evmManualNonce = String(draft.nonce)
            sendFlow.useCustomEvmFees = true
            sendFlow.customEvmMaxFeeGwei = draft.maxFeeGwei
            sendFlow.customEvmPriorityFeeGwei = draft.priorityFeeGwei
        } catch {
            guard sendFlow.session.isCurrent(session) else { return }
            sendFlow.session.error = AppLocalization.format("Could not prepare to speed up or cancel the transaction: %@", userErrorMessage(error))
        }
    }
    func confirmSigning(password: String?, registrationPassword: String?) async {
        await sendFlow.sign(password: password, registrationPassword: registrationPassword) {
            await self.authenticate(.send, reason: AppLocalization.string("Authorize transaction signing"))
        }
    }
    var stagedSendRequiresPassword: Bool {
        guard let artifact = sendFlow.session.artifact else { return false }
        // An unknown wallet asks for a password rather than signing without one.
        return wallet(for: artifact.walletId)?.signing.requiresPassword ?? true
    }
    func broadcastPreparedSend() async {
        guard let submitted = await sendFlow.broadcast() else { return }
        await handleBroadcastCompletion(submitted)
    }

    /// Delete the staged send, close the composer as a finished send does, and
    /// read the list that offered it again.
    func discardPreparedSend() async {
        guard await sendFlow.discard(leave: { cancelSend() }) else { return }
        await sendFlow.loadStoredSends()
    }

    /// Delete a stored send core cannot read. A composer left with no wallet
    /// and no stored send has nothing to show, and closes.
    func discardUnreadableSend(id: String) async {
        await sendFlow.discardUnreadableSend(id: id)
        if sendFlow.isPresented, !canBeginSend { cancelSend() }
    }

    /// Application completion is independent of the originating form's lifetime.
    func handleBroadcastCompletion(_ submitted: SendArtifact) async {
        await refreshTransactionProjection()
        // Resolve the completed operation by its own ID, never the current
        // composer or the bounded history summary.
        if let transaction = try? await bridge.ready().transaction(id: submitted.id),
           submitted.attempts.contains(where: { $0.outcome == .accepted }) {
            notifications.startSendLiveActivity(for: transaction, amounts: amounts)
            notifications.requestPermissionAfterSend(settings: committedAppSettings)
            // Broadcast acceptance alone does not establish confirmation.
            await performCoreRefresh(.afterSend(chainId: transaction.chainId))
        }
    }

    func availableSendCoins(for walletId: String) -> [AssetHolding] { walletDerivedCache.availableSendCoinsByWalletId[walletId] ?? [] }
    var sendEnabledWallets: [WalletState] { walletDerivedCache.sendEnabledWallets }
    /// Whether Send opens: a wallet can send, or a stored send waits to be
    /// resumed or discarded, which takes no wallet that can.
    var canBeginSend: Bool { !sendEnabledWallets.isEmpty || !sendFlow.storedSends.isEmpty }
}
