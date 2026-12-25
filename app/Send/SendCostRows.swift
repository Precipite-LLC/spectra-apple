import SwiftUI

/// The fee and what leaves the wallet, under a transfer's parties: one style
/// on the review and on the built transaction, so the same fee does not read
/// as two different things a page apart.
struct SendCostRows: View {
    let fee: String
    /// The most the transaction can cost, where that is not the fee.
    var ceiling: String? = nil
    /// The amount and the fee together, when the fee is paid in the sent asset.
    var total: String? = nil

    var body: some View {
        VStack(alignment: .leading, spacing: SpectraLayout.Space.s) {
            SpectraValueRow(label: AppLocalization.string("Network Fee"), value: fee)
            if let ceiling {
                SpectraValueRow(label: AppLocalization.string("Most it can cost"), value: ceiling)
            }
            if let total {
                SpectraValueRow(label: AppLocalization.string("Total"), value: total)
            }
        }
    }
}
