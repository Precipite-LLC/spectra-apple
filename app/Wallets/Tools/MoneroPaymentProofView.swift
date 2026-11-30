import SpectraCore
import SwiftUI

/// The proof of a Monero payment, as core derives and checks it: the
/// transaction, its key and the address it paid. The recipient, or anyone
/// they show it to, checks it with monero-wallet-cli's `check_tx_key`.
struct MoneroPaymentProofView: View {
    let proof: MoneroPaymentProof
    let chain: Chain

    private var command: String { "check_tx_key \(proof.txid) \(proof.txKey) \(proof.address)" }

    var body: some View {
        Form {
            Section {
                copyRow(AppLocalization.string("Transaction ID"), proof.txid)
                copyRow(AppLocalization.string("Transaction Key"), proof.txKey)
                copyRow(
                    AppLocalization.string("Address"), proof.address,
                    shown: Text(readableAddress(proof.address, chain: chain)))
                LabeledContent(AppLocalization.string("Proves"), value: AmountPresentation.exactAmount(proof.amount, symbol: chain.coinSymbol))
            } footer: {
                Text(AppLocalization.string("Anyone with these three can see that this address received the amount, and nothing else about the wallet. Share them only with whoever needs to check the payment."))
            }
            Section {
                copyRow(AppLocalization.string("Command"), command)
            } footer: {
                Text(AppLocalization.string("Any Monero wallet checks the proof with its transaction-key check, such as this command in monero-wallet-cli."))
            }
        }
        .navigationTitle(AppLocalization.string("Payment Proof")).inlineNavigationTitle()
    }

    /// A row that copies `value` whole. It shows `shown`, else the value
    /// itself, whole: a key or a command cut in the middle cannot be read
    /// back or checked against what was pasted.
    private func copyRow(_ title: String, _ value: String, shown: Text? = nil) -> some View {
        CopyButton(value: value, padded: false) {
            VStack(alignment: .leading, spacing: SpectraLayout.Space.xxs) {
                Text(title).font(.caption).foregroundStyle(.secondary)
                (shown ?? Text(verbatim: breakableAnywhere(value))).font(.caption.monospaced())
                    .foregroundStyle(Color.primary)
                    .fixedSize(horizontal: false, vertical: true)
                    .accessibilityLabel(Text(verbatim: value))
            }
        }
    }
}
