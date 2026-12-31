import SpectraCore
import SwiftUI

/// Setting up a new Safe: its owners, this wallet's own among them to begin
/// with, and how many of them sign. Core derives the Safe's address from
/// those and builds the deployment, which this wallet pays for and sends
/// like any other transaction.
struct WalletDeploySafeView: View {
    let store: AppState
    let wallet: WalletState
    @State private var owners: [MultisigSignerWeight]
    @State private var threshold: UInt64 = 1
    @State private var highThreshold: UInt64 = 1
    @State private var deploying: SafeToDeploy?

    init(store: AppState, wallet: WalletState) {
        self.store = store
        self.wallet = wallet
        _owners = State(initialValue: [MultisigSignerWeight(signer: wallet.address ?? "", weight: 1)])
    }

    var body: some View {
        SpectraForm {
            if let rules = multisigSignerRules(scheme: .safe) {
                MultisigSignerSetSections(
                    store: store, wallet: wallet, rules: rules, title: AppLocalization.string("Owners"),
                    signers: $owners, threshold: $threshold, highThreshold: $highThreshold)
            }
            Section {
                Button(AppLocalization.string("Review")) {
                    deploying = SafeToDeploy(owners: owners.map(\.signer), threshold: threshold)
                }
                .disabled(owners.isEmpty || threshold > UInt64(owners.count))
            } footer: {
                Text(AppLocalization.string("Check every owner's address. A Safe whose owners cannot sign locks what it holds for good."))
            }
        }
        .navigationTitle(WalletAction.deploySafe.title).inlineNavigationTitle()
        .pageSheet(item: $deploying) { safe in
            NavigationStack {
                SafeDeploymentView(store: store, wallet: wallet) {
                    try await store.bridge.ready().buildSafeDeployment(
                        deployerWalletId: wallet.id, owners: safe.owners, threshold: safe.threshold)
                }
            }
        }
    }
}

/// The owners and threshold a review was asked for.
private struct SafeToDeploy: Identifiable {
    let id = UUID()
    let owners: [String]
    let threshold: UInt64
}

/// Building, signing and broadcasting one Safe's deployment. Core adds the
/// Safe to the wallets, watched, once a node takes the transaction.
struct SafeDeploymentView: View {
    let store: AppState
    let wallet: WalletState
    let build: () async throws -> SendArtifact

    var body: some View {
        WalletOperationSheet(
            store: store, wallet: wallet, title: AppLocalization.string("Deploy Safe"),
            authenticationReason: AppLocalization.format("Authenticate to sign from %@", wallet.name),
            submittedText: AppLocalization.string("Submitted. The Safe is now among your wallets as a watched one, and works once this confirms."),
            build: build
        ) { artifact in
            if case let .deploySafe(safe, owners, threshold, version)? = artifact?.operation {
                SafeDeploymentSections(
                    store: store, chain: wallet.chainId, safe: safe, owners: owners, threshold: threshold, version: version)
            }
        }
    }
}

/// The Safe a deployment makes: the address it is to have, its owners in their
/// order and how many of them sign.
struct SafeDeploymentSections: View {
    let store: AppState
    let chain: Chain
    let safe: String
    let owners: [String]
    let threshold: UInt64
    let version: String

    var body: some View {
        Section {
            CopyButton(value: safe, padded: false) {
                Text(readableAddress(safe, chain: chain)).font(.footnote.monospaced())
                    .foregroundStyle(Color.primary)
            }
        } header: {
            Text(AppLocalization.string("The Safe's Address"))
        } footer: {
            Text(AppLocalization.string("The owners, their order and the threshold give it this address. Send nothing to it before the deployment confirms."))
        }
        Section {
            ForEach(owners, id: \.self) { owner in
                VStack(alignment: .leading, spacing: SpectraLayout.Space.xxs) {
                    Text(readableAddress(owner, chain: chain)).font(.footnote.monospaced())
                        .fixedSize(horizontal: false, vertical: true)
                    if let name = store.wallets.first(where: {
                        $0.chainId == chain && $0.address?.lowercased() == owner.lowercased()
                    })?.name {
                        Text(AppLocalization.format("On this device: %@", name))
                            .font(.footnote).foregroundStyle(.secondary)
                    }
                }
            }
            LabeledContent(
                AppLocalization.string("Signatures Needed"),
                value: AppLocalization.format("%lld of %lld", Int64(clamping: threshold), Int64(owners.count)))
            LabeledContent(AppLocalization.string("Safe Version"), value: version)
        } header: {
            Text(AppLocalization.string("Owners"))
        }
    }
}
