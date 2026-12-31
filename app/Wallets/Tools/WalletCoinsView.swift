import SpectraCore
import SwiftUI

/// The addresses an account-discovery UTXO wallet has handed out and the
/// coins they hold, as core reads them from the network: what holds each
/// coin back from a send, and whether the user froze it. A coin can be
/// frozen or thawed here, and on a network whose sends take coin options a
/// coin still waiting to confirm can be sped up by a child transaction,
/// which core builds as a send and this page signs and broadcasts through
/// the same stages.
struct WalletCoinsView: View {
    let store: AppState
    let wallet: WalletState
    @State private var coins: WalletCoins?
    @State private var error: String?
    /// Why the last freeze or thaw failed.
    @State private var actionError: String?
    @State private var isLoading = false
    @State private var speedingUp: UnspentOutput?

    /// Whether a coin waiting to confirm can be sped up from here: core
    /// builds the child on a network it offers that for, and signing it
    /// needs the wallet's keys.
    private var offersChildPaysForParent: Bool {
        SpectraCore.offersChildPaysForParent(chain: wallet.chainId) && !wallet.signing.isWatchOnly
    }

    var body: some View {
        SpectraList {
            if let actionError { WalletToolErrorSection(message: actionError) }
            if let coins {
                content(coins)
            } else if let error {
                WalletToolErrorSection(message: error)
            } else {
                WalletToolLoadingSection()
            }
        }
        .navigationTitle(WalletAction.coins.title).inlineNavigationTitle()
        .pageRefreshable { await load() }
        .task { await load() }
        .pageSheet(item: $speedingUp, onDismiss: { Task { await load() } }) { output in
            NavigationStack { ChildPaysForParentView(store: store, wallet: wallet, output: output) }
        }
    }

    @ViewBuilder
    private func content(_ coins: WalletCoins) -> some View {
        if let next = coins.nextReceiveAddress {
            Section {
                addressText(next)
            } header: {
                Text(AppLocalization.string("Next Receive Address"))
            } footer: {
                Text(AppLocalization.string("Unused: a payment to it does not link to your other addresses."))
            }
        }
        if coins.maturing != "0" {
            Section {
                Label {
                    BalanceText(text: coins.maturing, isHidden: store.preferences.hideBalances) {
                        AppLocalization.format(
                            "%@ %@ in minting rewards is still maturing: counted in the balance, not yet spendable.",
                            $0, coins.symbol)
                    }
                } icon: {
                    Image(systemName: "hourglass")
                }
                .font(.subheadline)
            }
        }
        addressSection(AppLocalization.string("Receive Addresses"), coins.addresses.filter { $0.branch == .receive }, coins)
        addressSection(AppLocalization.string("Change Addresses"), coins.addresses.filter { $0.branch == .change }, coins)
        addressSection(AppLocalization.string("Other Addresses"), coins.addresses.filter { $0.branch == nil }, coins)
        Section {
            if coins.outputs.isEmpty {
                Text(AppLocalization.string("No unspent coins.")).foregroundStyle(.secondary)
            }
            SpectraListRows(coins.outputs, id: \.outpoint) { output in
                VStack(alignment: .leading, spacing: SpectraLayout.Space.xxs) {
                    HStack {
                        BalanceText(
                            text: AmountPresentation.exactAmount(output.amount, symbol: coins.symbol),
                            isHidden: store.preferences.hideBalances)
                            .font(.subheadline.weight(.semibold)).monospacedDigit()
                        Spacer()
                        Text(output.confirmationsText).font(.footnote).foregroundStyle(.secondary)
                    }
                    Text(verbatim: output.outpoint).font(.caption.monospaced()).foregroundStyle(.secondary)
                        .lineLimit(1).truncationMode(.middle)
                    if let hold = output.hold {
                        Label(hold.title, systemImage: hold.systemImage)
                            .font(.footnote).foregroundStyle(Color.spectraWarning)
                        if case let .inscribed(inscriptions) = hold {
                            ForEach(inscriptions, id: \.self) {
                                Text(verbatim: $0).font(.caption.monospaced()).foregroundStyle(.secondary)
                                    .lineLimit(1).truncationMode(.middle)
                            }
                        }
                    }
                    if output.frozen {
                        Label(AppLocalization.string("Frozen"), systemImage: "snowflake")
                            .font(.footnote).foregroundStyle(.tint)
                    }
                    HStack(spacing: SpectraLayout.Space.l) {
                        Button(AppLocalization.string(output.frozen ? "Thaw Coin" : "Freeze Coin")) {
                            Task { await setFrozen(output, !output.frozen) }
                        }
                        if output.confirmations == 0, offersChildPaysForParent {
                            Button(AppLocalization.string("Speed Up With a Child Transaction")) { speedingUp = output }
                        }
                    }
                    .font(.footnote.weight(.semibold)).buttonStyle(.borderless)
                }
            }
        } header: {
            Text(AppLocalization.format("Coins (%lld)", coins.outputs.count))
        }
    }

    @ViewBuilder
    private func addressSection(_ title: String, _ rows: [OwnedAddressCoins], _ coins: WalletCoins) -> some View {
        if !rows.isEmpty {
            Section(title) {
                SpectraListRows(rows, id: \.address) { row in
                    VStack(alignment: .leading, spacing: SpectraLayout.Space.xxs) {
                        HStack {
                            if let index = row.index {
                                Text(verbatim: "#\(index)").font(.footnote.monospacedDigit()).foregroundStyle(.secondary)
                            }
                            Spacer()
                            BalanceText(
                                text: AmountPresentation.exactAmount(row.balance, symbol: coins.symbol),
                                isHidden: store.preferences.hideBalances)
                                .font(.subheadline).monospacedDigit()
                        }
                        addressText(row.address)
                        if !row.used {
                            Text(AppLocalization.string("Unused")).font(.caption).foregroundStyle(.secondary)
                        }
                    }
                }
            }
        }
    }

    private func addressText(_ address: String) -> some View {
        CopyButton(value: displayAddress(chain: wallet.chainId, address: address), padded: false) {
            Text(readableAddress(address, chain: wallet.chainId)).font(.footnote.monospaced())
                .lineLimit(1).truncationMode(.middle)
        }
    }

    private func load() async {
        guard !isLoading else { return }
        isLoading = true
        defer { isLoading = false }
        do {
            coins = try await store.bridge.ready().walletCoins(walletId: wallet.id)
            error = nil
        } catch {
            self.error = userErrorMessage(error)
        }
    }

    /// Core keeps which coins are frozen; the list is read again to show it.
    private func setFrozen(_ output: UnspentOutput, _ frozen: Bool) async {
        do {
            try await store.bridge.ready().setCoinFrozen(
                walletId: wallet.id, txid: output.txid, vout: output.vout, frozen: frozen)
            actionError = nil
        } catch {
            actionError = userErrorMessage(error)
        }
        await load()
    }
}

/// Speeding up the unconfirmed transaction that pays the wallet `output`:
/// core builds a child spending it back to the wallet at a fee that lifts
/// both to the rate given, and the stages sign and broadcast it.
private struct ChildPaysForParentView: View {
    let store: AppState
    let wallet: WalletState
    let output: UnspentOutput
    @State private var feeRate = ""

    var body: some View {
        WalletOperationSheet(
            store: store, wallet: wallet, title: AppLocalization.string("Speed Up With a Child Transaction"),
            authenticationReason: AppLocalization.format("Authenticate to sign from %@", wallet.name),
            submittedText: AppLocalization.format("Waiting for %@ to confirm this send.", wallet.chainName),
            formIsComplete: !feeRate.trimmingCharacters(in: .whitespaces).isEmpty,
            build: build
        ) {
            coin
            Section {
                TextField(AppLocalization.string("Fee Rate (sat/vB)"), text: $feeRate)
                    .keyboardType(.decimalPad).monospacedDigit()
            } footer: {
                Text(AppLocalization.string("A child transaction spends this coin at a fee that lifts the transaction paying it to the rate given."))
            }
        } summary: { _ in
            coin
        }
    }

    private var coin: some View {
        Section {
            LabeledContent(AppLocalization.string("Coin")) {
                Text(verbatim: output.outpoint).font(.footnote.monospaced()).lineLimit(1).truncationMode(.middle)
            }
            LabeledContent(AppLocalization.string("Amount"),
                           value: AmountPresentation.exactAmount(output.amount, symbol: wallet.chainId.coinSymbol))
        }
    }

    private func build() async throws -> SendArtifact {
        try await store.bridge.ready().buildBitcoinChildPaysForParent(
            walletId: wallet.id, txid: output.txid, vout: output.vout,
            feeRate: AmountPresentation.canonicalDecimalInput(feeRate))
    }
}

extension UnspentOutput: @retroactive Identifiable {
    public var id: String { outpoint }
}

extension UnspentOutput {
    var outpoint: String { "\(txid):\(vout)" }
    /// Whether a send may be told to spend it: it has confirmed, nothing
    /// holds it back and the user has not frozen it. Core refuses any other
    /// coin a send names.
    var isChoosable: Bool { confirmations > 0 && hold == nil && !frozen }
    var confirmationsText: String {
        confirmations == 0
            ? AppLocalization.string("Unconfirmed")
            : AppLocalization.format("%lld confirmations", count: Int(confirmations), Int(confirmations))
    }
}

extension CoinHold {
    /// What holds the coin back from a send, as the coins page says it.
    var title: String {
        switch self {
        case .maturing: AppLocalization.string("Maturing")
        case .inscribed: AppLocalization.string("Inscribed")
        case .assets: AppLocalization.string("Carries Other Assets")
        case .unlisted: AppLocalization.string("Not Listed by the Ordinals Indexer")
        case .postageSized: AppLocalization.string("May Carry an Inscription")
        }
    }

    var systemImage: String {
        switch self {
        case .maturing: "hourglass"
        case .inscribed: "seal"
        case .assets: "square.stack.3d.up"
        case .unlisted, .postageSized: "questionmark.circle"
        }
    }
}
