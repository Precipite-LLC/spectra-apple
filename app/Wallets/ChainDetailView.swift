import SpectraCore
import SwiftUI

/// What a chain is, for a reader, opened from the network's page in Add
/// Wallet. A testnet shows its mainnet's description, as core gives it.
struct ChainDetailView: View {
    let chain: Chain
    var body: some View {
        if let entry = chain.entry {
            ScrollView(showsIndicators: false) {
                LazyVStack(spacing: SpectraLayout.sectionSpacing) {
                    heroCard(entry)
                    identityCard(entry)
                }
                .spectraScreenPadding()
            }
            .background(SpectraBackdrop().ignoresSafeArea())
            .navigationTitle(entry.name).inlineNavigationTitle()
            .clearNavigationBar()
        }
    }

    private func heroCard(_ entry: ChainEntry) -> some View {
        VStack(alignment: .leading, spacing: SpectraLayout.Space.m) {
            HStack(spacing: SpectraLayout.Space.m) {
                CoinBadge(artworkName: entry.artworkName, fallbackText: entry.coinSymbol, color: entry.color.color, size: SpectraLayout.Badge.hero, kind: .chain)
                Text(entry.name).font(.title3.weight(.semibold))
                Spacer(minLength: 0)
            }
            Text(entry.description).font(.subheadline).foregroundStyle(.secondary)
                .fixedSize(horizontal: false, vertical: true)
            ScrollView(.horizontal, showsIndicators: false) {
                HStack(spacing: SpectraLayout.Space.xs) {
                    ForEach(entry.tags, id: \.self) { tag in
                        Text(tag.title).font(.footnote.weight(.semibold)).foregroundStyle(.secondary)
                            .padding(.horizontal, SpectraLayout.Space.s).padding(.vertical, SpectraLayout.Space.xs)
                            .background(SpectraLayout.insetFill, in: Capsule())
                    }
                }
            }
        }
        .padding(SpectraLayout.Space.l).frame(maxWidth: .infinity, alignment: .leading)
        .spectraCardFill()
    }

    private func identityCard(_ entry: ChainEntry) -> some View {
        VStack(alignment: .leading, spacing: SpectraLayout.Space.m) {
            SpectraValueRow(systemImage: "link.circle.fill", label: AppLocalization.string("Family"), value: entry.family)
            Divider()
            SpectraValueRow(systemImage: "checkmark.shield.fill", label: AppLocalization.string("Consensus"), value: entry.consensus)
            Divider()
            SpectraValueRow(systemImage: "cylinder.split.1x2.fill", label: AppLocalization.string("State Model"), value: entry.stateModel)
        }
        .padding(SpectraLayout.Space.l).frame(maxWidth: .infinity, alignment: .leading)
        .spectraCardFill()
    }
}
