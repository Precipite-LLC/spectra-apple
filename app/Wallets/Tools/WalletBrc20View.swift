import SpectraCore
import SwiftUI

/// Sending BRC-20 tokens, which takes two transactions of the user's: one
/// inscribes the amount to the wallet's own address, and once that confirms
/// the inscription is sent to whom it pays. The page lists what is
/// inscribed and where each stands, as core reads it from the Ordinals
/// indexer and from what this device signed.
struct WalletBrc20View: View {
    let store: AppState
    let wallet: WalletState
    @State private var transfers: Brc20Transfers?
    @State private var error: String?
    @State private var isLoading = false
    @State private var isInscribing = false
    @State private var isTakingBack = false
    @State private var moving: Brc20Move?
    /// What submitting a missing transaction again came to.
    @State private var notice: String?

    var body: some View {
        SpectraList {
            if !wallet.signing.isWatchOnly {
                Section {
                    Button(AppLocalization.string("Inscribe a Transfer")) { isInscribing = true }
                } footer: {
                    Text(AppLocalization.string("First inscribe the amount to this wallet; once that confirms, send the inscription to whom it pays."))
                }
            }
            if let notice { Section { Text(verbatim: notice).font(.callout) } }
            if let transfers {
                if transfers.transfers.isEmpty {
                    WalletToolEmptySection(message: AppLocalization.string("No transfer is inscribed."))
                } else {
                    Brc20TransferSection(
                        wallet: wallet, transfers: transfers, move: { moving = $0 },
                        submitAgain: { id in
                            Task {
                                notice = await store.rebroadcastSignedTransaction(for: id)
                                await load()
                            }
                        })
                }
            } else if let error {
                WalletToolErrorSection(message: error)
            } else {
                WalletToolLoadingSection()
            }
            if !wallet.signing.isWatchOnly {
                Section {
                    Button(AppLocalization.string("Take Back a First Payment")) { isTakingBack = true }
                } footer: {
                    Text(AppLocalization.string(
                        "For an inscription whose first transaction was paid and whose second is lost, as when this wallet was restored on another device in between."))
                }
            }
        }
        .navigationTitle(WalletAction.brc20Transfers.title).inlineNavigationTitle()
        .pageRefreshable { await load() }
        .task { await load() }
        .pageSheet(isPresented: $isInscribing, onDismiss: { Task { await load() } }) {
            NavigationStack { InscribeBrc20View(store: store, wallet: wallet) }
        }
        .pageSheet(isPresented: $isTakingBack, onDismiss: { Task { await load() } }) {
            NavigationStack { TakeBackBrc20View(store: store, wallet: wallet) }
        }
        .pageSheet(item: $moving, onDismiss: { Task { await load() } }) { move in
            NavigationStack { MoveBrc20View(store: store, wallet: wallet, move: move) }
        }
    }

    private func load() async {
        guard !isLoading else { return }
        isLoading = true
        defer { isLoading = false }
        do {
            transfers = try await store.bridge.ready().brc20Transfers(walletId: wallet.id)
            error = nil
        } catch {
            self.error = userErrorMessage(error)
        }
    }
}

/// The transfers a wallet has inscribed, each with where it stands and what
/// can be done with it.
struct Brc20TransferSection: View {
    let wallet: WalletState
    let transfers: Brc20Transfers
    let move: (Brc20Move) -> Void
    /// Submits the stored transaction with this id again.
    let submitAgain: (String) -> Void

    var body: some View {
        Section {
            SpectraListRows(transfers.transfers, id: \.inscription) { row($0) }
        } header: {
            Text(AppLocalization.string("Inscribed Transfers"))
        } footer: {
            if !transfers.complete {
                Text(AppLocalization.string("The indexer's list stopped short; the wallet may hold more transfers."))
            }
        }
    }

    private func row(_ transfer: Brc20TransferInscription) -> some View {
        VStack(alignment: .leading, spacing: SpectraLayout.Space.xs) {
            Text(verbatim: "\(AmountPresentation.localizedDecimal(transfer.amount)) \(transfer.ticker)")
                .font(.subheadline.weight(.semibold)).monospacedDigit()
            Text(readableAddress(transfer.address, chain: wallet.chainId)).font(.caption.monospaced())
                .foregroundStyle(.secondary).lineLimit(1).truncationMode(.middle)
            switch transfer.state {
            case .waitingForConfirmation:
                Label(AppLocalization.string("Waiting for it to confirm and be indexed."), systemImage: "clock")
                    .font(.footnote).foregroundStyle(.secondary)
            case .ready:
                if !wallet.signing.isWatchOnly {
                    HStack(spacing: SpectraLayout.Space.l) {
                        Button(AppLocalization.string("Send")) { move(Brc20Move(transfer: transfer, cancels: false)) }
                        Button(AppLocalization.string("Cancel Transfer"), role: .destructive) {
                            move(Brc20Move(transfer: transfer, cancels: true))
                        }
                    }.font(.footnote.weight(.semibold)).buttonStyle(.borderless)
                }
            case .revealMissing:
                Label(
                    AppLocalization.string("Its second transaction is not on the network. Until it is, nothing is inscribed."),
                    systemImage: "exclamationmark.triangle")
                    .font(.footnote).foregroundStyle(Color.spectraWarning)
                if let id = transfer.transactionId {
                    Button(AppLocalization.string("Submit It Again")) { submitAgain(id) }.font(.footnote.weight(.semibold)).buttonStyle(.borderless)
                }
            case .notCounted:
                Label(
                    AppLocalization.string("The indexer does not count it as a transfer, so it moves no tokens."),
                    systemImage: "xmark.circle")
                    .font(.footnote).foregroundStyle(Color.spectraWarning)
            }
        }
        .labelStyle(RowLineLabelStyle())
        .padding(.vertical, SpectraLayout.Space.xxs)
    }
}

/// An inscription to send, or to use up without sending.
struct Brc20Move: Identifiable {
    let transfer: Brc20TransferInscription
    let cancels: Bool
    var id: String { "\(cancels)-\(transfer.inscription)" }
}

/// The first step: which token and how much, then the two transactions that
/// inscribe it.
struct InscribeBrc20View: View {
    let store: AppState
    let wallet: WalletState
    @State private var ticker = ""
    @State private var amount = ""

    /// The BRC-20 tokens the wallet's list holds.
    private var held: [AssetHolding] {
        wallet.holdings.filter { $0.tokenStandard == .brc20 }
    }

    var body: some View {
        WalletOperationSheet(
            store: store, wallet: wallet, title: AppLocalization.string("Inscribe a Transfer"),
            authenticationReason: AppLocalization.format("Authenticate to sign from %@", wallet.name),
            submittedText: AppLocalization.string("Submitted. Once the inscription confirms, send it from this page."),
            formIsComplete: ![ticker, amount].contains { $0.trimmingCharacters(in: .whitespaces).isEmpty },
            build: {
                try await store.bridge.ready().buildBrc20Inscription(
                    walletId: wallet.id, ticker: ticker.trimmingCharacters(in: .whitespaces),
                    amount: AmountPresentation.canonicalDecimalInput(amount), feeRate: nil)
            }
        ) {
            Section {
                if held.isEmpty {
                    TextField(AppLocalization.string("Ticker"), text: $ticker)
                        .textInputAutocapitalization(.never).autocorrectionDisabled()
                } else {
                    Picker(AppLocalization.string("Token"), selection: $ticker) {
                        ForEach(held) { Text(verbatim: $0.symbol).tag($0.contractAddress ?? $0.symbol) }
                    }
                }
                TextField(AppLocalization.string("Amount"), text: $amount).keyboardType(.decimalPad)
            }
            .onAppear { if ticker.isEmpty, let first = held.first { ticker = first.contractAddress ?? first.symbol } }
        } summary: { artifact in
            Brc20InscriptionSummary(chain: wallet.chainId, operation: artifact?.operation)
        }
    }
}

/// What inscribing does: the text, where it stays and what each of the two
/// transactions costs.
struct Brc20InscriptionSummary: View {
    let chain: Chain
    let operation: WalletOperation?

    var body: some View {
        if case let .inscribeBrc20Transfer(ticker, amount, content, _, _, postage, commitFee, revealFee)? = operation {
            Section {
                LabeledContent(
                    AppLocalization.string("Inscribes"), value: AmountPresentation.exactAmount(amount, symbol: ticker))
                LabeledContent(AppLocalization.string("Stays With It"), value: coins(postage))
                LabeledContent(AppLocalization.string("Commit Fee"), value: coins(commitFee))
                LabeledContent(AppLocalization.string("Reveal Fee"), value: coins(revealFee))
            } footer: {
                Text(AppLocalization.string("This pays nobody yet: the inscription stays in this wallet, and the tokens move only when you send it."))
            }
            Section(AppLocalization.string("Inscribed Text")) {
                Text(verbatim: content).font(.footnote.monospaced())
            }
        }
    }

    private func coins(_ amount: String) -> String {
        AmountPresentation.exactAmount(amount, symbol: chain.coinSymbol)
    }
}

/// Taking back what an inscription's first transaction paid, where the second
/// was lost with the data that held it: core finds the payment from the
/// ticker and the amount.
struct TakeBackBrc20View: View {
    let store: AppState
    let wallet: WalletState
    @State private var ticker = ""
    @State private var amount = ""

    var body: some View {
        WalletOperationSheet(
            store: store, wallet: wallet, title: AppLocalization.string("Take Back a First Payment"),
            authenticationReason: AppLocalization.format("Authenticate to sign from %@", wallet.name),
            submittedText: AppLocalization.string("Submitted. The payment is back in this wallet once it confirms."),
            formIsComplete: ![ticker, amount].contains { $0.trimmingCharacters(in: .whitespaces).isEmpty },
            build: {
                try await store.bridge.ready().buildBrc20CommitReturn(
                    walletId: wallet.id, ticker: ticker.trimmingCharacters(in: .whitespaces),
                    amount: AmountPresentation.canonicalDecimalInput(amount), feeRate: nil)
            }
        ) {
            Section {
                TextField(AppLocalization.string("Ticker"), text: $ticker)
                    .textInputAutocapitalization(.never).autocorrectionDisabled()
                TextField(AppLocalization.string("Amount"), text: $amount).keyboardType(.decimalPad)
            } footer: {
                Text(AppLocalization.string("Enter the ticker and amount you inscribed."))
            }
        } summary: { artifact in
            Brc20CommitReturnSummary(chain: wallet.chainId, operation: artifact?.operation, returned: artifact?.amount)
        }
    }
}

/// What taking a first payment back returns, and which inscription it was
/// paid for.
struct Brc20CommitReturnSummary: View {
    let chain: Chain
    let operation: WalletOperation?
    /// What arrives at the wallet, in the network's coin.
    let returned: String?

    var body: some View {
        if let returned, case let .returnBrc20Commit(ticker, amount, address)? = operation {
            Section {
                LabeledContent(
                    AppLocalization.string("Returns"),
                    value: AmountPresentation.exactAmount(returned, symbol: chain.coinSymbol))
                LabeledContent(
                    AppLocalization.string("Was to Inscribe"),
                    value: AmountPresentation.exactAmount(amount, symbol: ticker))
                LabeledContent(AppLocalization.string("From")) {
                    Text(readableAddress(address, chain: chain)).font(.footnote.monospaced())
                        .fixedSize(horizontal: false, vertical: true)
                }
            } footer: {
                Text(AppLocalization.string("Nothing is inscribed and no tokens move."))
            }
        }
    }
}

/// The second step: sending the inscription to whom it pays, or using it up
/// by paying it back to the wallet.
struct MoveBrc20View: View {
    let store: AppState
    let wallet: WalletState
    let move: Brc20Move
    @State private var recipient = ""

    var body: some View {
        WalletOperationSheet(
            store: store, wallet: wallet,
            title: AppLocalization.string(move.cancels ? "Cancel Transfer" : "Send BRC-20 Tokens"),
            authenticationReason: AppLocalization.format("Authenticate to sign from %@", wallet.name),
            submittedText: AppLocalization.string(
                move.cancels
                    ? "Submitted. The tokens can be inscribed again once it confirms."
                    : "Submitted. The tokens move once it confirms."),
            formIsComplete: move.cancels ? nil : !recipient.trimmingCharacters(in: .whitespaces).isEmpty,
            build: {
                let bridge = try await store.bridge.ready()
                return move.cancels
                    ? try await bridge.buildBrc20TransferCancel(
                        walletId: wallet.id, inscription: move.transfer.inscription)
                    : try await bridge.buildBrc20Transfer(
                        walletId: wallet.id, inscription: move.transfer.inscription,
                        recipient: recipient.trimmingCharacters(in: .whitespacesAndNewlines))
            }
        ) {
            token(number: nil)
            Section {
                AddressEntryRow(
                    title: AppLocalization.string("Destination Address"), text: $recipient, chain: wallet.chainId,
                    contacts: store.addressBook.entries.filter { $0.chainId == wallet.chainId })
            }
        } summary: { artifact in
            if case let .transferBrc20(_, _, _, number, _)? = artifact?.operation {
                token(number: number)
            } else {
                token(number: nil)
            }
            if let artifact {
                Section {
                    LabeledContent(AppLocalization.string("To")) {
                        Text(readableAddress(artifact.recipient, chain: artifact.chainId)).font(.footnote.monospaced())
                            .fixedSize(horizontal: false, vertical: true)
                    }
                    if let carried = artifact.review.transferTerms?.carriedNative {
                        LabeledContent(
                            AppLocalization.string("Sent With It"),
                            value: AmountPresentation.exactAmount(carried, symbol: artifact.chainId.coinSymbol))
                    }
                } footer: {
                    if move.cancels {
                        Text(AppLocalization.string("The inscription goes back to this wallet's own address, which uses it up without sending the tokens."))
                    }
                }
            }
        }
    }

    private func token(number: String?) -> some View {
        Section {
            LabeledContent(
                AppLocalization.string("Amount"),
                value: AmountPresentation.exactAmount(move.transfer.amount, symbol: move.transfer.ticker))
            LabeledContent(AppLocalization.string("Inscription")) {
                Text(verbatim: number.map { "#\($0)" } ?? move.transfer.inscription).font(.footnote.monospaced())
                    .lineLimit(1).truncationMode(.middle)
            }
        }
    }
}
