import SpectraCore
import SwiftUI

@MainActor
struct SendFromPage: View {
    @Bindable var store: AppState
    @Environment(\.dynamicTypeSize) private var dynamicTypeSize

    private var presentation: SendComposerPresentation { SendComposerPresentation(store: store) }

    var body: some View {
        VStack(alignment: .leading, spacing: SpectraLayout.sectionSpacing) {
            VStack(alignment: .leading, spacing: SpectraLayout.Space.s) {
                SpectraSectionHeader(title: AppLocalization.string("Sending wallet"))
                walletRow.spectraRowPadding().spectraCardFill()
            }

            if !presentation.availableSendCoins.isEmpty {
                // One card, a row per asset, the choice marked with a
                // trailing checkmark — as every selectable list is.
                SpectraRowGroup(
                    title: AppLocalization.string("Available assets"), data: presentation.availableSendCoins
                ) { coin in
                    assetRow(coin: coin, isSelected: coin.id == store.sendFlow.holdingKey)
                }
            }
        }
    }

    private var walletRow: some View {
        HStack(spacing: SpectraLayout.Space.m) {
            if let selectedWallet = presentation.selectedWallet {
                let badge = AssetHolding.nativeChainBadge(for: selectedWallet.family) ?? (nil, Color.mint)
                CoinBadge(
                    artworkName: badge.artworkName,
                    fallbackText: selectedWallet.familyName,
                    color: badge.color,
                    size: SpectraLayout.Badge.row, kind: .chain
                )
                VStack(alignment: .leading, spacing: SpectraLayout.Space.xxs) {
                    Text(selectedWallet.name).font(.headline).lineLimit(1)
                    // The network, not the family: a Sepolia wallet read
                    // "Ethereum" and looked like a mainnet one.
                    Text(selectedWallet.chainName).font(.footnote).foregroundStyle(.secondary)
                }
            }
            Spacer(minLength: 0)
            if presentation.sendWallets.count > 1 {
                Menu {
                    // Each with its network: two wallets of one name, on
                    // mainnet and on Sepolia, read the same by name alone.
                    Picker(AppLocalization.string("Wallet"), selection: Bindable(store.sendFlow).walletId) {
                        ForEach(presentation.sendWallets) { wallet in
                            VStack {
                                Text(wallet.name)
                                Text(wallet.chainName)
                            }
                            .tag(wallet.id)
                        }
                    }
                } label: {
                    Text(AppLocalization.string("Change"))
                        .font(.subheadline.weight(.semibold))
                        .foregroundStyle(.tint)
                }
                // Before macOS 26 a menu takes all the width it is offered.
                .fixedSize()
                .onChange(of: store.sendFlow.walletId) { _, _ in store.syncSendAssetSelection() }
            }
        }
    }

    /// One row per asset, full width.
    private func assetRow(coin: AssetHolding, isSelected: Bool) -> some View {
        Button {
            guard !isSelected else { return }
            store.sendFlow.holdingKey = coin.id
            spectraHaptic(.light)
        } label: {
            HStack(spacing: SpectraLayout.Space.m) {
                CoinBadge(artworkName: coin.artworkName, fallbackText: coin.symbol, color: coin.color, size: SpectraLayout.Badge.row)
                (dynamicTypeSize.isAccessibilitySize
                    ? AnyLayout(VStackLayout(alignment: .leading, spacing: SpectraLayout.Space.s))
                    : AnyLayout(HStackLayout(spacing: SpectraLayout.Space.m))) {
                    VStack(alignment: .leading, spacing: SpectraLayout.Space.xxs) {
                        Text(coin.symbol).font(.headline)
                        Text(coin.name).font(.footnote).foregroundStyle(.secondary)
                    }
                    if !dynamicTypeSize.isAccessibilitySize { Spacer(minLength: SpectraLayout.Space.s) }
                    BalanceText(
                        text: store.amounts.formattedAssetAmount(coin.amount, symbol: coin.symbol, deploymentId: coin.id),
                        isHidden: store.preferences.hideBalances)
                        .font(.subheadline.weight(.medium))
                        .spectraNumericTextLayout()
                }
                .frame(maxWidth: .infinity, alignment: .leading)
                Image(systemName: "checkmark")
                    .font(.headline)
                    .foregroundStyle(.tint)
                    .opacity(isSelected ? 1 : 0)
                    .accessibilityHidden(true)
            }
            .spectraRowPadding()
            .frame(minHeight: 60)
        }
        .buttonStyle(.plain)
        .accessibilityAddTraits(isSelected ? .isSelected : [])
    }
}
