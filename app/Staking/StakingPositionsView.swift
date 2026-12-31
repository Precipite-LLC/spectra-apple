import SpectraCore
import SwiftUI

/// The wallet's positions, once there is something to say of them: a wallet
/// that stakes nothing yet has the stake form alone. A network whose
/// positions are read with the wallet's key reads them when asked.
struct StakingPositionsView: View {
    @Bindable var staking: StakingState
    let canSign: Bool
    let requiresPassword: Bool
    /// Hide Balances is on: the position's amounts are masked.
    let hidesBalances: Bool

    private var readsOnRequest: Bool { staking.rules.positionsRequireAuthorization }

    var body: some View {
        if !staking.positions.isEmpty || staking.positionsError != nil || readsOnRequest {
            VStack(alignment: .leading, spacing: SpectraLayout.Space.s) {
                SpectraSectionHeader(title: AppLocalization.string("staking.positions"))
                if !staking.positions.isEmpty {
                    SpectraCardRows {
                        ForEach(staking.positions) { positionRow($0) }
                    }
                } else if readsOnRequest {
                    Text(AppLocalization.string(
                        staking.hasLoadedPositions ? "staking.no_positions" : "staking.positions_not_loaded"))
                        .font(.subheadline).foregroundStyle(.secondary)
                        .padding(.horizontal, SpectraLayout.rowHorizontal)
                }
                if let error = staking.positionsError {
                    StakingErrorText(message: error).padding(.horizontal, SpectraLayout.rowHorizontal)
                }
                if readsOnRequest {
                    StakingRefreshButton(
                        staking: staking, isAllowed: canSign && !(requiresPassword && staking.password.isEmpty))
                        .padding(.horizontal, SpectraLayout.rowHorizontal)
                }
            }.disabled(staking.isBusy)
        }
    }

    private func positionRow(_ position: StakingPosition) -> some View {
        VStack(alignment: .leading, spacing: SpectraLayout.Space.s) {
            HStack(alignment: .firstTextBaseline, spacing: SpectraLayout.Space.m) {
                Text(position.status.localizedTitle).font(.headline)
                Spacer(minLength: SpectraLayout.Space.s)
                BalanceText(text: amount(position.stakedAmountSmallestUnit), isHidden: hidesBalances)
                    .font(.headline).spectraNumericTextLayout()
            }
            Text(verbatim: position.id).font(.footnote.monospaced()).foregroundStyle(.secondary)
                .lineLimit(1).truncationMode(.middle).textSelection(.enabled)
            Group {
                if let unstakable = position.unstakableAmountSmallestUnit {
                    amountRow("Can unstake now", unstakable)
                }
                amountRow("staking.unbonding_balance", position.unbondingAmountSmallestUnit)
                amountRow("staking.withdrawable_balance", position.withdrawableAmountSmallestUnit)
                if let rewards = position.claimableRewardsSmallestUnit { amountRow("staking.rewards", rewards) }
                if let drep = position.voteDelegateIdentifier {
                    SpectraValueRow(
                        label: AppLocalization.string("staking.vote_delegate"),
                        value: staking.validatorName(drep) ?? drep)
                }
                if let pending = position.pendingRewardsSmallestUnit { amountRow("staking.pending_rewards", pending) }
                if let payoutTime = position.rewardsUnlockTimeUnix {
                    SpectraValueRow(label: AppLocalization.string("staking.rewards_unlock_time"), value: time(payoutTime))
                }
                if let unlock = position.unlockTimeUnix {
                    SpectraValueRow(label: AppLocalization.string("staking.unlock_time"), value: time(unlock))
                }
                if let epoch = position.unlockEpoch {
                    Text(AppLocalization.format("staking.unlock_epoch", epoch)).foregroundStyle(.secondary)
                }
            }.font(.subheadline)
            if !position.availableActions.isEmpty {
                ViewThatFits(in: .horizontal) {
                    HStack(spacing: SpectraLayout.Space.s) { actions(position) }
                    VStack(alignment: .leading, spacing: SpectraLayout.Space.s) { actions(position) }
                }
                .padding(.top, SpectraLayout.Space.xs)
            }
        }
        .padding(.vertical, SpectraLayout.Space.xs)
        .spectraRowPadding()
    }

    /// One of a position's further amounts; one that is zero says nothing.
    @ViewBuilder private func amountRow(_ title: String, _ units: String) -> some View {
        if units != "0" {
            SpectraValueRow(label: AppLocalization.string(title), value: amount(units), isHidden: hidesBalances)
        }
    }

    private func amount(_ units: String) -> String {
        "\(formatNativeAmount(chain: staking.chain, smallestUnit: units).map(AmountPresentation.localizedDecimal) ?? "—") \(staking.chain.coinSymbol)"
    }

    private func time(_ unix: UInt64) -> String {
        Date(timeIntervalSince1970: Double(unix))
            .formatted(.dateTime.year().month().day().hour().minute().locale(AppLocalization.locale))
    }

    @ViewBuilder private func actions(_ position: StakingPosition) -> some View {
        ForEach(position.availableActions, id: \.self) { action in
            Button(action.localizedTitle) { staking.selectPosition(position, action: action) }
                .spectraCardButton().disabled(!canSign)
        }
    }
}

/// Reads the positions again: with the wallet's key where a network asks
/// for one, else with a pool the wallet's own reads do not name.
private struct StakingRefreshButton: View {
    let staking: StakingState
    let isAllowed: Bool

    var body: some View {
        Button(AppLocalization.string("staking.refresh_positions")) { staking.begin(.positions) }
            .font(.subheadline.weight(.semibold))
            .spectraCardButton()
            .disabled(staking.isBusy || !isAllowed)
            .accessibilityIdentifier("staking.refresh_positions")
    }
}

/// For a position the page does not show: naming its pool has the pool
/// asked too. Out of the way, since most wallets never need it.
struct StakingMissingPositionView: View {
    @Bindable var staking: StakingState

    var body: some View {
        DisclosureGroup(AppLocalization.string("staking.position_missing")) {
            VStack(alignment: .leading, spacing: SpectraLayout.Space.s) {
                SpectraCardRows {
                    TextField(AppLocalization.string("staking.additional_pool"), text: $staking.extraTarget)
                        .textInputAutocapitalization(.never).autocorrectionDisabled()
                        .spectraRowPadding()
                }
                HStack(spacing: SpectraLayout.Space.m) {
                    StakingRefreshButton(staking: staking, isAllowed: true)
                    if staking.hasLoadedPositions, staking.positions.isEmpty, !staking.isBusy {
                        Text(AppLocalization.string("staking.no_positions")).font(.footnote).foregroundStyle(.secondary)
                    }
                }
                .padding(.horizontal, SpectraLayout.rowHorizontal)
            }
        }
        .font(.subheadline)
        .disclosureGroupStyle(.spectra)
        .padding(.horizontal, SpectraLayout.Space.m)
    }
}

extension View {
    /// Pulling the staking page down reads its positions again, unless
    /// reading them takes the wallet's key, which only its button asks for.
    @ViewBuilder func stakingRefreshable(_ staking: StakingState) -> some View {
        if staking.rules.positionsRequireAuthorization {
            self
        } else {
            pageRefreshable { await staking.loadWalletData() }
        }
    }
}

/// A staking failure, where the step that raised it is.
struct StakingErrorText: View {
    let message: String
    var body: some View {
        Label(message, systemImage: "exclamationmark.triangle.fill")
            .font(.subheadline).foregroundStyle(.red)
            .accessibilityIdentifier("staking.error")
    }
}

struct StakingValidatorPicker: View {
    let validators: [StakingValidator]
    let isLoading: Bool
    @Binding var selected: String
    @State private var search = ""
    @Environment(\.dismiss) private var dismiss

    private var filtered: [StakingValidator] {
        guard !search.isEmpty else { return validators }
        return validators.filter {
            $0.displayName.localizedCaseInsensitiveContains(search)
                || $0.identifier.localizedCaseInsensitiveContains(search)
        }
    }

    /// What was typed, when it is no listed identifier: a target the list
    /// lacks is named by it, and core judges it when the action is built.
    private var typedIdentifier: String? {
        let typed = search.trimmingCharacters(in: .whitespacesAndNewlines)
        return typed.isEmpty || validators.contains { $0.identifier == typed } ? nil : typed
    }

    var body: some View {
        ScrollView(showsIndicators: false) {
            VStack(alignment: .leading, spacing: SpectraLayout.sectionSpacing) {
                // Loading is not empty: "No validators" waits for the answer.
                if isLoading && validators.isEmpty {
                    ProgressView().frame(maxWidth: .infinity)
                } else if filtered.isEmpty {
                    Text(AppLocalization.string("staking.no_validators")).foregroundStyle(.secondary)
                        .padding(.horizontal, SpectraLayout.rowHorizontal)
                } else {
                    SpectraRowGroup(data: filtered, dividerInset: SpectraLayout.rowHorizontal) { validator in
                        row(
                            title: validator.displayName, identifier: validator.identifier,
                            commission: validator.commission)
                    }
                }
                if let typedIdentifier {
                    SpectraCardRows {
                        row(title: AppLocalization.string("staking.use_identifier"), identifier: typedIdentifier, commission: nil)
                    }
                }
            }.spectraScreenPadding()
        }
        .background(SpectraBackdrop().ignoresSafeArea())
        .navigationTitle(AppLocalization.string("Validators"))
        .inlineNavigationTitle().clearNavigationBar()
        .searchable(text: $search)
        .textInputAutocapitalization(.never).autocorrectionDisabled()
    }

    private func row(title: String, identifier: String, commission: Double?) -> some View {
        Button {
            selected = identifier
            dismiss()
        } label: {
            HStack(spacing: SpectraLayout.Space.m) {
                VStack(alignment: .leading, spacing: SpectraLayout.Space.xxs) {
                    Text(title).font(.headline).foregroundStyle(Color.primary).lineLimit(1)
                    Text(verbatim: identifier).font(.footnote.monospaced()).foregroundStyle(.secondary)
                        .lineLimit(1).truncationMode(.middle)
                }
                Spacer(minLength: SpectraLayout.Space.s)
                if let commission {
                    Text(AppLocalization.format(
                        "staking.commission_format",
                        commission.formatted(.percent.precision(.fractionLength(0...2)).locale(AppLocalization.locale))))
                        .font(.footnote).foregroundStyle(.secondary).fixedSize()
                }
                if selected == identifier { Image(systemName: "checkmark").foregroundStyle(.tint) }
            }.spectraRowPadding()
        }.buttonStyle(.plain)
    }
}

extension StakingPosition: @retroactive Identifiable {}
extension StakingValidator: @retroactive Identifiable { public var id: String { identifier } }
extension SendArtifact: @retroactive Identifiable {}
