import SpectraCore
import SwiftUI

/// Signing and submission are explicit steps over one immutable core review;
/// which of them, and whether a check, a repair or a discard is offered, is
/// core's `SendProgress`.
struct StakingTransactionView: View {
    @Bindable var store: AppState
    @Bindable var staking: StakingState
    let progress: SendProgress
    /// Whether signing waits for the registering wallet's password too.
    let registrationRequiresPassword: Bool
    @Binding var confirmsSigning: Bool
    @Binding var confirmsBroadcast: Bool

    private var artifact: SendArtifact { progress.artifact }
    private var canBroadcast: Bool {
        progress.next == .broadcast || (progress.next == .rebroadcast && progress.canRebroadcast)
    }
    /// The page's password field holds it; an unknown wallet asks for one.
    private var needsPassword: Bool { store.wallet(for: artifact.walletId)?.signing.requiresPassword ?? true }
    private var needsReadPassword: Bool { staking.rules.positionsRequireAuthorization && needsPassword }

    var body: some View {
        VStack(alignment: .leading, spacing: SpectraLayout.Space.m) {
            reviewCard
            statusCard
            if canBroadcast { destinations }
            if artifact.review.staking != nil, progress.next == .sign {
                Text(AppLocalization.string("staking.review_before_signing")).font(.caption)
                    .foregroundStyle(.secondary)
                Button(AppLocalization.string("Sign Transaction")) { confirmsSigning = true }
                    .buttonStyle(.glassProminent)
                    .disabled(
                        staking.isBusy || artifact.review.networkFee == nil
                            || (needsPassword && staking.password.isEmpty)
                            || (registrationRequiresPassword && staking.registrationPassword.isEmpty))
                    .accessibilityIdentifier("staking.sign")
            } else if canBroadcast {
                Button(AppLocalization.string(progress.next.title)) { confirmsBroadcast = true }
                    .buttonStyle(.glassProminent).disabled(staking.isBusy || staking.session.selectedEndpoints.isEmpty)
                    .accessibilityIdentifier("staking.broadcast")
            }
            if progress.canRecheck {
                Button(AppLocalization.string("staking.check_status")) { staking.begin(.recheck) }
                    .buttonStyle(.glass).disabled(staking.isBusy || (needsReadPassword && staking.password.isEmpty))
            }
            if progress.canRepair {
                Text(AppLocalization.string("staking.repair_explanation")).font(.caption).foregroundStyle(.secondary)
                Button(AppLocalization.string("staking.repair")) { staking.begin(.repair) }
                    .buttonStyle(.glass).disabled(staking.isBusy || (needsReadPassword && staking.password.isEmpty))
                    .accessibilityIdentifier("staking.repair")
            }
            if let link = progress.transaction?.explorerLink {
                Link(AppLocalization.string("View in block explorer"), destination: link.url).buttonStyle(
                    .glass)
            }
            if staking.isBusy { ProgressView() }
            if let error = staking.stepError {
                StakingErrorText(message: error)
            }
            Button(AppLocalization.string("staking.close_review")) { staking.startStake() }
                .buttonStyle(.glass).disabled(staking.isBusy)
            DiscardSendButton(progress: progress, isBusy: staking.isBusy) { staking.begin(.discard) }
        }
    }

    private var reviewCard: some View {
        VStack(alignment: .leading, spacing: SpectraLayout.Space.m) {
            Text(AppLocalization.string("staking.review")).font(.headline)
            if let intent = artifact.staking {
                SpectraValueRow(label: AppLocalization.string("staking.action"), value: intent.action.localizedTitle)
                SpectraValueRow(
                    label: AppLocalization.string("Amount"),
                    value: AmountPresentation.exactAmount(artifact.amount, symbol: artifact.symbol))
                if intent.amount == nil {
                    Text(AppLocalization.string("staking.full_position_action")).font(.caption)
                        .foregroundStyle(.secondary)
                }
                if let validator = intent.validatorId {
                    let vote = intent.action == .delegateVote
                    if let name = staking.validatorName(validator) {
                        SpectraValueRow(
                            label: AppLocalization.string(vote ? "staking.vote_delegate" : "staking.validator"), value: name)
                        Text(verbatim: validator).font(.caption.monospaced()).foregroundStyle(.secondary)
                    } else {
                        SpectraValueRow(
                            label: AppLocalization.string(
                                vote ? "staking.vote_delegate_identifier" : "staking.validator_identifier"),
                            value: validator)
                    }
                }
                if let position = intent.positionId {
                    SpectraValueRow(label: AppLocalization.string("staking.position"), value: position)
                }
                if let delay = artifact.review.staking?.lockupSeconds {
                    SpectraValueRow(
                        label: AppLocalization.string("staking.dissolve_delay"),
                        value: AppLocalization.format("staking.seconds", delay))
                }
            }
            SpectraValueRow(
                label: AppLocalization.string("Wallet"),
                value: store.wallet(for: artifact.walletId)?.name ?? artifact.walletId)
            VStack(alignment: .leading, spacing: SpectraLayout.Space.xs) {
                Text(AppLocalization.string("From")).font(.caption).foregroundStyle(.secondary)
                HStack(alignment: .firstTextBaseline, spacing: SpectraLayout.Space.s) {
                    Text(readableAddress(artifact.sender, chain: artifact.chainId)).font(.subheadline.monospaced())
                        .fixedSize(horizontal: false, vertical: true)
                        .frame(maxWidth: .infinity, alignment: .leading)
                        .accessibilityLabel(Text(verbatim: artifact.sender))
                    CopyButton(value: displayAddress(chain: artifact.chainId, address: artifact.sender))
                }
            }
            if let entry = CoreReferenceTables.stakingEntry(for: artifact.chainId) {
                SpectraValueRow(label: AppLocalization.string("Unbonding"), value: AppLocalization.string(entry.unbondingPeriod))
            }
            if let review = artifact.review.staking {
                if review.fundingAlreadyCompleted {
                    Text(AppLocalization.string("staking.funding_completed")).font(.caption).foregroundStyle(.secondary)
                }
                // With its display-currency value and its bound, as a send's
                // fee is shown.
                if let fee = artifact.review.networkFee {
                    SpectraValueRow(
                        label: AppLocalization.string("Network Fee"),
                        value: store.amounts.reviewedNetworkFee(fee, chain: artifact.chainId))
                    if let ceiling = fee.ceiling {
                        SpectraValueRow(
                            label: AppLocalization.string("Most it can cost"),
                            value: store.amounts.formattedNetworkFee(ceiling, chain: artifact.chainId))
                    }
                }
                if review.feeIsDeductedFromAmount {
                    Text(AppLocalization.string("staking.fee_deducted")).font(.caption).foregroundStyle(.secondary)
                }
                if let deposit = review.refundableDeposit {
                    SpectraValueRow(
                        label: AppLocalization.string("staking.refundable_deposit"),
                        value:
                            AmountPresentation.exactAmount(deposit, symbol: artifact.chainId.coinSymbol))
                }
                if review.rewardPayoutIsDelayed {
                    Text(AppLocalization.string("staking.delayed_reward_payout")).font(.caption)
                        .foregroundStyle(.secondary)
                }
                if let terms = review.bitcoinStake { bitcoinStakeRows(terms) }
            } else {
                Text(AppLocalization.string("staking.review_unavailable")).font(.caption).foregroundStyle(
                    .red)
            }
            ReviewWarnings(artifact: artifact)
            Text(AppLocalization.string("staking.saved_review")).font(.caption).foregroundStyle(
                .secondary)
        }.textSelection(.enabled).padding(SpectraLayout.cardPadding).spectraElevatedFill()
    }

    /// A Bitcoin stake's terms: how long it locks, what unbonding costs, the
    /// committee that signs for it, what a slashing takes, and the Babylon
    /// Genesis wallet that registers it and what that costs, or that it is
    /// registered already.
    @ViewBuilder private func bitcoinStakeRows(_ terms: BitcoinStakeTerms) -> some View {
        let registration = Chain.babylon
        SpectraValueRow(
            label: AppLocalization.string("staking.staking_time"),
            value: AppLocalization.format(
                "staking.blocks_format", count: Int(terms.stakingBlocks), Int64(terms.stakingBlocks)))
        SpectraValueRow(
            label: AppLocalization.string("staking.unbonding_time"),
            value: AppLocalization.format(
                "staking.blocks_format", count: Int(terms.unbondingBlocks), Int64(terms.unbondingBlocks)))
        SpectraValueRow(
            label: AppLocalization.string("staking.unbonding_fee"),
            value: AmountPresentation.exactAmount(terms.unbondingFee, symbol: artifact.chainId.coinSymbol))
        SpectraValueRow(
            label: AppLocalization.string("staking.covenant_committee"),
            value: AppLocalization.format(
                "staking.covenant_quorum_format", Int64(terms.covenantQuorum), Int64(terms.covenantMembers)))
        if let rate = Decimal(string: terms.slashingRate, locale: Locale(identifier: "en_US_POSIX")) {
            SpectraValueRow(
                label: AppLocalization.string("staking.slashing_rate"),
                value: rate.formatted(.percent.precision(.fractionLength(0...4)).locale(AppLocalization.locale)))
        }
        SpectraValueRow(
            label: AppLocalization.string("staking.slashed_amount"),
            value: AmountPresentation.exactAmount(terms.slashedAmount, symbol: artifact.chainId.coinSymbol))
        SpectraValueRow(
            label: AppLocalization.string("staking.slashing_fee"),
            value: AmountPresentation.exactAmount(terms.slashingFee, symbol: artifact.chainId.coinSymbol))
        if let name = artifact.staking?.registrationWalletId.flatMap({ store.wallet(for: $0)?.name }) {
            SpectraValueRow(label: AppLocalization.string("staking.registration_wallet"), value: name)
        }
        SpectraValueRow(
            label: AppLocalization.string("staking.registration_address"), value: terms.registrationAddress,
            style: .identifier)
        // Core's "0" says Babylon Genesis already holds the stake.
        if terms.registrationFee == "0" {
            Text(AppLocalization.string("staking.already_registered")).font(.caption)
                .foregroundStyle(.secondary)
        } else {
            SpectraValueRow(
                label: AppLocalization.string("staking.registration_fee"),
                value: AmountPresentation.exactAmount(terms.registrationFee, symbol: registration.coinSymbol))
            Text(AppLocalization.string("staking.registration_explanation")).font(.caption)
                .foregroundStyle(.secondary)
        }
    }

    private var statusCard: some View {
        VStack(alignment: .leading, spacing: SpectraLayout.Space.m) {
            SendStatusLabel(status: progress.status)
            if let failure = progress.transaction?.localizedFailureReason {
                Text(verbatim: failure).font(.subheadline).foregroundStyle(.red)
            }
            if progress.status == .awaitingConfirmation {
                Text(AppLocalization.string("staking.submission_pending")).font(.subheadline)
                    .foregroundStyle(.secondary)
            }
            if !artifact.attempts.isEmpty {
                Divider().opacity(SpectraLayout.dividerOpacity)
                SubmissionResults(progress: progress)
            }
            // The results name the hash until the chain settles it; a staking
            // page has no receipt to name it after.
            if progress.status.isSettled,
               let hash = progress.transaction?.transactionHash ?? artifact.transactionHash {
                Divider().opacity(SpectraLayout.dividerOpacity)
                TransactionHashRow(hash: hash)
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(SpectraLayout.cardPadding).spectraCardFill()
    }

    private var destinations: some View {
        BroadcastNodePicker(session: staking.session)
            .padding(SpectraLayout.cardPadding).spectraCardFill().disabled(staking.isBusy)
    }
}
