import Foundation
import SpectraCore
import SwiftUI
struct DonationsView: View {
    var body: some View {
        ScrollView(showsIndicators: false) {
            LazyVStack(alignment: .leading, spacing: SpectraLayout.sectionSpacing) {
                addressesCard
            }.spectraScreenPadding()
        }.background(SpectraBackdrop().ignoresSafeArea())
            .navigationTitle(AppLocalization.string("donations.navigationTitle")).inlineNavigationTitle()
            .clearNavigationBar()
    }
    /// One card, a row per address. The whole row copies — what the footer
    /// says a tap does — and says so for a moment.
    private var addressesCard: some View {
        SpectraRowGroup(
            data: CoreReferenceTables.donationDestinations.map(DonationRow.init),
            footer: {
                Text(AppLocalization.string(PlatformCopy.copyAddress)).font(.footnote).foregroundStyle(.secondary)
                    .padding(.horizontal, SpectraLayout.rowHorizontal).padding(.bottom, SpectraLayout.Space.m)
                    .frame(maxWidth: .infinity, alignment: .leading)
            }
        ) { row in
            donationRow(chain: row.destination.chainId, title: row.destination.title, address: row.destination.address)
        }
    }
    private struct DonationRow: Identifiable {
        let destination: DonationDestination
        var id: String { destination.address }
    }
    private func donationRow(chain: Chain, title: String, address: String) -> some View {
        let badge = AssetHolding.nativeChainBadge(for: chain) ?? (artworkName: nil, color: Color.mint)
        return CopyButton(value: address) {
            CoinBadge(artworkName: badge.artworkName, fallbackText: title, color: badge.color, size: SpectraLayout.Badge.row, kind: .chain)
            VStack(alignment: .leading, spacing: SpectraLayout.Space.xxs) {
                Text(title).font(.headline).foregroundStyle(Color.primary)
                Text(address).font(.footnote.monospaced()).foregroundStyle(.secondary).lineLimit(1)
                    .truncationMode(.middle)
            }
        }
    }
}
