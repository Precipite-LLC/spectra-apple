import SpectraCore
import SwiftUI

struct EndpointCatalogSettingsView: View {
    let store: AppState
    /// The one network the page lists, when it opens for one: a notice about
    /// that network's reads leads here.
    var chain: Chain? = nil
    /// `nil` until the directory is first read.
    @State private var entries: [EndpointDirectoryEntry]?
    @State private var loadError: String?
    @State private var sourceFilter: SourceFilter = .all
    @State private var searchText = ""
    @State private var editingEntry: EndpointDirectoryEntry?

    private var query: String { searchText.trimmingCharacters(in: .whitespacesAndNewlines) }
    /// Each mainnet with its testnets, as the catalog groups them.
    private func networks(of section: Chain) -> Set<Chain> {
        Set(CoreReferenceTables.endpointGroups(for: section).map(\.chainId) + [section])
    }
    private var endpointSections: [Chain] {
        Chain.mainnets.filter { section in
            (chain.map { networks(of: section).contains($0) } ?? true) && !visibleEntries(for: section).isEmpty
        }
    }
    /// A section's entries the filter keeps: all of them when the search
    /// names its network, as the chain pickers match one, else those whose
    /// address holds the search.
    private func visibleEntries(for section: Chain) -> [EndpointDirectoryEntry] {
        let chains = networks(of: section)
        let named = query.isEmpty || chains.contains { chainMatchesSearch(chain: $0, query: query) }
        return (entries ?? []).filter {
            chains.contains($0.record.chainId) && sourceFilter.admits(isBuiltIn: $0.isBuiltIn)
                && (named || $0.record.endpoint.localizedCaseInsensitiveContains(query))
        }
    }
    /// A custom endpoint can be edited or removed by a swipe or from its
    /// menu; a built-in one is the catalog's.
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
    private func remove(_ entry: EndpointDirectoryEntry) {
        store.updateSetting(.removeCustomEndpoint(chainId: entry.record.chainId, endpoint: entry.record.endpoint))
    }
    /// Only the user's endpoints on one network: offered once there is one to
    /// use, since with none the network would have nothing to ask — or while
    /// it is on, so it can be turned off.
    @ViewBuilder
    private func onlyMineToggle(for chain: Chain) -> some View {
        if store.appSettings.customEndpointsOnly.contains(chain)
            || (entries ?? []).contains(where: { !$0.isBuiltIn && $0.record.chainId == chain })
        {
            Toggle(isOn: Binding(
                get: { store.appSettings.customEndpointsOnly.contains(chain) },
                set: { store.updateSetting(.customEndpointsOnly(chainId: chain, value: $0)) }
            )) {
                Text(AppLocalization.string("Use only my endpoints")).font(.subheadline)
            }
        }
    }
    private func endpointText(_ entry: EndpointDirectoryEntry) -> some View {
        VStack(alignment: .leading, spacing: SpectraLayout.Space.xxs) {
            Text(entry.record.endpoint).font(.caption.monospaced()).textSelection(.enabled).lineLimit(3)
            let tags = [entry.apiName] + entry.record.capabilities.map {
                AppLocalization.string("endpointCapability.\(endpointCapabilityId(capability: $0))")
            }
            Text(tags.joined(separator: " · ")).font(.caption2).foregroundStyle(.secondary)
            SourceLabel(isBuiltIn: entry.isBuiltIn)
        }
    }
    var body: some View {
        let sections = endpointSections
        Form {
            if let loadError { Section { Text(loadError).foregroundStyle(.red) } }
            ForEach(sections) { section in
                Section(section.displayName) {
                    let rows = visibleEntries(for: section)
                    let groups = CoreReferenceTables.endpointGroups(for: section)
                    if groups.count > 1 {
                        ForEach(groups, id: \.chainId) { group in
                            let groupRows = rows.filter { $0.record.chainId == group.chainId }
                            if !groupRows.isEmpty {
                                Text(group.title).font(.subheadline.weight(.semibold))
                                ForEach(groupRows, id: \.record.id) { endpointRow($0) }
                                onlyMineToggle(for: group.chainId)
                            }
                        }
                    } else {
                        ForEach(rows, id: \.record.id) { endpointRow($0) }
                        onlyMineToggle(for: section)
                    }
                }
            }
        }
        .overlay {
            if entries == nil, loadError == nil {
                ProgressView()
            } else if entries != nil, sections.isEmpty {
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
        .navigationDestination(item: $editingEntry) { entry in
            AddCustomEndpointView(store: store, editing: entry)
        }
        .toolbar {
            ToolbarItem(placement: .barTrailing) {
                NavigationLink {
                    AddCustomEndpointView(store: store, initialChain: chain)
                } label: { Image(systemName: "plus") }
                .accessibilityLabel(AppLocalization.string("endpoints.addEndpointTitle"))
            }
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
        }
        .task(id: store.appSettings.customEndpoints) {
            do {
                let directory = try await store.bridge.ready().endpointDirectory()
                guard !Task.isCancelled else { return }
                entries = directory
                loadError = nil
            } catch {
                guard !Task.isCancelled else { return }
                loadError = userErrorMessage(error)
            }
        }
    }
}
