import SpectraCore
import SwiftUI

/// What a dapp asks this wallet to approve, as core reviews it: connecting
/// the site, or signing a transaction, data, a PSBT, a listing, a Babylon
/// stake or a message. A signature first asks the device owner, as a send
/// does, and takes the password of the wallet that signs where it has one. Declining, or dismissing the sheet,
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
    /// The Babylon Genesis wallet picked to connect; the first until one is.
    @State private var genesisWalletId: String?

    /// The wallet that signs: this one, but for the requests a Babylon
    /// Genesis wallet answers.
    private var signer: WalletState {
        let id: String? = switch pending.approval.request {
        case .connectGenesis: genesisWallet?.walletId
        case .signGenesis(let review): review.walletId
        default: nil
        }
        return id.flatMap { id in store.wallets.first { $0.id == id } } ?? wallet
    }
    private var genesisWallet: DappGenesisWallet? {
        guard case .connectGenesis(let wallets) = pending.approval.request else { return nil }
        return wallets.first { $0.walletId == genesisWalletId } ?? wallets.first
    }
    private var needsPassword: Bool { pending.approval.signs && signer.signing.requiresPassword }
    private var coin: String { wallet.chainId.coinSymbol }

    var body: some View {
        SpectraForm {
            switch pending.approval.request {
            case .connect:
                // The question heads the sheet rather than its bar, which
                // has no room for it beside both buttons on a phone.
                Section {
                    VStack(alignment: .leading, spacing: SpectraLayout.Space.s) {
                        Text(AppLocalization.string("Connect to This Site?")).font(.headline)
                        Text(connectSentence)
                    }
                }
            case .connectGovernance:
                Section {
                    VStack(alignment: .leading, spacing: SpectraLayout.Space.s) {
                        Text(AppLocalization.string("Connect to This Site?")).font(.headline)
                        Text(connectSentence)
                        Text(AppLocalization.string(
                            "It also wants to read your DRep key and stake key, and to ask you to sign votes, proposals and DRep certificates."))
                    }
                }
            case .connectGenesis(let wallets):
                genesisWallets(wallets)
            case .signTransaction(let review):
                transaction(review)
            case .signData(let review):
                data(review)
            case .signPsbt(let review):
                psbt(review)
            case .signListing(let review):
                Section { site }
                DappListingSections(review: review, chain: wallet.chainId)
            case .signBabylon(let review):
                Section { site }
                DappBabylonSections(review: review, chain: wallet.chainId)
            case .signGenesis(let review):
                Section { site }
                DappGenesisSections(review: review, bitcoin: wallet.chainId, genesis: signer.chainId)
            case .signMessage(let review):
                message(review)
            }
            if needsPassword && !isRefused {
                Section {
                    SecureField(AppLocalization.string("Wallet Password"), text: $password)
                        .textInputAutocapitalization(.never).autocorrectionDisabled().privacySensitive()
                        .disabled(isWorking)
                } footer: {
                    if signer.id != wallet.id {
                        Text(AppLocalization.format("The password of %@.", signer.name))
                    }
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
                Button(AppLocalization.string(connects ? "Connect" : "Sign")) {
                    Task { await approve() }
                }.disabled(isWorking || isRefused || (needsPassword && password.isEmpty))
            }
        }
        .interactiveDismissDisabled(isWorking)
        .onDisappear { password = "" }
    }

    /// Whether approving connects the site rather than signing for it.
    private var connects: Bool {
        switch pending.approval.request {
        case .connect, .connectGovernance, .connectGenesis: true
        default: false
        }
    }

    private var connectSentence: String {
        AppLocalization.format(
            "%@ wants to read this wallet's addresses and balance, and to ask it to sign.", pending.origin)
    }

    private var title: String {
        switch pending.approval.request {
        case .connect, .connectGovernance, .connectGenesis: ""
        case .signTransaction, .signPsbt, .signBabylon, .signGenesis: AppLocalization.string("Sign Transaction")
        case .signListing: AppLocalization.string("List for Sale")
        case .signData: AppLocalization.string("Sign Data")
        case .signMessage: AppLocalization.string("Sign Message")
        }
    }

    private var site: some View {
        LabeledContent(AppLocalization.string("Site")) { Text(verbatim: pending.origin) }
    }

    /// The Babylon Genesis wallets the page can be connected to, one picked.
    @ViewBuilder
    private func genesisWallets(_ wallets: [DappGenesisWallet]) -> some View {
        Section {
            VStack(alignment: .leading, spacing: SpectraLayout.Space.s) {
                Text(AppLocalization.string("Connect a Babylon Genesis Wallet?")).font(.headline)
                Text(AppLocalization.format(
                    "%@ wants to read the address and public key of the wallet you pick, and to ask it to sign. Its rewards for your Bitcoin stakes go there.",
                    pending.origin))
            }
        }
        Section(AppLocalization.string("Babylon Genesis Wallet")) {
            ForEach(wallets, id: \.walletId) { choice in
                let isPicked = choice.walletId == genesisWallet?.walletId
                Button {
                    genesisWalletId = choice.walletId
                    password = ""
                } label: {
                    HStack {
                        VStack(alignment: .leading, spacing: SpectraLayout.Space.xxs) {
                            Text(verbatim: choice.name)
                            Text(verbatim: choice.address).font(.footnote.monospaced()).foregroundStyle(.secondary)
                                .lineLimit(1).truncationMode(.middle)
                        }
                        Spacer()
                        if isPicked { Image(systemName: "checkmark").foregroundStyle(.tint) }
                    }
                    .contentShape(.rect)
                }
                .buttonStyle(.plain).disabled(isWorking)
                .accessibilityAddTraits(isPicked ? .isSelected : [])
            }
        }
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
        DappGovernanceSections(items: review.governance, chain: wallet.chainId)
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
        DappTransactionIdSection(transactionId: review.transactionId)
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
                        .font(.footnote).foregroundStyle(.secondary)
                }
            }
        }
    }

    @ViewBuilder
    private func data(_ review: DappDataReview) -> some View {
        Section {
            site
            LabeledContent(AppLocalization.string(review.key == .drep ? "DRep" : "Address")) { address(review.address) }
        }
        Section(AppLocalization.string("Data")) {
            if let text = review.text {
                Text(verbatim: text)
            } else {
                Text(verbatim: breakableAnywhere(review.hex)).font(.footnote.monospaced())
            }
        }
        switch review.key {
        case .payment: EmptyView()
        case .stake: Section { Label(AppLocalization.string("The stake key signs it."), systemImage: "key") }
        case .drep: Section { Label(AppLocalization.string("Your DRep key signs it."), systemImage: "key") }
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
                            Text(verbatim: breakableAnywhere(data)).font(.footnote.monospaced())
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
        DappTransactionIdSection(transactionId: review.transactionId)
    }

    @ViewBuilder
    private func message(_ review: DappMessageReview) -> some View {
        Section {
            site
            LabeledContent(AppLocalization.string("Address")) { address(review.address) }
        }
        Section {
            Text(verbatim: review.message)
        } header: {
            Text(AppLocalization.string("Message"))
        } footer: {
            if let genesis = review.genesisAddress {
                Text(AppLocalization.format("This message proves your Bitcoin key stakes for %@.", genesis))
            }
        }
    }

    private func address(_ address: String) -> some View {
        DappAddressText(address: address, chain: wallet.chainId)
    }

    private func amount(_ amount: String, _ unit: String) -> String {
        AppLocalization.format("%@ %@", amount, unit)
    }

    private func approve() async {
        isWorking = true
        defer { isWorking = false }
        error = nil
        if pending.approval.signs, let failure = await store.authenticate(
            .send, reason: AppLocalization.format("Authenticate to sign from %@", signer.name)) {
            error = failure
            return
        }
        do {
            try await state.approve(
                pending, digest: genesisWallet?.digest ?? pending.approval.digest,
                password: needsPassword ? password : nil)
        } catch {
            self.error = userErrorMessage(error)
            isRefused = true
        }
        password = ""
    }
}

/// An address or id, whole, wrapping where it must.
struct DappAddressText: View {
    let address: String
    let chain: Chain

    var body: some View {
        Text(readableAddress(address, chain: chain)).font(.footnote.monospaced())
            .fixedSize(horizontal: false, vertical: true)
            .accessibilityLabel(Text(verbatim: address))
    }
}

/// A transaction's id, copied when tapped.
struct DappTransactionIdSection: View {
    let transactionId: String

    var body: some View {
        Section(AppLocalization.string("Transaction ID")) {
            CopyButton(value: transactionId, padded: false) {
                Text(verbatim: breakableAnywhere(transactionId)).font(.footnote.monospaced())
                    .foregroundStyle(Color.primary)
            }
        }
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
