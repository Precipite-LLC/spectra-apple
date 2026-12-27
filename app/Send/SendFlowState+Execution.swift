import Foundation
import SpectraCore

// Building, signing, broadcasting and discarding the staged send. Core does
// each step and keeps the artifact; `session` adopts its answers for the
// composer that asked.
extension SendFlowState {
    private func reviewInput() throws -> SendReviewInput {
        if let error = customEvmFeeValidationError ?? evmNonceValidationError {
            throw DisplayedError(error)
        }
        let nonce = try explicitEvmNonce().map(Int64.init)
        let fees = customEvmFeeConfiguration()
        let overrides = nonce == nil && fees == nil ? nil : EvmSendOverridesInput(
            nonce: nonce, customFees: fees, gasLimit: nil, calldataHex: nil, accessListJson: nil)
        return SendReviewInput(walletId: walletId, holdingKey: holdingKey,
            amount: amountInput, destination: address, overrides: overrides, memo: paymentMemo,
            options: sendOptions(for: selectedHolding()), expiresAt: scannedPayment?.expiresAt,
            references: scannedPayment?.references ?? [])
    }

    func build() async {
        guard session.artifact == nil, !session.isBusy else { return }
        do {
            let input = try reviewInput()
            await session.load(operation: .build, prepare: {
                let artifact = try await self.bridge.ready().buildOwnedSend(input: input)
                guard try self.reviewInput() == input else {
                    throw DisplayedError(AppLocalization.string("Send inputs changed. Build the transaction again."))
                }
                return artifact
            }, endpoints: {
                let choices = try await self.bridge.ready().sendEndpoints(id: $0)
                guard try self.reviewInput() == input else {
                    throw DisplayedError(AppLocalization.string("Send inputs changed. Build the transaction again."))
                }
                return choices
            })
        } catch { session.error = userErrorMessage(error) }
    }

    /// Signs only. Broadcasting is its own action, to the nodes the user
    /// selects on the signed transaction. `registrationPassword` is the
    /// registering wallet's, for a resumed Bitcoin stake.
    func sign(password: String?, registrationPassword: String?, authenticate: () async -> String?) async {
        isShowingHighRiskConfirmation = false
        await session.sign(password: password, authenticate: authenticate, sign: {
            try await self.bridge.ready().signSend(
                id: $0, reviewDigest: $1, password: $2, registrationPassword: registrationPassword)
        })
    }

    /// The staged send as the file the device that holds its keys signs.
    func unsignedFile() async -> ExchangedFile? {
        guard let id = session.artifact?.id, !session.isBusy else { return nil }
        let request = session.id
        do {
            let file = try await bridge.ready().exportMoneroUnsigned(id: id)
            guard session.isCurrent(request) else { return nil }
            session.error = nil
            return ExchangedFile(name: "unsigned_monero_tx", bytes: file)
        } catch {
            if session.isCurrent(request) { session.error = userErrorMessage(error) }
            return nil
        }
    }

    /// Take back the staged send as that device signed it.
    func takeSigned(_ file: ExchangedFile) async {
        await session.takeSigned { try await self.bridge.ready().importMoneroSigned(id: $0, file: file.bytes) }
    }

    /// The broadcast artifact, which belongs to the application even after
    /// this composer closes; `nil` if nothing was broadcast.
    func broadcast() async -> SendArtifact? {
        await session.broadcast(submit: { try await self.bridge.ready().broadcastSend(id: $0, endpoints: $1) })
    }

    /// Whether core deleted the staged send; `leave` closes the composer it
    /// was on.
    func discard(leave: () -> Void) async -> Bool {
        await session.discard(delete: { try await self.bridge.ready().discardSend(id: $0) }, leave: leave)
    }

    /// Read core's stored sends. A failure is the composer's to show; read
    /// from another page, it leaves the list as it was.
    func loadStoredSends() async {
        let request = session.id
        do {
            let stored = try await bridge.ready().storedSends()
            guard session.isCurrent(request) else { return }
            storedSends = stored
        } catch { if isPresented, session.isCurrent(request) { session.error = userErrorMessage(error) } }
    }

    /// Delete a stored send core cannot read, and read the list that showed it
    /// again.
    func discardUnreadableSend(id: String) async {
        let request = session.id
        do {
            try await bridge.ready().discardSend(id: id)
        } catch {
            if session.isCurrent(request) { session.error = userErrorMessage(error) }
            return
        }
        if session.isCurrent(request) { session.error = nil }
        await loadStoredSends()
    }

    @discardableResult
    func resume(id: String) async -> Bool {
        invalidateSession()
        return await session.load(operation: .resume,
            prepare: { try await self.bridge.ready().inspectSend(id: id) },
            endpoints: { try await self.bridge.ready().sendEndpoints(id: $0) })
    }

    /// What core says about the last send, judged from its stored record.
    func updateVerificationNotice() async {
        let request = session.id
        guard let transactionId = session.artifact?.id else {
            clearVerificationNotice()
            return
        }
        guard let notice = try? await bridge.ready().sendVerificationNotice(transactionId: transactionId),
            session.isCurrent(request), session.artifact?.id == transactionId
        else { return }
        verificationNotice = notice.notice
        verificationNoticeIsWarning = notice.isWarning
    }
}
