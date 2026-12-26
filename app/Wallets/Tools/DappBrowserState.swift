import Foundation
import SpectraCore

/// A page's request that waits for the user: core's approval, the request as
/// the page sent it, the origin it came from and the page's promise.
struct DappPendingApproval: Identifiable {
    /// Its place in the order the page asked.
    let id: Int
    let origin: String
    let request: String
    let approval: DappApproval
    /// Called once, by `DappBrowserState`, with core's answer.
    fileprivate let reply: @MainActor (String?, String?) -> Void

    init(
        id: Int, origin: String, request: String, approval: DappApproval,
        reply: @escaping @MainActor (String?, String?) -> Void
    ) {
        self.id = id
        self.origin = origin
        self.request = request
        self.approval = approval
        self.reply = reply
    }
}

/// The dapp browser's side of core's provider. Each call the page's main
/// frame makes goes to core unread, with the origin WebKit reports for the
/// frame; core's answer goes back to the page unread. What core wants
/// approved waits here and is shown one at a time, in the order the page
/// asked.
@MainActor @Observable
final class DappBrowserState {
    let walletId: String
    @ObservationIgnored private let bridge: WalletServiceBridge
    /// The requests waiting for the user; the first is on screen.
    private(set) var approvals: [DappPendingApproval] = []
    @ObservationIgnored private var received = 0
    @ObservationIgnored private var isClosed = false

    init(walletId: String, bridge: WalletServiceBridge) {
        self.walletId = walletId
        self.bridge = bridge
    }

    /// A call from `origin`: core's answer, handed to `reply` as is, or its
    /// approval, queued for the user. Core answers every call it gets, a
    /// refusal included; one that cannot reach it, as when the wallet store
    /// does not open, rejects the page's promise with the reason. Once the
    /// browser has closed, an approval is declined.
    func receive(request: String, origin: String, reply: @escaping @MainActor (String?, String?) -> Void) async {
        received += 1
        let order = received
        let answer: DappReply
        do {
            answer = try await bridge.ready().dappRequest(walletId: walletId, origin: origin, request: request)
        } catch {
            reply(nil, userErrorMessage(error))
            return
        }
        switch answer {
        case .answer(let json):
            reply(json, nil)
        case .approval(let approval):
            guard !isClosed else {
                reply(declineDappRequest(request: request), nil)
                return
            }
            // Core can answer a later request first; it still waits behind
            // the ones the page asked before it, and never moves the one on
            // screen.
            let pending = DappPendingApproval(id: order, origin: origin, request: request, approval: approval, reply: reply)
            let index = approvals.indices.dropFirst().first { approvals[$0].id > order } ?? approvals.endIndex
            approvals.insert(pending, at: index)
        }
    }

    /// Answer `pending` with what the user approved: core reviews the request
    /// again and signs, or connects the page. `digest` is the approval's own,
    /// or that of the Babylon Genesis wallet the user picked. Throws core's
    /// refusal, and the request stays to be declined.
    func approve(_ pending: DappPendingApproval, digest: String, password: String?) async throws {
        let answer = try await bridge.ready().approveDappRequest(
            walletId: walletId, origin: pending.origin, request: pending.request, digest: digest,
            password: password)
        settle(pending, answer: answer)
    }

    /// Answer `pending` that the user declined.
    func decline(_ pending: DappPendingApproval) {
        settle(pending, answer: declineDappRequest(request: pending.request))
    }

    /// The browser is closing: every request still waiting is declined, and
    /// so is one core reviews after this.
    func close() {
        isClosed = true
        let waiting = approvals
        approvals.removeAll()
        for pending in waiting {
            pending.reply(declineDappRequest(request: pending.request), nil)
        }
    }

    /// A request is answered once: one the browser's closing already
    /// declined is not answered again.
    private func settle(_ pending: DappPendingApproval, answer: String) {
        guard let index = approvals.firstIndex(where: { $0.id == pending.id }) else { return }
        approvals.remove(at: index)
        pending.reply(answer, nil)
    }
}
