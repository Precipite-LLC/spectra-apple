import Foundation
import SwiftUI

struct BuyCryptoHelpView: View {

    /// Resolve once per process to keep row identities stable during balance
    /// and price updates; replacing a row mid-tap can prevent its link firing.
    private static let directory = BuyProviders.current

    private func section(_ title: String, _ note: String, _ providers: [BuyProviderSeed]) -> some View {
        Section {
            ForEach(providers) { provider in
                if let url = URL(string: provider.url) {
                    Link(destination: url) {
                        HStack(alignment: .firstTextBaseline) {
                            VStack(alignment: .leading, spacing: SpectraLayout.Space.xxs) {
                                Text(provider.name).font(.body)
                                Text(provider.label)
                                    .font(.footnote)
                                    .foregroundStyle(.secondary)
                            }
                            Spacer(minLength: SpectraLayout.Space.m)
                            Image(systemName: "arrow.up.right")
                                .font(.footnote.weight(.semibold))
                                .foregroundStyle(.secondary)
                        }
                        .contentShape(Rectangle())
                    }
                    .buttonStyle(.plain)
                }
            }
        } header: {
            Text(title)
        } footer: {
            Text(note)
        }
    }

    var body: some View {
        SpectraForm {
            section(
                AppLocalization.string("On-ramps"), AppLocalization.string("settings.buyOnrampNote"), Self.directory.onramps)
            section(
                AppLocalization.string("Exchanges"), AppLocalization.string("settings.buyExchangeNote"), Self.directory.exchanges)
            Section {
            } footer: {
                Text(verbatim: [
                    AppLocalization.string("settings.buyWarning"), AppLocalization.string("settings.buyListingNote"),
                ].joined(separator: "\n\n"))
            }
        }
        .navigationTitle(AppLocalization.string("Where can I buy crypto?"))
    }
}
