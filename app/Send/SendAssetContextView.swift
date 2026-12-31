import SpectraCore
import SwiftUI

/// The current asset and exact wallet network remain visible while composing.
@MainActor
struct SendAssetContextView: View {
    let store: AppState

    private var presentation: SendComposerPresentation { SendComposerPresentation(store: store) }

    var body: some View {
        if let coin = presentation.selectedCoin {
            HStack(spacing: SpectraLayout.Space.s) {
                CoinBadge(artworkName: coin.artworkName, fallbackText: coin.symbol, color: coin.color, size: SpectraLayout.Badge.inline)
                Text(coin.symbol).font(.subheadline.weight(.semibold))
                Text(presentation.selectedWallet?.chainName ?? coin.chainName)
                    .font(.footnote).foregroundStyle(.secondary)
                    .fixedSize(horizontal: false, vertical: true)
                Spacer(minLength: 0)
            }
            .padding(.horizontal, SpectraLayout.Space.xs)
            .accessibilityElement(children: .combine)
        }
    }
}
