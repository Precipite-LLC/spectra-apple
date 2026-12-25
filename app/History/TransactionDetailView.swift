import Foundation
import SpectraCore
import SwiftUI
/// One stored transfer, most-read first: what moved and where it stands, the
/// one action a pending send may still take, how it got there, who was on
/// each end, and the few facts a reader checks. Everything else — gas, paths,
/// payload — is folded under Technical Details. Each fact appears once.
struct TransactionDetailView: View {
    let store: AppState
    let transaction: TransactionRecord
    /// What the last action on this page — a recheck, a rebroadcast, a
    /// replacement — came to.
    @State private var actionMessage: String?
    @State private var isRunningAction = false
    @State private var liveTransaction: TransactionRecord?
    /// Which ends to show and whether each is the wallet's own: core's
    /// answer, cached for the body. View state: losing it costs a redraw.
    @State private var endpoints: TransactionEndpoints?
    /// A Monero send's payment proof, from core; `nil` for anything else.
    @State private var paymentProof: MoneroPaymentProof?
    /// The pending send being sped up or cancelled in its own sheet, where
    /// core builds the replacement.
    @State private var replacement: ReplacementRequest?
    init(store: AppState, transaction: TransactionRecord) {
        self.store = store
        self.transaction = transaction
    }
    private var displayedTransaction: TransactionRecord { liveTransaction ?? transaction }
    var body: some View {
        ZStack {
            SpectraBackdrop().ignoresSafeArea()
            ScrollView(showsIndicators: false) {
                VStack(alignment: .leading, spacing: SpectraLayout.sectionSpacing) {
                    heroCard
                    pendingActionsCard
                    transactionTimelineCard
                    addressesCard
                    detailsCard
                    technicalDetailsCard
                }.spectraScreenPadding()
            }
        }.navigationTitle(AppLocalization.string("Transaction")).inlineNavigationTitle()
            .clearNavigationBar()
            .task(id: refreshKey) { await rebuildDisplayedTransactionState() }
            .task(id: transaction.id) { await loadPaymentProof() }
            .pageSheet(item: $replacement) { request in
                if let wallet = store.wallet(for: request.pending.walletId) {
                    NavigationStack { ReplacementView(store: store, wallet: wallet, request: request) }
                }
            }
    }
    /// Only a Monero payment this device signed has a proof; core answers
    /// `nil` for every other transaction.
    private func loadPaymentProof() async {
        guard transaction.kind == .send, let walletId = transaction.walletId,
              let hash = transaction.transactionHash else { return }
        paymentProof = try? await store.bridge.ready().moneroPaymentProof(walletId: walletId, txid: hash)
    }
    /// What moved, from which wallet on which network, and where it stands.
    /// The amount is signed and coloured as the history row draws it, so the
    /// direction needs no row of its own.
    private var heroCard: some View {
        let tx = displayedTransaction
        return VStack(alignment: .leading, spacing: SpectraLayout.Space.m) {
            HStack(alignment: .top, spacing: SpectraLayout.Space.m) {
                CoinBadge(artworkName: tx.artworkName, fallbackText: tx.symbol, color: tx.badgeColor, size: 42)
                VStack(alignment: .leading, spacing: SpectraLayout.Space.xxs) {
                    Text(tx.titleText).font(.headline).foregroundStyle(.primary)
                    Text(tx.subtitleText).font(.subheadline).foregroundStyle(.secondary)
                }
                Spacer(minLength: SpectraLayout.Space.s)
                TransactionStatusBadge(status: tx.status)
            }
            BalanceText(text: signedAmountText, isHidden: store.preferences.hideBalances)
                .font(.title.weight(.bold))
                .foregroundStyle(tx.amountColor)
                .spectraNumericTextLayout(minimumScaleFactor: 0.5)
        }.padding(SpectraLayout.cardPadding).frame(maxWidth: .infinity, alignment: .leading)
            .spectraElevatedFill()
    }
    private var signedAmountText: String {
        let amount = store.amounts.formattedTransactionDetailAmount(displayedTransaction)
        return displayedTransaction.amountSign + amount
    }
    /// What a pending transaction can still have done to it: checked again,
    /// sent to the network again, sped up or cancelled — each where core
    /// offers it. Second on the page because it is the only thing here a
    /// reader can act on, and it cannot wait. The result shows here.
    @ViewBuilder
    private var pendingActionsCard: some View {
        let tx = displayedTransaction
        let canRecheck = tx.actions.recheckUnavailableReason == nil
        let canRebroadcast = tx.actions.rebroadcastUnavailableReason == nil
        let replaceable = store.replaceableSend(forTransaction: tx.id)
        if canRecheck || canRebroadcast || replaceable != nil {
            spectraDetailCard(title: AppLocalization.string("Pending Transaction")) {
                if store.sendFlow.isPreparingReplacement || isRunningAction {
                    SpectraLoadingRow(title: AppLocalization.string("Working…"))
                } else {
                    GlassEffectContainer(spacing: SpectraLayout.Space.s) {
                        VStack(spacing: SpectraLayout.Space.s) {
                            if let replaceable, replaceable.canSpeedUp {
                                actionButton(AppLocalization.string("Speed Up This Transaction"), systemImage: "hare", prominent: true) {
                                    await replace(replaceable, cancel: false)
                                }
                            }
                            if canRecheck {
                                actionButton(AppLocalization.string("Recheck"), systemImage: "arrow.clockwise") {
                                    await store.retryUTXOTransactionStatus(for: tx.id)
                                }
                            }
                            if canRebroadcast {
                                actionButton(AppLocalization.string("Rebroadcast"), systemImage: "dot.radiowaves.up.forward") {
                                    await store.rebroadcastSignedTransaction(for: tx.id)
                                }
                            }
                            if let replaceable {
                                actionButton(AppLocalization.string("Cancel This Transaction"), systemImage: "xmark.circle", destructive: true) {
                                    await replace(replaceable, cancel: true)
                                }
                            }
                        }
                    }
                    if let replaceable, let caption = replacementCaption(replaceable) {
                        Text(caption).font(.caption).foregroundStyle(.secondary)
                    }
                }
                if let actionMessage {
                    Text(actionMessage).font(.caption).foregroundStyle(.secondary)
                }
            }
        }
    }
    /// What replacing `pending` does, where the button alone does not say.
    /// A send replaced at a fee rate says it in its sheet, and one core prices
    /// at its nonce is only the review the button opens.
    private func replacementCaption(_ pending: ReplaceableSend) -> String? {
        if pending.feeRate != nil { return nil }
        if pending.corePriced {
            return pending.recordedNonce == nil
                ? AppLocalization.string("This sends every coin the pending transaction spends back to your wallet. Only one of the two can be confirmed.")
                : nil
        }
        return AppLocalization.string(
            pending.canSpeedUp
                ? "This opens the Send composer with the same nonce and higher fee defaults so you can safely speed up or cancel the pending transaction."
                : "This opens the Send composer with the same nonce and higher fee defaults so you can cancel the pending transaction. Only a plain payment of the network's coin can be sped up.")
    }
    /// A replacement core builds has its own sheet; an EVM one opens the
    /// composer on core's replacement draft.
    private func replace(_ pending: ReplaceableSend, cancel: Bool) async -> String? {
        guard pending.feeRate != nil || pending.corePriced else {
            return await store.openReplacementComposer(for: pending.transactionId, cancel: cancel)
        }
        replacement = ReplacementRequest(pending: pending, cancel: cancel)
        return nil
    }
    @ViewBuilder
    private func actionButton(
        _ title: String, systemImage: String, prominent: Bool = false, destructive: Bool = false,
        run: @escaping () async -> String?
    ) -> some View {
        let button = Button {
            spectraHaptic(.light)
            Task {
                isRunningAction = true
                actionMessage = await run()
                isRunningAction = false
            }
        } label: {
            Label(title, systemImage: systemImage).font(.headline)
                .frame(maxWidth: .infinity).padding(.vertical, SpectraLayout.Space.s)
        }
        if prominent {
            button.buttonStyle(.glassProminent)
        } else {
            button.buttonStyle(.glass).tint(destructive ? .red : nil)
        }
    }
    @ViewBuilder
    private var addressesCard: some View {
        let from = endpoints?.from
        let to = endpoints?.to
        if from != nil || to != nil {
            spectraDetailCard(title: AppLocalization.string("Addresses")) {
                if let from { TransactionAddressRow(label: AppLocalization.string("From"), endpoint: from, chain: displayedTransaction.chainId) }
                if from != nil, to != nil { Divider().opacity(SpectraLayout.dividerOpacity) }
                if let to { TransactionAddressRow(label: AppLocalization.string("To"), endpoint: to, chain: displayedTransaction.chainId) }
            }
        }
    }
    /// The facts a reader checks: the network, what it cost, and the hash
    /// to look it up by. Status, time, block and confirmations are the
    /// timeline's; wallet, asset and amount are the hero's.
    private var detailsCard: some View {
        let tx = displayedTransaction
        return spectraDetailCard(title: AppLocalization.string("Details")) {
            SpectraValueRow(systemImage: "network", label: AppLocalization.string("Network"), value: tx.chainName)
            if let memo = tx.memo {
                Divider().opacity(SpectraLayout.dividerOpacity)
                SpectraValueRow(systemImage: "text.bubble", label: AppLocalization.string("Memo"), value: memo)
            }
            if let networkFeeText {
                Divider().opacity(SpectraLayout.dividerOpacity)
                SpectraValueRow(systemImage: "fuelpump.fill", label: AppLocalization.string("Network Fee"), value: networkFeeText)
            }
            if let hash = nonEmptyAddress(tx.transactionHash) {
                Divider().opacity(SpectraLayout.dividerOpacity)
                CopyButton(value: hash, padded: false) {
                    SpectraValueRow(systemImage: "number", label: AppLocalization.string("Transaction Hash"), value: hash, style: .identifier)
                }
            }
            if let paymentProof {
                Divider().opacity(SpectraLayout.dividerOpacity)
                NavigationLink {
                    MoneroPaymentProofView(proof: paymentProof, chain: transaction.chainId)
                } label: {
                    HStack(spacing: SpectraLayout.Space.s) {
                        Image(systemName: "checkmark.seal").font(.subheadline.weight(.semibold)).frame(width: 22)
                        Text(AppLocalization.string("Prove Payment")).font(.subheadline.weight(.semibold))
                        Spacer(minLength: SpectraLayout.Space.m)
                        Image(systemName: "chevron.right").font(.footnote.weight(.semibold)).foregroundStyle(.tertiary)
                    }.contentShape(Rectangle())
                }.buttonStyle(.plain)
            }
            if let explorer = tx.explorerLink {
                Divider().opacity(SpectraLayout.dividerOpacity)
                Link(destination: explorer.url) {
                    HStack(spacing: SpectraLayout.Space.s) {
                        Image(systemName: "safari").font(.subheadline.weight(.semibold)).frame(width: 22)
                        Text(explorer.label).font(.subheadline.weight(.semibold))
                        Spacer(minLength: SpectraLayout.Space.m)
                        Image(systemName: "arrow.up.right").font(.footnote.weight(.semibold)).foregroundStyle(.tertiary)
                    }.contentShape(Rectangle())
                }
            }
        }
    }
    /// The receipt's fee when there is one, else the fee stored at
    /// confirmation. When both exist the other sits under Technical Details.
    private var networkFeeText: String? {
        store.amounts.receiptNetworkFeeText(for: displayedTransaction)
            ?? store.amounts.confirmedNetworkFeeText(for: displayedTransaction)
    }
    private struct TechnicalRow: Identifiable {
        let label: String
        let value: String
        let isIdentifier: Bool
        var id: String { label }
    }
    private var technicalRows: [TechnicalRow] {
        let tx = displayedTransaction
        let amounts = store.amounts
        var rows: [TechnicalRow] = []
        func add(_ label: String, _ value: String?, isIdentifier: Bool = false) {
            guard let value, !value.isEmpty else { return }
            rows.append(TechnicalRow(label: label, value: value, isIdentifier: isIdentifier))
        }
        add(AppLocalization.string("History Source"), amounts.historySourceText(for: tx))
        add(AppLocalization.string("Gas Used"), tx.receiptGasUsed)
        add(AppLocalization.string("Effective Gas Price"), amounts.receiptEffectiveGasPriceText(for: tx))
        if amounts.receiptNetworkFeeText(for: tx) != nil {
            add(AppLocalization.string("Confirmed Fee"), amounts.confirmedNetworkFeeText(for: tx))
        }
        add(AppLocalization.string("Used Change Output"), tx.storedUsedChangeOutputText)
        add(AppLocalization.string("Source Path"), tx.sourceDerivationPath)
        add(AppLocalization.string("Change Path"), tx.changeDerivationPath)
        // On an account chain the source is the From address above.
        if tx.sourceAddress != endpoints?.from?.address {
            add(AppLocalization.string("Source Address"), tx.sourceAddress, isIdentifier: true)
        }
        add(AppLocalization.string("Change Address"), tx.changeAddress, isIdentifier: true)
        return rows
    }
    /// Folded by default: gas, paths and payload are for the reader who asks.
    @ViewBuilder
    private var technicalDetailsCard: some View {
        let rows = technicalRows
        if !rows.isEmpty {
            DisclosureGroup {
                VStack(alignment: .leading, spacing: SpectraLayout.Space.m) {
                    ForEach(rows) { row in
                        Divider().opacity(SpectraLayout.dividerOpacity)
                        if row.isIdentifier {
                            CopyButton(value: row.value, padded: false) {
                                SpectraValueRow(label: row.label, value: row.value, style: .identifier)
                            }
                        } else {
                            SpectraValueRow(label: row.label, value: row.value)
                        }
                    }
                }
            } label: {
                Text(AppLocalization.string("Technical Details")).font(.headline).foregroundStyle(.primary)
            }
            .disclosureGroupStyle(.spectra)
            .padding(.horizontal, SpectraLayout.cardPadding).padding(.vertical, SpectraLayout.cardHeaderVertical)
            .frame(maxWidth: .infinity, alignment: .leading)
            .spectraCardFill()
        }
    }
    /// The two revision counters the rebuild depends on, bundled because
    /// `.task(id:)` takes one `Equatable` value. One cancellable task replaces
    /// a `.task` plus two `onChange` closures that each spawned a detached one:
    /// a revision arriving mid-rebuild now cancels the stale pass instead of
    /// racing it to the `live*` assignments.
    private var refreshKey: RefreshKey {
        RefreshKey(transactions: store.transactionRevision, wallets: store.walletIdentityRevision)
    }
    private struct RefreshKey: Equatable {
        let transactions: UInt64
        let wallets: UInt64
    }
    private var transactionTimelineCard: some View {
        spectraDetailCard(title: AppLocalization.string("Timeline")) {
            VStack(alignment: .leading, spacing: 0) {
                ForEach(Array(transactionTimelineItems.enumerated()), id: \.element.id) { index, item in
                    timelineRow(item, isLast: index == transactionTimelineItems.count - 1)
                }
            }
        }
    }
    private var transactionTimelineItems: [TransactionTimelineItem] {
        var items: [TransactionTimelineItem] = [
            TransactionTimelineItem(
                id: "recorded",
                title: AppLocalization.string(displayedTransaction.submitted ? "Created" : "Recorded"),
                detail: displayedTransaction.fullTimestampText,
                systemImage: displayedTransaction.submitted ? "paperplane.fill" : "arrow.down.circle.fill",
                tint: .accentColor,
                isComplete: true,
                isCurrent: false
            )
        ]

        if nonEmptyAddress(displayedTransaction.transactionHash) != nil {
            items.append(
                TransactionTimelineItem(
                    id: "network-hash",
                    title: AppLocalization.string(displayedTransaction.submitted ? "Broadcast" : "Detected"),
                    // The hash is the Details card's; here, only that the network has it.
                    detail: AppLocalization.string(displayedTransaction.submitted
                        ? "The network accepted the transaction." : "Spectra found this transaction on the network."),
                    systemImage: "link",
                    tint: .accentColor,
                    isComplete: true,
                    isCurrent: false
                )
            )
        } else {
            items.append(
                TransactionTimelineItem(
                    id: "network-hash",
                    title: AppLocalization.string("Awaiting Network Hash"),
                    detail: AppLocalization.string("Spectra has not attached a network transaction hash yet."),
                    systemImage: "hourglass",
                    tint: .spectraWarning,
                    isComplete: false,
                    isCurrent: false
                )
            )
        }

        switch displayedTransaction.status {
        case .pending:
            items.append(
                TransactionTimelineItem(
                    id: "pending",
                    title: AppLocalization.string("Pending Confirmation"),
                    detail: AppLocalization.string("Spectra will keep refreshing this transaction."),
                    systemImage: "clock.arrow.circlepath",
                    tint: .spectraWarning,
                    isComplete: false,
                    isCurrent: true
                )
            )
        case .confirmed:
            items.append(
                TransactionTimelineItem(
                    id: "confirmed",
                    title: AppLocalization.string("Confirmed"),
                    detail: confirmedTimelineDetail,
                    systemImage: "checkmark.seal.fill",
                    tint: .green,
                    isComplete: true,
                    isCurrent: false
                )
            )
        case .failed:
            items.append(
                TransactionTimelineItem(
                    id: "failed",
                    title: AppLocalization.string("Failed"),
                    detail: displayedTransaction.localizedFailureReason
                        ?? AppLocalization.string("Network or local validation failed."),
                    systemImage: "xmark.octagon.fill",
                    tint: .red,
                    isComplete: false,
                    isCurrent: false
                )
            )
        }
        return items
    }
    private var confirmedTimelineDetail: String {
        var parts: [String] = []
        if let receiptBlockNumberText = displayedTransaction.receiptBlockNumberText {
            parts.append(AppLocalization.format("Block %@", receiptBlockNumberText))
        }
        if let storedConfirmationCountText = displayedTransaction.storedConfirmationCountText {
            parts.append(storedConfirmationCountText)
        }
        return parts.isEmpty ? AppLocalization.string("Network has confirmed this transaction.") : parts.joined(separator: " · ")
    }
    /// The connector runs the row's full height, however tall its text
    /// grows: the row is fixed to its content, and the line fills the rest.
    private func timelineRow(_ item: TransactionTimelineItem, isLast: Bool) -> some View {
        HStack(alignment: .top, spacing: SpectraLayout.Space.m) {
            VStack(spacing: SpectraLayout.Space.xs) {
                Image(systemName: item.systemImage)
                    .font(.caption.weight(.bold))
                    .foregroundStyle(item.isComplete || item.isCurrent ? item.tint : Color.secondary)
                    .frame(width: 30, height: 30)
                    .background(
                        Circle()
                            .fill((item.isComplete || item.isCurrent ? item.tint : Color.primary).opacity(0.14))
                    )
                if !isLast {
                    Rectangle()
                        .fill(item.isComplete ? item.tint.opacity(0.35) : Color.primary.opacity(0.12))
                        .frame(width: 2)
                        .frame(minHeight: SpectraLayout.Space.m, maxHeight: .infinity)
                }
            }
            VStack(alignment: .leading, spacing: SpectraLayout.Space.xxs) {
                HStack(spacing: SpectraLayout.Space.s) {
                    Text(item.title)
                        .font(.subheadline.weight(.semibold))
                    if item.isCurrent {
                        Text(AppLocalization.string("Current"))
                            .font(.caption2.weight(.bold))
                            .foregroundStyle(item.tint)
                            .padding(.horizontal, SpectraLayout.Space.s)
                            .padding(.vertical, SpectraLayout.Space.xxs)
                            .background(item.tint.opacity(0.14), in: Capsule())
                    }
                }
                Text(item.detail)
                    .font(.caption)
                    .foregroundStyle(.secondary)
                    .textSelection(.enabled)
            }
            Spacer(minLength: 0)
        }
        .padding(.bottom, isLast ? 0 : SpectraLayout.Space.s)
        .fixedSize(horizontal: false, vertical: true)
    }
    private func nonEmptyAddress(_ value: String?) -> String? {
        guard let trimmed = value?.trimmingCharacters(in: .whitespacesAndNewlines), !trimmed.isEmpty else { return nil }
        return trimmed
    }
    private func rebuildDisplayedTransactionState() async {
        guard let projection = try? await loadTransactionDetailProjection(
            fallback: transaction,
            transaction: { try await store.bridge.ready().transaction(id: transaction.id) },
            endpoints: { try await store.bridge.ready().transactionEndpoints(transactionId: transaction.id) }
        ) else { return }
        liveTransaction = projection.transaction
        endpoints = projection.endpoints
    }
    private struct TransactionTimelineItem: Identifiable {
        let id: String
        let title: String
        let detail: String
        let systemImage: String
        let tint: Color
        let isComplete: Bool
        let isCurrent: Bool
    }
}

/// Read one detail projection before adopting either field. UniFFI reads can
/// finish after SwiftUI has cancelled the task for a newer revision.
@MainActor
func loadTransactionDetailProjection(
    fallback: TransactionRecord,
    transaction: () async throws -> TransactionRecord?,
    endpoints: () async throws -> TransactionEndpoints?
) async throws -> (transaction: TransactionRecord, endpoints: TransactionEndpoints?) {
    try Task.checkCancellation()
    let record = (try? await transaction()) ?? fallback
    try Task.checkCancellation()
    let parties = try? await endpoints()
    try Task.checkCancellation()
    return (record, parties)
}

/// One end of the transfer: its label, who holds it — a wallet of the
/// user's or a saved contact, as core names it — and the address in groups
/// of four on one line, cut in the middle so its ends, what a reader
/// compares against, show in full. The row copies the whole address.
private struct TransactionAddressRow: View {
    let label: String
    let endpoint: TransactionEndpoint
    let chain: Chain

    var body: some View {
        CopyButton(value: displayAddress(chain: chain, address: endpoint.address), padded: false) {
            VStack(alignment: .leading, spacing: SpectraLayout.Space.xs) {
                HStack(spacing: SpectraLayout.Space.s) {
                    Text(label).font(.subheadline).foregroundStyle(.secondary)
                    if let holder = endpoint.holder {
                        EndpointHolderLabel(holder: holder)
                    } else if endpoint.isMine {
                        Text(AppLocalization.string("Mine")).font(.caption.weight(.semibold)).foregroundStyle(.secondary)
                            .padding(.horizontal, SpectraLayout.Space.s).padding(.vertical, SpectraLayout.Space.xs)
                            .spectraInsetFill()
                    }
                }
                Text(readableAddress(endpoint.address, chain: chain)).font(.body.monospaced())
                    .lineLimit(1).truncationMode(.middle)
            }
        }
    }
}

/// A pending send whose replacement core builds, and whether that cancels it.
struct ReplacementRequest: Identifiable {
    let pending: ReplaceableSend
    let cancel: Bool
    var id: String { "\(pending.transactionId):\(cancel)" }
}

/// Speeding up or cancelling a pending send with a replacement core builds,
/// signed and broadcast through the stages. A send on Bitcoin asks for the
/// rate the replacement pays, beside the rate it pays now, and core refuses
/// one too low to replace; a replacement core prices is built as the sheet
/// opens.
private struct ReplacementView: View {
    let store: AppState
    let wallet: WalletState
    let request: ReplacementRequest
    @State private var feeRate = ""

    var body: some View {
        WalletOperationSheet(
            store: store, wallet: wallet,
            title: AppLocalization.string(request.cancel ? "Cancel This Transaction" : "Speed Up This Transaction"),
            authenticationReason: AppLocalization.format("Authenticate to sign from %@", wallet.name),
            submittedText: AppLocalization.format("Waiting for %@ to confirm this send.", wallet.chainName),
            formIsComplete: request.pending.feeRate == nil ? nil : !feeRate.trimmingCharacters(in: .whitespaces).isEmpty,
            build: build
        ) {
            Section {
                if let rate = request.pending.feeRate {
                    Text(AppLocalization.format("Pays %@ sat/vB now.", AmountPresentation.localizedDecimal(rate)))
                }
                TextField(AppLocalization.string("New Fee Rate (sat/vB)"), text: $feeRate)
                    .keyboardType(.decimalPad).monospacedDigit()
            } footer: {
                Text(AppLocalization.string("A speed-up pays the same recipients at a higher fee rate. A cancel pays everything this send spent back to this wallet."))
            }
        } summary: { artifact in
            if let artifact { SendPaymentsSection(artifact: artifact) }
        }
    }

    private func build() async throws -> SendArtifact {
        let core = try await store.bridge.ready()
        let pending = request.pending
        if pending.feeRate != nil {
            return try await core.buildBitcoinReplacement(
                transactionId: pending.transactionId,
                feeRate: AmountPresentation.canonicalDecimalInput(feeRate), cancel: request.cancel)
        }
        if pending.recordedNonce != nil {
            return try await core.buildNonceReplacement(transactionId: pending.transactionId, cancel: request.cancel)
        }
        return try await core.buildSendCancel(transactionId: pending.transactionId)
    }
}
