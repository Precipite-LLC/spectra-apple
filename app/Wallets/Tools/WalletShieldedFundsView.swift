import SpectraCore
import SwiftUI

/// A Zcash wallet's shielded funds, as core keeps them: the scan from the
/// wallet's restore height through a lightwalletd server, the unified address
/// it receives at, moving its transparent funds into the shielded pool, and
/// paying from it, which a wallet watched by its viewing key cannot. Core builds each transaction; this page signs and
/// broadcasts it through the same stages as any send.
struct WalletShieldedFundsView: View {
    let store: AppState
    let wallet: WalletState
    @State private var status: ZcashShieldedStatus?
    @State private var error: String?
    @State private var scan = ScanRun()
    @State private var flow: PrivateFundsFlow?

    /// A wallet watched by its viewing key scans and shows its funds and
    /// spends none of them.
    private var canSpend: Bool { !wallet.signing.isWatchOnly }

    var body: some View {
        List {
            if let status {
                scanSection(status)
                if status.ready {
                    balanceSection(status)
                }
                if let address = status.address {
                    addressSection(address)
                }
            } else if let error {
                WalletToolErrorSection(message: error)
            } else {
                WalletToolLoadingSection()
            }
        }
        .navigationTitle(WalletAction.shieldedFunds.title).inlineNavigationTitle()
        .task(id: wallet.id) { await load() }
        .task(id: scan.requestId) {
            guard let request = scan.requestId else { return }
            await run(request)
        }
        .onDisappear { scan.cancel() }
        .pageSheet(item: $flow, onDismiss: { Task { await load() } }) { flow in
            NavigationStack { ShieldedTransactionView(store: store, wallet: wallet, flow: flow) }
        }
    }

    private func scanSection(_ status: ZcashShieldedStatus) -> some View {
        Section {
            LabeledContent(AppLocalization.string("Restore Height")) {
                Text(verbatim: "\(status.restoreHeight)").monospacedDigit()
            }
            if status.ready {
                LabeledContent(AppLocalization.string("Scanned")) {
                    Text(verbatim: "\(status.scannedHeight) / \(status.chainTipHeight)").monospacedDigit()
                }
            }
            if scan.isRunning {
                ProgressView(value: Double(status.progressPermille), total: 1000)
                if status.unreadTransactions > 0 {
                    Text(AppLocalization.format("Reading %@ transactions found by the scan.",
                                                String(status.unreadTransactions)))
                        .font(.caption).foregroundStyle(.secondary)
                }
                Button(AppLocalization.string("Cancel")) { scan.cancel() }
            } else {
                // The first batch makes the shielded account from the seed,
                // or a watched wallet's from its viewing key.
                if !status.ready && wallet.signing.requiresPassword {
                    SecureField(AppLocalization.string("Wallet Password"), text: $scan.password)
                        .textInputAutocapitalization(.never).autocorrectionDisabled().privacySensitive()
                }
                Button(status.complete
                       ? AppLocalization.string("Scan Again")
                       : AppLocalization.string("Scan for Shielded Funds")) { scan.begin() }
                    .disabled(!status.ready && wallet.signing.requiresPassword && scan.password.isEmpty)
            }
            if let failure = scan.error {
                Text(failure).font(.caption).foregroundStyle(.red)
            }
        } footer: {
            Text(AppLocalization.string(
                "This device reads every block from the restore height on and finds what was sent to this wallet; the keys never leave it. The server sees which transactions are fetched in full, and the transparent address."
            ))
        }
    }

    private func balanceSection(_ status: ZcashShieldedStatus) -> some View {
        let symbol = wallet.chainId.coinSymbol
        return Section {
            LabeledContent(AppLocalization.string("Spendable"), balance: AmountPresentation.exactAmount(status.spendable, symbol: symbol), isHidden: store.preferences.hideBalances)
            if status.pending != "0" {
                LabeledContent(AppLocalization.string("Pending"), balance: AmountPresentation.exactAmount(status.pending, symbol: symbol), isHidden: store.preferences.hideBalances)
            }
            if status.shieldable != "0" {
                LabeledContent(AppLocalization.string("Transparent, to Shield"),
                               balance: AmountPresentation.exactAmount(status.shieldable, symbol: symbol), isHidden: store.preferences.hideBalances)
                if canSpend {
                    Button(AppLocalization.string("Shield Transparent Funds")) { flow = .moveIn }
                        .disabled(scan.isRunning)
                }
            }
            if canSpend {
                Button(AppLocalization.string("Send Shielded Funds")) { flow = .send }
                    .disabled(scan.isRunning || status.spendable == "0")
            }
        } footer: {
            if !status.complete {
                Text(AppLocalization.string("The scan is not finished; funds it has not reached are not counted."))
            }
        }
    }

    private func addressSection(_ address: String) -> some View {
        Section {
            QRCodeImage(address: address).frame(maxWidth: 220).frame(maxWidth: .infinity)
            CopyButton(value: address, padded: false) {
                Text(readableAddress(address, chain: wallet.chainId)).font(.caption.monospaced())
            }
        } header: {
            Text(AppLocalization.string("Shielded Address"))
        } footer: {
            Text(AppLocalization.string(
                "A unified address with Orchard and Sapling receivers. Funds sent here are shielded; the wallet's transparent address stays unlinked to it."
            ))
        }
    }

    private func load() async {
        do {
            status = try await store.bridge.ready().zcashShieldedStatus(walletId: wallet.id)
            error = nil
        } catch {
            self.error = userErrorMessage(error)
        }
    }

    /// Scan one core batch at a time until the scan is complete. Core keeps
    /// every batch, so a cancelled scan resumes where it stopped; the first
    /// batch makes the shielded account from the seed, and only it asks for
    /// the password.
    private func run(_ request: UUID) async {
        defer { scan.finish(request) }
        scan.error = nil
        let makesAccount = !(status?.ready ?? false)
        if makesAccount, let failure = await store.authenticate(
            .send, reason: AppLocalization.string("Authorize the shielded scan")) {
            scan.error = failure
            return
        }
        let password = makesAccount && !scan.password.isEmpty ? scan.password : nil
        do {
            while scan.isCurrent(request) {
                let next = try await store.bridge.ready().syncZcashShielded(walletId: wallet.id, password: password)
                guard scan.isCurrent(request) else { return }
                status = next
                if next.complete { break }
            }
        } catch is CancellationError {
            return
        } catch {
            if scan.isCurrent(request) { scan.error = userErrorMessage(error) }
            return
        }
        await store.refreshBalances()
    }
}


/// One recipient of a shielded payment, as typed or scanned.
private struct ShieldedPaymentDraft: Identifiable {
    let id = UUID()
    var address = ""
    var amount = ""
    var memo = ""

    var isBlank: Bool {
        [address, amount, memo].allSatisfy { $0.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty }
    }
}

/// Shielding, or a payment's recipients, each with its amount and memo;
/// then the transaction core builds, signed and broadcast through the
/// stages to the network's lightwalletd servers.
private struct ShieldedTransactionView: View {
    let store: AppState
    let wallet: WalletState
    let flow: PrivateFundsFlow
    @State private var payments = [ShieldedPaymentDraft()]

    /// Shielding asks for nothing and is built as the sheet opens. A
    /// recipient row left blank is dropped; the first is required.
    private var formIsComplete: Bool? {
        guard flow == .send else { return nil }
        let first = payments[0]
        return !first.address.trimmingCharacters(in: .whitespaces).isEmpty
            && !first.amount.trimmingCharacters(in: .whitespaces).isEmpty
    }

    /// A scanned ZIP-321 code fills its row's amount and memo, and the
    /// payments it asks for after the first replace the rows after it.
    private func readScan(into id: UUID, _ payload: String) throws -> String {
        let scanned = try readScannedPayment(chain: wallet.chainId, tokenContract: nil, payload: payload)
        guard let index = payments.firstIndex(where: { $0.id == id }) else { return scanned.address }
        if let amount = scanned.amount { payments[index].amount = AmountPresentation.decimalFieldText(amount) }
        if let memo = scanned.memo { payments[index].memo = memo.value }
        if !scanned.furtherPayments.isEmpty {
            payments = Array(payments[...index]) + scanned.furtherPayments.map {
                ShieldedPaymentDraft(
                    address: $0.address, amount: AmountPresentation.decimalFieldText($0.amount), memo: $0.memo ?? "")
            }
        }
        return scanned.address
    }

    var body: some View {
        WalletOperationSheet(
            store: store, wallet: wallet,
            title: flow == .moveIn
                ? AppLocalization.string("Shield Transparent Funds") : AppLocalization.string("Send Shielded Funds"),
            authenticationReason: AppLocalization.format("Authenticate to send shielded funds from %@", wallet.name),
            submittedText: AppLocalization.string("Submitted. The funds move once it confirms; scan again to see them."),
            formIsComplete: formIsComplete,
            endpoints: { try await store.bridge.ready().zcashShieldedBroadcastEndpoints(chain: $0) },
            build: build
        ) {
            ForEach($payments) { $payment in
                let isFirst = payment.id == payments.first?.id
                Section {
                    AddressEntryRow(
                        title: AppLocalization.string("Destination Address"), text: $payment.address, chain: wallet.chainId,
                        contacts: store.addressBook.entries.filter { $0.chainId == wallet.chainId },
                        readScan: { [id = payment.id] in try readScan(into: id, $0) })
                    TextField(AppLocalization.string("Amount"), text: $payment.amount)
                        .keyboardType(.decimalPad).monospacedDigit()
                    TextField(AppLocalization.string("Memo (Optional)"), text: $payment.memo, axis: .vertical)
                        .lineLimit(1...4)
                    if !isFirst {
                        Button(AppLocalization.string("Remove Recipient"), role: .destructive) {
                            payments.removeAll { $0.id == payment.id }
                        }
                    }
                } header: {
                    if !isFirst { Text(AppLocalization.string("Further Recipients")) }
                } footer: {
                    if payment.id == payments.last?.id {
                        Text(AppLocalization.string(
                            "A unified or Sapling address receives privately; a transparent one is public. A memo reaches only a shielded recipient, and only the recipient reads it. A TEX address is paid through a one-time transparent address of this wallet."
                        ))
                    }
                }
            }
            Section {
                Button {
                    payments.append(ShieldedPaymentDraft())
                } label: {
                    Label(AppLocalization.string("Add Recipient"), systemImage: "plus.circle")
                }
            }
        } summary: { artifact in
            switch artifact?.operation {
            case let .shieldTransparent(amount):
                Section {
                    LabeledContent(
                        AppLocalization.string("Shielded"),
                        value: store.amounts.formattedNativeAmount(amount, chain: wallet.chainId))
                } footer: {
                    Text(AppLocalization.string(
                        "Every transparent output of this wallet moves into its own shielded pool. The transaction shows the transparent address it came from."
                    ))
                }
            case let .shieldedPayment(memo):
                if let artifact {
                    PrivatePaymentSummary(store: store, wallet: wallet, artifact: artifact, memo: memo)
                }
            default:
                EmptyView()
            }
        }
    }

    private func build() async throws -> SendArtifact {
        switch flow {
        case .moveIn:
            return try await store.bridge.ready().buildZcashShielding(walletId: wallet.id)
        case .send:
            let sent = payments.enumerated().filter { $0.offset == 0 || !$0.element.isBlank }.map { _, payment in
                let memo = payment.memo.trimmingCharacters(in: .whitespacesAndNewlines)
                return SendPayment(
                    address: payment.address.trimmingCharacters(in: .whitespacesAndNewlines),
                    amount: AmountPresentation.canonicalDecimalInput(payment.amount),
                    memo: memo.isEmpty ? nil : memo)
            }
            return try await store.bridge.ready().buildZcashShieldedSend(walletId: wallet.id, payments: sent)
        }
    }
}

/// A payment out of a wallet's private funds, as both private-funds sheets
/// review it: the recipient, the amount, and the memo it carries.
struct PrivatePaymentSummary: View {
    let store: AppState
    let wallet: WalletState
    let artifact: SendArtifact
    let memo: String?

    var body: some View {
        Section {
            LabeledContent(AppLocalization.string("To")) {
                Text(readableAddress(artifact.recipient, chain: artifact.chainId)).font(.caption.monospaced())
                    .lineLimit(2).truncationMode(.middle)
            }
            LabeledContent(
                AppLocalization.string("Amount"),
                value: store.amounts.formattedNativeAmount(artifact.amount, chain: wallet.chainId))
            if let memo {
                LabeledContent(AppLocalization.string("Memo")) { Text(verbatim: memo).lineLimit(4) }
            }
        }
        if !artifact.additionalPayments.isEmpty {
            Section(AppLocalization.string("Further Recipients")) {
                FurtherRecipientRows(payments: artifact.additionalPayments, chain: artifact.chainId, symbol: artifact.symbol)
            }
        }
    }
}
