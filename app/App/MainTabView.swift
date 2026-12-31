import SwiftUI

struct MainTabView: View {
    @Bindable var store: AppState
    var body: some View {
        #if os(macOS)
            // A Mac's tabs are a sidebar; the window is wide enough for one.
            if #available(macOS 15, *) {
                TabView(selection: $store.selectedMainTab) {
                    Tab(AppLocalization.string("Home"), systemImage: "chart.pie.fill", value: MainAppTab.home) {
                        DashboardView(store: store)
                    }
                    Tab(AppLocalization.string("History"), systemImage: "clock.arrow.circlepath", value: MainAppTab.history) {
                        HistoryView(store: store)
                    }
                    .badge(Int(store.pendingTransactionCount))
                    Tab(AppLocalization.string("Settings"), systemImage: "gearshape.fill", value: MainAppTab.settings) {
                        SettingsView(store: store)
                    }
                }
                .tabViewStyle(.sidebarAdaptable)
            } else {
                sidebar
            }
        #else
            TabView(selection: $store.selectedMainTab) {
                DashboardView(store: store)
                    .tabItem { Label(AppLocalization.string("Home"), systemImage: "chart.pie.fill") }
                    .tag(MainAppTab.home)
                // A send still waiting on its network is worth a glance from
                // any tab; zero shows no badge.
                HistoryView(store: store)
                    .tabItem { Label(AppLocalization.string("History"), systemImage: "clock.arrow.circlepath") }
                    .tag(MainAppTab.history)
                    .badge(Int(store.pendingTransactionCount))
                SettingsView(store: store)
                    .tabItem { Label(AppLocalization.string("Settings"), systemImage: "gearshape.fill") }
                    .tag(MainAppTab.settings)
            }
        #endif
    }

    #if os(macOS)
        /// The same sidebar on macOS 14, whose tab view has none. A page starts
        /// over each time it is chosen.
        private var sidebar: some View {
            NavigationSplitView {
                List(selection: $store.selectedMainTab) {
                    Label(AppLocalization.string("Home"), systemImage: "chart.pie.fill").tag(MainAppTab.home)
                    Label(AppLocalization.string("History"), systemImage: "clock.arrow.circlepath")
                        .badge(Int(store.pendingTransactionCount)).tag(MainAppTab.history)
                    Label(AppLocalization.string("Settings"), systemImage: "gearshape.fill").tag(MainAppTab.settings)
                }
            } detail: {
                switch store.selectedMainTab {
                case .home: DashboardView(store: store)
                case .history: HistoryView(store: store)
                case .settings: SettingsView(store: store)
                }
            }
        }
    #endif
}
