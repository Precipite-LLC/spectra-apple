import SpectraCore
import SwiftUI

/// The composer's recipient: the address, entered as on every page that asks
/// for one, and what core said of it.
@MainActor
struct SendRecipientPage: View {
    @Bindable var store: AppState

    private var presentation: SendComposerPresentation { SendComposerPresentation(store: store) }
    private var flow: SendFlowState { store.sendFlow }
    /// The user's other wallets on the asset's network, which the contacts
    /// menu offers over the contacts.
    @State private var ownWallets: [OwnWalletRecipient] = []

    private struct OwnWalletsLookup: Hashable {
        let walletId: String
        let chain: Chain
    }

    var body: some View {
        VStack(alignment: .leading, spacing: SpectraLayout.sectionSpacing) {
            SendAssetContextView(store: store)
            VStack(alignment: .leading, spacing: SpectraLayout.sectionSpacing) {
                toCard
                memoCard
                Label(AppLocalization.string("Check the full address. A valid address does not verify the recipient's identity."), systemImage: "info.circle")
                    .font(.footnote).foregroundStyle(.secondary)
                    .fixedSize(horizontal: false, vertical: true)
            }
            .keyboardAnchor()
        }
    }

    private var toCard: some View {
        VStack(alignment: .leading, spacing: SpectraLayout.Space.m) {
            // The identity row is an empty container until core names the
            // holder, so it sits with the field in an unspaced stack and
            // carries its own gap below: in the spaced stack, its empty
            // container would add a gap over the field.
            VStack(alignment: .leading, spacing: 0) {
                SendRecipientIdentityView(
                    store: store, chain: presentation.selectedCoin?.chainId,
                    address: flow.currentRecipient?.address ?? flow.address)
                if let coin = presentation.selectedCoin {
                    AddressEntryRow(
                        title: AppLocalization.string("Recipient address"), text: Bindable(flow).address,
                        chain: coin.chainId, contacts: presentation.addressBookEntries,
                        ownWallets: ownWallets, readScan: flow.applyScannedPayment)
                    .task(id: OwnWalletsLookup(walletId: flow.walletId, chain: coin.chainId)) {
                        ownWallets = []
                        let found = try? await store.bridge.ready().ownWalletRecipients(
                            walletId: flow.walletId, chain: coin.chainId)
                        guard !Task.isCancelled else { return }
                        ownWallets = found ?? []
                    }
                }
            }

            // One row while anything about the recipient is being asked:
            // the address check and the preview's look at its history.
            if flow.isResolvingRecipient || flow.isCheckingDestination {
                SpectraLoadingRow(title: AppLocalization.string("Checking recipient..."))
            } else if let problem = flow.recipientProblem {
                HStack(spacing: SpectraLayout.Space.s) {
                    Label(problem.message, systemImage: "exclamationmark.triangle.fill")
                        .font(.footnote).foregroundStyle(.red)
                    Spacer(minLength: 0)
                    if problem.canRetry {
                        Button(AppLocalization.string("Retry"), action: flow.retryRecipientResolution)
                            .font(.footnote.weight(.semibold))
                    }
                }
            } else if let resolution = flow.currentRecipient {
                Label(
                    resolution.usedEns
                        ? AppLocalization.format(
                            "Resolved ENS %@ to %@.",
                            flow.address.trimmingCharacters(in: .whitespacesAndNewlines),
                            resolution.address)
                        : AppLocalization.string("Valid address for this network"),
                    systemImage: "checkmark.circle.fill"
                )
                .font(.footnote).foregroundStyle(.green)
            }
            recipientMessages
        }
        .padding(SpectraLayout.Space.l)
        .frame(maxWidth: .infinity, alignment: .leading)
        .spectraCardFill()
    }

    /// The memo is its own card: it is about the payment, not the address.
    @ViewBuilder
    private var memoCard: some View {
        if let chain = presentation.selectedCoin?.chainId,
           case let kinds = paymentMemoKinds(chain: chain), !kinds.isEmpty {
            SendPaymentMemoField(
                kinds: kinds, kind: Bindable(flow).memoKind,
                text: Bindable(flow).memoText,
                isLocked: flow.scannedPayment?.memoLocked == true)
            .spectraRowPadding()
            .spectraCardFill()
        }
    }

    /// "From the code: 0.1 BTC and Destination Tag 123456." — what the scan
    /// filled in besides the address, while that address stands.
    private var scanNotice: String? {
        guard let payment = flow.scannedPayment else { return nil }
        var filled: [String] = []
        if let amount = payment.amount, let coin = presentation.selectedCoin {
            filled.append(AppLocalization.format("scan.filled.part_format", amount, coin.symbol))
        }
        if let memo = payment.memo {
            filled.append(AppLocalization.format("scan.filled.part_format", memo.kind.localizedTitle, memo.value))
        }
        guard !filled.isEmpty else { return nil }
        return AppLocalization.format(
            "scan.filled_format", filled.formatted(.list(type: .and).locale(AppLocalization.locale)))
    }

    @ViewBuilder
    private var recipientMessages: some View {
        if let scanNotice {
            Label(scanNotice, systemImage: "qrcode.viewfinder").font(.footnote).foregroundStyle(.secondary)
        }

        // What the recipient's history says is about a valid address only;
        // beside a refusal or mid-check it would describe nothing.
        if flow.currentRecipient != nil, flow.recipientProblem == nil, !flow.isResolvingRecipient,
           !flow.isCheckingDestination {
            if let lookalike = flow.lookalike, let coin = presentation.selectedCoin {
                LookalikeWarning(destination: lookalike.destination, known: lookalike.known, chain: coin.chainId) {
                    flow.useKnownAddress(lookalike.known)
                }
            }
            ForEach(flow.destinationWarnings, id: \.self) { warning in
                Label(warning, systemImage: "exclamationmark.triangle.fill")
                    .font(.footnote).foregroundStyle(.spectraWarning)
            }
            if let info = flow.destinationInfoMessage {
                Label(info, systemImage: "info.circle").font(.footnote).foregroundStyle(.secondary)
            }
        }
    }
}
