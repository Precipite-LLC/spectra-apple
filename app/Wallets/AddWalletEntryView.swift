import SpectraCore
import SwiftUI

/// Add Wallet: choose the network first. Every page after it — the ways of
/// adding a wallet, the formats they accept, the options they offer — is that
/// network's own: a wallet is on one network, and Add to Another Network
/// takes its phrase to the next. Funds Finder sits under the list, for a
/// phrase whose network is unknown.
struct AddWalletEntryView: View {
    let store: AppState
    private static let descriptors = ChainSelectionDescriptor.popularOrder(Chain.all)
    @State private var searchText = ""
    @State private var chosenChain: Chain?
    @State private var isShowingFundsFinder = false
    var body: some View {
        AllChainsSelectionView(
            chainSearchText: $searchText, title: AppLocalization.string("Add Wallet"), descriptors: Self.descriptors,
            selectedChains: [], accessory: .disclosure, toggleSelection: { chosenChain = $0 }
        ) {
            fundsFinderRow
        }
        .navigationDestination(item: $chosenChain) { chain in
            WalletSetupMethodsView(store: store, chain: chain)
        }
        .navigationDestination(isPresented: $isShowingFundsFinder) {
            FundsFinderView(store: store)
        }
    }
    private var fundsFinderRow: some View {
        Button {
            isShowingFundsFinder = true
        } label: {
            HStack(spacing: SpectraLayout.Space.m) {
                SpectraRowIcon(systemName: "magnifyingglass").frame(width: SpectraLayout.Badge.row)
                Text(AppLocalization.string("Find Lost Funds")).font(.headline).foregroundStyle(Color.primary)
                Spacer(minLength: SpectraLayout.Space.s)
                Image(systemName: "chevron.right").font(.footnote.weight(.semibold)).foregroundStyle(.tertiary)
            }
            .spectraRowPadding()
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .spectraCardFill()
    }
}

/// One network's ways of adding a wallet, as core's setup descriptor lists
/// them, each with the formats it accepts there. Opened from a watched
/// wallet's page, the ways of giving that wallet its keys instead, as core
/// offers them for it. Its info button says what the network is.
struct WalletSetupMethodsView: View {
    let store: AppState
    let chain: Chain
    /// The watched wallet the methods give their keys to, and what doing so
    /// means, when the page was opened from that wallet's page.
    var upgrading: (wallet: WalletState, note: String)? = nil
    @Environment(\.dismiss) private var dismiss
    @State private var upgradeMethods: [WalletSetupMethod] = []
    private var descriptor: WalletSetupDescriptor { walletSetupDescriptor(chain: chain) }
    private var options: [WalletSetupOption] {
        guard upgrading != nil else { return descriptor.options }
        return descriptor.options.filter { upgradeMethods.contains($0.method) }
    }
    private var upgradedIsWatchOnly: Bool? {
        upgrading.flatMap { store.wallet(for: $0.wallet.id)?.signing.isWatchOnly }
    }
    var body: some View {
        ZStack {
            SpectraBackdrop().ignoresSafeArea()
            ScrollView(showsIndicators: false) {
                VStack(alignment: .leading, spacing: SpectraLayout.sectionSpacing) {
                    networkHeader
                    if let upgrading {
                        Text(AppLocalization.string(upgrading.note)).font(.subheadline).foregroundStyle(.secondary)
                    }
                    SpectraRowGroup(data: options) { option in
                        Button { begin(option.method) } label: {
                            methodRow(option)
                        }.buttonStyle(.plain)
                    }
                }.spectraScreenPadding()
            }
        }
        .task(id: upgrading?.wallet.id) {
            guard let id = upgrading?.wallet.id else { return }
            upgradeMethods = (try? await store.bridge.ready().walletUpgradeMethods(walletId: id)) ?? []
        }
        // Once the wallet has its keys there is nothing left to give it.
        .onChange(of: upgradedIsWatchOnly) { _, isWatchOnly in
            if isWatchOnly == false { dismiss() }
        }
        // The header names the network; the bar would say it a second time.
        .navigationTitle(upgrading == nil ? "" : WalletAction.addKeys.title)
        .inlineNavigationTitle()
        .toolbar {
            ToolbarItem(placement: .barTrailing) {
                NavigationLink {
                    ChainDetailView(chain: chain)
                } label: {
                    Image(systemName: "info.circle")
                }
                .accessibilityLabel(AppLocalization.string("Network Details"))
            }
        }
        .navigationDestination(
            isPresented: Binding(
                get: { store.walletImport.isPresented && store.walletImport.editingWalletId == nil },
                set: { isPresented in
                    if !isPresented { store.walletImport.isPresented = false }
                }
            )
        ) {
            SetupView(store: store, draft: store.walletImport.draft)
        }
    }
    private func begin(_ method: WalletSetupMethod) {
        if let upgrading {
            store.beginWalletUpgrade(walletId: upgrading.wallet.id, chain: chain, method: method)
        } else {
            store.beginWalletSetup(chain: chain, method: method)
        }
    }
    @ViewBuilder
    private var networkHeader: some View {
        if let entry = chain.entry {
            let row = ChainSelectionDescriptor(chain: chain, entry: entry)
            HStack(spacing: SpectraLayout.Space.m) {
                CoinBadge(artworkName: row.artworkName, fallbackText: row.symbol, color: row.color, size: SpectraLayout.Badge.hero, kind: .chain)
                VStack(alignment: .leading, spacing: SpectraLayout.Space.xxs) {
                    Text(row.title).font(.title2.weight(.bold)).foregroundStyle(Color.primary)
                    Text(row.tagLine).font(.subheadline).foregroundStyle(.secondary)
                }
            }
        }
    }
    private func methodRow(_ option: WalletSetupOption) -> some View {
        HStack(spacing: SpectraLayout.Space.m) {
            Image(systemName: option.method.icon).font(.body.weight(.semibold)).foregroundStyle(Color.primary)
                .frame(width: SpectraLayout.Badge.row, height: SpectraLayout.Badge.row)
                .background(SpectraLayout.insetFill, in: Circle())
            VStack(alignment: .leading, spacing: SpectraLayout.Space.xxs) {
                Text(option.method.title).font(.headline).foregroundStyle(Color.primary)
                if let detail = option.method.detail {
                    Text(detail).font(.subheadline).foregroundStyle(.secondary).multilineTextAlignment(.leading)
                }
            }
            Spacer(minLength: SpectraLayout.Space.s)
            Image(systemName: "chevron.right").font(.footnote.weight(.semibold)).foregroundStyle(.tertiary)
        }.spectraRowPadding()
    }
}

extension WalletSetupOption: @retroactive Identifiable {
    public var id: WalletSetupMethod { method }
}

extension WalletSetupMethod {
    var title: String {
        switch self {
        case .createPhrase: AppLocalization.string("Create New Wallet")
        case .importPhrase: AppLocalization.string("Import Seed Phrase")
        case .importPrivateKey: AppLocalization.string("Import Private Key")
        case .watchAddresses: AppLocalization.string("Watch Addresses")
        case .watchAccountXpub: AppLocalization.string("Watch Account")
        case .watchViewKey: AppLocalization.string("Watch with View Key")
        case .watchMultisig: AppLocalization.string("Watch Multisig")
        }
    }
    /// What the title leaves unsaid: for the ways of watching, which look
    /// alike by name, what each takes.
    var detail: String? {
        switch self {
        case .createPhrase, .importPhrase, .importPrivateKey: nil
        case .watchAddresses: AppLocalization.string("Track public addresses without adding private keys.")
        case .watchAccountXpub: AppLocalization.string("Track a whole account from its extended public key.")
        case .watchViewKey: AppLocalization.string("Scan a wallet's funds from its viewing key, without its spending key.")
        case .watchMultisig: AppLocalization.string("Watch a multisig account from the policy its address derives from.")
        }
    }
    var icon: String {
        switch self {
        case .createPhrase: "plus"
        case .importPhrase: "text.word.spacing"
        case .importPrivateKey: "key"
        case .watchAddresses: "eye"
        case .watchAccountXpub: "binoculars"
        case .watchViewKey: "eye.square"
        case .watchMultisig: "person.2"
        }
    }
}
