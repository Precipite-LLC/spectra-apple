import Foundation

/// Paging through on-chain history: which wallets core says have pages left,
/// which failed to read it, which its network's nodes cut short, and whether
/// a page is being fetched.
///
/// Core owns the cursors and the stored history; this holds what the history
/// screen's "Load more" button, its read failure and its note on where
/// history starts read.
@MainActor
@Observable
final class HistoryPagingState {
    /// Wallets whose chain history has pages left, from core's transaction snapshot.
    private(set) var walletsWithMoreHistory: Set<String> = []
    /// Wallets whose last history read failed, from the same snapshot.
    private(set) var walletsWithFailedHistory: Set<String> = []
    /// Wallets whose network's nodes no longer keep some of their older
    /// history, with when what they keep starts, from the same snapshot.
    private(set) var historyKeptSince: [String: Date] = [:]
    private(set) var isLoadingMore = false

    /// The only writer of what core says, called with each transaction snapshot.
    func adopt(walletsWithMoreHistory: Set<String>, walletsWithFailedHistory: Set<String>,
               historyKeptSince: [String: Date]) {
        if self.walletsWithMoreHistory != walletsWithMoreHistory { self.walletsWithMoreHistory = walletsWithMoreHistory }
        if self.walletsWithFailedHistory != walletsWithFailedHistory { self.walletsWithFailedHistory = walletsWithFailedHistory }
        if self.historyKeptSince != historyKeptSince { self.historyKeptSince = historyKeptSince }
    }

    func canLoadMore(for walletIds: Set<String>) -> Bool {
        !isLoadingMore && !walletIds.isDisjoint(with: walletsWithMoreHistory)
    }

    func hasFailedHistory(for walletIds: Set<String>) -> Bool {
        !walletIds.isDisjoint(with: walletsWithFailedHistory)
    }

    /// The latest date before which some of `walletIds`' history is not
    /// kept, or nil when the nodes keep all of it.
    func historyKeptSince(for walletIds: Set<String>) -> Date? {
        walletIds.compactMap { historyKeptSince[$0] }.max()
    }

    /// Fetch the next page for `walletIds` through `fetch`, one fetch at a time.
    func loadMore(for walletIds: Set<String>, fetch: (Set<String>) async -> Void) async {
        guard !isLoadingMore, !walletIds.isEmpty else { return }
        isLoadingMore = true
        defer { isLoadingMore = false }
        await fetch(walletIds)
    }
}
