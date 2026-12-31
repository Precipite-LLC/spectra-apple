import SpectraCore
import SwiftUI
import Testing

@testable import Spectra

/// Each page that shows a secret a scammer asks for draws it covered, under
/// the warning that no one from Spectra asks for it.
@MainActor
@Suite(.isolatedAppState, .serialized)
struct SpendingSecretTests: IsolatedAppStateSuite {
    /// The published BIP-39 test phrase, which is nobody's wallet.
    private static let phrase = Array(repeating: "abandon", count: 11) + ["about"]
    private static let key = "4c0883a69102937d6231471b5dbb6204fe5129617082792ae468d01a3f362318"
    private static let format = WalletSecretFormatNote(format: .hexSecret32, note: "32-byte key in hex")

    private func show(_ view: some View, named name: String) async throws {
        let window = try RenderWindow()
        defer { window.close() }
        window.show(view.frame(width: RenderWindow.phoneSize.width, height: RenderWindow.phoneSize.height))
        try await Task.sleep(for: .milliseconds(300))
        window.layout()
        try window.record(named: name)
    }

    @Test func eachSecretIsWarnedOfByItsOwnName() {
        let titles = SpendingSecret.allCases.map(\.warningTitle)
        #expect(Set(titles).count == SpendingSecret.allCases.count)
        #expect(titles.allSatisfy { !$0.hasPrefix("secret.") }, "a title is a sentence, not its key")
        #expect(SpendingSecret.allCases.allSatisfy { !$0.warningDetail.hasPrefix("secret.") })
        let spending: [WalletKeyKind] = [.privateKey, .moneroSpendKey]
        let watching: [WalletKeyKind] = [.moneroViewKey, .accountPublicKey, .zcashViewingKey]
        #expect(spending.allSatisfy(\.spends) && !watching.contains(where: \.spends))
    }

    @Test func aRevealedPhraseOrPassphraseIsDrawnCovered() async throws {
        try await show(
            RecoveryRevealSheet(revealed: .phrase(Self.phrase.joined(separator: " "), hasPassphrase: true), done: {}) { EmptyView() },
            named: "Seed phrase")
        try await show(
            RecoveryRevealSheet(revealed: .passphrase(" two words ", hmacKey: "custom"), done: {}) { EmptyView() },
            named: "Passphrase")
    }

    @Test func aKeyThatSpendsIsDrawnCoveredAndOneThatWatchesIsNot() async throws {
        try await show(
            WalletKeyRevealSheet(export: WalletKeyExport(kind: .privateKey, format: Self.format, value: Self.key), done: {}),
            named: "Private key")
        try await show(
            WalletKeyRevealSheet(export: WalletKeyExport(kind: .moneroViewKey, format: Self.format, value: Self.key), done: {}),
            named: "View key")
    }

    /// Setup warns of nothing, and still covers the new phrase.
    @Test func theSetupPagesAreDrawn() async throws {
        for (method, name) in [
            (WalletSetupMethod.createPhrase, "New phrase"), (.importPhrase, "Import phrase"), (.importPrivateKey, "Import key"),
        ] {
            let draft = WalletImportDraft()
            draft.configure(chain: .solana, method: method)
            try await show(NavigationStack { SetupView(store: makeState(), draft: draft) }, named: name)
            if method != .importPrivateKey {
                draft.overridePassphrase = "two words"
                try await show(NavigationStack { WalletDerivationOptionsView(draft: draft) }, named: "\(name), advanced")
            }
        }
    }
}
