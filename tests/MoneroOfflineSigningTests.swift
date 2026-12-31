import Foundation
import SpectraCore
import SwiftUI
import Testing

@testable import Spectra

/// Both ends of a Monero send that another device signs: what the device with
/// the spend key reads, answers and lets go of, and what each page shows.
@MainActor
@Suite(.isolatedAppState, .serialized)
struct MoneroOfflineSigningTests: IsolatedAppStateSuite {
    private static let password = "correct horse battery"

    private func importWallet(
        _ store: AppState, _ name: String, _ kind: WalletImportKind, privateKey: String? = nil, password: String? = nil
    ) async throws -> WalletState {
        let outcome = try await store.bridge.ready().importWallets(commit: WalletImportCommit(
            password: password, request: WalletImportRequest(walletName: name, chain: .monero, kind: kind),
            derivationPath: nil, derivationOverrides: WalletDerivationOverrides(passphrase: nil, hmacKey: nil),
            seedPhrase: nil, privateKey: privateKey, restoreHeight: 0, namedAccount: nil, tonWalletVersion: nil,
            upgradeWalletId: nil))
        await store.rebuildWalletDerivedStateFromCore()
        return try #require(outcome.wallets.first)
    }

    /// The wallet that holds the spend key, under a password.
    private func coldWallet(_ store: AppState) async throws -> WalletState {
        try await importWallet(
            store, "Cold", .privateKey, privateKey: MoneroOfflineFiles.spendKey, password: Self.password)
    }

    private func viewOnlyWallet(_ store: AppState) async throws -> WalletState {
        try await importWallet(
            store, "Watch",
            .watchViewKey(address: MoneroOfflineFiles.address, viewKey: MoneroOfflineFiles.viewKey))
    }

    private func open(
        _ bytes: Data, in signing: MoneroOfflineSigningState, _ store: AppState, _ wallet: WalletState
    ) async {
        await signing.open(ExchangedFile(name: "chosen", bytes: bytes)) {
            try await store.bridge.ready().reviewMoneroUnsigned(walletId: wallet.id, file: $0)
        }
    }

    private func answer(
        _ signing: MoneroOfflineSigningState, _ store: AppState, _ wallet: WalletState, password: String
    ) async {
        await signing.answer(
            authenticate: { nil },
            sign: {
                try await store.bridge.ready().signMoneroUnsigned(
                    walletId: wallet.id, file: $0, reviewDigest: $1, password: password)
            },
            keyImages: {
                try await store.bridge.ready().exportMoneroKeyImages(
                    walletId: wallet.id, outputs: $0, password: password)
            })
    }

    /// The official wallet's unsigned transaction, reviewed and signed by core
    /// behind the page's own state: a wrong password leaves it to be signed.
    @Test func anOfficialUnsignedTransactionIsReviewedAndSigned() async throws {
        let store = makeState()
        let wallet = try await coldWallet(store)
        let signing = MoneroOfflineSigningState()
        await open(MoneroOfflineFiles.unsigned, in: signing, store, wallet)
        let transaction = try #require(signing.review?.transactions.first)
        #expect(transaction.payments.map(\.amount) == ["0.7", "0.05"])
        #expect(transaction.fee == "0.0026328")
        #expect(signing.awaitsKeys && signing.error == nil)

        await answer(signing, store, wallet, password: "another password")
        #expect(signing.error != nil && signing.signed == nil && signing.saving == nil)
        #expect(signing.awaitsKeys)

        await answer(signing, store, wallet, password: Self.password)
        #expect(signing.error == nil && !signing.awaitsKeys)
        #expect(signing.signed?.transactions.count == 1)
        #expect(signing.saving?.name == "signed_monero_tx")
        #expect(signing.saving?.bytes.starts(with: Data("Monero signed tx set".utf8)) == true)
    }

    @Test func officialOutputsAreAnsweredWithTheirKeyImages() async throws {
        let store = makeState()
        let wallet = try await coldWallet(store)
        let signing = MoneroOfflineSigningState()
        signing.job = .keyImages
        await open(MoneroOfflineFiles.outputs, in: signing, store, wallet)
        #expect(signing.review == nil && signing.awaitsKeys)
        await answer(signing, store, wallet, password: Self.password)
        #expect(signing.error == nil)
        #expect(signing.saving?.name == "key_images")
        #expect(signing.saving?.bytes.starts(with: Data("Monero key image export".utf8)) == true)
    }

    /// A file core cannot read leaves nothing to sign, and says why.
    @Test func anotherKindOfFileIsLetGoWithTheReason() async throws {
        let store = makeState()
        let wallet = try await coldWallet(store)
        let signing = MoneroOfflineSigningState()
        await open(MoneroOfflineFiles.outputs, in: signing, store, wallet)
        #expect(signing.file == nil && signing.review == nil && !signing.awaitsKeys)
        #expect(signing.error?.isEmpty == false)
        await answer(signing, store, wallet, password: Self.password)
        #expect(signing.signed == nil && signing.saving == nil)
    }

    /// The next file, and the other job, start with nothing of the last one.
    @Test func whatWasReadAndSignedDoesNotOutliveItsFile() async {
        let signing = MoneroOfflineSigningState()
        for leave in [
            { await signing.open(ExchangedFile(name: "next", bytes: Data([3]))) { _ in Self.review } },
            { signing.job = .keyImages },
        ] as [() async -> Void] {
            signing.job = .transaction
            await signed(signing)
            signing.savedName = "signed_monero_tx"
            await leave()
            #expect(signing.signed == nil && signing.savedName == nil && signing.password.isEmpty)
            #expect(signing.file?.name != "unsigned_monero_tx")
        }
        #expect(signing.file == nil && signing.review == nil)
    }

    @Test func nothingIsSignedUntilTheDeviceOwnerAnswers() async {
        let signing = MoneroOfflineSigningState()
        await signing.open(ExchangedFile(name: "unsigned_monero_tx", bytes: Data([1]))) { _ in Self.review }
        await signing.answer(
            authenticate: { "Not authenticated" },
            sign: { _, _ in
                Issue.record("A declined signature is not made")
                return Self.signature
            },
            keyImages: { _ in Data() })
        #expect(signing.error == "Not authenticated")
        #expect(signing.awaitsKeys && signing.saving == nil)
    }

    /// The device that signs: nothing chosen, the review, and what it made
    /// with where it was saved.
    @Test func theSigningPageDrawsEachOfItsStates() async throws {
        let store = makeState()
        let wallet = WalletState(
            name: "Cold", chainId: .monero, address: MoneroOfflineFiles.address,
            signing: .privateKey(passwordProtected: true))
        let signing = MoneroOfflineSigningState()
        let page = MoneroOfflineSigningView(store: store, wallet: wallet, signing: signing)
        try await show(page, named: "Offline signing, no file")
        await signing.open(ExchangedFile(name: "unsigned_monero_tx", bytes: Data([1]))) { _ in Self.review }
        try await show(page, named: "Offline signing, review", height: 1130)
        await signed(signing)
        signing.savedName = "signed_monero_tx"
        try await show(page, named: "Offline signing, signed", height: 1330)
    }

    /// The view-only wallet: core offers it Send and the exchange of key
    /// images, and its send asks for a file in place of a password.
    @Test func theViewOnlyWalletIsOfferedWhatAnotherDeviceCompletes() async throws {
        let store = makeState()
        let wallet = try await viewOnlyWallet(store)
        let offers = try await store.bridge.ready().walletActions(walletId: wallet.id).actions
        #expect(offers.contains { $0.action == .send })
        #expect(offers.contains { $0.action == .importKeyImages })
        #expect(!offers.contains { $0.action == .signOffline })
        try await show(MoneroKeyImagesView(store: store, wallet: wallet), named: "Key images")

        let progress = SendProgress.staged(Self.unsigned(wallet), next: .signOffline)
        store.sendFlow.session.progress = progress
        try await show(
            ScrollView {
                VStack(alignment: .leading, spacing: SpectraLayout.sectionSpacing) {
                    SendStagesView(store: store, progress: progress)
                    SendOfflineSigningCard(flow: store.sendFlow)
                }.spectraScreenPadding()
            },
            named: "Send signed on another device", height: 1450)
    }

    private func signed(_ signing: MoneroOfflineSigningState) async {
        await signing.open(ExchangedFile(name: "unsigned_monero_tx", bytes: Data([1]))) { _ in Self.review }
        await signing.answer(
            authenticate: { nil },
            sign: { file, digest in
                #expect(file == Data([1]) && digest == "digest")
                return Self.signature
            },
            keyImages: { _ in Data() })
        #expect(signing.saving?.bytes == Self.signature.file)
        // The dialog that saves it is the system's own.
        signing.saving = nil
    }

    private func show(_ view: some View, named name: String, height: CGFloat = RenderWindow.phoneSize.height) async throws {
        let size = CGSize(width: RenderWindow.phoneSize.width, height: height)
        let window = try RenderWindow(size: size)
        defer { window.close() }
        window.show(NavigationStack { view }.frame(width: size.width, height: size.height))
        try await Task.sleep(for: .milliseconds(300))
        window.layout()
        try window.record(named: name)
    }

    private static let recipient =
        "43FiKNYz1KRJX4Vw5NhCEMYNRXqujzWB2WYaX3AqEAB5LyNZHGvRFYGRTSj6t8y7KXW2yUpiEcU8EXzAzJUBtMVyGDJEqiT"

    private static let review = MoneroOfflineReview(reviewDigest: "digest", transactions: [
        MoneroOfflineTransaction(
            account: 0, payments: [SendPayment(address: recipient, amount: "0.05", memo: nil)],
            fee: "0.0026328", change: "2.2473672")
    ])

    private static let signature = MoneroOfflineSigned(
        file: Data([2]),
        transactions: [
            MoneroOfflineSignature(
                txid: String(repeating: "e42f2458", count: 8), txKey: String(repeating: "1c3a920a", count: 8))
        ])

    private static func unsigned(_ wallet: WalletState) -> SendArtifact {
        SendArtifact(
            id: "offline", revision: 1, stage: .prepared, walletId: wallet.id, chainId: .monero,
            sender: MoneroOfflineFiles.address, recipient: recipient, memo: nil, amount: "0.05", additionalPayments: [],
            asset: "XMR", symbol: "XMR", staking: nil, operation: nil, createdAt: 0, reviewDigest: "digest",
            review: SendArtifactReview(
                warnings: [], staking: nil, transferTerms: nil,
                networkFee: NetworkFee(amount: "0.0026328", bound: .estimate, value: nil)),
            preparedFields: [], signingPayloadHex: "", signedPayload: nil, transactionHash: nil, attempts: [],
            selectedEndpoints: [])
    }
}
