import SpectraCore
import SwiftUI

/// The assets Home's Assets list leads with: the pins in their order, dragged
/// into another or swiped away, and a search of every asset to pin one more.
struct PinnedAssetsView: View {
    let store: AppState
    @State private var searchText: String = ""
    @State private var isConfirmingReset = false
    /// The pins as drawn: core's order, or the one a drag just made until
    /// core's arrives, so the row does not spring back in between.
    @State private var pinned: [DashboardPinOption] = []
    private var query: String { searchText.trimmingCharacters(in: .whitespacesAndNewlines) }
    private var results: [DashboardPinOption] { store.cachedDashboardPins.options.filter { $0.matches(query) } }
    var body: some View {
        List {
            if query.isEmpty { pinnedSection } else { resultsSection }
        }
        // Neither section has a header, so the room a grouped list keeps
        // above its first one would be a gap under the search field.
        .contentMargins(.top, SpectraLayout.screenTop, for: .scrollContent)
        .overlay { emptyState }
        .navigationTitle(AppLocalization.string("Pinned Assets"))
        .searchable(text: $searchText, placement: .alwaysVisible, prompt: AppLocalization.string("Search assets"))
        .textInputAutocapitalization(.never).autocorrectionDisabled()
        .toolbar {
            ToolbarItem(placement: .barTrailing) {
                Button(AppLocalization.string("Reset")) {
                    isConfirmingReset = true
                }
            }
        }.confirmationDialog(
            AppLocalization.string("Pin only the default assets again?"), isPresented: $isConfirmingReset,
            titleVisibility: .visible
        ) {
            Button(AppLocalization.string("Reset Pins"), role: .destructive) { store.resetPinnedDashboardAssets() }
        }
        .onChange(of: store.cachedDashboardPins.pinned, initial: true) { _, pins in pinned = pins }
    }
    private var pinnedSection: some View {
        Section {
            ForEach(pinned) { option in
                HStack(spacing: SpectraLayout.Space.s) {
                    DashboardPinnedAssetRowView(option: option).equatable()
                    Spacer(minLength: 0)
                    Image(systemName: "line.3.horizontal").foregroundStyle(.tertiary).accessibilityHidden(true)
                }
                .swipeActions {
                    Button(AppLocalization.string("Unpin"), systemImage: "pin.slash", role: .destructive) {
                        store.setDashboardAssetPinned(false, tokenId: option.tokenId)
                    }
                }
                .accessibilityActions {
                    if let index = pinned.firstIndex(of: option) {
                        if index > 0 {
                            Button(AppLocalization.string("Move Up")) { move(from: [index], to: index - 1) }
                        }
                        if index < pinned.count - 1 {
                            Button(AppLocalization.string("Move Down")) { move(from: [index], to: index + 2) }
                        }
                    }
                }
            }
            .onMove(perform: move)
        } footer: {
            if !pinned.isEmpty {
                Text(AppLocalization.string("Pinned assets lead the Assets list in this order and are never hidden as small balances."))
            }
        }
    }
    /// Every asset the search finds, in an order pinning does not change, so
    /// a row stays under the finger: a tap pins it, or unpins a ticked one.
    private var resultsSection: some View {
        Section {
            ForEach(results) { option in
                Button {
                    spectraHaptic(.light)
                    store.setDashboardAssetPinned(!option.isPinned, tokenId: option.tokenId)
                } label: {
                    HStack(spacing: SpectraLayout.Space.s) {
                        DashboardPinnedAssetRowView(option: option).equatable()
                        Spacer(minLength: 0)
                        Image(systemName: option.isPinned ? "checkmark.circle.fill" : "plus.circle")
                            .font(.title3).foregroundStyle(.tint)
                    }
                    .contentShape(Rectangle())
                }
                .buttonStyle(.plain)
                .accessibilityAddTraits(option.isPinned ? .isSelected : [])
                .accessibilityHint(AppLocalization.string(option.isPinned ? "Unpin" : "Pin"))
            }
        }
    }
    @ViewBuilder
    private var emptyState: some View {
        if !query.isEmpty, results.isEmpty {
            ContentUnavailableView.search(text: query)
        } else if query.isEmpty, pinned.isEmpty {
            ContentUnavailableView(
                AppLocalization.string("No pinned assets"), systemImage: "pin",
                description: Text(AppLocalization.string("Search for an asset to pin it.")))
        }
    }
    /// `destination` is the row the moved one lands before, in the order
    /// before the move, or the end.
    private func move(from source: IndexSet, to destination: Int) {
        guard let index = source.first else { return }
        let tokenId = pinned[index].tokenId
        let before = destination < pinned.count ? pinned[destination].tokenId : nil
        pinned.move(fromOffsets: source, toOffset: destination)
        store.moveDashboardAssetPin(tokenId, before: before)
    }
}

struct DashboardPinnedAssetRowView: View, Equatable {
    let option: DashboardPinOption
    nonisolated static func == (lhs: Self, rhs: Self) -> Bool { lhs.option == rhs.option }
    /// The symbol, and where a custom token lives; a catalog asset's pin
    /// covers every network, so it names none.
    private var subtitleText: String {
        guard let subtitle = option.subtitle else { return option.symbol }
        return AppLocalization.format("dashboard.pinnedAsset.symbolSubtitle", option.symbol, subtitle)
    }
    var body: some View {
        HStack(spacing: SpectraLayout.Space.m) {
            CoinBadge(artworkName: option.artworkName, fallbackText: option.symbol, color: option.color, size: 34)
            VStack(alignment: .leading, spacing: SpectraLayout.Space.xxs) {
                Text(option.name).foregroundStyle(.primary)
                Text(subtitleText).font(.caption).foregroundStyle(.secondary)
            }
        }
    }
}

extension DashboardPinOption: @retroactive Identifiable {
    public var id: String { tokenId }
    var color: Color { AssetPresentationCatalog.color(deploymentId: deploymentId) }
    /// Whether a search finds it, by symbol, name or where a custom token lives.
    func matches(_ query: String) -> Bool {
        symbol.localizedCaseInsensitiveContains(query) || name.localizedCaseInsensitiveContains(query)
            || (subtitle?.localizedCaseInsensitiveContains(query) ?? false)
    }
}
