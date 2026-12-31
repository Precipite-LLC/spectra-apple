import SpectraCore
import SwiftUI

/// Every network with the servers it is read from, one row a network; its
/// row opens them.
struct EndpointCatalogSettingsView: View {
    let store: AppState
    /// `nil` until the directory is first read.
    @State private var entries: [EndpointDirectoryEntry]?
    @State private var loadError: String?
    @State private var sourceFilter: SourceFilter = .all
    @State private var searchText = ""

    private var query: String { searchText.trimmingCharacters(in: .whitespacesAndNewlines) }

    private struct NetworkRow: Identifiable {
        let chain: Chain
        let entries: [EndpointDirectoryEntry]
        var id: Chain { chain }
        var hasCustom: Bool { entries.contains { !$0.isBuiltIn } }
    }
    /// The mainnets with an entry the filter keeps, each with those entries,
    /// its testnets' among them: all of them when the search names its
    /// network, as the chain pickers match one, else those whose address
    /// holds the search.
    private var rows: [NetworkRow] {
        Chain.mainnets.compactMap { section in
            let chains = section.endpointNetworks
            let named = query.isEmpty || chains.contains { chainMatchesSearch(chain: $0, query: query) }
            let kept = (entries ?? []).filter {
                chains.contains($0.record.chainId) && sourceFilter.admits(isBuiltIn: $0.isBuiltIn)
                    && (named || $0.record.endpoint.localizedCaseInsensitiveContains(query))
            }
            return kept.isEmpty ? nil : NetworkRow(chain: section, entries: kept)
        }
    }

    var body: some View {
        let rows = rows
        SpectraForm {
            if let loadError { Section { Text(loadError).foregroundStyle(.red) } }
            if !rows.isEmpty {
                Section {
                    ForEach(rows) { row in
                        NavigationLink {
                            NetworkEndpointsView(store: store, chain: row.chain, entries: entries)
                        } label: {
                            HStack(spacing: SpectraLayout.Space.s) {
                                NetworkRowLabel(chain: row.chain)
                                if row.hasCustom { SourceLabel(isBuiltIn: false) }
                                Text(row.entries.count.formatted(.number.locale(AppLocalization.locale)))
                                    .foregroundStyle(.secondary).monospacedDigit()
                            }
                        }
                    }
                }
            }
        }
        .overlay {
            if entries == nil, loadError == nil {
                ProgressView()
            } else if entries != nil, rows.isEmpty {
                if query.isEmpty {
                    ContentUnavailableView(
                        AppLocalization.string("No Endpoints"),
                        systemImage: "line.3.horizontal.decrease.circle",
                        description: Text(AppLocalization.string(
                            sourceFilter == .custom
                                ? "Endpoints you add are listed here." : "No endpoints match the selected filter.")))
                } else {
                    ContentUnavailableView.search(text: query)
                }
            }
        }
        .navigationTitle(AppLocalization.string("endpoints.navigationTitle"))
        .searchable(text: $searchText, prompt: AppLocalization.string("Search network or endpoint"))
        .textInputAutocapitalization(.never).autocorrectionDisabled()
        .toolbar {
            ToolbarItem(placement: .barTrailing) {
                Menu {
                    Picker(AppLocalization.string("Source"), selection: $sourceFilter) {
                        ForEach(SourceFilter.allCases) { filter in Text(filter.title).tag(filter) }
                    }
                } label: {
                    Image(systemName: sourceFilter == .all
                        ? "line.3.horizontal.decrease.circle" : "line.3.horizontal.decrease.circle.fill")
                }.accessibilityLabel(AppLocalization.string("Filters"))
            }
            ToolbarItem(placement: .barTrailing) { AddEndpointLink(store: store, chain: nil) }
        }
        .readsEndpointDirectory(store: store, entries: $entries, error: $loadError)
    }
}

/// One network's servers, its testnets' under them. A custom endpoint can be
/// edited or removed by a swipe or from its menu; a built-in one is the
/// catalog's.
struct NetworkEndpointsView: View {
    let store: AppState
    /// The network asked for, a testnet or a mainnet; the page shows its
    /// mainnet and all its testnets.
    let chain: Chain
    /// What the page before this one read, shown until this one has read it.
    @State var entries: [EndpointDirectoryEntry]?
    @State private var loadError: String?
    @State private var editingEntry: EndpointDirectoryEntry?

    init(store: AppState, chain: Chain, entries: [EndpointDirectoryEntry]? = nil) {
        self.store = store
        self.chain = chain
        _entries = State(initialValue: entries)
    }

    private var mainnet: Chain { Chain.mainnets.first { $0.endpointNetworks.contains(chain) } ?? chain }

    var body: some View {
        SpectraForm {
            if let loadError { Section { Text(loadError).foregroundStyle(.red) } }
            let groups = CoreReferenceTables.endpointGroups(for: mainnet)
            if groups.count > 1 {
                ForEach(groups, id: \.chainId) { group in section(group.title, chain: group.chainId) }
            } else {
                section(nil, chain: mainnet)
            }
        }
        .overlay { if entries == nil, loadError == nil { ProgressView() } }
        .navigationTitle(mainnet.displayName).inlineNavigationTitle()
        .navigationDestination(item: $editingEntry) { entry in
            AddCustomEndpointView(store: store, editing: entry)
        }
        .toolbar {
            ToolbarItem(placement: .barTrailing) { AddEndpointLink(store: store, chain: chain) }
        }
        .readsEndpointDirectory(store: store, entries: $entries, error: $loadError)
    }

    @ViewBuilder
    private func section(_ title: String?, chain: Chain) -> some View {
        let rows = (entries ?? []).filter { $0.record.chainId == chain }
        if !rows.isEmpty {
            Section {
                ForEach(rows, id: \.record.id) { endpointRow($0) }
                onlyMineToggle(for: chain, hasCustom: rows.contains { !$0.isBuiltIn })
            } header: {
                if let title { Text(title) }
            }
        }
    }

    @ViewBuilder
    private func endpointRow(_ entry: EndpointDirectoryEntry) -> some View {
        if entry.isBuiltIn {
            endpointText(entry)
        } else {
            endpointText(entry)
                .swipeActions {
                    Button(AppLocalization.string("Remove"), systemImage: "trash", role: .destructive) { remove(entry) }
                    Button(AppLocalization.string("Edit"), systemImage: "pencil") { editingEntry = entry }
                }
                .contextMenu {
                    Button(AppLocalization.string("Edit"), systemImage: "pencil") { editingEntry = entry }
                    Button(AppLocalization.string("Remove"), systemImage: "trash", role: .destructive) { remove(entry) }
                }
        }
    }

    private func endpointText(_ entry: EndpointDirectoryEntry) -> some View {
        HStack(alignment: .firstTextBaseline, spacing: SpectraLayout.Space.s) {
            VStack(alignment: .leading, spacing: SpectraLayout.Space.xxs) {
                Text(verbatim: breakableAnywhere(entry.record.endpoint)).font(.subheadline)
                    .accessibilityLabel(Text(verbatim: entry.record.endpoint))
                let tags = [entry.apiName] + entry.record.capabilities.map {
                    AppLocalization.string("endpointCapability.\(endpointCapabilityId(capability: $0))")
                }
                Text(tags.joined(separator: " · ")).font(.footnote).foregroundStyle(.secondary)
            }
            .frame(maxWidth: .infinity, alignment: .leading)
            if !entry.isBuiltIn { SourceLabel(isBuiltIn: false) }
        }
    }

    private func remove(_ entry: EndpointDirectoryEntry) {
        store.updateSetting(.removeCustomEndpoint(chainId: entry.record.chainId, endpoint: entry.record.endpoint))
    }

    /// Only the user's endpoints on one network: offered once there is one to
    /// use, since with none the network would have nothing to ask — or while
    /// it is on, so it can be turned off.
    @ViewBuilder
    private func onlyMineToggle(for chain: Chain, hasCustom: Bool) -> some View {
        if hasCustom || store.appSettings.customEndpointsOnly.contains(chain) {
            Toggle(isOn: Binding(
                get: { store.appSettings.customEndpointsOnly.contains(chain) },
                set: { store.updateSetting(.customEndpointsOnly(chainId: chain, value: $0)) }
            )) {
                Text(AppLocalization.string("Use only my endpoints"))
            }
        }
    }
}

/// The toolbar's way to a new endpoint, on the page's network when it has one.
private struct AddEndpointLink: View {
    let store: AppState
    let chain: Chain?

    var body: some View {
        NavigationLink {
            AddCustomEndpointView(store: store, initialChain: chain)
        } label: { Image(systemName: "plus") }
        .accessibilityLabel(AppLocalization.string("endpoints.addEndpointTitle"))
    }
}

private extension Chain {
    /// A mainnet and its testnets, as the catalog groups their endpoints.
    var endpointNetworks: Set<Chain> {
        Set(CoreReferenceTables.endpointGroups(for: self).map(\.chainId) + [self])
    }
}

private extension View {
    /// Reads core's endpoint directory, again whenever the user's change.
    func readsEndpointDirectory(
        store: AppState, entries: Binding<[EndpointDirectoryEntry]?>, error: Binding<String?>
    ) -> some View {
        task(id: store.appSettings.customEndpoints) {
            do {
                let directory = try await store.bridge.ready().endpointDirectory()
                guard !Task.isCancelled else { return }
                entries.wrappedValue = directory
                error.wrappedValue = nil
            } catch let failure {
                guard !Task.isCancelled else { return }
                error.wrappedValue = userErrorMessage(failure)
            }
        }
    }
}
