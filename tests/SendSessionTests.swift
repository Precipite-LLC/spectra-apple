import Foundation
import SpectraCore
import Testing
@testable import Spectra

@MainActor
@Suite(.isolatedAppState, .timeLimit(.minutes(1)))
struct SendSessionTests: IsolatedAppStateSuite {
    private func artifact(_ id: String, stage: SendStage = .prepared) -> SendArtifact {
        SendArtifact(id: id, revision: 0, stage: stage, walletId: "wallet", chainId: .ethereum,
            sender: "sender", recipient: "recipient", memo: nil, amount: "1.000000000000000001", additionalPayments: [], asset: "ETH", symbol: "ETH", staking: nil, operation: nil,
            createdAt: 0, reviewDigest: "digest-\(id)",
            review: SendArtifactReview(warnings: [.risk(warning: .newAddress), .ownAddress], staking: nil, transferTerms: nil),
            preparedFields: [PreparedField(name: "nonce", value: "7")], signingPayloadHex: "", signedPayload: nil,
            transactionHash: nil, attempts: [], selectedEndpoints: [])
    }

    /// A session whose core answers every artifact with the step its stage
    /// and submissions reach first.
    private func makeSession() -> SendSession {
        SendSession(progress: { .staged($0) })
    }

    @Test func lateEndpointResponseCannotMixTwoResumedArtifacts() async {
        let session = makeSession()
        let oldGate = SuspensionGate<[String]>()
        let newGate = SuspensionGate<[String]>()
        let old = Task {
            await session.load(operation: .resume, prepare: { self.artifact("old") },
                endpoints: { _ in await oldGate.wait() })
        }
        await oldGate.reached()
        #expect(session.artifact == nil, "Do not expose an artifact before its endpoints arrive")
        session.reset()
        let current = Task {
            await session.load(operation: .resume, prepare: { self.artifact("new") },
                endpoints: { _ in await newGate.wait() })
        }
        await newGate.reached()
        oldGate.resume(["old-node"])
        let oldAdopted = await old.value
        #expect(!oldAdopted)
        #expect(session.operation == .resume, "Old cleanup must not clear the new request's busy state")
        newGate.resume(["new-node"])
        let adopted = await current.value
        #expect(adopted)
        #expect(session.artifact?.id == "new")
        #expect(session.endpoints == ["new-node"])
        #expect(session.operation == nil)
    }

    @Test func closingDuringAuthenticationNeverCallsSigner() async {
        let session = makeSession()
        session.progress = .staged(artifact("old"))
        let authentication = SuspensionGate<String?>()
        var signed = false
        let work = Task {
            await session.sign(password: nil, authenticate: { await authentication.wait() }, sign: { _, _, _ in
                signed = true
                return self.artifact("old", stage: .signed)
            })
        }
        await authentication.reached()
        session.reset()
        session.progress = .staged(artifact("new"))
        authentication.resume(nil)
        await work.value
        #expect(!signed)
        #expect(session.artifact?.id == "new")
        #expect(session.error == nil)
    }

    @Test func closedBuildFailureCannotOverwriteNewSessionError() async {
        let session = makeSession()
        let gate = SuspensionGate<Bool>()
        let work = Task {
            await session.load(operation: .build, prepare: {
                _ = await gate.wait()
                throw NSError(domain: "obsolete", code: 1)
            }, endpoints: { _ in Issue.record("Failed builds have no endpoints"); return [] })
        }
        await gate.reached()
        session.reset()
        session.error = "current error"
        gate.resume(true)
        let adopted = await work.value
        #expect(!adopted)
        #expect(session.error == "current error")
        #expect(session.artifact == nil)
    }

    @Test func broadcastCompletionAfterCloseStillReturnsCommittedResultWithoutReopeningArtifact() async {
        let session = makeSession()
        session.progress = .staged(artifact("old", stage: .signed))
        session.endpoints = ["selected", "unselected"]
        session.selectedEndpoints = ["selected"]
        let gate = SuspensionGate<Bool>()
        let work = Task {
            await session.broadcast { id, endpoints in
                #expect(id == "old")
                #expect(endpoints == ["selected"])
                _ = await gate.wait()
                return self.artifact("old", stage: .signed)
            }
        }
        await gate.reached()
        session.reset()
        session.progress = .staged(artifact("new"))
        session.error = "New session error"
        gate.resume(true)
        let result = await work.value
        #expect(result?.id == "old", "Application completion must run even after the composer closes")
        #expect(session.artifact?.id == "new")
        #expect(session.error == "New session error")
    }

    @Test func broadcastCompletionRefreshesApplicationAfterComposerIsReplaced() async {
        let store = makeState()
        store.sendFlow.session.progress = .staged(artifact("old", stage: .signed))
        let gate = SuspensionGate<Bool>()
        let work = Task {
            guard let result = await store.sendFlow.session.broadcast(submit: { _, _ in
                _ = await gate.wait()
                return self.artifact("old", stage: .signed)
            }) else { return }
            await store.handleBroadcastCompletion(result)
        }
        await gate.reached()
        store.sendFlow.reset()
        store.sendFlow.session.progress = .staged(artifact("new"))
        let before = store.transactionSnapshotRevision
        gate.resume(true)
        await work.value
        // The completion re-read core's history although its composer is gone,
        // and left the composer that replaced it alone.
        #expect(store.transactionSnapshotRevision > before)
        #expect(store.sendFlow.session.artifact?.id == "new")
    }

    /// A step core does not allow is not taken, whatever the artifact's stage.
    @Test func onlyCoresNextStepRuns() async {
        let session = makeSession()
        session.progress = .staged(artifact("done", stage: .signed), next: .done)
        let submitted = await session.broadcast { _, _ in
            Issue.record("A finished send is not submitted again")
            return self.artifact("done", stage: .signed)
        }
        #expect(submitted == nil)
        session.progress = .staged(artifact("signed", stage: .signed), next: .broadcast)
        await session.sign(password: nil, authenticate: { nil }, sign: { _, _, _ in
            Issue.record("A signed send is not signed again")
            return self.artifact("signed", stage: .signed)
        })
        #expect(session.artifact?.id == "signed")
    }

    /// A send another device signs is taken back signed, and no other is.
    @Test func aSignedFileIsTakenOnlyForASendAnotherDeviceSigns() async {
        let session = makeSession()
        session.progress = .staged(artifact("send"), next: .sign)
        await session.takeSigned { _ in
            Issue.record("A send this device signs takes no signed file")
            return self.artifact("send", stage: .signed)
        }
        session.progress = .staged(artifact("send"), next: .signOffline)
        await session.takeSigned { id in
            #expect(id == "send")
            return self.artifact("send", stage: .signed)
        }
        #expect(session.progress?.next == .broadcast)
        #expect(session.error == nil && !session.isBusy)
    }

    /// A file core refuses leaves the send waiting for the right one; one read
    /// after the composer closed is not adopted.
    @Test func aSignedFileThatIsRefusedOrLateChangesNothing() async {
        let session = makeSession()
        session.progress = .staged(artifact("send"), next: .signOffline)
        await session.takeSigned { _ in throw NSError(domain: "refused", code: 1) }
        #expect(session.progress?.next == .signOffline)
        #expect(session.error != nil && !session.isBusy)

        let gate = SuspensionGate<Void>()
        let late = Task {
            await session.takeSigned { _ in
                await gate.wait()
                return self.artifact("send", stage: .signed)
            }
        }
        await gate.reached()
        session.reset()
        session.progress = .staged(artifact("new"))
        gate.resume()
        await late.value
        #expect(session.artifact?.id == "new")
        #expect(session.error == nil)
    }

    /// A progress read that started before signing lands after it: the
    /// signed artifact's later revision stays.
    @Test func readStartedBeforeSigningCannotUndoIt() async {
        let gate = SuspensionGate<Void>()
        let session = SendSession(progress: { artifact in
            if artifact.stage == .prepared { await gate.wait() }
            return .staged(artifact)
        })
        session.progress = .staged(artifact("send"))
        let stale = Task { await session.refresh() }
        await gate.reached()
        var signed = artifact("send", stage: .signed)
        signed.revision = 1
        await session.sign(password: nil, authenticate: { nil }, sign: { _, _, _ in signed })
        gate.resume()
        await stale.value
        #expect(session.artifact?.revision == 1)
        #expect(session.progress?.next == .broadcast)
    }

    /// Two reads of one revision: the one that started first and lands last
    /// does not replace the newer record.
    @Test func olderReadCannotReplaceANewerOne() async {
        let gate = SuspensionGate<Void>()
        var reads = 0
        let session = SendSession(progress: { artifact in
            reads += 1
            guard reads > 1 else {
                await gate.wait()
                return .staged(artifact, status: .awaitingConfirmation)
            }
            return .staged(artifact, status: .confirmed)
        })
        session.progress = .staged(artifact("send", stage: .signed))
        let older = Task { await session.refresh() }
        await gate.reached()
        await session.refresh()
        #expect(session.progress?.status == .confirmed)
        gate.resume()
        await older.value
        #expect(session.progress?.status == .confirmed)
    }

    /// Built or signed, a send nothing was submitted of is deleted by its id,
    /// and its page is left with the session already empty.
    @Test(arguments: [SendStage.prepared, .signed])
    func discardingAnUnsubmittedSendLeavesItsPage(stage: SendStage) async {
        let session = makeSession()
        session.progress = .staged(artifact("send", stage: stage))
        session.endpoints = ["node"]
        var deleted: [String] = []
        var left = 0
        let discarded = await session.discard(delete: { deleted.append($0) }, leave: {
            left += 1
            #expect(session.artifact == nil)
        })
        #expect(discarded)
        #expect(deleted == ["send"])
        #expect(left == 1)
        #expect(session.endpoints.isEmpty && !session.isBusy)
    }

    /// Core says which sends can be: one that may be on the network cannot.
    @Test func aSendCoreKeepsIsNotDiscarded() async {
        let session = makeSession()
        session.progress = .staged(artifact("send", stage: .signed), canDiscard: false)
        let discarded = await session.discard(
            delete: { _ in Issue.record("A submitted send is not deleted") },
            leave: { Issue.record("Its page is not left") })
        #expect(!discarded)
        #expect(session.artifact?.id == "send")
    }

    @Test func aSendIsNeverDiscardedAndBroadcastAtOnce() async {
        let session = makeSession()
        session.progress = .staged(artifact("send", stage: .signed))
        session.endpoints = ["node"]
        session.selectedEndpoints = ["node"]
        let deletion = SuspensionGate<Void>()
        let discard = Task { await session.discard(delete: { _ in await deletion.wait() }, leave: {}) }
        await deletion.reached()
        #expect(session.operation == .discard && session.isBusy)
        let submitted = await session.broadcast { _, _ in
            Issue.record("A send being deleted is not submitted")
            return self.artifact("send", stage: .signed)
        }
        #expect(submitted == nil)
        deletion.resume()
        #expect(await discard.value)

        session.progress = .staged(artifact("next", stage: .signed))
        let submission = SuspensionGate<SendArtifact>()
        let broadcast = Task { await session.broadcast { _, _ in await submission.wait() } }
        await submission.reached()
        let discarded = await session.discard(
            delete: { _ in Issue.record("A send being submitted is not deleted") }, leave: {})
        #expect(!discarded)
        submission.resume(artifact("next", stage: .signed))
        #expect(await broadcast.value?.id == "next")
    }

    /// A composer closed while core deletes the send, and open again on
    /// another, is not closed under it.
    @Test func discardCompletionLeavesTheSendThatReplacedItAlone() async {
        let session = makeSession()
        session.progress = .staged(artifact("old", stage: .signed))
        let gate = SuspensionGate<Void>()
        let work = Task {
            await session.discard(delete: { _ in await gate.wait() }, leave: { Issue.record("Not this page's send") })
        }
        await gate.reached()
        session.reset()
        session.progress = .staged(artifact("new"))
        gate.resume()
        #expect(await work.value, "The saved list is still read again")
        #expect(session.artifact?.id == "new")
    }

    @Test func aRefusedDiscardKeepsTheSendAndSaysWhy() async {
        let session = makeSession()
        session.progress = .staged(artifact("send", stage: .signed))
        let discarded = await session.discard(
            delete: { _ in throw DisplayedError("It may be on the network.") },
            leave: { Issue.record("Its page is not left") })
        #expect(!discarded)
        #expect(session.artifact?.id == "send")
        #expect(session.error == "It may be on the network.")
        #expect(!session.isBusy)
    }

    /// A stored send is resumed or discarded with no wallet that can send, so
    /// it opens the composer by itself, on no wallet; with none stored, Send
    /// has nothing to open.
    @Test func aStoredSendOpensTheComposerWithNoWalletToSendFrom() {
        let store = makeState()
        #expect(!store.canBeginSend)
        store.beginSend()
        #expect(!store.sendFlow.isPresented)

        store.sendFlow.storedSends.unreadable = [UnreadableSend(
            id: "unreadable", walletId: nil, chainId: nil, holdsReservations: true, canDiscard: true)]
        #expect(store.canBeginSend)
        store.beginSend()
        #expect(store.sendFlow.isPresented && store.selectedWalletForSend() == nil)
        store.cancelSend()
    }
}
