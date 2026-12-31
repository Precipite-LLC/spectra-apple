import SpectraCore
import SwiftUI

/// Monero's proofs, as monero-wallet-cli makes and checks them: that a
/// transaction paid an address, that this wallet sent a transaction, and
/// what the wallet holds. Core makes each with the wallet's keys and checks
/// each against the network's daemon; this page forwards what is typed and
/// shows what core answers.
struct MoneroProofsView: View {
    private enum Kind: Hashable, CaseIterable { case payment, spend, reserve }
    private enum Mode: Hashable { case make, check }
    private enum Outcome {
        case payment(MoneroPaymentCheck)
        case spend(Bool)
        case reserve(MoneroReserveCheck)

        var holds: Bool {
            switch self {
            case .payment(let check): check.good
            case .spend(let good): good
            case .reserve(let check): check.good
            }
        }
    }
    private enum Answer {
        case made(String)
        case checked(Outcome)
    }

    let store: AppState
    let wallet: WalletState
    @State private var kind: Kind = .payment
    @State private var mode: Mode = .make
    @State private var txid = ""
    @State private var address = ""
    @State private var message = ""
    @State private var proofInput = ""
    @State private var wholeWallet = true
    @State private var accountInput = "0"
    @State private var amount = ""
    @State private var password = ""
    @State private var made: String?
    @State private var outcome: Outcome?
    @State private var error: String?
    @State private var isWorking = false
    /// Counts the edits to what is asked, so an answer to an earlier
    /// question is never shown beside a later one.
    @State private var question = 0

    private var chain: Chain { wallet.chainId }
    private var needsPassword: Bool { wallet.signing.requiresPassword }
    /// A spend or reserve proof is signed with the spend key, which a
    /// view-only wallet lacks: it makes payment proofs and checks the rest.
    private var makes: Bool { kind == .payment || !wallet.signing.isWatchOnly }
    private var shownMode: Mode { makes ? mode : .check }
    private var account: UInt32? { UInt32(accountInput.trimmingCharacters(in: .whitespaces)) }
    private var signsWithSpendKey: Bool { shownMode == .make && kind != .payment }

    var body: some View {
        SpectraForm {
            Picker(AppLocalization.string("Proof"), selection: $kind) {
                Text(AppLocalization.string("Payment Proof")).tag(Kind.payment)
                Text(AppLocalization.string("Spend Proof")).tag(Kind.spend)
                Text(AppLocalization.string("Reserve Proof")).tag(Kind.reserve)
            }.pickerStyle(.segmented).listRowBackground(Color.clear)
            if makes {
                Picker(AppLocalization.string("Mode"), selection: $mode) {
                    Text(AppLocalization.string("Make")).tag(Mode.make)
                    Text(AppLocalization.string("Check")).tag(Mode.check)
                }.pickerStyle(.segmented).listRowBackground(Color.clear)
            }
            inputSection
            Section {
                TextField(AppLocalization.string("Message (Optional)"), text: $message, axis: .vertical)
                    .textInputAutocapitalization(.never).autocorrectionDisabled()
            } footer: {
                Text(AppLocalization.string("A proof holds only for the message it was made with."))
            }
            if shownMode == .check {
                Section(AppLocalization.string("Proof")) {
                    TextField(AppLocalization.string("Proof"), text: $proofInput, axis: .vertical).labelsHidden()
                        .font(.footnote.monospaced()).textInputAutocapitalization(.never).autocorrectionDisabled()
                }
            } else if signsWithSpendKey, needsPassword {
                Section {
                    SecureField(AppLocalization.string("Wallet Password"), text: $password)
                        .textInputAutocapitalization(.never).autocorrectionDisabled().privacySensitive()
                }
            }
            actionSection
            if let made { madeSection(made) }
            if let outcome { outcomeSection(outcome) }
            if let error { WalletToolErrorSection(message: error) }
        }
        .navigationTitle(WalletAction.proofs.title).inlineNavigationTitle()
        .onChange(of: kind) { _, _ in clearAnswer() }
        .onChange(of: mode) { _, _ in clearAnswer() }
        .onChange(of: txid) { _, _ in clearAnswer() }
        .onChange(of: address) { _, _ in clearAnswer() }
        .onChange(of: message) { _, _ in clearAnswer() }
        .onChange(of: proofInput) { _, _ in clearAnswer() }
        .onChange(of: wholeWallet) { _, _ in clearAnswer() }
        .onChange(of: accountInput) { _, _ in clearAnswer() }
        .onChange(of: amount) { _, _ in clearAnswer() }
        .onDisappear { password = "" }
    }

    @ViewBuilder
    private var inputSection: some View {
        switch kind {
        case .payment:
            Section {
                transactionField
                TextField(AppLocalization.string("Address"), text: $address, axis: .vertical)
                    .font(.footnote.monospaced()).textInputAutocapitalization(.never).autocorrectionDisabled()
            } footer: {
                if shownMode == .make {
                    Text(AppLocalization.string("To this wallet's own address the view key signs the proof; to another address only a transaction this device sent can be proved."))
                }
            }
        case .spend:
            Section {
                transactionField
            } footer: {
                if shownMode == .make {
                    Text(AppLocalization.string("Proves that this wallet sent the transaction: each input's ring is signed with the spend key."))
                }
            }
        case .reserve:
            if shownMode == .make {
                Section {
                    Picker(AppLocalization.string("Proof"), selection: $wholeWallet) {
                        Text(AppLocalization.string("All Funds")).tag(true)
                        Text(AppLocalization.string("One Account")).tag(false)
                    }.labelsHidden().pickerStyle(.segmented)
                    if !wholeWallet {
                        TextField(AppLocalization.string("Account"), text: $accountInput)
                            .keyboardType(.numberPad).font(.body.monospacedDigit())
                        TextField(AppLocalization.string("Amount"), text: $amount)
                            .keyboardType(.decimalPad).font(.body.monospacedDigit())
                    }
                } footer: {
                    Text(AppLocalization.string("Proves what this wallet's unspent outputs hold, signed with the spend key. The proof lists their key images, so whoever checks it can see when they are spent."))
                }
            } else {
                Section {
                    TextField(AppLocalization.string("Address"), text: $address, axis: .vertical)
                        .font(.footnote.monospaced()).textInputAutocapitalization(.never).autocorrectionDisabled()
                }
            }
        }
    }

    private var transactionField: some View {
        TextField(AppLocalization.string("Transaction ID"), text: $txid, axis: .vertical)
            .font(.footnote.monospaced()).textInputAutocapitalization(.never).autocorrectionDisabled()
    }

    private var canRun: Bool {
        guard !isWorking else { return false }
        let hasTransaction = !txid.trimmingCharacters(in: .whitespaces).isEmpty
        let hasAddress = !address.trimmingCharacters(in: .whitespaces).isEmpty
        if shownMode == .check, proofInput.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty { return false }
        if signsWithSpendKey, needsPassword, password.isEmpty { return false }
        switch kind {
        case .payment: return hasTransaction && hasAddress
        case .spend: return hasTransaction
        case .reserve:
            if shownMode == .check { return hasAddress }
            return wholeWallet || (account != nil && !amount.trimmingCharacters(in: .whitespaces).isEmpty)
        }
    }

    private var actionSection: some View {
        Section {
            Button {
                Task { await run() }
            } label: {
                HStack {
                    Text(AppLocalization.string(shownMode == .make ? "Make Proof" : "Check Proof"))
                    if isWorking { Spacer(); ProgressView() }
                }
            }.disabled(!canRun)
        } footer: {
            if shownMode == .check {
                Text(AppLocalization.string("Checked against this network's daemon, as monero-wallet-cli checks proofs."))
            }
        }
    }

    private func madeSection(_ proof: String) -> some View {
        Section(AppLocalization.string("Proof")) {
            CopyButton(value: proof, padded: false) {
                Text(verbatim: breakableAnywhere(proof)).font(.footnote.monospaced())
                    .foregroundStyle(Color.primary)
            }
        }
    }

    private func outcomeSection(_ outcome: Outcome) -> some View {
        Section {
            Label(
                AppLocalization.string(outcome.holds ? "This proof holds." : "This proof does not hold."),
                systemImage: outcome.holds ? "checkmark.seal.fill" : "xmark.seal.fill"
            ).foregroundStyle(outcome.holds ? Color.green : Color.red)
            switch outcome {
            case .payment(let check) where check.good:
                LabeledContent(
                    AppLocalization.string("Received"),
                    value: AmountPresentation.exactAmount(check.received, symbol: chain.coinSymbol))
                if check.inPool {
                    Text(AppLocalization.string("Pending Confirmation")).foregroundStyle(.secondary)
                } else {
                    LabeledContent(
                        AppLocalization.string("Confirmations"), value: "\(check.confirmations)")
                }
            case .reserve(let check) where check.good:
                LabeledContent(
                    AppLocalization.string("Holds"),
                    value: AmountPresentation.exactAmount(check.total, symbol: chain.coinSymbol))
                LabeledContent(
                    AppLocalization.string("Spent Since"),
                    value: AmountPresentation.exactAmount(check.spent, symbol: chain.coinSymbol))
            default:
                EmptyView()
            }
        }
    }

    private func clearAnswer() {
        question += 1
        made = nil
        outcome = nil
        error = nil
    }

    private func run() async {
        isWorking = true
        defer { isWorking = false }
        clearAnswer()
        let asked = question
        let message = self.message
        let txid = self.txid.trimmingCharacters(in: .whitespacesAndNewlines)
        let address = self.address.trimmingCharacters(in: .whitespacesAndNewlines)
        let proof = proofInput.trimmingCharacters(in: .whitespacesAndNewlines)
        let password = signsWithSpendKey && needsPassword ? self.password : nil
        if signsWithSpendKey, let failure = await store.authenticate(
            .send, reason: AppLocalization.format("Authenticate to make a proof with %@", wallet.name)) {
            if question == asked { error = failure }
            return
        }
        do {
            let answer = try await answer(txid: txid, address: address, message: message, proof: proof, password: password)
            self.password = ""
            guard question == asked else { return }
            switch answer {
            case .made(let proof): made = proof
            case .checked(let outcome):
                self.outcome = outcome
                spectraNotificationHaptic(outcome.holds ? .success : .error)
            }
        } catch {
            guard question == asked else { return }
            self.error = userErrorMessage(error)
        }
    }

    private func answer(
        txid: String, address: String, message: String, proof: String, password: String?
    ) async throws -> Answer {
        let service = try await store.bridge.ready()
        switch (kind, shownMode) {
        case (.payment, .make):
            return .made(try await service.moneroTransactionProof(
                walletId: wallet.id, txid: txid, address: address, message: message))
        case (.payment, .check):
            return .checked(.payment(try await service.checkMoneroTransactionProof(
                chain: chain, txid: txid, address: address, message: message, signature: proof)))
        case (.spend, .make):
            return .made(try await service.moneroSpendProof(
                walletId: wallet.id, txid: txid, message: message, password: password))
        case (.spend, .check):
            return .checked(.spend(try await service.checkMoneroSpendProof(
                chain: chain, txid: txid, message: message, signature: proof)))
        case (.reserve, .make):
            let reserve = wholeWallet ? nil : account.map {
                MoneroReserve(account: $0, amount: amount.trimmingCharacters(in: .whitespaces))
            }
            return .made(try await service.moneroReserveProof(
                walletId: wallet.id, reserve: reserve, message: message, password: password))
        case (.reserve, .check):
            return .checked(.reserve(try await service.checkMoneroReserveProof(
                chain: chain, address: address, message: message, signature: proof)))
        }
    }
}
