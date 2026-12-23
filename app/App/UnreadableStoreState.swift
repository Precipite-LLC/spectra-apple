import Foundation
import SpectraCore

/// The wallets of a store core cannot read, and what the user answers before
/// it is discarded. Without a list there is no reset, since nobody can say
/// what it would delete; and a list that is not complete takes a second
/// question, whose answer alone accepts losing the wallets it lacks.
@MainActor
@Observable
final class UnreadableStoreState {
    enum Question { case reset, unlisted }
    /// The question on screen.
    var question: Question?
    /// `nil` until core has listed the wallets, and where it could not.
    private(set) var listed: UnreadableStore?
    private(set) var error: String?
    private(set) var isDiscarding = false
    @ObservationIgnored private let read: @MainActor () async throws -> UnreadableStore
    /// `nil` once the store is discarded; otherwise why it is not.
    @ObservationIgnored private let discard: @MainActor (_ acceptUnlisted: Bool) async -> String?

    init(
        read: @escaping @MainActor () async throws -> UnreadableStore,
        discard: @escaping @MainActor (_ acceptUnlisted: Bool) async -> String?
    ) {
        self.read = read
        self.discard = discard
    }

    func load() async {
        do {
            listed = try await read()
            error = nil
        } catch {
            listed = nil
            self.error = userErrorMessage(error)
        }
    }

    /// The user said yes to `answered`.
    func confirm(_ answered: Question) async {
        guard let listed, !isDiscarding else { return }
        question = nil
        if answered == .reset, !listed.complete {
            question = .unlisted
            return
        }
        isDiscarding = true
        defer { isDiscarding = false }
        guard let failure = await discard(answered == .unlisted) else { return }
        // Core reads the store again before it deletes anything, so a refusal
        // can mean that the list on screen is no longer the store's.
        await load()
        if self.listed != nil { error = failure }
    }
}
