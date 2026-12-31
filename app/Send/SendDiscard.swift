import SpectraCore
import SwiftUI

// Deleting a staged transaction instead of submitting it: the action a send
// and a staking action share, and the question both ask, as a multisig
// session does.

/// Discards the staged transaction on screen once the user confirms; nothing
/// where core would refuse to.
struct DiscardSendButton: View {
    let progress: SendProgress
    let isBusy: Bool
    let discard: () async -> Void
    @State private var isConfirming = false

    var body: some View {
        if progress.canDiscard {
            // The dialog hangs off the button, which it points at.
            Button(role: .destructive) {
                isConfirming = true
            } label: {
                Text(AppLocalization.string("Discard"))
                    .font(.subheadline.weight(.semibold))
                    .frame(maxWidth: .infinity, minHeight: 44)
                    .contentShape(Rectangle())
            }
            .buttonStyle(.plain)
            .foregroundStyle(.red)
            .disabled(isBusy)
            .accessibilityIdentifier("send.discard")
            .discardTransactionDialog(isPresented: $isConfirming, message: message, discard: discard)
        }
    }

    /// Only a signed transaction reserves anything, and only it can be sent
    /// from elsewhere.
    private var message: String {
        AppLocalization.string(
            progress.status == .signed
                ? "This deletes the transaction and frees the coins or nonce it reserves. A copy of the signed transaction kept elsewhere stays valid and can still be sent."
                : "This deletes the transaction. It has not been signed, and nothing has been sent.")
    }
}

extension View {
    /// Asks before a staged transaction is deleted from this device.
    func discardTransactionDialog(
        isPresented: Binding<Bool>, message: String, discard: @escaping () async -> Void
    ) -> some View {
        confirmationDialog(
            AppLocalization.string("Discard Transaction"),
            isPresented: isPresented,
            titleVisibility: .visible
        ) {
            Button(AppLocalization.string("Discard"), role: .destructive) {
                spectraHaptic(.medium)
                Task { await discard() }
            }
            Button(AppLocalization.string("Cancel"), role: .cancel) {}
        } message: {
            Text(message)
        }
    }
}
