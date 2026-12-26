import SwiftUI

// The wallet tool pages — coins, approvals, NFTs, access keys, trust lines
// and the rest — are system lists over one read from core. They share the
// states around that read, drawn here once so every page says them the same
// way.

/// Core's answer was a failure: its reason, with a symbol, so the state is
/// not carried by colour alone. Pull to refresh asks again.
struct WalletToolErrorSection: View {
    let message: String
    var body: some View {
        Section {
            Label(message, systemImage: "exclamationmark.triangle.fill").foregroundStyle(.red)
        }
    }
}

/// A label that is one line of a row of several: its icon starts where the
/// other lines do. The style a `Form` gives a label sets the icon in a column of
/// its own and starts the row's separator after it.
struct RowLineLabelStyle: LabelStyle {
    func makeBody(configuration: Configuration) -> some View {
        HStack(alignment: .firstTextBaseline, spacing: SpectraLayout.Space.xs) {
            configuration.icon
            configuration.title
        }
    }
}

/// The first read has not answered yet.
struct WalletToolLoadingSection: View {
    var body: some View {
        Section { ProgressView().frame(maxWidth: .infinity) }
    }
}

/// The read answered with nothing to list.
struct WalletToolEmptySection: View {
    let message: String
    var body: some View {
        Section { Text(message).foregroundStyle(.secondary) }
    }
}
