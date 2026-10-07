# Open items

App work that remains. Core's remaining work is in spectra-core's
`docs/OPEN-ITEMS.md`, and Rule 0 in spectra-core's `AGENTS.md` applies. Delete an
item once it is done; what changed belongs in spectra-core's
`docs/BEHAVIOUR-CHANGES.md`.

## Tasks

None open.

## Single-wallet setup

Every Add Wallet path should work on one network and create one wallet:
creating a wallet, importing a phrase or a private key, watching addresses
and importing a Funds Finder result. The one exception is a watch-only import,
which can add several addresses on its network at once, one wallet each. A
wallet already belongs to one network
for good (`WalletView.chain_id`). Creating or importing a phrase across N
chains is a batch of N independent wallets, each sealing its own copy of the
phrase, refused together when any one fails and named "Name 1…N". The
private-key, watch-only and edit flows already take one chain. Once setup
is on one network, the network can be chosen first, and everything after it
can be specific to that network: the ways it can be added, the secret formats
they accept and the options they offer. The first two items are the
foundation; the rest build on them and need not land together.

- [x] **Collapse the setup request to one chain.** Core replaces
  `WalletImportRequest.selected_chain_ids` with one `chain`; delete what
  only a batch needs in Swift: `selectedChainsStorage`,
  `allowsMultipleChainSelection`, `selectableDerivationChains` and the
  picker's clear-all. Creation makes one wallet like every import. A
  watch-only import still takes several addresses on its one chain, one
  wallet each, or one account xpub. Core's side is in
  spectra-core's `docs/OPEN-ITEMS.md`.
- [x] **Choose the network first, then how to add it.** Add Wallet becomes
  the network picker. It lists mainnets, and a "Show test networks" switch
  adds the test networks as rows of the same list. The chosen network's page
  offers only the methods the network supports: create, phrase, private
  key, watched address, account xpub and, later, view key. Each method lists
  the formats it accepts, its derivation profiles, its extra fields and its
  limits. All of this is one per-chain setup descriptor from core, which
  Swift renders generically. It replaces `AddWalletEntryView`'s fixed list, the
  `importsPrivateKey`/`isWatchOnlyMode` flags with `offers(_:)`, and the
  static `SetupFlow`s; pages follow from the chosen method instead. As core's
  wallet import and address recovery items land, they become methods or
  fields on their network's page.
- [x] **Copy the phrase from a wallet's seed sheet.** One wallet per setup
  means the phrase is entered once per chain. Spectra will not model several
  wallets sharing one phrase. The wallet detail page already reveals the phrase
  after Face ID and its optional password, and the setup grid already has a
  paste button, so add a Copy button to the reveal sheet. Copy the phrase,
  both here and on the create page, as a local-only pasteboard item with a
  short expiration (`UIPasteboard` `.localOnly` and `.expirationDate`). It
  must not reach other devices through Universal Clipboard or stay on the
  pasteboard indefinitely. The create page's copy currently does neither;
  record that change in spectra-core's `docs/BEHAVIOUR-CHANGES.md`.

## Wallet details

The details page shows a total, holdings and an address; everything else is
a level down under Advanced or elsewhere in the app. Staking is its own tab
with a wallet picker, and Monero's sync sits inside Send. Make the page the
wallet's home: what any wallet can do and what its network adds, each with a
short note on what it does. Core derives the page's actions, and the items
for each are in spectra-core's `docs/OPEN-ITEMS.md`; Swift renders them
generically and decides no network-specific action. A watch-only wallet
lists only what needs no key.
Customisation stays functional: no colours, icons or other decoration.

- [x] **Start actions from the wallet; delete the Staking tab.** A wallet on
  a network with a staking adapter shows its positions on its page and starts
  every staking action there. Delete the Staking tab with its network list
  and wallet picker (`StakingView`, `ChainStakingDetailView`,
  `MainAppTab.staking`), so staking has one way in: its wallet. Record the
  removal in spectra-core's `docs/BEHAVIOUR-CHANGES.md`. Monero's sync and its
  restore height move from Send to the wallet's page.
