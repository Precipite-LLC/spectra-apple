import SpectraCore
import SwiftUI

/// Where a password would be, for a send another device signs: the file that
/// goes to it, what is done there, and the file that comes back, which the
/// page's own button opens.
struct SendOfflineSigningCard: View {
    let flow: SendFlowState
    @State private var saving: ExchangedFile?
    @State private var savedName: String?

    var body: some View {
        VStack(alignment: .leading, spacing: SpectraLayout.Space.l) {
            Text(AppLocalization.string("Sign on Another Device")).font(.headline)
            ExchangeStep(
                number: 1,
                text: AppLocalization.string("Save the unsigned transaction and take it to the device that holds the spend key.")
            ) {
                Button(AppLocalization.string("Save Unsigned Transaction")) {
                    Task {
                        savedName = nil
                        saving = await flow.unsignedFile()
                    }
                }
                .spectraCardButton().disabled(flow.session.isBusy)
                SavedFileLabel(name: savedName).font(.footnote)
            }
            ExchangeStep(
                number: 2,
                text: AppLocalization.string("Check the addresses and amounts there and sign it: under Offline Signing in Spectra, or with sign_transfer in monero-wallet-cli."))
            ExchangeStep(
                number: 3,
                text: AppLocalization.string("Open the signed file here. You choose the nodes and submit it separately."))
            Label(
                AppLocalization.string("This wallet cannot see whom a signed file pays. Only the review on the other device shows it."),
                systemImage: "exclamationmark.triangle"
            )
            .font(.footnote).foregroundStyle(.spectraWarning)
        }
        .padding(SpectraLayout.cardPadding)
        .frame(maxWidth: .infinity, alignment: .leading)
        .spectraCardFill()
        .savesExchangedFile($saving) { result in
            switch result {
            case .success(let url): savedName = url.lastPathComponent
            case .failure(let failure): flow.session.error = failure.localizedDescription
            }
        }
    }
}
