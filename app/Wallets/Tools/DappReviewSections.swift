import SpectraCore
import SwiftUI

// What the requests of marketplaces, Babylon and Cardano's governance sites
// do, as core decoded each, for `DappApprovalView`.

/// Coins offered for sale: what each carries, what it nets, and that the
/// signature sells it to whoever holds it for as long as the coin is unspent.
struct DappListingSections: View {
    let review: DappListingReview
    let chain: Chain

    var body: some View {
        Section {
            LabeledContent(AppLocalization.string("You Receive"), value: coins(review.price))
        } footer: {
            Text(AppLocalization.string("Beyond the bitcoin the coins themselves hold."))
        }
        ForEach(review.coins, id: \.outpoint) { coin in
            Section(AppLocalization.string("For Sale")) {
                ForEach(coin.inscriptions, id: \.id) { inscription in
                    VStack(alignment: .leading, spacing: SpectraLayout.Space.xxs) {
                        Text(AppLocalization.format("Inscription #%@", String(inscription.number)))
                            .font(.subheadline.weight(.semibold))
                        if !inscription.contentType.isEmpty {
                            Text(verbatim: inscription.contentType).font(.footnote).foregroundStyle(.secondary)
                        }
                        Text(verbatim: breakableAnywhere(inscription.id)).font(.caption.monospaced())
                            .foregroundStyle(.secondary)
                    }
                }
                if coin.unnamedInscriptions > 0 {
                    Text(AppLocalization.format(
                        "%lld more inscriptions the indexer does not name", count: Int(clamping: coin.unnamedInscriptions),
                        Int64(clamping: coin.unnamedInscriptions)))
                }
                ForEach(coin.runes, id: \.id) { rune in
                    VStack(alignment: .leading, spacing: SpectraLayout.Space.xxs) {
                        Text(verbatim: "\(AmountPresentation.localizedDecimal(rune.amount)) \(rune.symbol)")
                            .font(.subheadline.weight(.semibold))
                        Text(verbatim: rune.name).font(.footnote).foregroundStyle(.secondary)
                    }
                }
                LabeledContent(AppLocalization.string("Bitcoin It Holds"), value: coins(coin.value))
                LabeledContent(AppLocalization.string("Buyer Pays"), value: coins(coin.pays))
                VStack(alignment: .leading, spacing: SpectraLayout.Space.xxs) {
                    Text(AppLocalization.string("Paid To")).font(.footnote).foregroundStyle(.secondary)
                    DappAddressText(address: coin.paysAddress, chain: chain)
                }
                VStack(alignment: .leading, spacing: SpectraLayout.Space.xxs) {
                    Text(AppLocalization.string("Coin")).font(.footnote).foregroundStyle(.secondary)
                    Text(verbatim: breakableAnywhere(coin.outpoint)).font(.caption.monospaced())
                }
            }
        }
        Section {
            Label(
                AppLocalization.string("Anyone who holds this signature can complete the sale at this price at any later time, until the coin is spent. To end the listing, spend the coin."),
                systemImage: "exclamationmark.triangle")
                .foregroundStyle(Color.spectraWarning)
            if review.unsignedInputs > 0 {
                Text(AppLocalization.format(
                    "Leaves %lld inputs for others to sign.", count: Int(review.unsignedInputs), Int64(review.unsignedInputs)))
            }
        }
    }

    private func coins(_ amount: String) -> String {
        AmountPresentation.exactAmount(amount, symbol: chain.coinSymbol)
    }
}

/// One of a Babylon stake's Bitcoin transactions.
struct DappBabylonSections: View {
    let review: DappBabylonReview
    let chain: Chain

    var body: some View {
        Section {
            Text(review.action.sentence).font(.headline)
            LabeledContent(AppLocalization.string("Amount"), value: coins(review.amount))
            if let burned = review.burned {
                LabeledContent(AppLocalization.string("Burned If Slashed")) {
                    Text(coins(burned)).foregroundStyle(Color.spectraWarning)
                }
            }
            if let receives = review.receives {
                LabeledContent(AppLocalization.string("You Receive"), value: coins(receives))
            }
            LabeledContent(AppLocalization.string("Network Fee"), value: coins(review.fee))
        }
        if let address = review.paysAddress {
            Section(AppLocalization.string("Paid To")) { DappAddressText(address: address, chain: chain) }
        }
        DappStakeTermsSection(
            finalityProviders: review.finalityProviders, stakingBlocks: review.stakingBlocks,
            unbondingBlocks: review.unbondingBlocks)
        DappTransactionIdSection(transactionId: review.transactionId)
        Section { Text(AppLocalization.string("The page sends this transaction itself.")) }
    }

    private func coins(_ amount: String) -> String {
        AmountPresentation.exactAmount(amount, symbol: chain.coinSymbol)
    }
}

/// Whom a Bitcoin stake is with and how long it is locked.
struct DappStakeTermsSection: View {
    let finalityProviders: [String]
    let stakingBlocks: UInt32?
    let unbondingBlocks: UInt32

    var body: some View {
        Section {
            if let stakingBlocks {
                LabeledContent(AppLocalization.string("Locked For"), value: blocks(stakingBlocks))
            }
            LabeledContent(AppLocalization.string("Unbonding Takes"), value: blocks(unbondingBlocks))
        }
        Section(AppLocalization.string("Finality Provider")) {
            ForEach(finalityProviders, id: \.self) {
                Text(verbatim: breakableAnywhere($0)).font(.footnote.monospaced())
            }
        }
    }

    private func blocks(_ count: UInt32) -> String {
        AppLocalization.format("%lld blocks", count: Int(count), Int64(count))
    }
}

extension DappBabylonAction {
    var sentence: String {
        switch self {
        case .stake: AppLocalization.string("Stake bitcoin through Babylon")
        case .allowSlashing:
            AppLocalization.string("Let part of the stake be burned if its finality provider signs two blocks at one height")
        case .allowUnbondingSlashing:
            AppLocalization.string("Let the same be burned while the stake is unbonding")
        case .unbond: AppLocalization.string("Unbond this stake")
        case .withdraw: AppLocalization.string("Withdraw unlocked bitcoin")
        }
    }
}

/// A transaction a Babylon Genesis wallet signs, by what each message does.
struct DappGenesisSections: View {
    let review: DappGenesisReview
    /// The Bitcoin wallet's network, whose coin a stake is of.
    let bitcoin: Chain
    let genesis: Chain

    var body: some View {
        Section(AppLocalization.string("Signs With")) {
            Text(verbatim: review.walletName)
            DappAddressText(address: review.address, chain: genesis)
        }
        ForEach(Array(review.messages.enumerated()), id: \.offset) { _, message in
            Section { Text(sentence(message)).font(.headline) }
            if case let .registerStake(transactionId, _, finalityProviders, stakingBlocks, unbondingBlocks) = message {
                DappStakeTermsSection(
                    finalityProviders: finalityProviders, stakingBlocks: stakingBlocks, unbondingBlocks: unbondingBlocks)
                DappTransactionIdSection(transactionId: transactionId)
            }
        }
        Section {
            LabeledContent(
                AppLocalization.string("Most it can cost"),
                value: AmountPresentation.exactAmount(review.fee, symbol: genesis.coinSymbol))
            if let memo = review.memo {
                LabeledContent(AppLocalization.string("Memo")) { Text(verbatim: memo) }
            }
        } footer: {
            Text(AppLocalization.string("The page sends this transaction itself."))
        }
    }

    private func sentence(_ message: DappGenesisMessage) -> String {
        switch message {
        case let .registerStake(_, amount, _, _, _):
            AppLocalization.format("Register a Bitcoin stake of %@ BTC", amount)
        case .claimStakeRewards: AppLocalization.string("Claim what your Bitcoin stakes earned")
        case let .delegate(validator, amount): AppLocalization.format("Stake %@ BABY with %@", amount, validator)
        case let .undelegate(validator, amount): AppLocalization.format("Take %@ BABY back from %@", amount, validator)
        case let .claimDelegationRewards(validator):
            AppLocalization.format("Claim what BABY staked with %@ earned", validator)
        }
    }
}

/// What a transaction does in Cardano's governance, one section each.
struct DappGovernanceSections: View {
    let items: [DappGovernanceItem]
    let chain: Chain

    var body: some View {
        ForEach(Array(items.enumerated()), id: \.offset) { _, item in
            switch item {
            case .vote(let vote): self.vote(vote)
            case .proposal(let proposal): self.proposal(proposal)
            case .drep(let change): drep(change)
            case .donation(let amount):
                Section(AppLocalization.string("Treasury")) {
                    Text(AppLocalization.format("Gives %@ ADA to the treasury.", amount))
                }
            case .treasuryValue(let amount):
                Section(AppLocalization.string("Treasury")) {
                    Text(AppLocalization.format("States that the treasury holds %@ ADA.", amount))
                }
            }
        }
    }

    private func vote(_ vote: DappVoteReview) -> some View {
        Section(AppLocalization.string("Vote")) {
            LabeledContent(AppLocalization.string("Vote"), value: vote.choice.title)
            identifier(AppLocalization.string("Governance Action"), vote.action)
            drep(vote.drep, own: vote.own)
            if let anchor = vote.anchor { self.anchor(anchor, title: AppLocalization.string("Reason")) }
        }
    }

    private func drep(_ change: DappDrepChange) -> some View {
        Section(AppLocalization.string("DRep")) {
            switch change.action {
            case .register(let deposit, let anchor):
                Text(AppLocalization.format("Registers as a DRep, paying a %@ ADA deposit.", deposit))
                if let anchor { self.anchor(anchor, title: AppLocalization.string("Details")) }
            case .deregister(let refund):
                Text(AppLocalization.format("Retires as a DRep, refunding %@ ADA.", refund))
            case .update(let anchor?):
                Text(AppLocalization.string("Replaces the DRep's details."))
                self.anchor(anchor, title: AppLocalization.string("Details"))
            case .update(nil):
                Text(AppLocalization.string("Removes the DRep's details."))
            }
            drep(change.drep, own: change.own)
        }
    }

    private func drep(_ id: String, own: Bool) -> some View {
        VStack(alignment: .leading, spacing: SpectraLayout.Space.xxs) {
            identifier(AppLocalization.string("DRep"), id)
            if own {
                Text(AppLocalization.string("This wallet's DRep key")).font(.footnote).foregroundStyle(.secondary)
            } else {
                Label(AppLocalization.string("Not this wallet's: it counts only with that DRep's own signature."),
                      systemImage: "exclamationmark.triangle")
                    .font(.footnote).foregroundStyle(Color.spectraWarning)
            }
        }
    }

    @ViewBuilder
    private func proposal(_ proposal: DappProposalReview) -> some View {
        Section {
            Text(proposal.action.sentence).font(.headline)
            action(proposal.action)
            anchor(proposal.anchor, title: AppLocalization.string("Reason"))
        } header: {
            Text(AppLocalization.string("Proposal"))
        }
        Section {
            LabeledContent(
                AppLocalization.string("Deposit"),
                value: AmountPresentation.exactAmount(proposal.deposit, symbol: chain.coinSymbol))
            VStack(alignment: .leading, spacing: SpectraLayout.Space.xxs) {
                Text(AppLocalization.string("Returns To")).font(.footnote).foregroundStyle(.secondary)
                DappAddressText(address: proposal.returnAddress, chain: chain)
            }
            if !proposal.returnsHere {
                Label(AppLocalization.string("The deposit returns to an address that is not this wallet's."),
                      systemImage: "exclamationmark.triangle")
                    .foregroundStyle(Color.spectraWarning)
            }
        } footer: {
            Text(AppLocalization.string("The deposit stays locked until the proposal is enacted, dropped or expires."))
        }
    }

    /// What a proposal asks for, beyond the sentence that names it.
    @ViewBuilder
    private func action(_ action: DappProposalKind) -> some View {
        switch action {
        case let .parameterChange(previous, parameters, guardrails):
            ForEach(parameters, id: \.name) { parameter in
                VStack(alignment: .leading, spacing: SpectraLayout.Space.xxs) {
                    Text(verbatim: parameter.name).font(.footnote).foregroundStyle(.secondary)
                    Text(verbatim: parameter.value).font(.callout.monospaced())
                }
            }
            Text(AppLocalization.string("Amounts are in lovelace, a millionth of an ADA."))
                .font(.footnote).foregroundStyle(.secondary)
            origin(previous: previous, guardrails: guardrails)
        case let .hardFork(previous, _, _), let .noConfidence(previous):
            origin(previous: previous, guardrails: nil)
        case let .treasuryWithdrawals(withdrawals, guardrails):
            ForEach(Array(withdrawals.enumerated()), id: \.offset) { _, withdrawal in
                VStack(alignment: .leading, spacing: SpectraLayout.Space.xxs) {
                    Text(AmountPresentation.exactAmount(withdrawal.amount, symbol: chain.coinSymbol))
                        .font(.subheadline.weight(.semibold))
                    DappAddressText(address: withdrawal.address, chain: chain)
                }
            }
            origin(previous: nil, guardrails: guardrails)
        case let .updateCommittee(previous, removed, added, threshold):
            ForEach(removed, id: \.self) { identifier(AppLocalization.string("Removes"), $0) }
            ForEach(added, id: \.id) { member in
                identifier(AppLocalization.format("Adds, until epoch %@", String(member.untilEpoch)), member.id)
            }
            LabeledContent(AppLocalization.string("Members Who Must Agree"), value: threshold)
            origin(previous: previous, guardrails: nil)
        case let .newConstitution(previous, constitution, guardrails):
            anchor(constitution, title: AppLocalization.string("Constitution"))
            origin(previous: previous, guardrails: guardrails)
        case .info:
            EmptyView()
        }
    }

    @ViewBuilder
    private func origin(previous: String?, guardrails: String?) -> some View {
        if let previous { identifier(AppLocalization.string("Follows"), previous) }
        if let guardrails { identifier(AppLocalization.string("Guardrails Script"), guardrails) }
    }

    /// Where the page says more, as it wrote it: read, never opened from here.
    private func anchor(_ anchor: DappAnchor, title: String) -> some View {
        VStack(alignment: .leading, spacing: SpectraLayout.Space.xxs) {
            Text(title).font(.footnote).foregroundStyle(.secondary)
            Text(verbatim: breakableAnywhere(anchor.url)).font(.callout)
            Text(verbatim: breakableAnywhere(anchor.hash)).font(.caption.monospaced()).foregroundStyle(.secondary)
        }
    }

    private func identifier(_ title: String, _ id: String) -> some View {
        VStack(alignment: .leading, spacing: SpectraLayout.Space.xxs) {
            Text(title).font(.footnote).foregroundStyle(.secondary)
            Text(verbatim: breakableAnywhere(id)).font(.footnote.monospaced())
        }
    }
}

extension DappVoteChoice {
    var title: String {
        switch self {
        case .yes: AppLocalization.string("Yes")
        case .no: AppLocalization.string("No")
        case .abstain: AppLocalization.string("Abstain")
        }
    }
}

extension DappProposalKind {
    var sentence: String {
        switch self {
        case .parameterChange: AppLocalization.string("Changes the protocol's parameters")
        case let .hardFork(_, major, minor):
            AppLocalization.format("Hard fork to protocol version %@", "\(major).\(minor)")
        case .treasuryWithdrawals: AppLocalization.string("Pays ADA out of the treasury")
        case .noConfidence: AppLocalization.string("Declares no confidence in the constitutional committee")
        case .updateCommittee: AppLocalization.string("Changes the constitutional committee")
        case .newConstitution: AppLocalization.string("Replaces the constitution")
        case .info: AppLocalization.string("Asks for opinions and changes nothing")
        }
    }
}
