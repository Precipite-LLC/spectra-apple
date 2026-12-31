import SpectraCore
import SwiftUI

/// The proof of a Monero payment, as core derives and checks it: the
/// transaction, its key and each address it paid. A recipient, or anyone
/// they show it to, checks their own with monero-wallet-cli's
/// `check_tx_key`.
struct MoneroPaymentProofView: View {
    let proof: MoneroPaymentProof
    let chain: Chain

    private func command(_ payment: MoneroProvenPayment) -> String {
        "check_tx_key \(proof.txid) \(proof.txKey) \(payment.address)"
    }

    var body: some View {
        SpectraForm {
            Section {
                copyRow(AppLocalization.string("Transaction ID"), proof.txid)
                copyRow(AppLocalization.string("Transaction Key"), proof.txKey)
            } footer: {
                Text(AppLocalization.string("Anyone with the transaction, its key and an address can see what that address received, and nothing else about the wallet. Share them only with whoever needs to check the payment."))
            }
            ForEach(proof.payments, id: \.address) { payment in
                Section {
                    copyRow(
                        AppLocalization.string("Address"), payment.address,
                        shown: Text(readableAddress(payment.address, chain: chain)))
                    LabeledContent(
                        AppLocalization.string("Proves"),
                        value: AmountPresentation.exactAmount(payment.amount, symbol: chain.coinSymbol))
                    copyRow(AppLocalization.string("Command"), command(payment))
                }
            }
            Section {
            } footer: {
                Text(AppLocalization.string("Any Monero wallet checks each payment with its transaction-key check, such as these commands in monero-wallet-cli."))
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
                Text(title).font(.footnote).foregroundStyle(.secondary)
                (shown ?? Text(verbatim: breakableAnywhere(value))).font(.footnote.monospaced())
                    .foregroundStyle(Color.primary)
                    .fixedSize(horizontal: false, vertical: true)
                    .accessibilityLabel(Text(verbatim: value))
            }
        }
    }
}
