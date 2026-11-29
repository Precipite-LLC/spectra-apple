import Foundation
import Testing
@testable import Spectra

@MainActor
@Suite(.timeLimit(.minutes(1)))
struct HistoryPagingStateTests {
    /// One page fetch at a time: nothing starts another while one is in
    /// flight, and the flag clears when that fetch ends.
    @Test func onePageFetchRunsAtATime() async {
        let paging = HistoryPagingState()
        paging.adopt(walletsWithMoreHistory: ["a"], walletsWithFailedHistory: ["b"], historyKeptSince: [:])
        #expect(paging.canLoadMore(for: ["a", "b"]))
        #expect(paging.hasFailedHistory(for: ["b"]))
        #expect(!paging.hasFailedHistory(for: ["a"]), "core named no failed read for this wallet")
        #expect(!paging.canLoadMore(for: ["b"]), "core named no page left for this wallet")

        let gate = SuspensionGate<Void>()
        let first = Task { await paging.loadMore(for: ["a"]) { _ in await gate.wait() } }
        await gate.reached()
        #expect(paging.isLoadingMore)
        #expect(!paging.canLoadMore(for: ["a"]))
        await paging.loadMore(for: ["a"]) { _ in Issue.record("a second fetch started beside the first") }

        gate.resume()
        await first.value
        #expect(!paging.isLoadingMore)
        #expect(paging.canLoadMore(for: ["a"]))
    }

    /// The note on where history starts names the latest date among the
    /// wallets in view whose nodes cut it, and none when theirs keep all.
    @Test func historyStartsAtTheLatestCutInView() {
        let paging = HistoryPagingState()
        let earlier = Date(timeIntervalSince1970: 1_790_000_000)
        let later = Date(timeIntervalSince1970: 1_795_000_000)
        paging.adopt(walletsWithMoreHistory: [], walletsWithFailedHistory: [],
                     historyKeptSince: ["a": earlier, "b": later])
        #expect(paging.historyKeptSince(for: ["a", "b", "c"]) == later)
        #expect(paging.historyKeptSince(for: ["a"]) == earlier)
        #expect(paging.historyKeptSince(for: ["c"]) == nil)
    }
}
