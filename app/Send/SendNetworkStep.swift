import SpectraCore
import SwiftUI

/// The send flow's network page: fee estimates and the per-chain options that
/// go with them.
///
/// Nothing here reads the flow's own state — the step, the scanner, the
/// address-book selection — so it is its own view, a diffing boundary: a step
/// change does not re-evaluate every fee row.
struct SendNetworkStep: View {
    @Bindable var store: AppState

    /// The quote for the selected holding; nil while none is current.
    private var quote: OwnedSendPreview? { store.sendQuote }

    private func hasNetworkSendSections(for coin: AssetHolding?) -> Bool {
        coin?.chainId.hasSendPreview ?? false
    }

    /// The quoted fee, with its display-currency value when core had one.
    private func networkFeeText(_ quote: OwnedSendPreview, chain: Chain) -> String {
        AppLocalization.format(
            "Estimated Network Fee: %@",
            store.amounts.compactNetworkFee(quote.preview.estimatedNetworkFee, value: quote.networkFeeValue, chain: chain))
    }

    var body: some View {
        networkStep(selectedCoin: selectedCoin)
    }

    private var selectedCoin: AssetHolding? {
        store.availableSendCoins(for: store.sendFlow.walletId).first(where: { $0.id == store.sendFlow.holdingKey })
    }

    @ViewBuilder
    private func networkStep(selectedCoin: AssetHolding?) -> some View {
        // Shown inside the review's disclosure, which already names it: no
        // page header of its own.
        if hasNetworkSendSections(for: selectedCoin) {
            networkCard(selectedCoin: selectedCoin)
        } else {
            noNetworkPreviewCard(selectedCoin: selectedCoin)
        }
    }

    private func noNetworkPreviewCard(selectedCoin: AssetHolding?) -> some View {
        VStack(alignment: .leading, spacing: SpectraLayout.Space.m) {
            networkSectionHeader(AppLocalization.string("Network"))
            if let selectedCoin {
                Text(AppLocalization.format("Spectra will prepare the %@ transfer with the default %@ network policy.", selectedCoin.symbol, selectedCoin.chainName))
                    .font(.subheadline)
                    .foregroundStyle(.secondary)
            } else {
                Text(AppLocalization.string("Select an asset to load network details."))
                    .font(.subheadline)
                    .foregroundStyle(.secondary)
            }
        }
        .padding(SpectraLayout.Space.l)
        .frame(maxWidth: .infinity, alignment: .leading)
        .spectraCardFill()
    }

    // MARK: - Network fee card

    @ViewBuilder
    private func networkCard(selectedCoin: AssetHolding?) -> some View {
        VStack(alignment: .leading, spacing: 0) {
            networkCardContent(selectedCoin: selectedCoin)
        }
        .padding(SpectraLayout.Space.l)
        .frame(maxWidth: .infinity, alignment: .leading)
        .spectraElevatedFill()
    }

    /// One branch per preview shape. The chain decides which, through the
    /// registry; nothing here names one.
    @ViewBuilder
    private func networkCardContent(selectedCoin: AssetHolding?) -> some View {
        if let selectedCoin {
            let chain = selectedCoin.chainId
            if chain.isEVM {
                evmNetworkContent(selectedCoin: selectedCoin)
            } else {
                simpleFeeContent(selectedCoin: selectedCoin, chain: chain)
            }
            sendPreviewDetailsContent(for: selectedCoin)
            let offered = SendFlowState.optionsOffered(selectedCoin)
            if offered.feeRate || offered.feePriority || offered.coins || offered.furtherRecipients {
                Divider().opacity(SpectraLayout.dividerOpacity).padding(.vertical, SpectraLayout.Space.s)
                SendOptionsView(store: store, coin: selectedCoin, offered: offered)
            }
        }
    }

    // MARK: — Network sub-sections

    /// A typed value that keeps its name and unit beside it once filled: a
    /// placeholder alone left Max Fee and Priority Fee looking the same. The
    /// placeholder is the quote's value, not the name beside it again.
    private func labeledField(
        _ title: String, unit: String?, estimate: String?, text: Binding<String>, keyboard: UIKeyboardType
    ) -> some View {
        HStack(spacing: SpectraLayout.Space.s) {
            Text(title).font(.subheadline).foregroundStyle(.secondary)
            TextField(text: text, prompt: Text(verbatim: estimate ?? "")) { Text(title) }
                .keyboardType(keyboard).multilineTextAlignment(.trailing).monospacedDigit()
            if let unit { Text(verbatim: unit).font(.subheadline).foregroundStyle(.secondary) }
        }
        .padding(.horizontal, SpectraLayout.Space.m).padding(.vertical, SpectraLayout.Space.s)
        .frame(minHeight: 44)
        .spectraInputFieldStyle(cornerRadius: SpectraLayout.Radius.inner)
    }

    @ViewBuilder
    private func evmNetworkContent(selectedCoin: AssetHolding) -> some View {
        VStack(alignment: .leading, spacing: SpectraLayout.Space.s) {
            networkSectionHeader(AppLocalization.format("%@ Network", selectedCoin.chainName))
            let terms = store.sendFlow.quotedEvmTerms
            Toggle(AppLocalization.string("Use Custom Fees"), isOn: Bindable(store.sendFlow).useCustomEvmFees)
            if store.sendFlow.useCustomEvmFees {
                labeledField(
                    AppLocalization.string("Max Fee"), unit: "gwei", estimate: terms.map { AmountPresentation.decimalFieldText($0.maxFeePerGasGwei) },
                    text: Bindable(store.sendFlow).customEvmMaxFeeGwei, keyboard: .decimalPad)
                labeledField(
                    AppLocalization.string("Priority Fee"), unit: "gwei",
                    estimate: terms.map { AmountPresentation.decimalFieldText($0.maxPriorityFeePerGasGwei) },
                    text: Bindable(store.sendFlow).customEvmPriorityFeeGwei, keyboard: .decimalPad)
                if let customEvmFeeValidationError = store.sendFlow.customEvmFeeValidationError {
                    Text(customEvmFeeValidationError).font(.caption).foregroundStyle(.red)
                } else {
                    Text(AppLocalization.string("Custom EIP-1559 fees are applied to this send and preview."))
                        .font(.caption).foregroundStyle(.secondary)
                }
            }
            Toggle(AppLocalization.string("Manual Nonce"), isOn: Bindable(store.sendFlow).evmManualNonceEnabled)
            if store.sendFlow.evmManualNonceEnabled {
                labeledField(
                    AppLocalization.string("Nonce"), unit: nil, estimate: terms.map { String($0.nonce) },
                    text: Bindable(store.sendFlow).evmManualNonce, keyboard: .numberPad)
                if let evmNonceValidationError = store.sendFlow.evmNonceValidationError {
                    Text(evmNonceValidationError).font(.caption).foregroundStyle(.red)
                }
            }
            if store.sendFlow.isPreparingPreview {
                SpectraLoadingRow(title: AppLocalization.string("Loading nonce and fee estimate..."))
            } else if let quote, case .evm(let quoted) = quote.preview.terms {
                Divider().opacity(SpectraLayout.dividerOpacity)
                SpectraValueRow(label: AppLocalization.string("Nonce"), value: "\(quoted.nonce)")
                SpectraValueRow(label: AppLocalization.string("Gas Limit"), value: quoted.gasLimit.formatted(.number.locale(AppLocalization.locale)))
                SpectraValueRow(label: AppLocalization.string("Max Fee"), value: store.amounts.compactGasPrice(gwei: quoted.maxFeePerGasGwei))
                SpectraValueRow(label: AppLocalization.string("Priority Fee"), value: store.amounts.compactGasPrice(gwei: quoted.maxPriorityFeePerGasGwei))
            } else if let error = store.sendFlow.previewError {
                Label(error, systemImage: "exclamationmark.triangle.fill").font(.caption).foregroundStyle(.red)
            } else {
                // The amount and recipient are in by this page; a missing
                // quote is one still on its way.
                SpectraLoadingRow(title: AppLocalization.string("Loading nonce and fee estimate..."))
            }
        }
    }

    /// The fee card for every chain but the EVM family, whose card carries
    /// fee and nonce overrides. A UTXO preview's rate, size, inputs and change
    /// are the detail rows below it.
    @ViewBuilder
    private func simpleFeeContent(selectedCoin: AssetHolding, chain: Chain) -> some View {
        let chainName = selectedCoin.chainName
        VStack(alignment: .leading, spacing: SpectraLayout.Space.s) {
            networkSectionHeader(AppLocalization.format("%@ Network", chainName))
            if store.sendFlow.isPreparingPreview {
                SpectraLoadingRow(title: AppLocalization.format("Loading %@ fee estimate...", chainName))
            } else if let quote {
                Text(networkFeeText(quote, chain: chain)).font(.subheadline.weight(.semibold))
                if case .budget(let maximumFee) = quote.preview.terms {
                    SpectraValueRow(
                        label: AppLocalization.string("Most it can cost"),
                        value: store.amounts.formattedNetworkFee(maximumFee, chain: chain))
                }
                if !selectedCoin.isNativeCoin {
                    Text(AppLocalization.format("Token transfers on %@ pay network fees in %@. Keep a %@ balance for fees.", chainName, chain.feeSymbol, chain.feeSymbol))
                        .font(.caption).foregroundStyle(.secondary)
                }
            } else if let error = store.sendFlow.previewError {
                Label(error, systemImage: "exclamationmark.triangle.fill").font(.caption).foregroundStyle(.red)
            } else {
                SpectraLoadingRow(title: AppLocalization.format("Loading %@ fee estimate...", chainName))
            }
            Text(AppLocalization.format("Spectra signs and broadcasts %@ transfers in-app.", chain.displayName))
                .font(.caption).foregroundStyle(.secondary)
        }
    }

    /// What the fee section above has not already said. The amount page
    /// states the balance and the maximum, so those are not repeated here.
    @ViewBuilder
    private func sendPreviewDetailsContent(for selectedCoin: AssetHolding) -> some View {
        if let preview = store.sendPreview(for: selectedCoin), preview.hasDetailRows {
            VStack(alignment: .leading, spacing: SpectraLayout.Space.s) {
                Divider().opacity(SpectraLayout.dividerOpacity).padding(.vertical, SpectraLayout.Space.xs)
                if let feeBasis = preview.feeBasis {
                    SpectraValueRow(label: AppLocalization.string("Fee Basis"), value: feeBasis.localizedText)
                }
                if let estimatedTransactionBytes = preview.estimatedTransactionBytes {
                    SpectraValueRow(label: AppLocalization.string("Estimated Size"), value: AppLocalization.format("%lld bytes", count: Int(estimatedTransactionBytes), estimatedTransactionBytes))
                }
                if case .utxo(_, let selectedInputCount, let usesChangeOutput, let unlistedBalance) = preview.terms {
                    SpectraValueRow(label: AppLocalization.string("Selected Inputs"), value: "\(selectedInputCount)")
                    SpectraValueRow(label: AppLocalization.string("Change Output"), value: AppLocalization.string(usesChangeOutput ? "Yes" : "No"))
                    if let unlistedBalance {
                        SpectraValueRow(
                            label: AppLocalization.string("Not Counted"),
                            value: store.amounts.formattedNativeAmount(unlistedBalance, chain: selectedCoin.chainId))
                        Text(AppLocalization.string("The Ordinals indexer does not list these coins. They may carry inscriptions or runes, so no send spends them."))
                            .font(.caption).foregroundStyle(.secondary)
                    }
                }
            }
        }
    }
}

/// Shared by the network card and the no-preview card that replaces it.
@ViewBuilder
private func networkSectionHeader(_ title: String) -> some View {
    Text(title)
        .font(.caption.weight(.semibold))
        .foregroundStyle(.secondary)
        .textCase(.uppercase)
        .padding(.bottom, SpectraLayout.Space.s)
}
