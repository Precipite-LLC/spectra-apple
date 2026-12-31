import SpectraCore
import SwiftUI

/// The NFTs a wallet holds, as core reads them: an EVM wallet's ERC-721 and
/// ERC-1155 tokens from its network's Blockscout inventory, a Cardano
/// wallet's CIP-25 and CIP-68 assets from their metadata, a Bitcoin wallet's
/// Ordinals inscriptions from the Ordinals indexer. Sending one, core checks
/// the standard and the wallet's holding and builds the transfer as a send,
/// which this page signs and broadcasts through the same stages. Token
/// images are not loaded: a token's metadata can point at any host, and
/// fetching from it tells that host who looked.
struct WalletNftsView: View {
    let store: AppState
    let wallet: WalletState
    @State private var nfts: WalletNfts?
    @State private var error: String?
    @State private var isLoading = false
    @State private var sending: WalletNft?

    var body: some View {
        SpectraList {
            if let nfts {
                if nfts.nfts.isEmpty {
                    WalletToolEmptySection(message: AppLocalization.string("This wallet holds no NFTs."))
                }
                Section {
                    SpectraListRows(nfts.nfts) { row($0) }
                } footer: {
                    if !nfts.complete {
                        Text(AppLocalization.string("The explorer's list stopped short; the wallet may hold more NFTs."))
                    }
                }
            } else if let error {
                WalletToolErrorSection(message: error)
            } else {
                WalletToolLoadingSection()
            }
        }
        .navigationTitle(WalletAction.nfts.title).inlineNavigationTitle()
        .pageRefreshable { await load() }
        .task { await load() }
        .pageSheet(item: $sending, onDismiss: { Task { await load() } }) { nft in
            NavigationStack { SendNftView(store: store, wallet: wallet, nft: nft) }
        }
    }

    private func row(_ nft: WalletNft) -> some View {
        VStack(alignment: .leading, spacing: SpectraLayout.Space.xs) {
            HStack {
                Text(verbatim: nft.title).font(.subheadline.weight(.semibold)).lineLimit(1)
                Spacer()
                if nft.standard == .erc1155 {
                    Text(verbatim: "×\(nft.quantity)").font(.subheadline).monospacedDigit().lineLimit(1)
                }
            }
            Text(verbatim: nft.standard.numbersTokens ? "#\(nft.tokenId)" : nft.tokenId)
                .font(.footnote.monospaced()).foregroundStyle(.secondary)
                .lineLimit(1).truncationMode(.middle)
            Text(readableAddress(nft.contract, chain: wallet.chainId)).font(.caption.monospaced())
                .lineLimit(1).truncationMode(.middle)
            if !wallet.signing.isWatchOnly {
                Button(AppLocalization.string("Send")) { sending = nft }.font(.footnote.weight(.semibold))
            }
        }.padding(.vertical, SpectraLayout.Space.xxs)
    }

    private func load() async {
        guard !isLoading else { return }
        isLoading = true
        defer { isLoading = false }
        do {
            nfts = try await store.bridge.ready().walletNfts(walletId: wallet.id)
            error = nil
        } catch {
            self.error = userErrorMessage(error)
        }
    }
}

extension WalletNft: @retroactive Identifiable {
    public var id: String { "\(contract):\(tokenId)" }
    /// The token's own name, else its collection's, else its standard.
    var title: String {
        if let name, !name.isEmpty { return name }
        return collection.isEmpty ? standard.label : collection
    }
}

extension NftStandard {
    var label: String {
        switch self {
        case .erc721: "ERC-721"
        case .erc1155: "ERC-1155"
        case .cip25: "CIP-25"
        case .cip68: "CIP-68"
        case .ordinals: "Ordinals"
        }
    }

    /// An EVM collection's: a contract and a token id, rather than a Cardano
    /// policy and asset name.
    var isEvm: Bool { self == .erc721 || self == .erc1155 }

    /// Whether a token is known by a number, shown as `#<number>`: an EVM
    /// token id, an inscription's number. A Cardano asset name is not one.
    var numbersTokens: Bool {
        switch self {
        case .erc721, .erc1155, .ordinals: true
        case .cip25, .cip68: false
        }
    }

    /// What the token's `contract` is called: an EVM contract, a Cardano
    /// policy, an inscription's id.
    var contractTitle: String {
        switch self {
        case .erc721, .erc1155: AppLocalization.string("Contract")
        case .cip25, .cip68: AppLocalization.string("Policy ID")
        case .ordinals: AppLocalization.string("Inscription ID")
        }
    }
}

/// Sending one NFT: the recipient, and how many of an ERC-1155 token (one
/// of anything else, an inscription included); then the transaction core
/// builds, signed and broadcast through the stages.
private struct SendNftView: View {
    let store: AppState
    let wallet: WalletState
    let nft: WalletNft
    @State private var recipient = ""
    @State private var quantity = "1"

    var body: some View {
        WalletOperationSheet(
            store: store, wallet: wallet, title: AppLocalization.string("Send NFT"),
            authenticationReason: AppLocalization.format("Authenticate to send an NFT from %@", wallet.name),
            submittedText: AppLocalization.string("Submitted. The token moves once it confirms."),
            formIsComplete: !recipient.trimmingCharacters(in: .whitespaces).isEmpty,
            build: build
        ) {
            token
            Section {
                AddressEntryRow(
                    title: AppLocalization.string("Destination Address"), text: $recipient, chain: wallet.chainId,
                    contacts: store.addressBook.entries.filter { $0.chainId == wallet.chainId })
                if nft.standard == .erc1155 {
                    TextField(AppLocalization.string("Quantity"), text: $quantity)
                        .keyboardType(.numberPad).monospacedDigit()
                }
            } footer: {
                if nft.standard == .erc1155 {
                    Text(AppLocalization.format("This wallet holds %@ of this token.", nft.quantity))
                }
            }
        } summary: { artifact in
            token
            if let artifact, case let .transferNft(_, _, _, quantity, _) = artifact.operation {
                Section {
                    LabeledContent(AppLocalization.string("To")) {
                        Text(readableAddress(artifact.recipient, chain: artifact.chainId)).font(.footnote.monospaced())
                            .lineLimit(1).truncationMode(.middle)
                    }
                    LabeledContent(AppLocalization.string("Quantity"), value: quantity)
                    if let carried = artifact.review.transferTerms?.carriedNative {
                        LabeledContent(AppLocalization.string("Sent With It"),
                                       value: AmountPresentation.exactAmount(carried, symbol: artifact.chainId.coinSymbol))
                    }
                } footer: {
                    if nft.standard.isEvm {
                        Text(AppLocalization.string("A contract recipient must accept the token, or the transfer is refused and only the fee is spent."))
                    }
                }
            }
        }
    }

    private var token: some View {
        Section {
            LabeledContent(AppLocalization.string("Token"), value: nft.title)
            LabeledContent(AppLocalization.string(nft.standard.numbersTokens ? "Token ID" : "Asset Name")) {
                Text(verbatim: nft.tokenId).font(.footnote.monospaced()).lineLimit(1).truncationMode(.middle)
            }
            LabeledContent(AppLocalization.string("Standard"), value: nft.standard.label)
            LabeledContent(nft.standard.contractTitle) {
                Text(readableAddress(nft.contract, chain: wallet.chainId)).font(.footnote.monospaced())
                    .lineLimit(1).truncationMode(.middle)
            }
        }
    }

    private func build() async throws -> SendArtifact {
        let recipient = recipient.trimmingCharacters(in: .whitespacesAndNewlines)
        let quantity = nft.standard == .erc1155 ? quantity.trimmingCharacters(in: .whitespaces) : "1"
        return try await store.bridge.ready().buildNftTransfer(
            walletId: wallet.id, contract: nft.contract, tokenId: nft.tokenId, quantity: quantity,
            recipient: recipient)
    }
}
