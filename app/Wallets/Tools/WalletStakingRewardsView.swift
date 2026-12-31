import SpectraCore
import SwiftUI

/// What the Bitcoin stakes registered from this Babylon Genesis account have
/// earned, as core reads it from a node; and claiming it: core builds the
/// claim as a send, and this page signs and broadcasts it through the same
/// stages.
struct WalletStakingRewardsView: View {
    let store: AppState
    let wallet: WalletState
    @State private var rewards: StakingRewards?
    @State private var error: String?
    @State private var isLoading = false
    @State private var isClaiming = false

    var body: some View {
        SpectraList {
            if let rewards {
                Section {
                    LabeledContent(
                        AppLocalization.string("Rewards"),
                        value: store.amounts.formattedNativeAmount(rewards.rewards, chain: wallet.chainId))
                    if rewards.claimable {
                        Button(AppLocalization.string("Claim Rewards")) { isClaiming = true }
                    }
                } footer: {
                    Text(AppLocalization.string("What the Bitcoin stakes registered from this account have earned in BABY and it has not claimed."))
                }
                if let address = rewards.paidElsewhere {
                    Section {
                        Label(
                            AppLocalization.format(
                                "This account's rewards go to %@, not to this wallet, so Spectra does not claim them.", address),
                            systemImage: "exclamationmark.triangle"
                        ).font(.callout)
                    }
                }
            } else if let error {
                WalletToolErrorSection(message: error)
            } else {
                WalletToolLoadingSection()
            }
        }
        .navigationTitle(WalletAction.stakingRewards.title).inlineNavigationTitle()
        .pageRefreshable { await load() }
        .task { await load() }
        .pageSheet(isPresented: $isClaiming, onDismiss: { Task { await load() } }) {
            NavigationStack { ClaimStakingRewardsView(store: store, wallet: wallet) }
        }
    }

    private func load() async {
        guard !isLoading else { return }
        isLoading = true
        defer { isLoading = false }
        do {
            rewards = try await store.bridge.ready().walletStakingRewards(walletId: wallet.id)
            error = nil
        } catch {
            self.error = userErrorMessage(error)
        }
    }
}

/// Building, signing and broadcasting one claim.
private struct ClaimStakingRewardsView: View {
    let store: AppState
    let wallet: WalletState

    var body: some View {
        WalletOperationSheet(
            store: store, wallet: wallet, title: AppLocalization.string("Claim Rewards"),
            authenticationReason: AppLocalization.format("Authenticate to claim the rewards of %@", wallet.name),
            submittedText: AppLocalization.string("Submitted. The rewards arrive once it confirms."),
            build: { try await store.bridge.ready().buildStakingRewardClaim(walletId: wallet.id) }
        ) { artifact in
            Section {
                if case let .claimStakingRewards(rewards)? = artifact?.operation {
                    LabeledContent(
                        AppLocalization.string("Rewards"),
                        value: store.amounts.formattedNativeAmount(rewards, chain: wallet.chainId))
                }
            } footer: {
                Text(AppLocalization.string("The network pays everything the account has earned by the time this confirms. The network fee comes out of its balance."))
            }
        }
    }
}
