import SpectraCore
import SwiftUI

/// What a dapp asks this wallet to approve, as core reviews it: connecting
/// the site, or signing a transaction, data, a PSBT or a message. A signature
/// first asks the device owner, as a send does, and takes the wallet's
/// password where it signs with one. Declining, or dismissing the sheet,
/// tells the page the user declined; once core refuses an approval,
/// declining is all that is left.
struct DappApprovalView: View {
    let store: AppState
    let wallet: WalletState
    let state: DappBrowserState
    let pending: DappPendingApproval
    @State private var password = ""
    @State private var error: String?
    @State private var isWorking = false
    /// Core refused the approval.
    @State private var isRefused = false

    private var needsPassword: Bool { pending.approval.signs && wallet.signing.requiresPassword }
    private var coin: String { wallet.chainId.coinSymbol }

    var body: some View {
        Form {
            switch pending.approval.request {
            case .connect:
                // The question heads the sheet rather than its bar, which
                // has no room for it beside both buttons on a phone.
                Section {
                    VStack(alignment: .leading, spacing: SpectraLayout.Space.s) {
                        Text(AppLocalization.string("Connect to This Site?")).font(.headline)
                        Text(AppLocalization.format(
                            "%@ wants to read this wallet's addresses and balance, and to ask it to sign.",
                            pending.origin))
                    }
                }
            case .signTransaction(let review):
                transaction(review)
            case .signData(let review):
                data(review)
            case .signPsbt(let review):
                psbt(review)
            case .signMessage(let review):
                message(review)
            }
            if needsPassword && !isRefused {
                Section {
                    SecureField(AppLocalization.string("Wallet Password"), text: $password)
                        .textInputAutocapitalization(.never).autocorrectionDisabled().privacySensitive()
                        .disabled(isWorking)
                }
            }
            if isWorking {
                Section { ProgressView().frame(maxWidth: .infinity) }
            }
            if let error {
                WalletToolErrorSection(message: error)
            }
        }
        .navigationTitle(title).inlineNavigationTitle()
        .toolbar {
            ToolbarItem(placement: .cancellationAction) {
                Button(AppLocalization.string("Decline")) { state.decline(pending) }.disabled(isWorking)
            }
            ToolbarItem(placement: .confirmationAction) {
                Button(AppLocalization.string(pending.approval.signs ? "Sign" : "Connect")) {
                    Task { await approve() }
                }.disabled(isWorking || isRefused || (needsPassword && password.isEmpty))
            }
        }
        .interactiveDismissDisabled(isWorking)
        .onDisappear { password = "" }
    }

    private var title: String {
        switch pending.approval.request {
        case .connect: ""
        case .signTransaction, .signPsbt: AppLocalization.string("Sign Transaction")
        case .signData: AppLocalization.string("Sign Data")
        case .signMessage: AppLocalization.string("Sign Message")
        }
    }

    private var site: some View {
        LabeledContent(AppLocalization.string("Site")) { Text(verbatim: pending.origin) }
    }

    @ViewBuilder
    private func transaction(_ review: DappTransactionReview) -> some View {
        Section {
            site
            LabeledContent(AppLocalization.string("Wallet Change")) {
                VStack(alignment: .trailing, spacing: SpectraLayout.Space.xxs) {
                    Text(amount(review.adaChange, coin))
                    ForEach(Array(review.assetChanges.enumerated()), id: \.offset) { _, asset in
                        Text(amount(asset.amount, asset.label))
                    }
                }
            }
            LabeledContent(AppLocalization.string("Network Fee"), value: amount(review.fee, coin))
        }
        if !review.outputs.isEmpty {
            Section(AppLocalization.string("Sent To")) { outputs(review.outputs) }
        }
        if !review.scriptSpends.isEmpty {
            Section {
                outputs(review.scriptSpends)
            } header: {
                Text(AppLocalization.string("Taken from Scripts"))
            } footer: {
                Text(AppLocalization.string(
                    "Your signature may be what unlocks these funds. Spectra cannot tell whose they are."))
            }
        }
        if let collateral = review.collateral {
            Section {
                LabeledContent(AppLocalization.string("Collateral at Risk"), value: amount(collateral, coin))
            }
        }
        if !review.mint.isEmpty {
            Section(AppLocalization.string("Mints and Burns")) {
                ForEach(Array(review.mint.enumerated()), id: \.offset) { _, asset in
                    Text(amount(asset.amount, asset.label))
                }
            }
        }
        if !review.stakeActions.isEmpty {
            Section(AppLocalization.string("Stake Key")) {
                ForEach(Array(review.stakeActions.enumerated()), id: \.offset) { _, action in
                    Text(action.sentence)
                }
            }
        }
        if let message = review.message {
            Section(AppLocalization.string("Message")) { Text(verbatim: message) }
        }
        if review.runsScripts || review.othersSign {
            Section {
                if review.runsScripts {
                    Label(AppLocalization.string("Runs smart contracts."), systemImage: "exclamationmark.triangle")
                        .foregroundStyle(Color.spectraWarning)
                }
                if review.othersSign {
                    Label(AppLocalization.string("Other keys sign this transaction too."), systemImage: "person.2")
                        .foregroundStyle(Color.spectraWarning)
                }
            }
        }
        if !review.signsWith.isEmpty {
            Section(AppLocalization.string("Signs With")) {
                ForEach(review.signsWith, id: \.self) { address($0) }
            }
        }
        Section(AppLocalization.string("Transaction ID")) {
            CopyButton(value: review.transactionId, padded: false) {
                Text(verbatim: breakableAnywhere(review.transactionId)).font(.footnote.monospaced())
                    .foregroundStyle(Color.primary)
            }
        }
    }

    /// What each address holds or receives, one row each.
    private func outputs(_ outputs: [DappOutputReview]) -> some View {
        ForEach(Array(outputs.enumerated()), id: \.offset) { _, output in
            VStack(alignment: .leading, spacing: SpectraLayout.Space.xs) {
                address(output.address)
                Text(amount(output.ada, coin)).font(.subheadline.weight(.semibold))
                ForEach(Array(output.assets.enumerated()), id: \.offset) { _, asset in
                    Text(amount(asset.amount, asset.label)).font(.subheadline)
                }
                if output.isScript {
                    Label(AppLocalization.string("Smart Contract"), systemImage: "doc.text.magnifyingglass")
                        .font(.caption).foregroundStyle(.secondary)
                }
            }
        }
    }

    @ViewBuilder
    private func data(_ review: DappDataReview) -> some View {
        Section {
            site
            LabeledContent(AppLocalization.string("Address")) { address(review.address) }
        }
        Section(AppLocalization.string("Data")) {
            if let text = review.text {
                Text(verbatim: text)
            } else {
                Text(verbatim: breakableAnywhere(review.hex)).font(.footnote.monospaced())
            }
        }
        if review.stakeKey {
            Section {
                Label(AppLocalization.string("The stake key signs it."), systemImage: "key")
            }
        }
    }

    @ViewBuilder
    private func psbt(_ review: DappPsbtReview) -> some View {
        Section {
            site
            LabeledContent(AppLocalization.string("Wallet Change"), value: amount(review.coinChange, coin))
            LabeledContent(AppLocalization.string("Network Fee"), value: amount(review.fee, coin))
        }
        if !review.outputs.isEmpty {
            Section(AppLocalization.string("Sent To")) {
                ForEach(Array(review.outputs.enumerated()), id: \.offset) { _, output in
                    VStack(alignment: .leading, spacing: SpectraLayout.Space.xs) {
                        if let to = output.address {
                            address(to)
                        } else if output.runestone {
                            Text(AppLocalization.string("Runestone"))
                        } else if let data = output.data {
                            Text(AppLocalization.string("Data"))
                            Text(verbatim: breakableAnywhere(data)).font(.caption.monospaced())
                                .foregroundStyle(.secondary)
                        } else {
                            Text(AppLocalization.string("Script Without an Address"))
                        }
                        Text(amount(output.amount, coin)).font(.subheadline.weight(.semibold))
                    }
                }
            }
        }
        Section {
            let inputs = Int(review.signedInputs) + Int(review.unsignedInputs)
            Text(AppLocalization.format(
                "Signs %1$lld of %2$lld inputs.", count: inputs, Int(review.signedInputs), inputs))
            if review.anyoneCanPay {
                Label(AppLocalization.string("Others may add inputs to this transaction."),
                      systemImage: "exclamationmark.triangle")
                    .foregroundStyle(Color.spectraWarning)
            }
            if review.broadcasts {
                Text(AppLocalization.string("Broadcasts the transaction once signed."))
            } else if review.finalizes {
                Text(AppLocalization.string("Finalizes the inputs it signs."))
            }
        }
        Section(AppLocalization.string("Transaction ID")) {
            CopyButton(value: review.transactionId, padded: false) {
                Text(verbatim: breakableAnywhere(review.transactionId)).font(.footnote.monospaced())
                    .foregroundStyle(Color.primary)
            }
        }
    }

    @ViewBuilder
    private func message(_ review: DappMessageReview) -> some View {
        Section {
            site
            LabeledContent(AppLocalization.string("Address")) { address(review.address) }
        }
        Section(AppLocalization.string("Message")) { Text(verbatim: review.message) }
    }

    private func address(_ address: String) -> some View {
        Text(readableAddress(address, chain: wallet.chainId)).font(.caption.monospaced())
            .fixedSize(horizontal: false, vertical: true)
            .accessibilityLabel(Text(verbatim: address))
    }

    private func amount(_ amount: String, _ unit: String) -> String {
        AppLocalization.format("%@ %@", amount, unit)
    }

    private func approve() async {
        isWorking = true
        defer { isWorking = false }
        error = nil
        if pending.approval.signs, let failure = await store.authenticate(
            .send, reason: AppLocalization.format("Authenticate to sign from %@", wallet.name)) {
            error = failure
            return
        }
        do {
            try await state.approve(pending, password: needsPassword ? password : nil)
        } catch {
            self.error = userErrorMessage(error)
            isRefused = true
        }
        password = ""
    }
}

extension DappAssetAmount {
    /// The asset's name where it reads as text, else its policy and hex
    /// name, wrapping anywhere: for display only.
    var label: String {
        if let name, !name.isEmpty { return name }
        return breakableAnywhere("\(policyId).\(assetName)")
    }
}

extension DappStakeAction {
    var sentence: String {
        switch self {
        case .register(let deposit?):
            AppLocalization.format("Registers the stake key, paying a %@ ADA deposit.", deposit)
        case .register(nil):
            AppLocalization.string("Registers the stake key, paying the protocol's deposit.")
        case .deregister(let refund?):
            AppLocalization.format("Deregisters the stake key, refunding %@ ADA.", refund)
        case .deregister(nil):
            AppLocalization.string("Deregisters the stake key, refunding its deposit.")
        case .delegateStake(let pool):
            AppLocalization.format("Delegates the stake to %@.", pool)
        case .delegateVote(let drep):
            AppLocalization.format("Delegates the vote to %@.", drep)
        case .withdraw(let amount):
            AppLocalization.format("Withdraws %@ ADA of rewards.", amount)
        }
    }
}
