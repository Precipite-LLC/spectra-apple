import ActivityKit
import SwiftUI
import WidgetKit
@main
struct SpectraLiveActivityExtensionBundle: WidgetBundle {
    var body: some Widget { SendTransactionLiveActivityWidget() }
}
struct SendTransactionLiveActivityWidget: Widget {
    var body: some WidgetConfiguration {
        ActivityConfiguration(for: SendTransactionLiveActivityAttributes.self) { context in SendTransactionLockScreenView(state: context.state).activityBackgroundTint(SendTransactionActivityPalette.background(for: context.state.phase)).activitySystemActionForegroundColor(.white) } dynamicIsland: { context in
            DynamicIsland {
                DynamicIslandExpandedRegion(.leading) {
                    HStack(spacing: 8) {
                        SendTransactionStatusGlyph(phase: context.state.phase, size: 32)
                        VStack(alignment: .leading, spacing: 2) {
                            Text(context.state.statusText).font(.headline)
                            SendTransactionElapsedTime(state: context.state)
                        }.lineLimit(1).minimumScaleFactor(0.7)
                    }.dynamicTypeSize(Self.expandedTextSizes)
                }
                DynamicIslandExpandedRegion(.trailing) {
                    SendTransactionAmount(state: context.state)
                        .dynamicTypeSize(Self.expandedTextSizes)
                        .dynamicIsland(verticalPlacement: .belowIfTooWide)
                }
                DynamicIslandExpandedRegion(.bottom) {
                    VStack(alignment: .leading, spacing: 4) {
                        SendTransactionOrigin(state: context.state)
                        SendTransactionDetails(state: context.state)
                    }.dynamicTypeSize(Self.expandedTextSizes).frame(maxWidth: .infinity, alignment: .leading)
                }
            } compactLeading: {
                SendTransactionStatusGlyph(phase: context.state.phase, size: 22)
            } compactTrailing: {
                Text(compactTrailingText(for: context.state)).font(.caption2.monospacedDigit().weight(.bold)).foregroundStyle(.white).lineLimit(1)
            } minimal: {
                SendTransactionStatusGlyph(phase: context.state.phase, size: 22)
            }.keylineTint(SendTransactionActivityPalette.tint(for: context.state.phase))
        }}
    /// The expanded island gives an activity 160 points of height, part of it
    /// beside the camera, and cuts what is over it: text does not grow past the
    /// default size.
    private static let expandedTextSizes = ...DynamicTypeSize.large
    private func compactTrailingText(for state: SendTransactionLiveActivityAttributes.ContentState) -> String {
        let compactAmount = state.amountText.replacingOccurrences(of: " ", with: "")
        if compactAmount.count <= 7 { return compactAmount }
        return state.symbol
    }
}
/// The card's sizes. A Mac opens the same card from its menu bar and draws it
/// at four fifths of its size, in text styles already smaller than an iPhone's,
/// so it has larger ones of its own.
private enum SendTransactionCardSize {
    #if os(macOS)
    static let title = Font.system(size: 19, weight: .semibold)
    static let detail = Font.system(size: 14)
    static let symbol = Font.system(size: 12)
    static let glyph: CGFloat = 42
    #else
    static let title = Font.headline
    static let detail = Font.caption
    static let symbol = Font.caption2
    static let glyph: CGFloat = 36
    #endif
}
/// The lock screen gives an activity 160 points of height too, all of it free
/// for text, which grows with the reader's setting as far as that holds.
private struct SendTransactionLockScreenView: View {
    let state: SendTransactionLiveActivityAttributes.ContentState
    var body: some View {
        VStack(alignment: .leading, spacing: 10) {
            HStack(spacing: 10) {
                SendTransactionStatusGlyph(phase: state.phase, size: SendTransactionCardSize.glyph)
                VStack(alignment: .leading, spacing: 2) {
                    HStack(alignment: .firstTextBaseline, spacing: 8) {
                        Text(state.statusText).font(SendTransactionCardSize.title)
                        SendTransactionElapsedTime(state: state)
                    }.lineLimit(1)
                    SendTransactionOrigin(state: state)
                }.frame(minWidth: 110, alignment: .leading)
                Spacer(minLength: 8)
                // A long amount takes its width from the wallet's name.
                SendTransactionAmount(state: state).layoutPriority(1)
            }
            SendTransactionDetails(state: state)
        }
        .foregroundStyle(.white)
        .padding(16)
        .dynamicTypeSize(...DynamicTypeSize.xLarge)
    }
}
/// How long the send has waited, counting; nothing once it is settled.
private struct SendTransactionElapsedTime: View {
    let state: SendTransactionLiveActivityAttributes.ContentState
    var body: some View {
        if state.phase == .sending {
            Text(state.startedAt, style: .timer).font(SendTransactionCardSize.detail.monospacedDigit()).foregroundStyle(.white.opacity(0.7))
        }
    }
}
private struct SendTransactionAmount: View {
    let state: SendTransactionLiveActivityAttributes.ContentState
    var body: some View {
        VStack(alignment: .trailing, spacing: 2) {
            Text(state.amountText).font(SendTransactionCardSize.title.monospacedDigit().weight(.bold)).foregroundStyle(.white)
            Text(state.symbol).font(SendTransactionCardSize.detail.weight(.semibold)).foregroundStyle(.white.opacity(0.7))
        }.lineLimit(1).minimumScaleFactor(0.6)
    }
}
/// The wallet that sent and the network it sent on, which a long wallet name
/// is shortened for.
private struct SendTransactionOrigin: View {
    let state: SendTransactionLiveActivityAttributes.ContentState
    var body: some View {
        HStack(spacing: 0) {
            Text(state.walletName)
            Text(verbatim: " · \(state.chainName)").layoutPriority(1)
        }.font(SendTransactionCardSize.detail).foregroundStyle(.white.opacity(0.7)).lineLimit(1)
    }
}
/// What core says of the send, where it goes, and its hash once it has one.
private struct SendTransactionDetails: View {
    let state: SendTransactionLiveActivityAttributes.ContentState
    var body: some View {
        VStack(alignment: .leading, spacing: 4) {
            Text(state.detailText).font(SendTransactionCardSize.detail).foregroundStyle(.white.opacity(0.85)).lineLimit(2)
            HStack(spacing: 12) {
                reference(state.destinationPreview, systemImage: "arrow.up.right")
                if let transactionHashPreview = state.transactionHashPreview {
                    reference(transactionHashPreview, systemImage: "number")
                }
            }
        }
    }
    private func reference(_ text: String, systemImage: String) -> some View {
        HStack(spacing: 4) {
            Image(systemName: systemImage).font(SendTransactionCardSize.symbol)
            Text(text).font(SendTransactionCardSize.detail.monospaced())
        }.foregroundStyle(.white.opacity(0.7)).lineLimit(1).minimumScaleFactor(0.7)
    }
}
private struct SendTransactionStatusGlyph: View {
    let phase: SendTransactionLiveActivityAttributes.ContentState.Phase
    let size: CGFloat
    var body: some View {
        ZStack {
            Circle().fill(backgroundColor.opacity(0.22))
            // A symbol in every phase: a Live Activity does not animate a spinner,
            // and draws it as an empty ring.
            Image(systemName: systemImage).font(.system(size: size * 0.55, weight: .bold)).foregroundStyle(foregroundColor)
        }.frame(width: size, height: size)
    }
    private var systemImage: String {
        switch phase {
        case .sending: return "arrow.up.circle.fill"
        case .complete: return "checkmark.circle.fill"
        case .failed: return "xmark.circle.fill"
        }}
    private var foregroundColor: Color {
        switch phase {
        case .sending: return .orange
        case .complete: return .green
        case .failed: return .red
        }}
    private var backgroundColor: Color {
        switch phase {
        case .sending: return .orange
        case .complete: return .green
        case .failed: return .red
        }}
}
private enum SendTransactionActivityPalette {
    static func background(for phase: SendTransactionLiveActivityAttributes.ContentState.Phase) -> Color {
        switch phase {
        case .sending: return Color.black.opacity(0.94)
        case .complete: return Color.green.opacity(0.22)
        case .failed: return Color.red.opacity(0.22)
        }}
    static func tint(for phase: SendTransactionLiveActivityAttributes.ContentState.Phase) -> Color {
        switch phase {
        case .sending: return .orange
        case .complete: return .green
        case .failed: return .red
        }}
}
