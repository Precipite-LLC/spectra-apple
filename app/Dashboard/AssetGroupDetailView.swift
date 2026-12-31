import SpectraCore
import SwiftUI

/// One asset across every wallet: what it is worth, where and by whom it is
/// held, and how to move it. Read from core's current groups by id, so a refresh lands here
/// as it lands on Home.
struct AssetGroupDetailView: View {
    let store: AppState
    let assetGroupId: String
    private var assetGroup: DashboardAssetGroup? {
        store.cachedDashboardAssetGroups.first { $0.id == assetGroupId }
    }
    /// What a token is and where it is deployed is Known Tokens' job.
    private var isKnownToken: Bool {
        store.tokenPreferences.tokens.contains { $0.tokenId == assetGroupId }
    }
    var body: some View {
        ScrollView(showsIndicators: false) {
            LazyVStack(alignment: .leading, spacing: SpectraLayout.sectionSpacing) {
                if let assetGroup {
                    AssetDetailHeader(assetGroup: assetGroup, store: store)
                    AssetMoveButtons(store: store, assetGroup: assetGroup)
                    ForEach(assetGroup.holdings.filter { $0.coin.tokenStandard == .cip113 }, id: \.coin.id) {
                        AssetIssuerControlsCard(store: store, holding: $0.coin)
                    }
                    // On one network, the wallets below already name it.
                    if assetGroup.holdings.count > 1 {
                        AssetChainBreakdownCard(assetGroup: assetGroup, store: store)
                    }
                    AssetWalletBreakdownCard(assetGroup: assetGroup, store: store)
                } else {
                    SpectraEmptyStateCard(
                        title: AppLocalization.string("Asset not listed"), message: AppLocalization.string("This asset is no longer in your portfolio."),
                        systemImage: "chart.pie")
                }
            }.spectraScreenPadding()
        }.background(SpectraBackdrop().ignoresSafeArea())
            .navigationTitle(assetGroup?.symbol ?? "").inlineNavigationTitle()
            .clearNavigationBar()
            .toolbar {
                if isKnownToken {
                    ToolbarItem(placement: .barTrailing) {
                        NavigationLink {
                            TokenRegistryDetailView(tokens: store.tokenPreferences, tokenId: assetGroupId)
                        } label: {
                            Image(systemName: "info.circle")
                        }
                        .accessibilityLabel(AppLocalization.string("Token Details"))
                    }
                }
            }
            .pageRefreshable { await store.performUserInitiatedRefresh() }
            .navigationDestination(isPresented: store.sendFlowBinding(on: .home, over: assetGroupId)) {
                SendView(store: store)
            }
            .navigationDestination(isPresented: store.receiveFlowBinding(over: assetGroupId)) {
                ReceiveView(store: store)
            }
    }
}
/// Send and Receive for this asset, from the wallets that can: Send opens on
/// a wallet holding it, Receive on the address of the one wallet on a network
/// it lives on, or on the wallet list when several are.
private struct AssetMoveButtons: View {
    let store: AppState
    let assetGroup: DashboardAssetGroup
    private var holdingKeys: Set<String> { Set(assetGroup.holdings.map(\.coin.id)) }
    private var sendTarget: (walletId: String, holdingKey: String)? {
        for wallet in store.sendEnabledWallets {
            if let coin = store.availableSendCoins(for: wallet.id).first(where: { holdingKeys.contains($0.id) }) {
                return (wallet.id, coin.id)
            }
        }
        return nil
    }
    private var receiveWalletIds: [String] {
        let chains = Set(assetGroup.holdings.map(\.coin.chainId))
        return store.receiveEnabledWallets.filter { chains.contains($0.chainId) }.map(\.id)
    }
    var body: some View {
        let send = sendTarget
        let receive = receiveWalletIds
        HStack(spacing: SpectraLayout.Space.s) {
            SpectraQuickAction(title: AppLocalization.string("Send"), systemImage: "arrow.up.right") {
                if let send {
                    store.beginSend(walletId: send.walletId, holdingKey: send.holdingKey, over: assetGroup.id)
                }
            }.disabled(send == nil)
            SpectraQuickAction(title: AppLocalization.string("Receive"), systemImage: "arrow.down.left") {
                store.beginReceive(walletId: receive.count == 1 ? receive[0] : nil, over: assetGroup.id)
            }.disabled(receive.isEmpty)
        }
    }
}
private struct AssetDetailHeader: View {
    let assetGroup: DashboardAssetGroup
    let store: AppState
    var body: some View {
        let hidden = store.preferences.hideBalances
        SpectraBalanceHeader(value: store.amounts.formattedFiat(assetGroup.totalValue), isHidden: hidden) {
            HStack(spacing: SpectraLayout.Space.s) {
                CoinBadge(
                    artworkName: assetGroup.artworkName, fallbackText: assetGroup.symbol,
                    color: assetGroup.color, size: SpectraLayout.Badge.inline
                )
                Text(assetGroup.name).font(.headline).foregroundStyle(.secondary)
                    .fixedSize(horizontal: false, vertical: true)
            }
        } notes: {
            BalanceText(
                text: store.amounts.formattedAssetAmount(
                    assetGroup.totalAmount, symbol: assetGroup.symbol, deploymentId: assetGroup.identity.id),
                isHidden: hidden
            ).font(.headline).foregroundStyle(.secondary).spectraNumericTextLayout(minimumScaleFactor: 0.7)
            Text(AppLocalization.format("dashboard.asset.price", store.amounts.formattedFiat(assetGroup.price), assetGroup.symbol))
                .font(.footnote).foregroundStyle(.secondary)
        }
    }
}
/// What a CIP-113 token's issuer can do with it on one network, read from
/// that network's registry when the page opens.
private struct AssetIssuerControlsCard: View {
    let store: AppState
    let holding: AssetHolding
    @State private var terms: [String]?
    @State private var error: String?
    var body: some View {
        VStack(alignment: .leading, spacing: SpectraLayout.Space.m) {
            VStack(alignment: .leading, spacing: SpectraLayout.Space.xxs) {
                Text(AppLocalization.string("Issuer Controls")).font(.headline).foregroundStyle(Color.primary)
                Text(holding.chainName).font(.caption).foregroundStyle(.secondary)
            }
            if let terms {
                ForEach(terms, id: \.self) { term in
                    Text(AppLocalization.string(term)).font(.subheadline).foregroundStyle(Color.primary)
                        .fixedSize(horizontal: false, vertical: true)
                }
            } else if let error {
                Label(error, systemImage: "exclamationmark.triangle.fill").font(.subheadline).foregroundStyle(.red)
            } else {
                ProgressView().frame(maxWidth: .infinity)
            }
        }.padding(SpectraLayout.Space.l).frame(maxWidth: .infinity, alignment: .leading)
            .spectraCardFill()
            .task(id: holding.id) { await load() }
    }
    private func load() async {
        guard let contract = holding.contractAddress else { return }
        do {
            terms = try await store.bridge.ready().cip113TokenTerms(chain: holding.chainId, contract: contract)
            error = nil
        } catch {
            self.error = userErrorMessage(error)
        }
    }
}
/// Every place the row's asset is held, largest first.
///
/// The badge is the **chain's**, which is what the row is about: USDC on
/// Ethereum and USDC on Solana must not look alike. The asset's colour stands
/// in for a chain the registry has no artwork for.
private struct AssetChainBreakdownCard: View {
    let assetGroup: DashboardAssetGroup
    let store: AppState
    var body: some View {
        AssetBreakdownCard(title: AppLocalization.string("Chain Breakdown"), count: assetGroup.holdings.count) { index in
            let holding = assetGroup.holdings[index]
            let badge = AssetHolding.nativeChainBadge(for: holding.coin.chainId) ?? (nil, holding.coin.color)
            AssetBreakdownRow(
                badgeArtworkName: badge.artworkName, badgeColor: badge.color, badgeMark: holding.coin.chainName,
                title: holding.coin.chainName, subtitle: holding.coin.standardLabel,
                amountText: store.amounts.formattedAssetAmount(
                    holding.coin.amount, symbol: holding.coin.symbol, deploymentId: holding.coin.id),
                valueText: store.amounts.formattedFiat(holding.value),
                hidesBalance: store.preferences.hideBalances)
        }
    }
}
/// Every wallet that holds the row's asset, largest first, each summed over
/// the networks it holds it on. The badge is the wallet's, as in the wallet
/// list.
private struct AssetWalletBreakdownCard: View {
    let assetGroup: DashboardAssetGroup
    let store: AppState
    private var shares: [(share: DashboardAssetWallet, wallet: WalletState)] {
        assetGroup.wallets.compactMap { share in store.wallet(for: share.walletId).map { (share, $0) } }
    }
    var body: some View {
        let shares = shares
        AssetBreakdownCard(title: AppLocalization.string("Wallet Breakdown"), count: shares.count) { index in
            let (share, wallet) = shares[index]
            let badge = AssetHolding.nativeChainBadge(for: wallet.family) ?? (nil, .mint)
            AssetBreakdownRow(
                badgeArtworkName: badge.artworkName, badgeColor: badge.color, badgeMark: wallet.familyName,
                title: wallet.name, subtitle: wallet.chainName,
                amountText: store.amounts.formattedAssetAmount(
                    share.amount, symbol: assetGroup.symbol, deploymentId: assetGroup.identity.id),
                valueText: store.amounts.formattedFiat(share.value),
                hidesBalance: store.preferences.hideBalances)
        }
    }
}
/// A titled card of breakdown rows with dividers between them.
private struct AssetBreakdownCard<Row: View>: View {
    let title: String
    let count: Int
    @ViewBuilder let row: (Int) -> Row
    var body: some View {
        VStack(alignment: .leading, spacing: SpectraLayout.Space.s) {
            SpectraSectionHeader(title: title)
            VStack(spacing: 0) {
                ForEach(0..<count, id: \.self) { index in
                    row(index).spectraRowPadding()
                    if index < count - 1 {
                        Divider().padding(.leading, SpectraLayout.rowDividerInset)
                    }
                }
            }.spectraCardFill()
        }
    }
}
/// One share of the asset: where or who, then how much and what it is worth.
private struct AssetBreakdownRow: View {
    let badgeArtworkName: String?
    let badgeColor: Color
    let badgeMark: String
    let title: String
    let subtitle: String
    let amountText: String
    let valueText: String
    let hidesBalance: Bool
    var body: some View {
        HStack(alignment: .center, spacing: SpectraLayout.Space.m) {
            CoinBadge(artworkName: badgeArtworkName, fallbackText: badgeMark, color: badgeColor, size: SpectraLayout.Badge.row, kind: .chain)
            VStack(alignment: .leading, spacing: SpectraLayout.Space.xxs) {
                Text(title).font(.headline).foregroundStyle(Color.primary).lineLimit(1)
                Text(subtitle).font(.subheadline).foregroundStyle(.secondary)
            }
            .frame(maxWidth: .infinity, alignment: .leading)
            VStack(alignment: .trailing, spacing: SpectraLayout.Space.xxs) {
                BalanceText(text: amountText, isHidden: hidesBalance)
                    .font(.subheadline.weight(.semibold)).foregroundStyle(Color.primary).spectraNumericTextLayout()
                BalanceText(text: valueText, isHidden: hidesBalance)
                    .font(.footnote).foregroundStyle(.secondary).spectraNumericTextLayout()
            }
        }
    }
}
