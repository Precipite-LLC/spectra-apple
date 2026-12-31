import SpectraCore
import SwiftUI

/// The rows and buttons a wallet's page draws from core's `WalletActions`.
/// Core decides what a wallet offers and says what each action does; these
/// views give each action its words and symbol and nothing more.
extension WalletAction {
    var title: String {
        switch self {
        case .send: AppLocalization.string("Send")
        case .multisig: AppLocalization.string("Multisig")
        case .receive: AppLocalization.string("Receive")
        case .history: AppLocalization.string("History")
        case .openInExplorer: AppLocalization.string("Explorer")
        case .addKeys: AppLocalization.string("Add Keys")
        case .stake: AppLocalization.string("Staking")
        case .stakingRewards: AppLocalization.string("Staking Rewards")
        case .scanBlocks: AppLocalization.string("Sync Local Wallet")
        case .importKeyImages: AppLocalization.string("Key Images")
        case .signOffline: AppLocalization.string("Offline Signing")
        case .proofs: AppLocalization.string("Proofs")
        case .coins: AppLocalization.string("Addresses and Coins")
        case .heldTokens: AppLocalization.string("Tokens Held")
        case .tokenApprovals: AppLocalization.string("Token Approvals")
        case .nfts: AppLocalization.string("NFTs")
        case .brc20Transfers: AppLocalization.string("BRC-20 Transfers")
        case .dapps: AppLocalization.string("Dapps")
        case .deploySafe: AppLocalization.string("New Safe")
        case .shieldedFunds: AppLocalization.string("Shielded Funds")
        case .mwebFunds: AppLocalization.string("MWEB Funds")
        case .networkAccount: AppLocalization.string("Network Account")
        case .accessKeys: AppLocalization.string("Access Keys")
        case .tokenStorage: AppLocalization.string("Token Storage")
        case .coinObjects: AppLocalization.string("Coin Objects")
        case .getTestCoins: AppLocalization.string("Get Test Coins")
        case .tokenAccounts: AppLocalization.string("Token Accounts")
        case .trustLines: AppLocalization.string("Trust Lines")
        case .signMessage: AppLocalization.string("Sign Message")
        case .verifyMessage: AppLocalization.string("Verify Message")
        case .addToNetwork: AppLocalization.string("Add to Another Network")
        case .rename: AppLocalization.string("Name")
        case .revealPhrase: AppLocalization.string("Show Seed Phrase")
        case .revealPassphrase: AppLocalization.string("Show Passphrase")
        case .exportKeys: AppLocalization.string("Export Keys")
        case .delete: AppLocalization.string("Delete Wallet")
        }
    }

    var systemImage: String {
        switch self {
        case .send: "arrow.up.right"
        case .multisig: "signature"
        case .receive: "arrow.down.left"
        case .history: "clock.arrow.circlepath"
        case .openInExplorer: "safari"
        case .addKeys: "key"
        case .stake: "link.circle"
        case .stakingRewards: "gift"
        case .scanBlocks: "square.stack.3d.down.right"
        case .importKeyImages: "arrow.left.arrow.right"
        case .signOffline: "wifi.slash"
        case .proofs: SystemSymbol.paymentProof
        case .coins: "list.bullet.rectangle"
        case .heldTokens: "circle.hexagongrid"
        case .tokenApprovals: "checkmark.shield"
        case .nfts: "square.on.square"
        case .brc20Transfers: "text.badge.checkmark"
        case .dapps: "globe"
        case .deploySafe: "person.2"
        case .shieldedFunds: "eye.slash"
        case .mwebFunds: "eye.slash.circle"
        case .networkAccount: "gauge.with.dots.needle.33percent"
        case .accessKeys: SystemSymbol.accessKeys
        case .tokenStorage: "archivebox"
        case .coinObjects: "circle.grid.3x3"
        case .getTestCoins: "drop"
        case .tokenAccounts: "tray"
        case .trustLines: "link"
        case .signMessage: "signature"
        case .verifyMessage: "checkmark.seal"
        case .addToNetwork: "plus.square.on.square"
        case .rename: "pencil"
        case .revealPhrase, .revealPassphrase: DeviceBiometry.current.symbol
        case .exportKeys: "key.horizontal"
        case .delete: "trash"
        }
    }
}

extension WalletActions {
    func actions(in section: WalletActionSection) -> [WalletActionOffer] {
        actions.filter { $0.section == section }
    }
}

/// Send, receive and history: one button each, in core's order, drawn as
/// Home draws Send and Receive. Side by side while the words fit, stacked
/// at accessibility sizes, never broken mid-word.
struct WalletEverydayActionBar: View {
    let offers: [WalletActionOffer]
    let perform: (WalletAction) -> Void
    @Environment(\.dynamicTypeSize) private var dynamicTypeSize

    var body: some View {
        (dynamicTypeSize.isAccessibilitySize
            ? AnyLayout(VStackLayout(spacing: SpectraLayout.Space.s))
            : AnyLayout(HStackLayout(spacing: SpectraLayout.Space.s))) {
            ForEach(offers, id: \.action) { offer in
                SpectraQuickAction(title: offer.action.title, systemImage: offer.action.systemImage) { perform(offer.action) }
                    .accessibilityHint(AppLocalization.string(offer.note))
            }
        }
    }
}

/// What the wallet's network adds, one row each, named; what it does is the
/// first thing its page says, and VoiceOver's hint.
struct WalletNetworkActionsCard: View {
    let offers: [WalletActionOffer]
    let perform: (WalletAction) -> Void

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            ForEach(Array(offers.enumerated()), id: \.element.action) { index, offer in
                if index > 0 { Divider().padding(.leading, SpectraLayout.iconDividerInset) }
                Button {
                    spectraHaptic(.light)
                    perform(offer.action)
                } label: {
                    HStack(spacing: SpectraLayout.Space.m) {
                        SpectraRowIcon(systemName: offer.action.systemImage)
                        Text(offer.action.title).foregroundStyle(Color.primary)
                        Spacer(minLength: SpectraLayout.Space.s)
                        Image(systemName: "chevron.right").font(.footnote.weight(.semibold))
                            .foregroundStyle(.tertiary)
                    }.spectraRowPadding()
                }
                .buttonStyle(.plain)
                .accessibilityHint(AppLocalization.string(offer.note))
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .spectraCardFill()
    }
}

/// What the network does not do for this wallet, or does only with the
/// user's endpoint: the limits and coverage the setup page showed. Draws
/// nothing when there is nothing to say.
struct WalletNetworkNotesCard: View {
    let summary: WalletSetupSummary

    private var gaps: [(String, CapabilityCoverage)] {
        var reads = [
            (AppLocalization.string("Balance"), summary.balance),
            (AppLocalization.string("History"), summary.history),
        ]
        if let tokens = summary.tokenDiscovery { reads.append((AppLocalization.string("Token Discovery"), tokens)) }
        return reads.filter { $0.1 != .configured }
    }

    var body: some View {
        let gaps = gaps
        if !summary.limits.isEmpty || !gaps.isEmpty {
            VStack(alignment: .leading, spacing: SpectraLayout.Space.s) {
                Text(AppLocalization.string("About This Network")).font(.headline)
                ForEach(gaps, id: \.0) { title, coverage in
                    HStack {
                        Text(title).font(.subheadline)
                        Spacer()
                        Text(coverage.title).font(.subheadline).foregroundStyle(Color.spectraWarning)
                    }
                }
                ForEach(summary.limits, id: \.self) { limit in
                    Label(limit.explanation, systemImage: "info.circle").font(.footnote).foregroundStyle(.secondary)
                }
            }
            .padding(SpectraLayout.Space.l).frame(maxWidth: .infinity, alignment: .leading)
            .spectraCardFill()
        }
    }
}
