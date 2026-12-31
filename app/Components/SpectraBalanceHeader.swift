import SwiftUI

/// The figure a page is about — the portfolio, a wallet, an asset — over the
/// page itself rather than in a card, and larger than anything under it.
struct SpectraBalanceHeader<Caption: View, Notes: View>: View {
    let value: String
    let isHidden: Bool
    /// Core has not read the balances behind the figure yet.
    var isReading = false
    /// Over the figure: what it is the balance of.
    @ViewBuilder var caption: Caption
    /// Under it: what it leaves out.
    @ViewBuilder var notes: Notes
    @ScaledMetric(relativeTo: .largeTitle) private var size: CGFloat = 44

    var body: some View {
        VStack(alignment: .leading, spacing: SpectraLayout.Space.xs) {
            caption
            if isReading {
                SpectraShimmer(height: size * 0.8).frame(maxWidth: 200).padding(.vertical, size * 0.1)
                    .accessibilityLabel(AppLocalization.string("Reading balances…"))
            } else {
                BalanceText(text: value, isHidden: isHidden)
                    .font(.system(size: size, weight: .bold)).foregroundStyle(Color.primary)
                    .lineLimit(1).minimumScaleFactor(0.5).allowsTightening(true)
            }
            notes
        }
        .padding(.horizontal, SpectraLayout.Space.xs).padding(.vertical, SpectraLayout.Space.s)
        .frame(maxWidth: .infinity, alignment: .leading)
    }
}

/// What moves money on a page — Send, Receive — and what else stands beside
/// them: equal buttons under the balance, none louder than the figure.
struct SpectraQuickAction: View {
    let title: String
    let systemImage: String
    let action: () -> Void
    @Environment(\.isEnabled) private var isEnabled

    var body: some View {
        Button {
            spectraHaptic(.medium)
            action()
        } label: {
            HStack(spacing: SpectraLayout.Space.s) {
                Image(systemName: systemImage)
                    .foregroundStyle(isEnabled ? AnyShapeStyle(.tint) : AnyShapeStyle(.tertiary))
                Text(title).foregroundStyle(isEnabled ? AnyShapeStyle(.primary) : AnyShapeStyle(.tertiary))
                    .lineLimit(1).minimumScaleFactor(0.8)
            }
            .font(.body.weight(.semibold))
            .padding(.horizontal, SpectraLayout.Space.s)
            .frame(maxWidth: .infinity, minHeight: SpectraLayout.rowMinHeight)
            .background(SpectraLayout.card, in: .capsule)
            .contentShape(.capsule)
        }
        .buttonStyle(.plain)
    }
}
