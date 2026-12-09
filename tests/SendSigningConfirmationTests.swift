import Foundation
import SpectraCore
import Testing
@testable import Spectra

/// What the signing prompt says. Which step comes next is core's, tested in
/// core; this is the prompt's wording of the artifact core built.
@MainActor
struct SendSigningConfirmationTests {
    private func artifact() -> SendArtifact {
        SendArtifact(id: "send-action", revision: 1, stage: .prepared, walletId: "wallet", chainId: .ethereum,
            sender: "0x1111111111111111111111111111111111111111",
            recipient: "0x2222222222222222222222222222222222222222", memo: nil,
            amount: "1.000000000000000001", additionalPayments: [], asset: "token-contract", symbol: "USDC", staking: nil, operation: nil, createdAt: 0,
            reviewDigest: "digest", review: SendArtifactReview(warnings: [], staking: nil, transferTerms: nil),
            preparedFields: [], signingPayloadHex: "02", signedPayload: nil,
            transactionHash: nil, attempts: [], selectedEndpoints: [])
    }

    private let amounts = AmountPresentation(assetPrecision: nil, valuation: nil, selectedFiatCurrency: .usd)

    @Test func signingSummaryUsesExactImmutableAmountAndCompleteRecipient() {
        var built = artifact()
        let message = sendSigningConfirmationMessage(artifact: built, amounts: amounts)
        #expect(message.contains(AmountPresentation.localizedDecimal(built.amount)))
        #expect(message.contains(built.symbol))
        #expect(message.contains(built.recipient))
        #expect(message.contains(built.chainId.displayName))
        #expect(!message.contains(built.asset))
        #expect(!message.contains(AppLocalization.format("Network Fee: %@", "")))
        built.review.warnings = [.ownAddress]
        #expect(sendSigningConfirmationMessage(artifact: built, amounts: amounts).contains(
            AppLocalization.string("This destination belongs to your wallet. Confirm intentional self-send.")))
    }

    /// The prompt says what the review says, in core's order, transfer terms
    /// included.
    @Test func signingSummaryCarriesEveryReviewWarning() {
        var built = artifact()
        built.review.warnings = [
            .risk(warning: .newAddress), .tokenFee(fee: "0.01", received: "0.99"), .transferHook(program: "Hook111"),
        ]
        let message = sendSigningConfirmationMessage(artifact: built, amounts: amounts)
        for warning in built.reviewWarningMessages { #expect(message.contains(warning)) }
        #expect(built.reviewWarningMessages.count == 3)
        #expect(message.contains("Hook111"))
    }

    /// Every recipient a Bitcoin send pays is in the prompt, each with what
    /// it is paid, in core's order.
    @Test func signingSummaryListsEveryFurtherRecipient() throws {
        var built = artifact()
        #expect(!sendSigningConfirmationMessage(artifact: built, amounts: amounts)
            .contains(AppLocalization.string("Further Recipients")))
        built.additionalPayments = [
            SendPayment(address: "bc1qsecond", amount: "0.2"), SendPayment(address: "bc1qthird", amount: "0.03"),
        ]
        let message = sendSigningConfirmationMessage(artifact: built, amounts: amounts)
        #expect(message.contains(AppLocalization.string("Further Recipients")))
        let second = try #require(message.range(of: "bc1qsecond"))
        let third = try #require(message.range(of: "bc1qthird"))
        #expect(second.lowerBound < third.lowerBound)
        #expect(message.contains(AmountPresentation.exactAmount("0.2", symbol: built.symbol)))
        #expect(message.contains(AmountPresentation.exactAmount("0.03", symbol: built.symbol)))
    }

    @Test func signingSummaryStatesTheReviewedNetworkFeeAndItsBound() {
        var built = artifact()
        built.review.networkFee = NetworkFee(amount: "0.00042", bound: .estimate, value: nil)
        let message = sendSigningConfirmationMessage(artifact: built, amounts: amounts)
        #expect(message.contains(AppLocalization.format("Network Fee: %@", "")))
        #expect(message.contains("≈ " + AmountPresentation.localizedDecimal("0.00042")))
        #expect(message.contains(Chain.ethereum.coinSymbol))
        built.review.networkFee = NetworkFee(amount: "0.00042", bound: .atMost, value: nil)
        #expect(sendSigningConfirmationMessage(artifact: built, amounts: amounts)
            .contains("≤ " + AmountPresentation.localizedDecimal("0.00042")))
        built.review.networkFee = NetworkFee(amount: "0.00042", bound: .exact, value: nil)
        let exact = sendSigningConfirmationMessage(artifact: built, amounts: amounts)
        #expect(!exact.contains("≈") && !exact.contains("≤"))
    }
}
