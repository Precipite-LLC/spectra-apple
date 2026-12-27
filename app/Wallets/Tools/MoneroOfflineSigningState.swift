import Foundation
import SpectraCore

/// One answer of the device that holds a Monero wallet's spend key: the file
/// it read, what core says of it, and the file it gives back. No key lives
/// here, and nothing here outlives the page.
@MainActor
@Observable
final class MoneroOfflineSigningState {
    enum Job: Hashable { case transaction, keyImages }

    var job = Job.transaction {
        didSet { if job != oldValue { start(with: nil) } }
    }
    private(set) var file: ExchangedFile?
    private(set) var review: MoneroOfflineReview?
    private(set) var signed: MoneroOfflineSigned?
    /// The answer waiting for a place to be saved.
    var saving: ExchangedFile?
    var savedName: String?
    var password = ""
    var error: String?
    private(set) var isWorking = false

    /// Whether there is something to answer with the wallet's keys.
    var awaitsKeys: Bool { job == .transaction ? review != nil && signed == nil : file != nil }

    /// Let go of what was read and made, for `file` or for none.
    private func start(with file: ExchangedFile?) {
        self.file = file
        review = nil
        signed = nil
        savedName = nil
        password = ""
        error = nil
    }

    /// Take the file chosen. A transaction core cannot read, or that is not
    /// this wallet's, is let go with the reason.
    func open(_ file: ExchangedFile, review: (Data) async throws -> MoneroOfflineReview) async {
        start(with: file)
        guard job == .transaction else { return }
        await work {
            do {
                self.review = try await review(file.bytes)
            } catch {
                self.file = nil
                throw error
            }
        }
    }

    /// Sign the transaction reviewed, or make the key images asked for.
    func answer(
        authenticate: () async -> String?,
        sign: (Data, String) async throws -> MoneroOfflineSigned,
        keyImages: (Data) async throws -> Data
    ) async {
        guard let file, awaitsKeys, !isWorking else { return }
        await work {
            if let failure = await authenticate() { throw DisplayedError(failure) }
            switch job {
            case .transaction:
                guard let review else { return }
                signed = try await sign(file.bytes, review.reviewDigest)
                saveSigned()
            case .keyImages:
                saving = ExchangedFile(name: "key_images", bytes: try await keyImages(file.bytes))
            }
            password = ""
        }
    }

    func saveSigned() {
        guard let signed else { return }
        saving = ExchangedFile(name: "signed_monero_tx", bytes: signed.file)
    }

    private func work(_ body: () async throws -> Void) async {
        isWorking = true
        defer { isWorking = false }
        error = nil
        do { try await body() } catch { self.error = userErrorMessage(error) }
    }
}
