import SpectraCore
import SwiftUI

/// What a send of a Bitcoin network's coin says beyond its recipient and
/// amount, under the review's fee and advanced settings: the fee rate, the
/// coins it spends and the recipients it pays after the first. Offered where
/// core's `takesUtxoSendOptions(chain:)` says so; core judges each when the
/// transaction is built, and its review states the exact fee and total.
struct SendUtxoOptionsView: View {
    @Bindable var store: AppState
    let coin: AssetHolding

    private var flow: SendFlowState { store.sendFlow }

    var body: some View {
        VStack(alignment: .leading, spacing: SpectraLayout.Space.s) {
            HStack(spacing: SpectraLayout.Space.s) {
                Text(AppLocalization.string("Fee Rate (sat/vB)")).font(.subheadline).foregroundStyle(.secondary)
                TextField(
                    text: Bindable(flow).utxoFeeRate, prompt: Text(AppLocalization.string("Network Rate"))
                ) { Text(AppLocalization.string("Fee Rate (sat/vB)")) }
                    .keyboardType(.decimalPad).multilineTextAlignment(.trailing).monospacedDigit()
            }
            .padding(.horizontal, SpectraLayout.Space.m).padding(.vertical, SpectraLayout.Space.s)
            .frame(minHeight: 44)
            .spectraInputFieldStyle(cornerRadius: SpectraLayout.Radius.inner)

            NavigationLink {
                SendCoinChoicePage(store: store)
            } label: {
                HStack(spacing: SpectraLayout.Space.s) {
                    Text(AppLocalization.string("Choose Coins")).font(.subheadline)
                    Spacer(minLength: SpectraLayout.Space.s)
                    Text(flow.utxoCoins.isEmpty
                        ? AppLocalization.string("Wallet Chooses")
                        : AppLocalization.format("Coins Chosen: %lld", flow.utxoCoins.count))
                        .font(.subheadline).foregroundStyle(.secondary)
                    Image(systemName: "chevron.right").font(.footnote.weight(.semibold)).foregroundStyle(.tertiary)
                }
                .padding(.horizontal, SpectraLayout.Space.m).frame(minHeight: 44)
                .contentShape(Rectangle())
            }
            .buttonStyle(.plain)
            .spectraInputFieldStyle(cornerRadius: SpectraLayout.Radius.inner)

            sendComposerSectionLabel(AppLocalization.string("Further Recipients"))
                .padding(.top, SpectraLayout.Space.s)
            ForEach(Bindable(flow).furtherRecipients) { $payment in
                VStack(alignment: .leading, spacing: SpectraLayout.Space.s) {
                    AddressEntryRow(
                        title: AppLocalization.string("Destination Address"), text: $payment.address,
                        chain: coin.chainId, contacts: store.sendAddressBookEntries, isOnCard: true)
                    HStack(spacing: SpectraLayout.Space.s) {
                        TextField(AppLocalization.string("Amount"), text: $payment.amount)
                            .keyboardType(.decimalPad).monospacedDigit()
                        Text(verbatim: coin.symbol).font(.subheadline).foregroundStyle(.secondary)
                    }
                    .padding(.horizontal, SpectraLayout.Space.m).frame(minHeight: 44)
                    .spectraInputFieldStyle(cornerRadius: SpectraLayout.Radius.inner)
                    Button(AppLocalization.string("Remove Recipient"), role: .destructive) {
                        flow.furtherRecipients.removeAll { $0.id == payment.id }
                    }
                    .font(.subheadline.weight(.semibold))
                }
                .padding(.bottom, SpectraLayout.Space.s)
            }
            Button {
                flow.furtherRecipients.append(SendPaymentDraft())
            } label: {
                Label(AppLocalization.string("Add Recipient"), systemImage: "plus.circle")
                    .font(.subheadline.weight(.semibold))
            }
        }
    }
}
