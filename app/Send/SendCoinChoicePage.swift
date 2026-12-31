import SpectraCore
import SwiftUI

/// The coins a Bitcoin send may be told to spend: the wallet's confirmed
/// coins that nothing holds back and that are not frozen, as core lists
/// them. None chosen lets the wallet choose.
struct SendCoinChoicePage: View {
    @Bindable var store: AppState
    @State private var outputs: [UnspentOutput]?
    @State private var symbol = ""
    @State private var error: String?

    private var chosen: [CoinOutpoint] { store.sendFlow.utxoCoins }

    var body: some View {
        SpectraList {
            Section {
                Button {
                    store.sendFlow.utxoCoins = []
                } label: {
                    HStack {
                        Text(AppLocalization.string("Wallet Chooses"))
                        Spacer()
                        if chosen.isEmpty { Image(systemName: "checkmark").foregroundStyle(.tint) }
                    }
                    .contentShape(Rectangle())
                }
                .buttonStyle(.plain)
            } footer: {
                if !chosen.isEmpty { Text(AppLocalization.format("Coins Chosen: %lld", chosen.count)) }
            }
            if let outputs {
                if outputs.isEmpty {
                    WalletToolEmptySection(message: AppLocalization.string("No unspent coins."))
                } else {
                    Section {
                        SpectraListRows(outputs) { row($0) }
                    }
                }
            } else if let error {
                WalletToolErrorSection(message: error)
            } else {
                WalletToolLoadingSection()
            }
        }
        .navigationTitle(AppLocalization.string("Choose Coins")).inlineNavigationTitle()
        .task { await load() }
    }

    private func row(_ output: UnspentOutput) -> some View {
        let outpoint = CoinOutpoint(txid: output.txid, vout: output.vout)
        let isChosen = chosen.contains(outpoint)
        return Button {
            if isChosen {
                store.sendFlow.utxoCoins.removeAll { $0 == outpoint }
            } else {
                store.sendFlow.utxoCoins.append(outpoint)
            }
        } label: {
            HStack(spacing: SpectraLayout.Space.m) {
                VStack(alignment: .leading, spacing: SpectraLayout.Space.xxs) {
                    BalanceText(
                        text: AmountPresentation.exactAmount(output.amount, symbol: symbol),
                        isHidden: store.preferences.hideBalances)
                        .font(.subheadline.weight(.semibold)).monospacedDigit()
                    Text(verbatim: output.outpoint).font(.caption.monospaced()).foregroundStyle(.secondary)
                        .lineLimit(1).truncationMode(.middle)
                    Text(output.confirmationsText).font(.footnote).foregroundStyle(.secondary)
                }
                Spacer(minLength: SpectraLayout.Space.s)
                Image(systemName: isChosen ? "checkmark.circle.fill" : "circle")
                    .foregroundStyle(isChosen ? AnyShapeStyle(.tint) : AnyShapeStyle(.secondary))
            }
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
    }

    private func load() async {
        do {
            let coins = try await store.bridge.ready().walletCoins(walletId: store.sendFlow.walletId)
            outputs = coins.outputs.filter(\.isChoosable)
            symbol = coins.symbol
            error = nil
        } catch {
            self.error = userErrorMessage(error)
        }
    }
}
