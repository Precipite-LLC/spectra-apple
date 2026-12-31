import SpectraCore
import SwiftUI

/// A multisig account as core reads its policy, and its sessions: build a
/// spend, read one another signer sent, and open one to sign it, hand it on,
/// or submit it, or execute it from a Safe's owner, once enough signers have
/// signed. Core decides who may sign and how a session reaches the network;
/// this view only asks.
struct WalletMultisigView: View {
    let store: AppState
    let wallet: WalletState
    @State private var account: MultisigAccount?
    @State private var sessions: [MultisigSession]?
    @State private var error: String?
    @State private var recipient = ""
    @State private var amount = ""
    /// The contract or id of the token to pay; `nil` for the coin.
    @State private var asset: String?
    @State private var memoKind: PaymentMemoKind?
    @State private var memo = ""
    @State private var pasted = ""
    @State private var isWorking = false
    @State private var opened: MultisigSession?
    @State private var editing: EditedSignerSet?
    /// The change of signers just built, opened once its sheet has closed.
    @State private var built: MultisigSession?

    /// The tokens the wallet holds, where its sessions can pay them.
    private var tokens: [AssetHolding] {
        account?.paysTokens == true ? wallet.holdings.filter { $0.contractAddress != nil } : []
    }

    private var paidSymbol: String {
        tokens.first { $0.contractAddress == asset }?.symbol ?? wallet.chainId.coinSymbol
    }

    var body: some View {
        SpectraList {
            if let account, let sessions {
                MultisigPolicySections(store: store, account: account)
                if !account.signerSets.isEmpty {
                    Section {
                        ForEach(Array(account.signerSets.enumerated()), id: \.offset) { index, set in
                            Button(
                                set.permission.map { AppLocalization.format("Change Signers: %@", $0) }
                                    ?? AppLocalization.string("Change Signers")
                            ) { editing = EditedSignerSet(id: index, set: set) }
                        }
                    }
                }
                Section {
                    AddressEntryRow(
                        title: AppLocalization.string("Recipient"), text: $recipient, chain: wallet.chainId,
                        contacts: store.addressBook.entries.filter { $0.chainId == wallet.chainId })
                    if !tokens.isEmpty {
                        Picker(AppLocalization.string("Asset"), selection: $asset) {
                            Text(verbatim: wallet.chainId.coinSymbol).tag(String?.none)
                            ForEach(tokens) { Text(verbatim: $0.symbol).tag($0.contractAddress) }
                        }
                    }
                    TextField(AppLocalization.format("Amount (%@)", paidSymbol), text: $amount)
                        .keyboardType(.decimalPad)
                    if case let kinds = paymentMemoKinds(chain: wallet.chainId), !kinds.isEmpty {
                        SendPaymentMemoField(kinds: kinds, kind: $memoKind, text: $memo)
                    }
                    Button(AppLocalization.string("Build Transaction")) { Task { await create() } }
                        .disabled(isWorking || recipient.isEmpty || amount.isEmpty)
                } header: {
                    Text(AppLocalization.string("Spend"))
                }
                Section {
                    TextField(AppLocalization.string("Transaction from a signer"), text: $pasted, axis: .vertical)
                        .lineLimit(3...6)
                        .textInputAutocapitalization(.never).autocorrectionDisabled().font(.footnote.monospaced())
                    Button(AppLocalization.string("Read Transaction")) { Task { await read() } }
                        .disabled(isWorking || pasted.isEmpty)
                } header: {
                    Text(AppLocalization.string("From a Signer"))
                } footer: {
                    Text(AppLocalization.string("A transaction already here joins it, its signatures with the others."))
                }
                if !sessions.isEmpty {
                    Section(AppLocalization.string("Transactions")) {
                        ForEach(sessions, id: \.id) { session in
                            if session.problem != nil {
                                MultisigProblemRow(session: session, isWorking: isWorking) { await discard(session) }
                            } else {
                                Button { opened = session } label: { row(session) }.formRowButtonStyle()
                            }
                        }
                    }
                }
                if let error { WalletToolErrorSection(message: error) }
            } else if let error {
                WalletToolErrorSection(message: error)
            } else {
                WalletToolLoadingSection()
            }
        }
        .navigationTitle(WalletAction.multisig.title).inlineNavigationTitle()
        .pageRefreshable { await load() }
        .task { await load() }
        .pageSheet(item: $editing, onDismiss: { (opened, built) = (built, nil) }) { edited in
            if let rules = account?.signerRules {
                NavigationStack {
                    MultisigSignersView(store: store, wallet: wallet, rules: rules, current: edited.set) { change in
                        built = try await store.bridge.ready().createMultisigSignerChange(
                            walletId: wallet.id, change: change)
                        await load()
                    }
                }
            }
        }
        .navigationDestination(item: $opened) { session in
            if let account {
                MultisigSessionView(store: store, account: account, session: session) {
                    try await readAccount()
                    return sessions?.first { $0.id == session.id }
                }
            }
        }
    }

    private func row(_ session: MultisigSession) -> some View {
        VStack(alignment: .leading, spacing: SpectraLayout.Space.xs) {
            Text(verbatim: session.transactionId).font(.footnote.monospaced()).lineLimit(1).truncationMode(.middle)
            if session.change != nil { Text(AppLocalization.string("Change Signers")).font(.callout) }
            Text(session.submittedTxid != nil
                 ? AppLocalization.string("Submitted")
                 : AppLocalization.format("%lld of %lld signed", Int64(session.signedWeight), Int64(session.threshold)))
                .font(.footnote).foregroundStyle(.secondary)
        }
    }

    private func readAccount() async throws {
        let service = try await store.bridge.ready()
        account = try await service.multisigAccount(walletId: wallet.id)
        sessions = try await service.multisigSessions(walletId: wallet.id)
    }

    private func load() async {
        do {
            try await readAccount()
            error = nil
        } catch {
            self.error = userErrorMessage(error)
        }
    }

    private func create() async {
        await work {
            let memo = memo.trimmingCharacters(in: .whitespacesAndNewlines)
            let session = try await store.bridge.ready().createMultisig(
                walletId: wallet.id,
                spend: MultisigSpend(
                    toAddress: recipient, amount: AmountPresentation.canonicalDecimalInput(amount), asset: asset,
                    feeRate: nil, expiresInSecs: nil,
                    memo: memo.isEmpty ? nil : memoKind.map { PaymentMemo(kind: $0, value: memo) }))
            recipient = ""
            amount = ""
            self.memo = ""
            opened = session
        }
    }

    private func read() async {
        await work {
            let session = try await store.bridge.ready().importMultisig(walletId: wallet.id, data: pasted)
            pasted = ""
            opened = session
        }
    }

    private func discard(_ session: MultisigSession) async {
        await work { try await store.bridge.ready().discardMultisig(sessionId: session.id) }
    }

    private func work(_ body: () async throws -> Void) async {
        isWorking = true
        defer { isWorking = false }
        do {
            try await body()
            error = nil
            await load()
        } catch {
            self.error = userErrorMessage(error)
        }
    }
}

/// The account's address, its signers and thresholds, and what else can
/// move or block its funds.
private struct MultisigPolicySections: View {
    let store: AppState
    let account: MultisigAccount

    var body: some View {
        Section {
            Text(readableAddress(account.address, chain: account.chain)).font(.callout.monospaced())
                .textSelection(.enabled)
        } header: {
            Text(AppLocalization.string("Account"))
        }
        ForEach(Array(account.permissions.enumerated()), id: \.offset) { _, permission in
            Section {
                ForEach(Array(permission.signers.enumerated()), id: \.offset) { _, signer in
                    MultisigSignerRow(store: store, signer: signer)
                }
                if !permission.covers.isEmpty {
                    Text(verbatim: permission.covers.joined(separator: ", ")).font(.footnote).foregroundStyle(.secondary)
                }
            } header: {
                Text(AppLocalization.format("%@: %lld to sign", permission.name, Int64(permission.threshold)))
            }
        }
        if !account.warnings.isEmpty {
            Section {
                ForEach(Array(account.warnings.enumerated()), id: \.offset) { _, warning in
                    Label(warning.localizedText, systemImage: "exclamationmark.triangle").font(.callout)
                }
            }
        }
    }
}

/// One signer: its key or address, its weight where weights differ, and the
/// wallet on this device that holds it.
private struct MultisigSignerRow: View {
    let store: AppState
    let signer: MultisigSigner

    var body: some View {
        VStack(alignment: .leading, spacing: SpectraLayout.Space.xxs) {
            HStack {
                if signer.signed { Image(systemName: "checkmark.circle.fill").foregroundStyle(.green) }
                Text(verbatim: signer.signer).font(.footnote.monospaced()).lineLimit(1).truncationMode(.middle)
                if signer.weight != 1 {
                    Spacer()
                    Text(AppLocalization.format("Weight %lld", Int64(signer.weight))).font(.footnote).foregroundStyle(.secondary)
                }
            }
            if let name = signer.walletId.flatMap({ id in store.wallets.first { $0.id == id }?.name }) {
                Text(AppLocalization.format("On this device: %@", name)).font(.footnote).foregroundStyle(.secondary)
            }
        }
    }
}

/// A session core cannot review: why, when it was built or read here, and
/// its one action, to discard it.
private struct MultisigProblemRow: View {
    let session: MultisigSession
    let isWorking: Bool
    let discard: () async -> Void
    @State private var isConfirmingDiscard = false

    var body: some View {
        VStack(alignment: .leading, spacing: SpectraLayout.Space.s) {
            if let problem = session.problem {
                Label(problem.localizedText, systemImage: "exclamationmark.triangle").font(.callout)
            }
            if let createdAt = session.createdAt {
                Text(Date(timeIntervalSince1970: TimeInterval(createdAt)).appFormatted(time: .shortened))
                    .font(.footnote).foregroundStyle(.secondary)
            }
            // Borderless, so that the row itself is not the button.
            Button(AppLocalization.string("Discard"), role: .destructive) { isConfirmingDiscard = true }
                .buttonStyle(.borderless)
                .disabled(isWorking)
        }
        .multisigDiscardDialog(isPresented: $isConfirmingDiscard, discard: discard)
    }
}

private extension View {
    /// Asks before a session is discarded.
    func multisigDiscardDialog(isPresented: Binding<Bool>, discard: @escaping () async -> Void) -> some View {
        discardTransactionDialog(
            isPresented: isPresented,
            message: AppLocalization.string("This transaction and the signatures it has collected will be deleted from this device."),
            discard: discard)
    }
}

@MainActor
private extension MultisigSession {
    func amount(_ smallestUnit: String) -> String {
        "\(formatNativeAmount(chain: chain, smallestUnit: smallestUnit).map(AmountPresentation.localizedDecimal) ?? smallestUnit) \(chain.coinSymbol)"
    }

    /// An amount as core states it in its coin or token; the raw count where
    /// the wallet's token list does not name the token.
    func amount(_ amount: String?, _ symbol: String?, raw: String) -> String {
        guard let amount, let symbol else { return raw }
        return "\(AmountPresentation.localizedDecimal(amount)) \(symbol)"
    }

    func amount(_ output: MultisigOutput) -> String {
        output.unlimited
            ? [AppLocalization.string("Unlimited"), output.symbol].compactMap(\.self).joined(separator: " ")
            : amount(output.amount, output.symbol, raw: output.value)
    }
}

/// What a session pays or lets another take, its fee and what core warns of
/// in either, wherever the session is reviewed.
private struct MultisigPaysSection: View {
    let session: MultisigSession
    var title = AppLocalization.string("Pays")
    /// Whether it says what the session's own transaction, or its next
    /// approval, costs: not beside another transaction's fee.
    var showsCosts = true

    var body: some View {
        Section(title) {
            ForEach(Array(session.outputs.enumerated()), id: \.offset) { _, output in
                VStack(alignment: .leading, spacing: SpectraLayout.Space.xxs) {
                    LabeledContent(session.amount(output)) {
                        if output.isChange {
                            Text(AppLocalization.string("Change"))
                        } else if output.isAllowance {
                            Text(AppLocalization.string("Allowance"))
                        }
                    }
                    if let expiresAt = output.expiresAt {
                        Text(AppLocalization.format(
                            "Allowed until %@",
                            Date(timeIntervalSince1970: TimeInterval(expiresAt)).appFormatted(time: .shortened)))
                            .font(.footnote).foregroundStyle(.secondary)
                    }
                    Text(readableAddress(output.address, chain: session.chain)).font(.caption.monospaced())
                        .lineLimit(1).truncationMode(.middle)
                    if let asset = output.asset {
                        Text(verbatim: asset).font(.caption.monospaced()).foregroundStyle(.secondary)
                    }
                    if let memo = output.memo {
                        Text(verbatim: memo).font(.footnote.monospaced())
                    }
                    // A token call's data is what the row already says.
                    if output.asset == nil, let data = output.data {
                        Text(verbatim: data).font(.caption.monospaced()).foregroundStyle(.secondary).lineLimit(2)
                    }
                    ForEach(Array(output.warnings.enumerated()), id: \.offset) { _, warning in
                        Label(warning.localizedText, systemImage: "exclamationmark.triangle").font(.callout)
                    }
                }
            }
            if showsCosts {
                if session.fee != "0" {
                    LabeledContent(AppLocalization.string("Network Fee"), value: session.amount(session.fee))
                }
                if let attached = session.attached {
                    Text(AppLocalization.format(
                        "Attached by the signer: %@, with the network fee on top", session.amount(attached)))
                        .font(.callout).foregroundStyle(.secondary)
                }
                ForEach(session.reviewWarningMessages, id: \.self) { warning in
                    Label(warning, systemImage: "exclamationmark.triangle").font(.callout)
                }
                if let deposit = session.deposit {
                    LabeledContent(AppLocalization.string("Reserved Deposit"), value: session.amount(deposit))
                }
            }
        }
    }
}

/// One of a Safe's owners executes its session: a transaction of that
/// owner's own, built, reviewed, signed and broadcast like any other tool's.
struct SafeExecutionView: View {
    let store: AppState
    /// The Safe's address.
    let safe: String
    let session: MultisigSession
    /// The owner's wallet that signs the execution and pays its fee.
    let executor: WalletState
    let build: @MainActor (_ sessionId: String, _ executorWalletId: String) async throws -> SendArtifact

    var body: some View {
        WalletOperationSheet(
            store: store, wallet: executor, title: AppLocalization.string("Execute Transaction"),
            authenticationReason: AppLocalization.format("Authenticate to sign from %@", executor.name),
            submittedText: AppLocalization.string("Submitted. The Safe's transaction is done once this confirms."),
            build: { try await build(session.id, executor.id) }
        ) { _ in
            Section {
                LabeledContent(AppLocalization.string("Safe")) {
                    Text(readableAddress(safe, chain: session.chain)).font(.footnote.monospaced())
                }
            } footer: {
                Text(AppLocalization.format(
                    "This executes the Safe's transaction shown here. %@ signs it and pays its network fee.", executor.name))
            }
            if let change = session.change {
                MultisigChangeSections(store: store, session: session, change: change)
            }
            if !session.outputs.isEmpty { MultisigPaysSection(session: session) }
        }
    }
}

/// The signatory whose approval came first ends a Substrate multisig's
/// transfer: a transaction of its own, built, reviewed, signed and broadcast
/// like any other tool's, which returns the deposit that approval reserved.
struct MultisigCancellationView: View {
    let store: AppState
    let session: MultisigSession
    /// The wallet that cancels it and pays the fee.
    let canceller: WalletState
    let build: @MainActor (_ sessionId: String) async throws -> SendArtifact

    var body: some View {
        WalletOperationSheet(
            store: store, wallet: canceller, title: AppLocalization.string("Cancel Transfer"),
            authenticationReason: AppLocalization.format("Authenticate to sign from %@", canceller.name),
            submittedText: AppLocalization.string("Submitted. The transfer is cancelled once this confirms."),
            build: { try await build(session.id) }
        ) { artifact in
            Section {
                if case let .cancelMultisig(_, _, _, _, deposit)? = artifact?.operation {
                    LabeledContent(AppLocalization.string("Deposit Returned"), value: store.amounts.formattedNativeAmount(deposit, chain: session.chain))
                }
            } footer: {
                Text(AppLocalization.format(
                    "This ends the transfer shown here, whose approvals so far count for nothing. %@ gave the first of them, so it signs this, pays its network fee and gets the deposit back.",
                    canceller.name))
            }
            MultisigPaysSection(
                session: session, title: AppLocalization.string("Transfer to Cancel"), showsCosts: false)
        }
    }
}

/// One session: what it spends and pays, who has signed, and what can be
/// done with it now, as last read; pulling the page, or an action on it,
/// reads it again.
private struct MultisigSessionView: View {
    let store: AppState
    let account: MultisigAccount
    @State var session: MultisigSession
    /// Reads the sessions again; this one as it is now, if it still is.
    let reload: () async throws -> MultisigSession?
    @Environment(\.dismiss) private var dismiss
    @State private var signerId: String?
    @State private var password = ""
    @State private var error: String?
    @State private var isWorking = false
    @State private var isConfirmingDiscard = false
    /// The user has confirmed the new signers, which a change of them asks
    /// for before anything is signed or submitted.
    @State private var understood = false
    /// The owner whose execution of a Safe's session is on screen.
    @State private var executing: WalletState?
    /// The signatory whose cancellation of the session is on screen.
    @State private var cancelling: WalletState?

    /// The wallet here whose signatory can cancel the session's transfer.
    private var canceller: WalletState? {
        session.cancellerWalletId.flatMap { id in store.wallets.first { $0.id == id } }
    }

    private var signers: [WalletState] {
        account.signerWalletIds.compactMap { id in store.wallets.first { $0.id == id } }
    }

    private var signer: WalletState? {
        signers.first { $0.id == signerId } ?? signers.first
    }

    var body: some View {
        SpectraForm {
            if session.problem != nil {
                Section {
                    MultisigProblemRow(session: session, isWorking: isWorking) { await discard() }
                }
            } else {
                reviewed
                actions
            }
            if let error { WalletToolErrorSection(message: error) }
        }
        .navigationTitle(AppLocalization.string("Multisig Transaction")).inlineNavigationTitle()
        .pageRefreshable { await pull() }
        .multisigDiscardDialog(isPresented: $isConfirmingDiscard) { await discard() }
        .pageSheet(item: $executing, onDismiss: { Task { await pull() } }) { executor in
            NavigationStack {
                SafeExecutionView(store: store, safe: account.address, session: session, executor: executor) {
                    try await store.bridge.ready().buildSafeExecution(sessionId: $0, executorWalletId: $1)
                }
            }
        }
        .pageSheet(item: $cancelling, onDismiss: { Task { await pull() } }) { canceller in
            NavigationStack {
                MultisigCancellationView(store: store, session: session, canceller: canceller) {
                    try await store.bridge.ready().buildMultisigCancellation(sessionId: $0)
                }
            }
        }
    }

    @ViewBuilder private var reviewed: some View {
        Section(AppLocalization.string("Transaction")) {
            Text(verbatim: session.transactionId).font(.footnote.monospaced()).textSelection(.enabled)
            if let sequence = session.sequence {
                LabeledContent(AppLocalization.string("Sequence"), value: sequence)
            }
            if let expiresAt = session.expiresAt {
                LabeledContent(AppLocalization.string("Expires")) {
                    Text(Date(timeIntervalSince1970: TimeInterval(expiresAt)), style: .date)
                }
            }
            if let height = session.expiresAtHeight {
                LabeledContent(AppLocalization.string("Expires After"), value: String(height))
            }
        }
        if !session.inputs.isEmpty {
            Section(AppLocalization.string("Spends")) {
                ForEach(Array(session.inputs.enumerated()), id: \.offset) { _, input in
                    VStack(alignment: .leading, spacing: SpectraLayout.Space.xxs) {
                        LabeledContent(session.amount(input.amount, input.symbol, raw: input.value)) {
                            Text(AppLocalization.format("%lld of %lld signed", Int64(input.signatures), Int64(session.threshold)))
                        }
                        Text(readableAddress(input.address, chain: session.chain)).font(.caption.monospaced())
                            .lineLimit(1).truncationMode(.middle)
                        if let asset = input.asset {
                            Text(verbatim: asset).font(.caption.monospaced()).foregroundStyle(.secondary)
                        }
                    }
                }
            }
        }
        if let change = session.change {
            MultisigChangeSections(store: store, session: session, change: change)
        }
        if paysOrCosts {
            MultisigPaysSection(
                session: session,
                title: AppLocalization.string(session.change != nil && session.outputs.isEmpty ? "Costs" : "Pays"))
        }
        Section {
            ForEach(Array(session.signers.enumerated()), id: \.offset) { _, signer in
                MultisigSignerRow(store: store, signer: signer)
            }
        } header: {
            Text(AppLocalization.format("%lld of %lld signed", Int64(session.signedWeight), Int64(session.threshold)))
        }
    }

    /// Whether the session pays, costs or warns of anything: a Safe's change of
    /// signers may do none.
    private var paysOrCosts: Bool {
        !session.outputs.isEmpty || session.fee != "0" || session.attached != nil
            || !session.reviewWarningMessages.isEmpty || session.deposit != nil
    }

    @ViewBuilder private var actions: some View {
        if let notice = session.notice {
            Section { Label(notice.localizedText, systemImage: "exclamationmark.triangle").font(.callout) }
        }
        if session.change != nil, session.submittedTxid == nil {
            Section {
                Toggle(
                    AppLocalization.string("I checked every signer's address above, and understand that a mistake can lock this account for good."),
                    isOn: $understood)
            }
        }
        Section {
            if let txid = session.submittedTxid {
                LabeledContent(AppLocalization.string("Submitted"), value: txid).font(.footnote.monospaced())
            } else {
                if session.takesSignatures {
                    if signers.count > 1 {
                        Picker(AppLocalization.string("Signer"), selection: Binding(get: { signer?.id }, set: { signerId = $0 })) {
                            ForEach(signers, id: \.id) { Text($0.name).tag(Optional($0.id)) }
                        }
                    }
                    if signer?.signing.requiresPassword == true {
                        SecureField(AppLocalization.string("Wallet Password"), text: $password)
                    }
                    if signer != nil {
                        Button(AppLocalization.string(account.submission == .byApproval ? "Approve" : "Sign")) {
                            Task { await sign() }
                        }
                        .disabled(isWorking || !isConfirmed)
                    }
                }
                if session.complete {
                    switch account.submission {
                    case .asIs:
                        Button(AppLocalization.string("Submit")) { Task { await submit() } }
                            .disabled(isWorking || !isConfirmed)
                    case .byExecutor:
                        if let signer {
                            Button(AppLocalization.format("Execute as %@", signer.name)) { executing = signer }
                                .disabled(isWorking || !isConfirmed)
                        }
                    case .byApproval:
                        EmptyView()
                    }
                }
            }
            ShareLink(item: session.data) {
                Label(AppLocalization.string("Share Transaction"), systemImage: "square.and.arrow.up")
            }
            if let canceller {
                Button(AppLocalization.format("Cancel Transfer as %@", canceller.name), role: .destructive) {
                    cancelling = canceller
                }
                .disabled(isWorking)
            }
            // One whose transaction failed keeps its id beside the notice of it.
            if session.submittedTxid == nil || session.notice != nil {
                Button(AppLocalization.string("Discard"), role: .destructive) { isConfirmingDiscard = true }
                    .disabled(isWorking)
            }
        } footer: {
            Text(footer)
        }
    }

    private var isConfirmed: Bool { session.change == nil || understood }

    private var footer: String {
        if signers.isEmpty && session.submittedTxid == nil {
            return AppLocalization.string("No wallet on this device can sign for this account: hand the transaction to a signer.")
        }
        switch account.submission {
        case .asIs:
            return AppLocalization.string("Hand the transaction to the next signer; once enough have signed, any of them can submit it.")
        case .byExecutor:
            return AppLocalization.string("Hand the transaction to the next owner; once enough have signed, one of them executes it and pays its fee.")
        case .byApproval:
            return AppLocalization.string("Each signer's approval is a transaction of its own; the one that meets the threshold executes the transfer.")
        }
    }

    private func sign() async {
        guard let signer else { return }
        if let failure = await store.authenticate(.send, reason: AppLocalization.format("Authenticate to sign from %@", signer.name)) {
            error = failure
            return
        }
        await work {
            session = try await store.bridge.ready().signMultisig(
                sessionId: session.id, reviewDigest: session.reviewDigest,
                signerWalletId: signer.id, password: password.isEmpty ? nil : password)
            password = ""
        }
    }

    private func submit() async {
        await work { session = try await store.bridge.ready().submitMultisig(sessionId: session.id) }
    }

    private func discard() async {
        await work {
            try await store.bridge.ready().discardMultisig(sessionId: session.id)
            dismiss()
        }
    }

    private func pull() async {
        error = nil
        await refresh()
    }

    /// The session as core reads it now; as it was, where it cannot be read.
    private func refresh() async {
        do {
            if let current = try await reload() { session = current }
        } catch {
            if self.error == nil { self.error = userErrorMessage(error) }
        }
    }

    private func work(_ body: () async throws -> Void) async {
        isWorking = true
        defer { isWorking = false }
        do {
            try await body()
            error = nil
        } catch {
            self.error = userErrorMessage(error)
        }
        // A refused action can have changed the session too: what came of an
        // approval in flight is read first.
        await refresh()
        if error == session.notice?.localizedText { error = nil }
    }
}
