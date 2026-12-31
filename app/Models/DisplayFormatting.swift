import Foundation
import SpectraCore

// Localized display messages. AmountPresentation owns native number rendering.

extension EvmRecipientPreflightWarning {
    /// The warning, worded. Exhaustive, with no `default`: a reason core adds
    /// does not compile until it has words.
    var localizedText: String {
        switch self {
        case .recipientIsContract(let chain, let symbol):
            AppLocalization.format(
                "Recipient is a smart contract on %@. Confirm it can receive %@ safely.", chain.displayName, symbol)
        case .recipientCodeUnknown(let chain):
            AppLocalization.format(
                "Could not verify recipient contract state on %@. Review destination carefully.", chain.displayName)
        case .tokenContractMissing(let chain, let tokenSymbol):
            AppLocalization.format(
                "Token contract %@ appears missing on %@. This may be a wrong-network token selection.",
                tokenSymbol, chain.displayName)
        case .tokenCodeUnknown(let chain, let tokenSymbol):
            AppLocalization.format("Could not verify %@ contract bytecode on %@.", tokenSymbol, chain.displayName)
        }
    }
}

/// A whole percentage of a balance, as the reader writes one.
func localizedPercent(_ percent: UInt64) -> String {
    (Double(percent) / 100.0).formatted(.percent.precision(.fractionLength(0)).locale(AppLocalization.locale))
}

extension KnownAddress {
    /// What an address made to look like this one is told apart by.
    var lookalikeTitle: String {
        switch holder {
        case .contact(let name): AppLocalization.format("send.lookalike.title.contact", name)
        case .wallet(let name): AppLocalization.format("send.lookalike.title.wallet", name)
        case .paidBefore: AppLocalization.string("send.lookalike.title.paid")
        }
    }

    /// Whose address this is, over the address itself.
    var holderText: String {
        switch holder {
        case .contact(let name): AppLocalization.format("send.lookalike.known.contact", name)
        case .wallet(let name): AppLocalization.format("send.lookalike.known.wallet", name)
        case .paidBefore: AppLocalization.string("send.lookalike.known.paid")
        }
    }

    /// The button that sends to this one instead.
    var useTitle: String {
        switch holder {
        case .contact(let name): AppLocalization.format("send.lookalike.use.contact", name)
        case .wallet(let name): AppLocalization.format("send.lookalike.use.wallet", name)
        case .paidBefore: AppLocalization.string("send.lookalike.use.paid")
        }
    }
}

extension HighRiskSendWarning {
    /// The reason, worded. Exhaustive for the same reason as
    /// `EvmRecipientPreflightWarning.localizedText`.
    var localizedText: String {
        switch self {
        case .invalidFormat(let chain):
            AppLocalization.format("The destination address format does not match %@.", chain.displayName)
        case .newAddress:
            AppLocalization.string("This is a new destination address with no prior history in this wallet.")
        case .lookalike(_, let known):
            known.lookalikeTitle + " " + AppLocalization.string("send.lookalike.detail")
        case .ensResolved(let name, let address):
            AppLocalization.format(
                "ENS name '%@' resolved to %@. Confirm this resolved address before sending.", name, address)
        case .largeSend(let percent, let symbol):
            AppLocalization.format(
                "This send is %@ of your %@ balance.", localizedPercent(percent), symbol)
        case .ensOffEthereum(let chain):
            AppLocalization.format(
                "ENS names are Ethereum-specific. For %@, verify the resolved EVM address very carefully.", chain.displayName)
        case .chainMismatch:
            AppLocalization.string("Wallet-chain context mismatch detected for this send.")
        }
    }
}

extension SendArtifact {
    /// What core's review says before this transaction is signed, worded:
    /// the same list wherever an artifact is reviewed.
    @MainActor
    var reviewWarningMessages: [String] {
        review.warnings.map { $0.localizedText(chain: chainId, symbol: symbol) }
    }
}

extension MultisigSession {
    /// What core says of the whole session before a signer signs it, in a
    /// send review's words.
    @MainActor
    var reviewWarningMessages: [String] {
        warnings.map { $0.localizedText(chain: chain, symbol: chain.coinSymbol) }
    }
}

extension ReviewWarning {
    /// The warning, worded, of a transaction on `chain`. `symbol` is the
    /// asset a token's own fee is taken in, which only a send is warned of; a
    /// high fee names the asset it is measured against. Exhaustive, so a new
    /// warning does not compile until it has words.
    @MainActor
    func localizedText(chain: Chain, symbol: String) -> String {
        switch self {
        case .risk(let warning): warning.localizedText
        case .contract(let warning): warning.localizedText
        case .ownAddress:
            AppLocalization.string("This destination belongs to your wallet. Confirm intentional self-send.")
        case .tokenFee(let fee, let received):
            AppLocalization.format(
                "The token takes %@ %@ of this amount on the way; the recipient receives %@ %@.",
                AmountPresentation.localizedDecimal(fee), symbol,
                AmountPresentation.localizedDecimal(received), symbol)
        case .carriesNative(let amount):
            AppLocalization.format(
                "The token goes with %@ %@, which the recipient keeps.",
                AmountPresentation.localizedDecimal(amount), chain.coinSymbol)
        case .registersRecipient(let deposit):
            AppLocalization.format(
                "The token has not registered the recipient. This send registers it first for %@ %@, which the token keeps for the recipient.",
                AmountPresentation.localizedDecimal(deposit), chain.coinSymbol)
        case .transferHook(let program):
            AppLocalization.format("This token runs program %@ on every transfer, and it can refuse this one.", program)
        case .texHop(let amount):
            AppLocalization.format(
                "A TEX address is paid in two transactions, through a one-time address of this wallet. If the second is never mined, %@ %@ waits there until it is shielded back.",
                AmountPresentation.localizedDecimal(amount), chain.coinSymbol)
        case .sharedBandwidth(let burn, let covered):
            covered
                ? AppLocalization.format(
                    "Free bandwidth pays for this transfer. If the network's shared pool of free bandwidth is spent, it burns %@ %@ more.",
                    AmountPresentation.localizedDecimal(burn), chain.coinSymbol)
                : AppLocalization.format(
                    "Free bandwidth pays for this transfer. If the network's shared pool of free bandwidth is spent, it needs %@ %@ more than the balance leaves and is not sent.",
                    AmountPresentation.localizedDecimal(burn), chain.coinSymbol)
        case .replayable(let networks):
            AppLocalization.format(
                "Every coin this send spends may be from before the split from %@. If so, anyone can repeat this transaction there, and it pays the recipient the coins your keys still hold on that network.",
                networks.map(\.displayName).formatted(.list(type: .and).locale(AppLocalization.locale)))
        case .cancelledMayLand(let blocks):
            AppLocalization.format(
                "The send this cancels can still be mined in its place until this one is %@ blocks deep. Paying the same again before then can pay twice.",
                blocks.formatted(.number.locale(AppLocalization.locale)))
        case .noOwnerHere:
            AppLocalization.string(
                "None of the owners is a wallet on this device that can sign. Check each address: a Safe whose owners cannot sign locks what it holds for good.")
        case .highFee(let fee, let amount, let sentSymbol, let feeValue, let amountValue, let currency):
            highFeeMessage(
                fee: fee, chain: chain, amount: amount, symbol: sentSymbol, feeValue: feeValue,
                amountValue: amountValue, currency: currency)
        }
    }

    /// The fee beside everything sent, each with what core valued it at, in
    /// the currency it valued them in.
    @MainActor
    private func highFeeMessage(
        fee: String, chain: Chain, amount: String, symbol: String, feeValue: Double?, amountValue: Double?,
        currency: FiatCurrency
    ) -> String {
        let amounts = AmountPresentation(assetPrecision: nil, valuation: nil, selectedFiatCurrency: currency)
        let sent = AmountPresentation.exactAmount(amount, symbol: symbol)
        return AppLocalization.format(
            "The network fee of %@ is high for an amount of %@. Check both before signing.",
            amounts.compactNetworkFee(fee, value: feeValue, chain: chain),
            amounts.formattedFiatIfAvailable(amountValue).map { "\(sent) (\($0.hasPrefix("<") ? $0 : "~\($0)"))" } ?? sent)
    }
}

/// Localized title and message for a destination verdict.
func chainRiskProbeMessages(chainName: String, symbol: String, activity: SendDestinationActivity) -> (
    warning: String?, info: String?
) {
    switch activity {
    case .unused:
        return (AppLocalization.format(
            "Warning: this %@ address has zero %@ balance and no transaction history. Double-check recipient details.",
            chainName, symbol), nil)
    case .emptyPreviouslyUsed:
        return (nil, AppLocalization.format(
            "Note: this %@ address has transaction history but currently zero %@ balance.", chainName, symbol))
    case .funded: return (nil, nil)
    }
}
extension LocalizableMessage {
    /// Core's sentence in the reader's language: its English template is the
    /// key into the string tables, and its values go in where the template
    /// says. Text with no table entry — a node's or a library's own words —
    /// reads as core sent it.
    var localizedText: String {
        let text = args.isEmpty ? AppLocalization.string(template) : AppLocalization.format(template, arguments: args)
        return text.prefix(1).uppercased() + text.dropFirst()
    }

    /// Whether the message quotes a web page: what a service in front of the
    /// one asked answers with, such as a challenge or a gateway's error. Its
    /// markup is for the operational log.
    var quotesWebPage: Bool {
        ([template] + args).contains {
            $0.localizedCaseInsensitiveContains("<!doctype html") || $0.localizedCaseInsensitiveContains("<html")
        }
    }
}

/// What the user reads when a call fails. UniFFI words its errors as their
/// Swift debug description — type, case and field names — so the
/// `localizedDescription` of a bridge error never belongs on screen. Core's
/// sentences for refused input and failed requests are translated here; a
/// network or decoding failure carries a transport or parser message meant
/// for the operational log, so it gets a fixed sentence instead.
func userErrorMessage(_ error: Error) -> String {
    if let error = error as? SpectraBridgeError {
        switch error {
        case .InvalidInput(let message), .Failure(let message):
            return message.quotesWebPage
                ? AppLocalization.string("The server refused the request. Try again later.") : message.localizedText
        case .Network:
            return AppLocalization.string("Couldn't reach the network. Check your connection and try again.")
        case .Decode:
            return AppLocalization.string("Spectra received data it couldn't read. Try again later.")
        case .StoreUnreadable:
            return AppLocalization.string("content.unreadable.subtitle")
        }
    }
    let description = error.localizedDescription
    // Every other UniFFI error is worded the same way and has no sentence.
    return description == String(reflecting: error)
        ? AppLocalization.string("Something went wrong. Try again.") : description
}

extension Date {
    /// This date in the app's language and the reader's region. The words
    /// around a date are in the app's language, which need not be the
    /// system's, so the date's month names and order are too.
    func appFormatted(time: Date.FormatStyle.TimeStyle) -> String {
        formatted(Date.FormatStyle(date: .abbreviated, time: time).locale(AppLocalization.locale))
    }
}
