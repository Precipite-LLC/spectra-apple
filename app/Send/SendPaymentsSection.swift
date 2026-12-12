import SpectraCore
import SwiftUI

/// What a built send pays, as a form section: its recipient and amount, its
/// memo, then each further recipient in order. A tool's sheet summarises a
/// send it built with it.
struct SendPaymentsSection: View {
    let artifact: SendArtifact

    var body: some View {
        Section {
            LabeledContent(AppLocalization.string("To")) {
                Text(readableAddress(artifact.recipient, chain: artifact.chainId)).font(.caption.monospaced())
                    .lineLimit(1).truncationMode(.middle)
            }
            LabeledContent(AppLocalization.string("Amount"),
                           value: AmountPresentation.exactAmount(artifact.amount, symbol: artifact.symbol))
            if let memo = artifact.memo { PaymentMemoRow(memo: memo) }
        }
        if !artifact.additionalPayments.isEmpty {
            Section(AppLocalization.string("Further Recipients")) {
                FurtherRecipientRows(payments: artifact.additionalPayments, chain: artifact.chainId, symbol: artifact.symbol)
            }
        }
    }
}

/// The recipients a send pays after its first, in order: what each is paid,
/// its whole address and the memo it carries, as a review states what is
/// signed.
struct FurtherRecipientRows: View {
    let payments: [SendPayment]
    let chain: Chain
    let symbol: String

    var body: some View {
        ForEach(Array(payments.enumerated()), id: \.offset) { _, payment in
            VStack(alignment: .leading, spacing: SpectraLayout.Space.xxs) {
                Text(verbatim: AmountPresentation.exactAmount(payment.amount, symbol: symbol))
                    .font(.subheadline.weight(.semibold)).spectraNumericTextLayout()
                Text(readableAddress(payment.address, chain: chain)).font(.caption.monospaced())
                    .fixedSize(horizontal: false, vertical: true)
                    .textSelection(.enabled)
                if let memo = payment.memo {
                    Text(verbatim: memo).font(.caption).foregroundStyle(.secondary)
                        .fixedSize(horizontal: false, vertical: true)
                        .textSelection(.enabled)
                }
            }
            .frame(maxWidth: .infinity, alignment: .leading)
        }
    }
}
