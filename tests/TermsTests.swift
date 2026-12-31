import Foundation
import SpectraCore
import SwiftUI
import Testing

@testable import Spectra

/// The terms of use stand before the app until core has their acceptance.
@MainActor
@Suite(.isolatedAppState, .serialized)
struct TermsTests: IsolatedAppStateSuite {
    private func show(_ view: some View, named name: String) async throws {
        let window = try RenderWindow()
        defer { window.close() }
        window.show(view.frame(width: RenderWindow.phoneSize.width, height: RenderWindow.phoneSize.height))
        try await Task.sleep(for: .milliseconds(400))
        window.layout()
        try window.record(named: name)
    }

    @Test func theAppAsksUntilTheTermsAreAcceptedAndNotAfter() async throws {
        let state = makeState()
        await state.reloadCoreProjections()
        #expect(state.storeStatus == .open && state.asksForTerms)
        try await show(ContentView(store: state), named: "Terms, first launch")

        try await state.stateCommands.apply(.acceptTerms)
        #expect(!state.asksForTerms)

        let relaunched = makeState()
        await relaunched.reloadCoreProjections()
        #expect(relaunched.storeStatus == .open && !relaunched.asksForTerms)
    }

    /// Whoever declines a new version leaves with their phrases and keys: the
    /// page offers them once there is a wallet that has one.
    @Test func aDeclineIsOfferedTheWalletsSecrets() async throws {
        let state = makeState()
        var snapshot = try await bridge.ready().portfolioSnapshot()
        snapshot.wallets = [
            WalletState(name: "Main Wallet", chainId: .ethereum, signing: .privateKey(passwordProtected: false)),
            WalletState(name: "Watched", chainId: .bitcoin)
        ]
        state.applyPortfolioSnapshot(snapshot)
        let page = TermsAcceptanceView(store: state)
        #expect(page.exportableWallets.map(\.name) == ["Main Wallet"])
        try await show(page, named: "Terms, with a wallet")
    }

    /// The statement is accepted by its link: without one, nobody could read
    /// what they agree to.
    @Test func theStatementLinksToTheTermsAndNothingElse() {
        let links = TermsAcceptanceView.agreement.runs.compactMap(\.link)
        #expect(links == [TermsAcceptanceView.termsURL].compactMap(\.self))
        #expect(links.first?.absoluteString.hasPrefix("https://spectrawallet.org/terms/") == true)
    }
}
