import SpectraCore
import SwiftUI

/// The approvals an EVM wallet has granted — a token's allowances, its own and
/// those kept in Permit2, an approval of a single NFT, and an NFT collection's
/// operators — as core reads them from its indexer and confirms live, and
/// revoking one: core builds the revocation as a send, and this page signs and
/// broadcasts it through the same stages.
struct WalletApprovalsView: View {
    let store: AppState
    let wallet: WalletState
    @State private var approvals: TokenApprovals?
    @State private var error: String?
    @State private var isLoading = false
    @State private var revoking: TokenApproval?

    var body: some View {
        List {
            if let approvals {
                if approvals.approvals.isEmpty {
                    WalletToolEmptySection(message: AppLocalization.string("This wallet has no standing token approvals."))
                }
                Section {
                    ForEach(approvals.approvals, id: \.id) { approval in
                        row(approval)
                    }
                } footer: {
                    if !approvals.complete {
                        Text(AppLocalization.string("Not every approval could be read; more may stand."))
                    }
                }
            } else if let error {
                WalletToolErrorSection(message: error)
            } else {
                WalletToolLoadingSection()
            }
        }
        .navigationTitle(WalletAction.tokenApprovals.title).inlineNavigationTitle()
        .pageRefreshable { await load() }
        .task { await load() }
        .pageSheet(item: $revoking, onDismiss: { Task { await load() } }) { approval in
            NavigationStack { RevokeApprovalView(store: store, wallet: wallet, approval: approval) }
        }
    }

    private func row(_ approval: TokenApproval) -> some View {
        VStack(alignment: .leading, spacing: SpectraLayout.Space.xs) {
            HStack {
                Text(approval.symbol.isEmpty ? AppLocalization.string("Token") : approval.symbol)
                    .font(.subheadline.weight(.semibold))
                Spacer()
                Text(approval.amountText)
                    .font(.subheadline).monospacedDigit()
                    .multilineTextAlignment(.trailing)
                    .lineLimit(1).truncationMode(.middle)
                    .foregroundStyle(approval.unlimited ? Color.spectraWarning : Color.primary)
            }
            if approval.kind == .permit2 {
                Text(AppLocalization.string("Kept in Permit2")).font(.caption).foregroundStyle(.secondary)
            }
            if let expiresAt = approval.expiresAt {
                Text(AppLocalization.format(
                    "Expires %@", Date(timeIntervalSince1970: TimeInterval(expiresAt)).appFormatted(time: .shortened)))
                    .font(.caption).foregroundStyle(.secondary)
            }
            Text(readableAddress(approval.token, chain: wallet.chainId)).font(.caption2.monospaced())
                .lineLimit(1).truncationMode(.middle)
            HStack {
                Text(AppLocalization.string("Spender")).font(.caption).foregroundStyle(.secondary)
                Text(readableAddress(approval.spender, chain: wallet.chainId)).font(.caption2.monospaced())
                    .lineLimit(1).truncationMode(.middle)
            }
            if !wallet.signing.isWatchOnly {
                Button(role: .destructive) { revoking = approval } label: {
                    Text(AppLocalization.string("Revoke"))
                }.font(.caption.weight(.semibold))
            }
        }.padding(.vertical, SpectraLayout.Space.xxs)
    }

    private func load() async {
        guard !isLoading else { return }
        isLoading = true
        defer { isLoading = false }
        do {
            approvals = try await store.bridge.ready().walletTokenApprovals(walletId: wallet.id)
            error = nil
        } catch {
            self.error = userErrorMessage(error)
        }
    }
}

extension TokenApproval: @retroactive Identifiable {
    public var id: String { "\(kind):\(token):\(spender)" }
}

@MainActor
private extension TokenApproval {
    /// What it lets the spender move.
    var amountText: String {
        switch kind {
        case .operator: AppLocalization.string("Every NFT of the collection")
        case .nft(let tokenId): AppLocalization.format("NFT %@", tokenId)
        case .allowance, .permit2: unlimited ? AppLocalization.string("Unlimited") : allowance ?? "—"
        }
    }
}

private extension ApprovalKind {
    /// What revoking an approval of this kind does.
    var revocationText: String {
        switch self {
        case .allowance:
            AppLocalization.string("This sets the allowance to zero. The spender can no longer move this token from the wallet.")
        case .permit2:
            AppLocalization.string("This ends the approval. The spender can no longer move this token through Permit2.")
        case .nft:
            AppLocalization.string("This ends the approval. The spender can no longer move this NFT from the wallet.")
        case .operator:
            AppLocalization.string("This ends the approval. The operator can no longer move this collection's NFTs from the wallet.")
        }
    }

    /// What the sheet says once the revocation is submitted.
    var submittedText: String {
        switch self {
        case .allowance: AppLocalization.string("Submitted. The allowance is zero once it confirms.")
        case .permit2, .nft, .operator: AppLocalization.string("Submitted. The approval ends once it confirms.")
        }
    }
}

/// Building, signing and broadcasting one revocation.
private struct RevokeApprovalView: View {
    let store: AppState
    let wallet: WalletState
    let approval: TokenApproval

    var body: some View {
        WalletOperationSheet(
            store: store, wallet: wallet, title: AppLocalization.string("Revoke Approval"),
            authenticationReason: AppLocalization.format("Authenticate to revoke an approval from %@", wallet.name),
            submittedText: approval.kind.submittedText,
            build: {
                try await store.bridge.ready().buildApprovalRevocation(
                    walletId: wallet.id, token: approval.token, spender: approval.spender, approval: approval.kind)
            }
        ) { _ in
            Section {
                LabeledContent(AppLocalization.string("Token"), value: approval.symbol.isEmpty ? approval.token : approval.symbol)
                LabeledContent(AppLocalization.string("Spender")) {
                    Text(readableAddress(approval.spender, chain: wallet.chainId)).font(.caption.monospaced())
                        .lineLimit(1).truncationMode(.middle)
                }
            } footer: {
                Text(approval.kind.revocationText)
            }
        }
    }
}
