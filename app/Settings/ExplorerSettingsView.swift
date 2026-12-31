import SpectraCore
import SwiftUI

/// The explorer each network's transactions and addresses open in.
/// Read-only: an explorer is a page Spectra links to, not a service it
/// requests.
struct ExplorerSettingsView: View {
    private let explorers = SpectraCore.explorers()

    var body: some View {
        SpectraForm {
            Section {
                ForEach(explorers, id: \.chainId) { explorer in
                    HStack(spacing: SpectraLayout.Space.m) {
                        NetworkRowLabel(chain: explorer.chainId)
                        Text(explorer.name).font(.subheadline).foregroundStyle(.secondary)
                            .lineLimit(1).fixedSize()
                    }
                    .accessibilityElement(children: .combine)
                }
            } footer: {
                Text(AppLocalization.string("explorers.footer"))
            }
        }
        .navigationTitle(AppLocalization.string("Explorers"))
    }
}

/// A network at the head of a settings row: its mark and its name, which
/// takes the room the rest of the row leaves.
struct NetworkRowLabel: View {
    let chain: Chain

    var body: some View {
        HStack(spacing: SpectraLayout.Space.m) {
            CoinBadge(
                artworkName: chain.entry?.artworkName, fallbackText: chain.displayName,
                color: chain.settingsIconTint, size: SpectraLayout.Badge.inline, kind: .chain)
                .accessibilityHidden(true)
            Text(chain.displayName).foregroundStyle(Color.primary)
                .frame(maxWidth: .infinity, alignment: .leading)
        }
    }
}
