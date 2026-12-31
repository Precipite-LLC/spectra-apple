import SpectraCore
import SwiftUI

/// The setup's last page: what a wallet on the network will not do once
/// added, and the way to give it the endpoint it lacks — all core's. A
/// network that does everything draws nothing.
struct WalletSetupSummaryCard: View {
    let store: AppState
    let chain: Chain
    @State private var summary: WalletSetupSummary?
    /// Why the summary could not be read; the one read before stays.
    @State private var loadError: String?

    var body: some View {
        // A container that is always there: an empty conditional is no view,
        // and its task would never start.
        VStack(alignment: .leading, spacing: SpectraLayout.sectionSpacing) {
            if let summary {
                WalletNetworkNotesCard(summary: summary)
                if summary.endpoints.isEmpty || [summary.balance, summary.history].contains(.needsCustomEndpoint) {
                    NavigationLink {
                        AddCustomEndpointView(store: store, initialChain: chain)
                    } label: {
                        HStack {
                            Text(AppLocalization.string("Add Endpoint")).foregroundStyle(Color.primary)
                            Spacer(minLength: SpectraLayout.Space.s)
                            Image(systemName: "chevron.right").font(.footnote.weight(.semibold)).foregroundStyle(.tertiary)
                        }.spectraRowPadding()
                    }
                    .buttonStyle(.plain).spectraCardFill()
                }
            }
            if let loadError {
                VStack(alignment: .leading, spacing: SpectraLayout.Space.s) {
                    Label(loadError, systemImage: "exclamationmark.triangle.fill")
                        .font(.subheadline).foregroundStyle(.red)
                    Button(AppLocalization.string("Retry"), systemImage: "arrow.clockwise") {
                        Task { await reload() }
                    }
                    .font(.subheadline.weight(.semibold))
                    .spectraCardButton()
                }
                .padding(SpectraLayout.Space.l).frame(maxWidth: .infinity, alignment: .leading)
                .spectraCardFill()
            }
        }
        // Read again whenever settings change: an endpoint added changes what
        // the network does.
        .task(id: store.appSettings) { await reload() }
    }

    private func reload() async {
        do {
            let loaded = try await store.bridge.ready().walletSetupSummary(chain: chain)
            guard !Task.isCancelled else { return }
            summary = loaded
            loadError = nil
        } catch {
            guard !Task.isCancelled else { return }
            loadError = userErrorMessage(error)
        }
    }
}

extension CapabilityCoverage {
    var title: String {
        switch self {
        case .configured: AppLocalization.string("Available")
        case .needsCustomEndpoint: AppLocalization.string("Needs your endpoint")
        case .unavailable: AppLocalization.string("Not available")
        }
    }
}

extension WalletSetupLimit {
    var explanation: String {
        switch self {
        case .accountReserve: AppLocalization.string("The account exists only once it holds the network's reserve; a smaller first payment fails.")
        case .shieldedScan: AppLocalization.string("Shielded funds are found by scanning blocks on this device from the restore height on; only a wallet restored from its seed phrase holds them.")
        case .scansOnDevice: AppLocalization.string("Balance and history come from scanning blocks on this device, from the restore height on.")
        }
    }
}
