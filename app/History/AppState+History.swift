import Foundation
import SpectraCore

extension AppState {
    func loadMoreOnChainHistory(for walletIds: Set<String>) async {
        await historyPaging.loadMore(for: walletIds) {
            await self.adoptHistoryRefresh(scope: .wallets(walletIds: Array($0)), loadMore: true)
        }
    }
    func refreshHistory(chain: Chain) async {
        await adoptHistoryRefresh(scope: .chains(chains: [chain]))
    }
    /// Run a history refresh and adopt what it changed.
    ///
    /// Core records the run's diagnostics rows and the chain's health itself;
    /// this re-reads them.
    private func adoptHistoryRefresh(scope: HistoryRefreshScope, loadMore: Bool = false) async {
        do {
            _ = try await self.bridge.ready().refreshHistory(
                scope: scope, loadMore: loadMore, limit: nil, intervalSecs: 0)
            chainDiagnosticsState.diagnosticsRevision &+= 1
            await diagnostics.loadFromSQLite()
            // A run changes which wallets have more history, or failed to read
            // it, even when it stores no record.
            await refreshTransactionProjection()
        } catch {
            appendOperationalLog(category: "History", message: String(describing: error))
        }
    }
    @discardableResult
    func performUserInitiatedRefresh(forChain chain: Chain) async -> Bool {
        await performCoreRefresh(.chain(chainId: chain))
    }
}
