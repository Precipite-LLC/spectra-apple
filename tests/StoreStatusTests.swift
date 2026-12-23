import Foundation
import SpectraCore
import Testing
@testable import Spectra

/// The app draws nothing of the wallet until core has said what is stored,
/// and what it says decides between the tabs and the page for unreadable data.
@MainActor
@Suite(.isolatedAppState)
struct StoreStatusTests: IsolatedAppStateSuite {
    /// A device with a wallet never shows the no-wallet welcome on its way
    /// in: the tabs open with the wallets already read.
    @Test func aReadableStoreOpensWithItsWallets() async throws {
        let first = makeState()
        first.beginWalletSetup(chain: .arbitrum, method: .watchAddresses)
        first.walletImport.draft.walletName = "Watched"
        first.walletImport.draft.watchOnlyInput = "0x000000000000000000000000000000000000dead"
        await first.importWallet()
        try #require(first.walletImport.error == nil)
        await first.stateCommands.awaitPending()

        let relaunched = makeState()
        #expect(relaunched.storeStatus == .opening)
        #expect(relaunched.wallets.isEmpty)
        await relaunched.reloadCoreProjections()
        #expect(relaunched.storeStatus == .open)
        #expect(relaunched.wallets.map(\.name) == ["Watched"])
    }

    /// A file that is not a database is unreadable, not merely failing, so
    /// the app offers the one way out instead of an empty wallet list; and
    /// the file stays as it was. The trait does not know this state, so the
    /// test waits for the log it queued, whose write opens the store again,
    /// before the directory goes: opened once the file is gone, core would
    /// make a new store there.
    @Test func dataCoreCannotReadIsUnreadable() async throws {
        let path = directory.appendingPathComponent("garbage.sqlite")
        let garbage = Data("this is not a database".utf8)
        try garbage.write(to: path)
        let service = try WalletService(endpoints: [])
        service.setSecretStore(store: TestSecretStore())
        let state = AppState(bridge: WalletServiceBridge(databasePath: path.path, service: service), startServices: false)
        await state.reloadCoreProjections()
        #expect(state.storeStatus == .unreadable)
        #expect(state.wallets.isEmpty)
        await state.diagnostics.flushPendingPersistence()
        #expect(try Data(contentsOf: path) == garbage)
    }

    /// Core is told that losing unlisted wallets is accepted only by the
    /// answer to the question that says so, which follows the reset's own.
    @Test func aListThatIsNotCompleteTakesASecondConfirmation() async {
        for complete in [true, false] {
            var accepted: [Bool] = []
            let state = UnreadableStoreState(
                read: { UnreadableStore(wallets: [], complete: complete) },
                discard: {
                    accepted.append($0)
                    return nil
                })
            await state.confirm(.reset)
            #expect(accepted.isEmpty, "nothing is discarded before the wallets are listed")
            await state.load()
            await state.confirm(.reset)
            #expect(accepted == (complete ? [false] : []))
            #expect(state.question == (complete ? nil : .unlisted))
            guard !complete else { continue }
            await state.confirm(.unlisted)
            #expect(accepted == [true])
            #expect(state.question == nil)
        }
    }

    /// Where the wallets cannot be listed, or no longer can after a refused
    /// reset, nothing is discarded.
    @Test func aListingThatFailsOffersNoReset() async {
        var isListed = true
        var discards = 0
        let state = UnreadableStoreState(
            read: {
                guard isListed else { throw DisplayedError("locked") }
                return UnreadableStore(wallets: [], complete: true)
            },
            discard: { _ in
                discards += 1
                return "refused"
            })
        await state.load()
        await state.confirm(.reset)
        #expect(state.listed != nil && state.error == "refused")
        isListed = false
        await state.confirm(.reset)
        #expect(discards == 2)
        #expect(state.listed == nil && state.error == "locked")
        await state.confirm(.reset)
        #expect(discards == 2)
    }
}
