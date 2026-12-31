# Changelog

## Beta 307: Draw pages as solid cards; warn of scams and lookalikes; ask for the terms of use; run from iOS 17 and macOS 14

- **A Mac shows a send's Live Activity in its menu bar, from the system that
  starts them** (`PlatformNotifications+SendLiveActivity.swift`; before: an iPhone
  alone)
  - The Live Activity extension is built for the Mac too, in the App Sandbox, and
    embedded in its app.
  - A click on it opens the lock-screen card, whose text and glyph are larger
    there than on an iPhone (`SendTransactionCardSize`): a Mac draws the card at
    about four fifths of its size.
  - An earlier Mac shows no activity.
- **The lock-screen card and the expanded Dynamic Island show a whole send**
  (`SendLiveActivityWidget.swift`; before: the system cut the last lines of both
  and the first of the card)
  - The wallet and its network share a line, and so do the destination and the
    hash.
  - A long amount stays whole and a long wallet name is shortened for it.
  - Text stops growing with the reader's setting where the system would cut it.
  - A send that waits shows an arrow (before: an empty ring where the system does
    not animate a spinner).
  - The hash in the island has a grey number sign (before: a green check, also
    while the send was unconfirmed).
- **A secret that spends a wallet's funds is shown under the warning that no one
  from Spectra will ever ask for it, and whoever does is almost certainly a
  scammer** (`SpendingSecret.swift`, `DangerCard.swift`)
  - It stands above a seed phrase, a passphrase or HMAC key and a private or spend
    key, on the wallet's page and on the page of a store that cannot be read.
  - A phrase, passphrase or key is covered until Tap to Reveal is tapped, and
    a screen reader does not read it before that (before: a new wallet's phrase
    alone).
  - A key that only watches is shown as before.
- **The app opens with a welcome that asks for the terms of use to be accepted**
  (`TermsAcceptanceView.swift`, `ContentView.swift`; before: it asked for nothing)
  - The page stands in place of the tabs: one statement to tick, whose link opens
    the terms on the website in the app's language, and Continue, off until then.
  - A user who has a wallet and does not accept can open the pages that show each
    wallet's phrase or key, with its derivation path, and nothing else the wallet
    offers.
- **A recipient made to look like an address the user knows is shown beside it**
  (`LookalikeWarning.swift`; before: only that the address was new)
  - Both addresses stand in groups of four with the groups that differ marked, and
    a button pays the known one.
  - Build Transaction waits until the user ticks that they compared them.
  - The built transaction's review shows the same card, for each recipient of a
    send to several.
- **What was said of a recipient goes as soon as the recipient changes**
  (`SendFlowState.swift`; before: it stayed until the next quote was asked for).
- **A page asks whether someone told the user to send, before the build**
  (`SendPressurePage.swift`)
  - It comes before a first payment to an address of a quarter or more of the
    holding, and before any first payment while an iPhone's screen is shared or
    recorded.
- **Receive covers the address of an account that other keys control**
  (`ReceiveView.swift`; Tron, XRP Ledger and Stellar)
  - The code and the address are blurred, and Copy, Share and the payment request
    are off, until the user says it is their own multisig, on each visit.
  - The address shows until the network has answered, and one that cannot be read
    covers nothing.
- **Setup says to write a new phrase down in plain grey**
  (`WalletSecretStep.swift`; before: in orange, beside a warning sign).
- **The passphrase and the HMAC key are options like the others under Advanced
  Options** (`WalletDerivationOptionsView.swift`; before: an orange box named
  Power-User Overrides, with a warning sign, inside the path's card).
- **Setup's last page says only what the wallet will not do**
  (`WalletSetupSummaryCard.swift`; before: all it does, and the endpoints its
  first refresh asks)
  - The switch to use only the user's own endpoints is on the network's page under
    Endpoints alone (before: here too).
  - Add Endpoint shows only where the network lacks one (before: always).
- **A seed word's suggestions take the place of the count, Paste and Clear while
  it is typed** (`SeedPhraseEntryView.swift`; before: a row of their own).
- **Three Chinese sentences name the right thing in each place**
  (`resources/strings/`, synced from spectra-core)
  - A confirmed or failed send reads as sent from the wallet, and a large send as
    a share of the coin's balance (before: the wallet and the coin, and the
    share and the coin, stood in each other's place).
- **The app's name and category are what Xcode's General tab sets**
  (`Spectra.xcodeproj`, `app/Info.plist`; before: the tab showed no category,
  though `Info.plist` had one, and what was set there never reached the app)
  - The build merges the app target's settings into `Info.plist`
    (`GENERATE_INFOPLIST_FILE`).
  - The app has a display name, Spectra, and English as its development region
    (before: neither).
  - `Info.plist` no longer holds the category or the seven keys the build
    writes itself, such as the identifier and the version.
- **The Live Activity extension has a display name, Spectra, set the same way**
  (`extensions/SpectraLiveActivityExtension/Info.plist`; before: none): its
  `Info.plist` holds its extension point alone.
- **The app icon is drawn by the system as glass, on the iPhone and the Mac**
  (`app/AppIcon.icon`; before: flat PNGs in `AppIcon.appiconset`, which is
  removed)
  - The tile is dark grey (before: black), and the bars keep their shapes and
    colours.
  - The logo inside the app, on the welcome, the launch and empty home screens and
    About, is drawn to match it (`SpectraLogo.swift`; before: flat bars on black).
  - `export-swift-icons.sh` copies the document from spectra-core and no longer
    needs ImageMagick, and `make lint` checks the copy.
- **The app ships a privacy manifest** (`app/PrivacyInfo.xcprivacy`; before:
  none, and App Store Connect asks for one)
  - It gives a reason for `UserDefaults`, for file metadata and `statfs`, which
    core's databases call, and for the system's uptime clock, which core's Tor
    client reads for randomness.
  - It says the app does no tracking, and does not say what data the app
    collects.
- **The app runs from iOS 17 and macOS 14** (`Spectra.xcodeproj`; before: iOS 26
  and macOS 26)
  - The app target takes the minimums Xcode recommends, which are these two; the
    project's own settings name them.
  - Before iOS 26 and macOS 26 the buttons that float over a page and the bar at
    its foot are flat, in the page's colours, and a card's corner is 10 points on
    an iPhone and 6 on a Mac (`PlatformChrome.swift`, `SpectraLayout.swift`).
  - Before macOS 26 a form's footer is small and grey and starts with the rows'
    text, as macOS 26 draws it (`Section` in `SpectraForm.swift`; the system's own
    there is in the rows' type, at the right edge).
  - On macOS 14 the sidebar is a split view, whose page starts over each time it
    is chosen (`MainTabView.swift`), and no page hides the window's title.
  - A symbol newer than iOS 17 and macOS 14 has an older one in its place there
    (`SystemSymbol`), and `make check-ui` refuses one that has none
    (`scripts/symbol-availability.py`).
- **A history row gives the day and the time under its month**
  (`CoreModels.swift`; before: the year too, which the month's header says).
- **Every page is solid cards on the system's grouped background, as a `Form`
  is** (`SpectraLayout.swift`, `SpectraRowGroup.swift`, `SpectraForm.swift`;
  before: tinted glass cards over slowly drifting coloured clouds)
  - Cards have one fill and one radius, that of the platform's own `Form`
    sections: 26 points on an iPhone and 12 on a Mac (before: 20, in two tints of
    glass). Most have their title over them (before: inside).
  - Pages are inset 20 points (before: 16), and a row is at least 52 points high.
  - Cards stand 16 points apart (before: 12) on every page that is not a form.
  - A field is a row of its card (before: a filled box inside it), except a
    private key, a path, a passphrase and a few others on the wallet pages, which
    keep the box.
  - A fact's label is in the text's colour and its value in grey (before: the
    other way round, the value semibold).
  - `make check-ui` refuses glass a view draws for itself and a divider with an
    opacity.
- **The accent is a deeper orange and marks only what can be done**
  (`AccentColor`, `Warning`; before: the system's orange, which was also the
  colour of warnings, icons and switches)
  - Icons that head a row are grey and a switch is green when on.
  - A warning is amber, a colour of its own.
  - A page's main action is filled, and most others in it are flat grey capsules
    (before: glass).
  - Paste is in the accent only while the address field is empty, and grey after.
- **Home, a wallet and an asset open with their balance on the page itself**
  (`SpectraBalanceHeader.swift`; before: in a card, smaller)
  - Send and Receive are equal buttons under it.
  - Home's bar has no title (before: Spectra), and a wallet's page is titled with
    the wallet's name (before: Wallet Details).
- **Send and Receive open over the wallet's or asset's page they were opened from,
  and Back returns there** (`AppState+SendFlow.swift`,
  `AppState+ReceiveFlow.swift`; before: over Home).
- **Home shows a button only where it has something to do**
  (`DashboardView.swift`; before: always)
  - The notices button shows with a notice, Portfolio Wallets from the second
    wallet and Pin Assets with an asset.
  - The counts of assets and wallets are left to VoiceOver (before: drawn beside
    the two titles).
- **An asset held on one network has no Chain Breakdown**
  (`AssetGroupDetailView.swift`; before: one of a single row).
- **A wallet's address is copied by a tap on it** (`WalletDetailView.swift`;
  before: by a button beside it).
- **Manage Wallet no longer shows the wallet's ID**
  (`WalletAdvancedDetailsView.swift`).
- **A Mac names a picker or a field once** (`PlatformChrome.swift` and the pages
  that have one; before: twice where the row or its section names it too, as in
  "Weight to pay Weight to pay")
  - The addresses of a Tor proxy and of a dapp have their example as a placeholder
    (before: as a label at the other end of the row).
- **A Mac's list pages are cards, as its settings pages are** (`SpectraList` in
  `SpectraForm.swift`; before: bare rows on white)
  - The text under a section is shown whole (before: its first line, in bold, and
    the rest cut).
  - A long section builds a row when it comes into view (`SpectraListRows.swift`),
    where a form would build them all before it shows any.
  - A pinned asset moves by dragging its row beside another, on the side a line
    marks (`SpectraMovableRows`).
  - A right click on a pinned asset can unpin it (`rowSwipeActions`; before: a
    swipe there, which a mouse cannot do).
- **The tab bar keeps its size while a page scrolls** (`MainTabView.swift`;
  before: it shrank on the way down).
- **Notes, times and second lines are larger** (footnote, caption and subheadline;
  before: caption and caption2).
- **Pages say a thing once** (before: a heading that repeated the page's title,
  and sentences that explained the row under them)
  - Gone are the headings of the send pages, setup's sentences on creating and
    importing a wallet and the formats under each way to add one, and the
    introductions of the address book, Donate and where to buy crypto.
  - Receive names the network its address is for in one line under it.
  - The two notes over a built transaction that said to review it are gone; the
    one before the build, to check the full address and amount, stays.
- **A built transaction shows no status before a node has been asked to take it**
  (`SendStagesView.swift`; before: one from the start).
- **A transaction's page has no timeline** (`TransactionDetailView.swift`; before:
  one that repeated its status)
  - Its time, and why it failed, stand under its amount, and its block and
    confirmations among its details.
- **A stake's validator is chosen on the page of validators alone**
  (`WalletStakingView.swift`; before: there, or typed on the form)
  - The page's search also takes an identifier the list lacks.
  - Review (before: Build Transaction) is on once the action has the validator
    and the amount it needs.
  - A watched wallet has no form (before: one it could not use).
- **A stake shows only the amounts that are not zero**
  (`StakingPositionsView.swift`; before: every amount)
  - A wallet that stakes nothing has no block of positions, except where reading
    them takes the wallet's key (before: always one).
  - Pulling the page down reads them again, unless that takes the wallet's key
    (before: a button alone).
  - The field for a pool the wallet's own reads lack is folded under "Position not
    listed?" (before: over the positions).
- **The settings tab is a `Form`** (`SettingsView.swift`; before: glass cards)
  - Appearance is chosen in place (before: on a page of its own, which is gone),
    beside Display Currency (before: under Wallets & Data).
- **Endpoints are a page per network** (`EndpointCatalogSettingsView.swift`,
  `NetworkEndpointsView`; before: every network's endpoints on one page)
  - An endpoint's address can no longer be selected.
- **Only an endpoint or a token the user added is labelled with its source**
  (`EndpointCatalogSettingsView.swift`, `TokenRegistryDetailView.swift`; before: a
  built-in one too).
- **Explorers list each network with its explorer's name**
  (`ExplorerSettingsView.swift`; before: with the explorer's two addresses too).
- **About is the version, the terms and what servers see of a wallet**
  (`AboutView.swift`; before: a turning rainbow, a statement of ethos and a
  story).
- **A figure shown as less than another has no second sign before it**
  (`AmountPresentation.swift`; before: "≈ <0.000001").
- **The notice of a failed wallet import has a symbol**
  (`AppState+Dashboard.swift`; before: an empty space, since the one it named does
  not exist)
  - `make check-ui` refuses the name of a symbol that does not exist
    (`scripts/symbol-availability.py`).
- **A server that answers with a web page is reported in a sentence**
  (`DisplayFormatting.swift`; before: with the page's markup).

- Measured:
  - 2026-12-27, development machine, Debug builds for the iOS simulator and the
    Mac: both built `Info.plist` files gained the display name and the
    development region, and the iOS one `LSRequiresIPhoneOS`; the extension's
    gained the display name; the rest is as before. The manifest is in both apps
    and names every kind of such API their binaries import; the extension's
    binary imports none.
  - 2026-12-27, iOS simulator, a made-up send, waiting, confirmed and failed, the
    failed one with a long amount, wallet name and reason at the largest text
    size: nothing cut on the lock screen or in the expanded island, in English.
  - 2026-12-28, iOS simulator, the app in Simplified Chinese: nothing cut on the
    lock screen in the same three states, or in the island waiting and failed.
  - 2026-12-28, development machine, a made-up send: the menu bar showed the arrow
    and the amount, then the check, and nothing once it ended. A click opened the
    whole card, with the text at the Mac's text styles.
  - 2026-12-28, development machine, the card at its present sizes drawn off
    screen by its own code: 123 points high, and 140 with the longest content,
    nothing cut. Opened from the menu bar, waiting and confirmed, it showed the
    same at about four fifths of that height.
  - 2026-12-29, iOS simulator, the home screen in the light and dark appearance,
    and the Mac app's icon as the system gives it: both show the glass. The clear
    and tinted appearances were seen in Icon Composer's own renderings alone.
  - 2026-12-29, iOS simulator, the welcome: a tap on the words or the circle ticks
    the statement, and one on the link opens the browser without ticking it.
  - 2026-12-28, development machine: the extension alone builds in Release for the
    Mac, signed with the hardened runtime and the App Sandbox, and for the iOS
    simulator. The app was not built in Release, which needs a Release core
    package.
  - 2026-12-29, iOS simulator and development machine, a throwaway build that takes
    every path an older system takes, marked as built with an older SDK so that
    the system draws its older controls: home, history, send, adding a wallet and
    settings read as they do today, and the 37 page tests pass on the Mac. The app
    has not run on a system before iOS 26 or macOS 26 itself.
  - 2026-12-29, development machine, the Mac app's pages drawn off screen: the
    corners of the settings sections and of the home page's cards both fit 12
    points, and 6 in the older look.
  - 2026-12-30, development machine, pages drawn off screen: a form of the app's
    sections and one of the system's own give the same picture, and in the older
    look a form's footer has the place, size and colour it has today.
  - 2026-12-31, development machine, all 23 list pages drawn off screen, light and
    dark, in today's look and the older one: every one is cards, the rows of the 12
    with long sections are drawn as a form draws its own, and on the three pages
    tried the text under a section stays whole as the window narrows and widens.
    Six made-up drags of a pinned asset each gave core the expected order.
  - 2026-12-31, development machine, today's look: 800 log entries opened in 0.3 s,
    against 1.4 s with a form's own rows.
  - 2026-12-31, iOS simulator, rows of the notices page, the wallets of a user who
    declines the terms and a memo field, drawn by the old code and the new: the
    same picture.
- Tests: 21 new, and 6 for the source scans
  - Secrets 4: two secrets under one warning, a viewing key taken for one that
    spends, and a page that shows a secret drawn empty.
  - Scams 7: a group marked that does not differ, a lookalike built for without
    being compared, a tick that outlives its recipient, a small or known payment
    asked about, and an address other keys control shown or shared before the user
    says it is theirs.
  - Terms of use 3: the tabs shown before they are accepted or the welcome after,
    a statement without its link, and a user who declines kept from their phrase.
  - Presentation 4: a second sign before a figure cut to "<", Receive opened over
    a page that did not ask for it, a server's web page shown as an error, and a
    history row that repeats its month's year.
  - Lists 3: a long section that builds rows out of view and, on a Mac, a pin that
    lands elsewhere than where it was dropped and a right click that offers no
    Unpin.
  - Source scans 6: a comment or a link read as code, a symbol the oldest systems
    cannot draw or one that does not exist let through, and another dotted name
    taken for a symbol.
- Docs: `AGENTS.md` (Platform constraints: the oldest systems; Swift conventions:
  where the names, version and category are set, and what the privacy manifest
  holds; Verification: the symbol check; Icons: the app icon);
  `docs/ARCHITECTURE.md` (One app for iOS and macOS); `docs/IOS-UI.md` (Product
  decision; Design baseline, its Scams and its Welcome and terms of use new; Send
  Live Activity and Older systems, new; macOS; Spacing; Corner radii; Examples in
  the app; Additional constraints); `docs/SWIFT-BINDINGS.md` (the default
  minimums); `README.md` (its introduction, list of docs and what `make check-ui`
  runs); `scripts/README.md` (Icons; what `check-design-tokens.py` refuses;
  `symbol-availability.py`).
- Total: 157 .swift files changed (12 new, 1 removed), +4,560 −3,212 lines
  (+3,991 −2,643 without re-indenting); `scripts/symbol-availability.py`
  (new), `export-swift-icons.sh` and four other .py scripts, and `Makefile`;
  config files: `project.pbxproj`, `app/Info.plist`, `app/PrivacyInfo.xcprivacy`
  (new), the extension's `Info.plist` and
  `SpectraLiveActivityExtension.macOS.entitlements` (new); resource files:
  `resources/strings/` (3 changed), `app/AppIcon.icon` (new) and
  `AppIcon.appiconset` (removed); `AccentColor` changed and `Warning` new in
  `Assets.xcassets`; dependencies unchanged; `make lint` and `make check-ui`
  passing; `make test-ios` 162 → 180, last run before a Mac's list pages became
  cards, with the 36 tests that draw what changed since passing after;
  `make test-mac` 157 → 183 (the Live Activity tests run on a Mac too), last run
  before the cards of Send, Receive, the address book and some wallet tools stood
  16 points apart.

## Beta 306: Sign Monero sends on an offline device; give a Bitcoin Cash address for CashTokens; stake Cosmos coins

- **A Bitcoin Cash, Sui, Aptos or Asset Hub multisig account's page offers the
  tokens its wallet holds** (spectra-core's `MultisigAccount.pays_tokens`;
  before: the network's own coin alone).
- **A Bitcoin Cash wallet's Receive page gives its address for CashTokens**
  (`ReceiveView.swift`, spectra-core's `token_receive_address`): a switch
  changes the address, its QR code and what is copied and shared, and hides
  Request an Amount while it is on.
- **A view-only Monero wallet sends, and a device that holds its spend key signs
  for it, by files passed between the two** (spectra-core's Monero offline
  signing; before: no page offered either)
  - Send saves the unsigned transaction and opens the signed one where it would
    ask for a password (`SendOfflineSigningCard.swift`).
  - A wallet with the spend key has Offline Signing
    (`MoneroOfflineSigningView.swift`): it shows whom a file pays, its fee and
    its change, signs that, and shows the transaction's key once. It also
    answers an outputs file with its key images.
  - A view-only wallet's Import Key Images is Key Images, which saves the
    wallet's outputs as well as opening the key images that answer them.
  - A page that saves a file says beside its button what it was saved as.
- **Twelve Cosmos SDK networks and three of their test networks are offered in
  staking, and six EVM test networks in Add Wallet** (spectra-core).
- **The string tables are synced from spectra-core** (`resources/strings/`): 78
  sentences added, nine removed.
- **The recipient test waits by turns, not by the clock**
  (`SendPreviewAdoptionTests.swift`; before: it failed where the suites sharing
  the main actor kept it waiting past five seconds).

- Tests: 9 new
  - Offline signing 7: the official wallet's files answered otherwise than core
    does, a file signed before its review or its owner's answer, what one file
    left behind for the next, and a page that offers the wrong side's steps.
  - Taking back a signed send 2: one this device signs itself, one core refuses
    and one that arrives after the send was closed.
- Total: 17 .swift files changed (6 new), +916 −38 lines; resource files:
  `resources/strings/` (3 changed); core package rebuilt; dependencies
  unchanged; `make lint` and `make check-ui` passing; `make test-ios` passing
  153 → 162 and `make test-mac` 148 → 157.

## Beta 305: Change multisig signers, deploy Safes and send BRC-20 tokens; review listings, stakes and votes

- **A multisig account's page changes its signers** (`MultisigSignersView.swift`,
  new; `WalletMultisigView.swift`)
  - Change Signers opens the whole set to be edited: who signs, the weights where
    the network has them, and the thresholds.
  - The session shows each signer as staying, removed or added, each threshold
    before and after, and core's warnings.
  - Sign, Submit and Execute wait for a switch that says every address was
    checked.
- **A multisig session pays a token** (`WalletMultisigView.swift`; before: the
  network's coin alone): the form picks one of the account's holdings where core
  says its sessions pay tokens.
- **A wallet's page has New Safe** (`WalletDeploySafeView.swift`, new): the owners
  and the threshold, then the address they give the Safe, signed and broadcast as
  any transaction. The review says so where none of the owners can sign on this
  device, and the Safe is among the wallets, watched, once it is submitted.
- **A Bitcoin wallet's page has BRC-20 Transfers** (`WalletBrc20View.swift`, new)
  - Inscribe a Transfer takes a token and an amount, and its review shows the
    inscribed text, both fees and the bitcoin that stays with it.
  - The list says where each inscription stands. One that is ready can be sent or
    cancelled, and one whose second transaction is missing submitted again.
  - Take Back a First Payment returns what an inscription's first transaction
    paid, where the second was lost with the data that held it.
- **The dapp browser asks for what core now signs** (`DappApprovalView.swift`,
  `DappReviewSections.swift`, new)
  - A Cardano site that asks for governance (CIP-95) says so when it connects.
    Votes, proposals and DRep certificates are shown before what a transaction
    pays.
  - A marketplace's listing shows what is sold, the price and what the wallet
    receives.
  - Babylon's dApp picks a Babylon Genesis wallet, whose password its requests ask
    for, and shows what each stake transaction locks, pays or burns. A message
    that proves the Bitcoin key names the Genesis address it stakes for.
- **A Cardano wallet's Dapps page shows its DRep ID**, and names the sites that
  may ask for governance (`WalletDappsView.swift`).
- **A Bitcoin wallet's Dapps page names the Babylon Genesis wallet a site uses**
  (`WalletDappsView.swift`).
- **History names the new kinds of transaction** (`CoreModels.swift`): Change
  Signers, Deploy Safe and Inscribe Transfer.
- **The string tables are synced from spectra-core** (`resources/strings/`).

- Tests: 8 new
  - Multisig signers 3: an editor or a review that leaves out a signer, a weight
    or a threshold.
  - BRC-20 and new Safes 5: an inscribed transfer offered a step it cannot take,
    and a fee, an owner or a returned amount the review leaves out.
- Docs: `IOS-UI.md` (Dapps, Multisig signers), `ARCHITECTURE.md` (dApps).
- Total: 19 .swift files changed (6 new), +1,702 −98 lines; resource files:
  `resources/strings/` (3 changed); core package rebuilt; `make lint` and
  `make check-ui` passing; tests passing in `make test-ios` 145 → 153 and in
  `make test-mac` 140 → 148.

## Beta 304: Pay Solana Pay references; draw the Mac's row buttons without a bezel

- **A scanned Solana Pay code's references go with its payment**
  (`SendFlowState+Execution.swift`; before: core refused the code).
- **On a Mac, a wallet's Name row, each key of a key export and a multisig
  session's row have no push-button bezel, and take a click anywhere in the
  row** (`FormRowButtonStyle` in `PlatformChrome.swift`; before: only the rows of
  Appearance).
- **The string tables are synced from spectra-core** (`resources/strings/`):
  four sentences added, two removed.

- Docs: `IOS-UI.md` (macOS), `OPEN-ITEMS.md` (the review of the Mac's
  buttons removed).
- Total: 6 .swift files changed, +27 −9 lines; resource files:
  `resources/strings/` (3 changed); core package rebuilt; `make lint` and
  `make check-ui` passing; tests passing: 145 in `make test-ios` and 140 in
  `make test-mac`.

## Beta 303: Cancel Substrate multisig transfers; claim Babylon staking rewards

- **A Substrate multisig's session offers to cancel its transfer**
  (`WalletMultisigView.swift`): `Cancel Transfer as …` where a wallet here gave the
  first approval. Its sheet shows what the transfer pays, the deposit returned
  and the fee.
- **A Babylon Genesis wallet's page has Staking Rewards**
  (`WalletStakingRewardsView.swift`): what its Bitcoin stakes have earned, and Claim
  Rewards. Where the account's rewards go to another address, it says so and
  offers no claim.
- **The string tables are synced from spectra-core** (`resources/strings/`): 25
  sentences added, four removed.

- Tests: 1 new
  - Substrate cancellations 1: a sheet that opens without building the
    cancellation of its session.
- Total: 6 .swift files changed (2 new), +223 −16 lines; resource files:
  `resources/strings/` (3 changed); core package rebuilt; `make lint` and
  `make check-ui` passing; tests passing: 144 → 145 in `make test-ios`, and
  139 → 140 in `make test-mac`.

## Beta 302: Name the servers a funds scan may contact; list approvals of single NFTs

- **Funds Finder names the servers a scan may contact before it starts**
  (`FundsFinderView.swift`; before: the page said only that addresses go to
  the configured endpoints)
  - Once the phrase is valid, a folded "Endpoints" row gives their count, and
    opened, each network's endpoints and how many addresses a scan sends.
  - Start Scan waits until they are named.
  - The accounts scan of one network reads the same model, `FundsScanDestinations`
    (`FundsScanRun.swift`).
- **Approvals lists an approval of a single NFT** (`WalletApprovalsView.swift`;
  before: core left it out): its row shows `NFT` and the token id, cut in the
  middle, and revoking it says that the spender can no longer move that NFT.
- **A Monero cancel's review says that the send it cancels can still be mined**
  (`DisplayFormatting.swift`), and until how many blocks deep the cancel is.
- **The warning of a send that is valid on another network says that its coins
  may be from before the split** (`DisplayFormatting.swift`; before: that every
  one is).
- **The proxy address field and the note under it name Orbot's port, 9050**
  (`TorSettingsView.swift`; before: 9150).
- **The string tables are synced from spectra-core** (`resources/strings/`):
  eight sentences added, two reworded.

- Total: 6 .swift files changed, +136 −36 lines; resource files:
  `resources/strings/` (3 changed); core package rebuilt; `make lint` and
  `make check-ui` passing; tests passing: 144 in `make test-ios`, and 139 in
  `make test-mac`.

## Beta 301: Show a wallet's passphrase; keep shielded databases out of device backups

- **A wallet with a passphrase or a custom HMAC key says so where its phrase is
  shown, and shows them on a second request** (`RecoveryRevealViews.swift`, new;
  `WalletAdvancedDetailsView.swift`, `UnreadableStoreView.swift`; before: nothing
  showed them, and the phrase alone restores another wallet)
  - Manage Wallet has a Show Passphrase row under Show Seed Phrase, behind the
    same wallet password and device check.
  - Their sheet draws every space as `␣` and has no Copy button.
  - The page of an unreadable store has the same row for each such wallet.
- **Device backups leave out the shielded Zcash databases**
  (`WalletServiceBridge.swift`): the directory core names is marked before
  core opens the store, at every launch. The files stay unencrypted.
- **The string tables are synced from spectra-core** (`resources/strings/`):
  seven sentences added, one removed, one reworded.

- Tests: 1 new
  - backups 1: a shielded database that a device backup copies
- Docs: `ARCHITECTURE.md` (The store on disk, new), `IOS-UI.md` (Secrets).
- Total: 9 .swift files changed (1 new), +259 −135 lines; resource files:
  `resources/strings/` (3 changed); core package rebuilt; `make lint` and
  `make check-ui` passing; tests passing in `make test-ios` 143 → 144, and
  138 → 139 in `make test-mac`.

## Beta 300: List every stored send; cancel more pending sends; show Permit2 and NFT approvals

- **Send lists every stored transaction, and opens for them alone**
  (`SendView.swift`, `AppState+SendFlow.swift`, `DashboardView.swift`)
  - A row under "Resume a transaction" is titled by what the transaction does,
    as history titles it.
  - A transaction core cannot read is listed with what it still holds, and can
    be discarded unless it may be on the network.
  - Send on Home stays enabled with no wallet that can send while a
    transaction is stored, and opens on that list.
  - A resumed Bitcoin stake asks for the registering wallet's password where
    core says signing takes it.
- **A pending send on more networks can be cancelled or sped up**
  (`TransactionDetailView.swift`): where core prices the replacement, the
  button opens the review of what core builds, with no fee to enter.
- **A review shows the inscription or rune a cancel returns**
  (`SendPaymentsSection.swift`, `SendStagesView.swift`).
- **A review shows the most a transaction can cost under its fee**, where core
  gives one (`SendCostRows.swift`, `WalletOperationSheet.swift`,
  `StakingTransactionView.swift`), and so do the composer's quote and the
  signing confirmation.
- **A scanned payment's terms hold while its recipient does**
  (`SendFlowState.swift`, `SendPaymentMemoField.swift`)
  - A memo the code fixes is read only.
  - The code's expiry goes to core with the send.
  - Changing the recipient or the asset drops both.
- **Core reads scanned payments and writes payment codes from its own store**
  (`AddressEntryRow.swift`, `ReceiveView.swift`)
  - The receive page shows the address the code names, and no code while core
    is asked for one.
  - A scan answered after its asset or its row has gone fills in nothing.
- **Token approvals include Permit2's and NFT operators**
  (`WalletApprovalsView.swift`), each with its expiry where it has one, and the
  revocation says what it ends.
- **A Bitcoin stake's review shows its covenant committee, what a slashing
  burns and its fee** (`StakingTransactionView.swift`), and says when Babylon
  Genesis already holds the stake, which then takes no registration password
  (`WalletStakingView.swift`).
- **A staking position shows what can be unstaked now**
  (`StakingPositionsView.swift`), and Unstake fills in that amount.
- **An account's reserve shows what open offers hold**
  (`WalletNetworkAccountView.swift`).
- **A multisig session shows what the signer attaches and when an allowance
  ends** (`WalletMultisigView.swift`).
- **A Bitcoin quote shows the coins the Ordinals indexer does not list**
  (`SendNetworkStep.swift`), which no send spends.
- **Two more warnings are worded on a review** (`DisplayFormatting.swift`): a
  Tron transfer that relies on shared free bandwidth, and a send that can be
  repeated on a network that split off.
- **The address book refuses an address that belongs to no one**
  (`AddressBookState.swift`).
- **The EVM derivation profile is titled MetaMask** (`CoreModels.swift`;
  before: EVM).
- **A transaction's nodes are asked of core by its id** (`SendSession.swift`,
  `StakingOperations.swift`, `WalletOperationSheet.swift`).
- **The string tables are synced from spectra-core** (`resources/strings/`):
  55 sentences added, 5 removed; the About text gains a paragraph on what
  public servers see.
- Tests: 3 new
  - scanned payment 1: a scanned code's terms kept for another recipient.
  - stored send 1: a stored transaction out of reach with no wallet that can
    send.
  - staking 1: an unstake filled in with more than can leave now.
- Docs: `ARCHITECTURE.md` (the composer's first page), `IOS-UI.md` (scanned
  payments).
- Total: 37 .swift files changed, +656 −185 lines; resource files:
  `resources/strings/` (3 changed); core package rebuilt; `make lint` and
  `make check-ui` passing; tests passing in `make test-ios` 140 → 143, and 138
  in `make test-mac`.

## Beta 299: Show secrets of unreadable stores; review Safe executions; warn of multisig fees

- **A store that cannot be read lists its wallets before it is reset**
  (`UnreadableStoreView.swift`, `UnreadableStoreState.swift`)
  - Each wallet the store still names shows its name, network, address and
    derivation path, or Unknown (before: the page offered the reset alone).
  - A wallet's own page reveals its phrase or the key it was imported from,
    after device authentication and the wallet's password where it has one; a
    watch-only wallet has neither.
  - The page, and the sheet showing the phrase, say when the wallet also had a
    passphrase and when its derivation path is lost.
  - A list that is not complete says so, and its reset takes a second
    confirmation, which alone passes `acceptUnlisted` to core.
  - Where the wallets cannot be listed, the page shows why and offers Retry
    instead of a reset.
  - The page stands in place of the tabs (`ContentView.swift`; before: a
    cover, which the snapshot replaced during every authentication).
- **A Safe's transaction is executed as a send of the owner's**
  (`WalletMultisigView.swift`)
  - Execute opens a sheet on that owner's wallet, built with core's
    `buildSafeExecution`, which shows the Safe, what its transaction pays and
    the network fee before it is signed (before: it was signed and submitted
    with no fee shown).
  - Submit calls `submitMultisig` with the session alone.
- **A multisig transaction that failed after it was submitted can be
  discarded** (`WalletMultisigView.swift`): Discard shows whenever the session
  has no submitted transaction or carries a notice.
- **A multisig session shows core's warning of a high network fee** beside the
  fee (`WalletMultisigView.swift`, `DisplayFormatting.swift`).
- **A high-fee warning names the asset it is measured against**
  (`DisplayFormatting.swift`; before: always the reviewed transaction's own
  symbol).
- **A Cardano dapp review lists what a transaction takes from scripts**
  (`DappApprovalView.swift`), in a section of its own after Sent To.
- **The rejected send status and submission outcome are gone**
  (`SendStageComponents.swift`), as core no longer reports them.
- **A pending transaction that can only be cancelled says that only a plain
  payment can be sped up** (`TransactionDetailView.swift`; before: it spoke of
  token transfers alone).
- **The sheets that show a phrase and a key are views of their own**
  (`SeedPhraseRevealSheet`, `WalletKeyRevealSheet`), shared with the page for a
  store that cannot be read.
- **The string tables are synced from spectra-core** (`resources/strings/`):
  31 sentences added, 13 removed, one reworded.
- Tests: 3 new
  - store status 2: a reset that loses unlisted wallets without a second
    confirmation; a reset without a list.
  - Safe execution 1: an execution built for the Safe's wallet instead of the
    owner's.
- Total: 20 .swift files changed (3 new), +712 −223 lines; resource files:
  `resources/strings/` (3 changed); core package rebuilt; `make lint` and
  `make check-ui` passing; tests passing in `make test-ios` 137 → 140.

## Beta 298: Discard unsent sends; warn of high fees; keep the first device key

- **A send that was never submitted can be discarded** (`SendDiscard.swift`,
  `SendView.swift`, `SendSession.swift`)
  - Discard, below the review of a built or signed send, asks first, deletes
    it through core's `discardSend`, closes the composer and reads the resume
    list again (before: a signed send nobody broadcast kept its coins or nonce
    reserved).
  - The question about a signed send says that a copy kept elsewhere can still
    be sent.
  - No signature or submission starts while a discard runs, and no discard
    while one of those does.
- **A saved staking transaction can be discarded the same way**
  (`StakingTransactionView.swift`, `StakingState.swift`); it returns to the
  staking form.
- **A review words core's warning of a high network fee**
  (`DisplayFormatting.swift`), the fee and the amount each with its value.
- **The first device key stored stays** (`SecureStores.swift`): the Keychain
  adds it once, whichever instance of the app asks, and core seals with the
  one it reads back.
- **A refused custom endpoint says why** (`AddCustomEndpointView.swift`), in
  core's words (before: one sentence for every reason).
- **A scan for funds or used accounts waits for the store to open**
  (`FundsScanRun.swift`, `UsedAccountsSheet.swift`), which says whether to use
  Tor (before: it could start first).
- **The Tor page says streams are isolated per destination**
  (`TorSettingsView.swift`; before: per connection), as core now isolates
  them.
- **The multisig pages' discard question is shared with sends**
  (`discardTransactionDialog`, moved to `SendDiscard.swift`).
- **The string tables are synced from spectra-core** (`resources/strings/`):
  18 sentences added, two removed.
- Tests: 8 new
  - send session 5: a submitted send deleted; a discard beside a submission; a
    composer closed under another send; a refusal left unsaid.
  - staking state 2: a discard that stays on the page; a funded ICP stake
    deleted.
  - secret store 1: a second device key replacing the first.
- Total: 21 .swift files changed (1 new), +300 −38 lines; resource files:
  `resources/strings/` (3 changed); core package rebuilt; `make lint` and
  `make check-ui` passing; tests passing in `make test-ios` 129 → 137.

## Beta 297: Show multisig token amounts, allowances and warnings

- **A multisig session shows its tokens' amounts, its allowances and core's
  warnings** (`WalletMultisigView.swift`):
  - An input's and output's amount is core's, in the coin's or token's own
    unit with its symbol (before: a token's was a raw integer); one the
    wallet's token list lacks keeps the raw integer.
  - An output that lets a spender take a token later is labelled Allowance,
    and Unlimited stands for an amount without limit.
  - Core's `MultisigOutput.warnings` show under the output they are about.
  - A native asset held by a coin being spent is a row of its own under
    Spends, with its id.
  - A token call's data is no longer shown as hex; the data of a call core
    does not decode still is.
- **The string tables are synced from spectra-core** (`resources/strings/`): fifteen
  sentences added.
- Total: 1 .swift file changed, +29 −5 lines; resource files:
  `resources/strings/` (3 changed); core package rebuilt; `make lint` and
  `make check-ui` passing; tests passing in `make test-ios` 129 → 129.

## Beta 296: Show multisig problems and notices; name new send and coin states

- **A multisig session that cannot be reviewed is listed and can be discarded**
  (`WalletMultisigView.swift`): its row shows core's
  `MultisigSession.problem`, when it was built or read here, and Discard
  alone (before: core left it out of the list).
- **A multisig session says what came of its approvals**
  (`WalletMultisigView.swift`):
  - Core's `MultisigSession.notice` shows above the actions: that the
    executing approval is still out, or why the last one sent nothing.
  - The signer, password and Approve or Sign show only while core's
    `takesSignatures` is true (before: Approve stayed while the executing
    approval was out).
- **An open multisig session is read again when the page is pulled and after
  every action on it, refused ones included** (`WalletMultisigView.swift`),
  so a settled one shows as settled.
- **A failed send names the nonce another transaction used, and a replaced one
  no longer claims a higher fee** (`CoreModels.swift`): core's new
  `TransactionFailure` case for a nonce used elsewhere is rendered, and the
  replaced and ancestor-replaced reasons read that the named transaction took
  the send's place.
- **A coin as small as an inscription's postage says it may carry one**
  (`WalletCoinsView.swift`): core's new `CoinHold` case, on Dogecoin and
  Litecoin, is titled "May Carry an Inscription".
- **The string tables are synced from spectra-core** (`resources/strings/`):
  nine sentences added and three reworded.
- Total: 3 .swift files changed, +172 −84 lines; resource files:
  `resources/strings/` (3 changed); core package rebuilt; `make lint` and
  `make check-ui` passing; tests passing in `make test-ios` 129 → 129.

## Beta 295: Sync the string tables

- **The string tables are synced from spectra-core** (`resources/strings/`): five
  sentences added, for refusals of an unproven or foreign EVM replacement, an
  EVM nonce past the next, a Filecoin ID recipient and what blocks closing an
  XRP Ledger account, and three removed.
- Total: no source file changed; resource files: `resources/strings/` (3 changed); core
  package rebuilt; `make lint` and `make check-ui` passing; tests passing in
  `make test-ios` 129 → 129.

## Beta 294: Sync the string tables

- **The string tables are synced from spectra-core** (`resources/strings/`): nine
  sentences added, for refusals of Aptos gas, EVM replacement fees and
  Cardano multisig scripts and outputs, and one removed.
- Total: no source file changed; resource files: `resources/strings/` (3 changed); core
  package rebuilt; `make lint` and `make check-ui` passing; tests passing in
  `make test-ios` 129 → 129.

## Beta 293: Show the reason for an expired send

- **A send that expired without landing shows that reason** (`app/Models/CoreModels.swift`): core's
  new `TransactionFailure` case is given its sentence (before: such a send
  showed the unconfirmed-broadcast sentence).
- **The string tables are synced from spectra-core** (`resources/strings/`), with two
  new sentences: the expiry reason, and core's refusal of a rune send from
  an address whose inscribed coins the indexer lists in part.
- Total: 1 .swift file changed, +4 −0 lines; resource files: `resources/strings/` (3
  changed); core package rebuilt for `WalletState` and
  `TransactionFailure`; `make lint` and `make check-ui` passing; tests passing in
  `make test-ios` 129 → 129.

## Beta 292: Reword the incomplete approvals footer

- **An approvals list that is not whole says approvals could not be read**
  (`app/Wallets/Tools/WalletApprovalsView.swift`): the footer reads "Not every approval could be read; more may
  stand." (before: it named the indexer's list, and core now also marks a
  list incomplete when an allowance read failed).
- **The string tables are synced from spectra-core** (`resources/strings/`), with
  three new sentences and one reworded: core's refusal when the device's
  clock and a network's time are apart, of a top-up to a fully unbonding
  nomination pool position and of a Substrate multisig approval that
  expired, and the approvals footer.
- Total: 1 .swift file changed, +1 −1 lines; resource files: `resources/strings/` (3
  changed); `make lint` and `make check-ui` passing; tests passing in
  `make test-ios` 129 → 129.

## Beta 291: Sync string tables with Aptos and Tron notes

- **The string tables are synced from spectra-core** (`resources/strings/`), with five new
  sentences and two removed: core's refusal of an Aptos transfer whose
  simulation fails and of a gas unit price above its ceiling, in place of
  the two about a fixed Aptos gas budget, and three Tron fee notes on what
  a spent free-bandwidth pool burns.
- Total: no code changed; resource files: `resources/strings/` (3
  changed); `make lint` and `make check-ui` passing; tests passing in
  `make test-ios` 129 → 129.

## Beta 290: Quote sends with the entered memo

- **The send form quotes with the memo entered** (`app/Send/SendFlowState.swift`,
  `SendFlowState+Preview.swift`): the memo goes to core's quote, and editing
  it or its kind asks for a new one (before: the quote took no memo).
- **A send evicted with the one it spent states so** (`app/Models/CoreModels.swift`):
  core's new failure reason has its sentence.
- **The string tables are synced from spectra-core** (`resources/strings/`), with eighteen
  new sentences and four removed: core's refusals and fee notes for Tron
  energy and bandwidth, a Solana token account's rent, a fee bump that
  evicts too much, a send evicted with the one it spent, an XRP or Stellar
  multisig fee above its ceiling, and the Filecoin, Cosmos and Tezos
  quotes.
- Tests: 0 new; the form-edit list of `SendPreviewAdoptionTests` gains the
  memo.
- Total: 3 .swift files changed (0 new), +18 −6 lines, and 1 test file;
  resource files: `resources/strings/` (3 changed); `make lint` and
  `make check-ui` passing; tests passing in `make test-ios` 129 → 129;
  `make test-mac` not run.

## Beta 289: Sync string tables with an XRP refusal

- **The string tables are synced from spectra-core** (`resources/strings/`), with one new
  sentence: core's refusal of an XRP payment too small to create the
  account it pays.
- Docs: `AGENTS.md` (CHANGELOG: a `Measured:` line gives the date alone
  and names the device generically).
- Total: no .swift file changed; resource files: `resources/strings/`
  (3 changed); `make lint` and `make check-ui` passing; tests passing in
  `make test-ios` 129 → 129; `make test-mac` not run.

## Beta 288: Show reserved deposit in multisig sessions

- **A multisig session shows the deposit its next signature reserves**
  (`app/Wallets/Tools/WalletMultisigView.swift`): a "Reserved Deposit" row under the network fee, from core's
  new `MultisigSession.deposit`, which a Substrate multisig's first
  approval sets.
- **The string tables are synced from spectra-core** (`resources/strings/`), with ten new
  sentences: "Reserved Deposit" and core's refusals of a Safe transaction
  that calls the Safe itself, of a 32-byte message on EVM networks, of a
  Tron multisig `fee_limit` above an ordinary transfer's, of a Cardano
  multisig transaction that moves native assets or that no signatures
  satisfy within its validity, of a CIP-30 deregistration that does not
  state its refund, and of a Substrate multisig transfer that is not yet
  finalized, failed on execution or was not executed.
- Total: 1 .swift file changed (0 new), +3 −0 lines; resource files:
  `resources/strings/` (3 changed); `make lint` and `make check-ui`
  passing; tests passing in `make test-ios` 129 → 129 and `make test-mac`
  124 → 124.

## Beta 287: Sync string tables with five new refusals

- **The string tables are synced from spectra-core** (`resources/strings/`), with five new
  sentences and two reworded: core's refusals of a SOL transfer below a new
  account's rent, of a NEAR token recipient that does not exist, of a
  scanned code with a parameter that does not decode or a Monero payment
  ID, and of a Substrate junction written with a plus sign; the two Solana
  recipient refusals read "what is sent to it" in place of "tokens sent to
  it".
- Total: no .swift files changed; resource files: `resources/strings/`
  (3 changed); `make lint` and `make check-ui` passing; tests passing in
  `make test-ios` 129 → 129 and `make test-mac` 124 → 124.

## Beta 286: Sync string tables with ten new refusals

- **The string tables are synced from spectra-core** (`resources/strings/`), with ten
  sentences: core's refusals of a Safe transaction that pays a gas refund, of an
  Aptos multisig session for another network, of a Solana token recipient
  that is not a wallet, of an inscription whose postage is dust, of an EVM
  send to the zero address or to the token's own contract, and of a scanned
  code asking for a reference, memo or note the payment cannot carry.
- Total: no .swift files changed; resource files: `resources/strings/`
  (3 changed); `make lint` and `make check-ui` passing; tests passing in
  `make test-ios` 129 → 129 and `make test-mac` 124 → 124.

## Beta 285: Send shielded Zcash to several recipients

- **A transaction's detail shows the text memo core read for it**
  (`TransactionDetailView.swift`, `TransactionRecord.memo`).
- **A shielded Zcash payment pays several recipients, each with its memo**
  (`WalletShieldedFundsView.swift`, `buildZcashShieldedSend(walletId:payments:)`)
  - The form takes further recipients, added and removed by row, and a row
    left blank after the first is dropped (before: one recipient).
  - A scanned ZIP-321 code fills its row's amount and memo and replaces the
    rows after it with the payments it asks for.
  - The summary lists the further recipients after the first.
- **A scanned ZIP-321 code fills the send page's further recipients**
  (`SendFlowState.applyScannedPayment(_:)`, `ScannedPayment.furtherPayments`).
- **A further recipient's row shows the memo it carries**
  (`FurtherRecipientRows`).
- **A Zcash wallet is watched by its viewing key, and exports one**
  (`SetupView.swift`, `WalletImportDraft.viewKeyFormats`,
  `WalletKeyExportView.swift`, `WalletKeyKind.zcashViewingKey`)
  - Watch with View Key asks for the address only where core's formats name
    one, so a Zcash watch takes the key alone; the key's placeholder is
    core's format note (before: always an address, and "64 hex digits").
  - Add Wallet describes the method as scanning a wallet's funds from its
    viewing key, and a Zcash key's footnote says it shows what the account
    receives and spends (before: Monero's wording for both).
  - Export Keys offers the viewing key where core lists it.
  - A watched wallet's shielded funds page shows no Shield or Send button.
- **A TEX payment's review says it goes in two transactions**
  (`reviewWarningMessages`, `ReviewWarning.texHop`), with what waits at the
  one-time address if the second is never mined.
- Tests: 0 new
  - import methods, updated: a Zcash viewing-key watch sending the address
    typed beside its key.
- Total: 10 .swift files changed (0 new), +164 −46 lines; resource files:
  `resources/strings/` (3 changed); `make lint` and `make check-ui`
  passing; tests passing in `make test-ios` 129 → 129 and `make test-mac`
  124 → 124.

## Beta 284: Add per-network send options and Monero proofs

- **The send page offers each option core says the network's coin takes**
  (`SendOptionsView.swift`, `SendFlowState.optionsOffered(_:)`,
  `sendOptionsOffered(chain:)`)
  - A Monero send offers a fee priority, Slow, Normal, Fast or Fastest, and
    further recipients (before: no options on Monero).
  - Each control shows, and each value goes to core, only where core offers
    it (before: all three wherever `takesUtxoSendOptions` was true).
  - A priority goes to core only when it is not Normal; another holding or
    closing the composer resets it to Normal.
  - A priority other than Normal, like a fee rate, leaves the fee and total
    to the built transaction's review (`optionsChangeTheQuote`).
  - `SendUtxoOptionsView.swift` is `SendOptionsView.swift`, and
    `SendUtxoOptionsTests.swift` is `SendOptionsTests.swift`.
- **A Monero payment proof lists every address the transaction paid**
  (`MoneroPaymentProofView.swift`, `MoneroPaymentProof.payments`): each with
  what it received and its own `check_tx_key` command, under one transaction
  key (before: one address and amount).
- **The coins page asks core's `offersChildPaysForParent(chain:)` whether to
  offer Speed Up** (`WalletCoinsView.swift`; before: `takesUtxoSendOptions`,
  the same networks).
- **A Monero wallet's page opens Proofs** (`MoneroProofsView.swift`,
  `WalletAction.proofs`)
  - It makes and checks payment, spend and reserve proofs through core and
    shows what a check found; a view-only wallet makes payment proofs and
    checks the other two.
  - Making a spend or reserve proof asks for device authentication, like a
    send, and the wallet's password where it has one.
- **A view-only Monero wallet's page opens Import Key Images**
  (`MoneroKeyImagesView.swift`, `WalletAction.importKeyImages`): it takes the
  file `export_key_images` wrote, shows how many key images matched, and
  draws the wallet's sync under it, which starts over.
- **Creating a Monero wallet offers the 25-word seed or a 16-word Polyseed**
  (`WalletDerivationOptionsView.swift`, `WalletImportDraft.formatNote(_:)`)
  - Lengths of different formats are named by their format (before: by word
    count; Monero offered one length).
  - The caption under the lengths is the chosen format's: the twelve-words
    sentence for a BIP-39 phrase only (before: on every network, TON's,
    Algorand's and Monero's included), and one each for the Monero seed and
    Polyseed.
- **Importing a Monero private spend key asks for a restore height**
  (`WalletSecretStep.swift`), with the card a phrase import shows (core now
  takes a Monero spend key; before: no private-key import on Monero).
- **Advanced Options shows only the derivation overrides core offers**
  (`WalletDerivationOptionsView.swift`, `WalletImportDraft.asksPassphrase` and
  `asksHmacKey`): each where the method's setup fields name it, and the path
  card only when it holds a path or an override (before: both on every
  network, Monero's included, where core refused them).
- **A further recipient row left blank is dropped before the send reaches
  core** (`SendFlowState.sendOptions(for:)`; before: it went to core, the fee
  waited for the built transaction, and core refused the row's empty
  amount). A half-typed row still goes for core to judge.
- Tests: 2 new
  - send options 2: a Monero send carrying a fee rate or coins, or a Normal
    priority read as changing the quote; a blank recipient row sent or read
    as changing the quote.
  - send options, updated: a Bitcoin send carrying a priority, options other
    than core offers on Bitcoin or Monero, Speed Up offered on Monero, or a
    priority outliving the holding or composer.
- Total: 15 .swift files changed (2 new, 2 renamed), +697 −165 lines;
  resource files: `resources/strings/` (3 changed); `make lint` and
  `make check-ui` passing; tests passing in `make test-ios` 127 → 129 and
  `make test-mac` 122 → 124.

## Beta 283: Show localized Fee Basis on send page

- **The send page's fee note reads in the app's language, as Fee Basis**
  (`SendNetworkStep.swift`, `SendPreview.hasDetailRows`)
  - Core's fee note, `feeBasis`, is a `LocalizableMessage` shown through
    `localizedText` (before: `feeRateDescription`, English on a Chinese
    screen, as core sent it).
  - The row's label is Fee Basis (before: Fee Rate, which most notes are
    not).
  - The row shows on every network that gives a note; an EVM preview gives
    none, its Max Fee and Priority Fee rows being the rate (before: hidden
    for EVM networks by the view).
- **The transaction detail's Fee Rate row is removed**
  (`TransactionDetailView.swift`, `AmountPresentation.storedFeeRateText`;
  core never set the field it read, so the row never showed).
- **`unused-strings.py` holds the tables to core's sentences built with
  `LocalizableMessage::sentence`** as well as `new`, `refused` and `failed`.
- **A Bitcoin stake is registered by a Babylon Genesis wallet the user
  picks** (`WalletStakingView.swift`, `StakingState.registrationWalletId`,
  `StakingRequest.registrationWalletId`)
  - The stake form lists the user's signing Babylon Genesis wallets in a
    menu, says what the chosen one does, and builds only once one is chosen;
    with none, it says to add one.
  - A registering wallet with a password has its own password field, and
    signing passes it to core as `registrationPassword`; it is forgotten with
    the page, as the wallet's own is.
- **A Bitcoin stake's review shows its terms** (`StakingTransactionView.swift`,
  `BitcoinStakeTerms`): the staking and unbonding times in blocks, the
  unbonding fee, the slashing rate, the registering wallet and address, the
  registration's BABY fee, and that the first broadcast registers the stake.
- Tests: 1 new
  - staking state 1: a Bitcoin stake built without its registering wallet,
    or signed without that wallet's password, or keeping the password after
    the page is left.
  - staking render, updated: a Bitcoin stake's review failing to draw its
    terms, or signing or submitting while it draws.
- Total: 14 .swift files changed, +201 −38 lines; scripts:
  `scripts/unused-strings.py`; resource files: `resources/strings/` (3
  changed); `make lint` and `make check-ui` passing; tests passing in
  `make test-ios` 126 → 127 and `make test-mac` 121 → 122.

## Beta 282: Add Bitcoin fee-bump sheet and coin freezing

- **A pending Bitcoin send is sped up or cancelled from a sheet of its own**
  (`TransactionDetailView.swift`, `buildBitcoinReplacement`,
  `SendPaymentsSection.swift`)
  - Speed Up This Transaction and Cancel This Transaction, on a row core
    gives a fee rate, open a sheet that shows the rate the send pays now and
    asks a new one; core builds the replacement, and the sheet shows what it
    pays, then signs and broadcasts it through the stages (an EVM send's
    buttons still open the composer on core's replacement draft).
  - The caption about the composer's nonce and fee defaults shows only where
    the composer opens.
- **The coins page says what holds each coin back, and freezes, thaws and
  speeds up coins** (`WalletCoinsView.swift`, `setCoinFrozen`,
  `buildBitcoinChildPaysForParent`)
  - Each coin shows core's hold, Maturing, Inscribed with its inscription
    ids, Carries Other Assets or Not Listed by the Ordinals Indexer, and
    Frozen (before: Maturing for every coin a send could not spend).
  - Freeze Coin and Thaw Coin set the coin in core and read the list again.
  - Where `takesUtxoSendOptions(chain:)` holds, a wallet that signs offers
    Speed Up With a Child Transaction on an unconfirmed coin: a sheet asks
    the fee rate, and core's child goes through the stages.
- **A Bitcoin send takes a fee rate, chosen coins and further recipients**
  (`SendUtxoOptionsView.swift`, `SendCoinChoicePage.swift`,
  `SendFlowState.swift`, `SendReviewInput.utxo`)
  - The review's fee and advanced settings add Fee Rate (sat/vB), empty for
    the network's rate, Choose Coins and Further Recipients where
    `takesUtxoSendOptions(chain:)` holds and the asset is the network's
    coin; the build sends them as `UtxoSendOptions`, and every other send
    sends none.
  - Choose Coins lists the wallet's confirmed coins with no hold that are
    not frozen; none chosen lets the wallet choose.
  - Chosen coins are cleared with another wallet, and all three with another
    holding or a closed composer.
  - With any of them set, the fee and total before the build read "Set when
    the transaction is built" (the quote prices the network's rate, the
    wallet's own choice of coins and one recipient).
  - The staged review and the signing prompt list each further recipient
    and what it is paid (`FurtherRecipientRows`).
- **A Bitcoin wallet's inscriptions are NFTs** (`WalletNftsView.swift`):
  `NftStandard.ordinals` is labelled Ordinals, its number shows as
  `#<number>` and its id as Inscription ID.
- **The dApp browser serves the wallet's network, and signs a Bitcoin
  page's PSBTs and messages** (`DappBrowserView.swift`,
  `DappApprovalView.swift`, `WalletDappsView.swift`)
  - A page gets core's provider for the wallet's network
    (`dappProviderScript(chain:)`), and none on a network that connects to
    no dApps; it posts to the `spectraDapp` handler (before: Cardano's
    provider on every page, posting to `spectraCardano`).
  - A PSBT's sheet, titled Sign Transaction, shows the site, how much the
    wallet's coin changes, the network fee, each output paying others (its
    address, Runestone, Data with its hex, or Script Without an Address) with
    its amount, how many of its inputs it signs, a warning where others may
    add inputs, whether it broadcasts or only finalizes, and its transaction
    ID.
  - A message's sheet, titled Sign Message, shows the site, the address and
    the message.
- **The watched-account key field fits a single-key output descriptor where
  core takes one** (`SetupView.swift`)
  - The field wraps over up to six lines on every network (before: one).
  - On a network whose watch import lists `accountDescriptor`, core's note
    for each format shows under it.
- **History words the new kinds and failure** (`CoreModels.swift`):
  `cancelSend` is "Cancel %@ Send", `speedUp` "Speed Up %@", and `replaced`
  "Replaced by transaction %@, which pays a higher fee."
- **The carried-native review warning is core's new sentence**
  (`DisplayFormatting.swift`): "The token goes with %@ %@, which the
  recipient keeps." (before: "…, the least its output can hold; the
  recipient keeps it.").
- **String tables synced from spectra-core** (`resources/strings/`), with the
  sentences above, the Ordinals endpoint capability, the single-key
  descriptor's format note and refusal, the rune identifier prompt and the
  rune send's fee note, and core's refusals of an inscription send, a PSBT's
  inputs, a replacement's fee rate and an output type a wallet does not pay;
  the NFT refusal names Bitcoin, and the reserved-input refusal is in core's
  new words.
- Tests: 6 new
  - Bitcoin send options 4: options sent for a token, another network or no
    holding; a typed rate, coin or recipient changed or dropped on the way to
    core; options outliving the wallet, holding or composer they belong to; or
    an unconfirmed, held or frozen coin offered to choose.
  - signing confirmation 1: a further recipient, or its amount, missing from
    the signing prompt, or out of core's order.
  - dapp browser 1: a page given a provider other than its wallet network's,
    or one posting to a handler the browser does not register.
  - dapp render, updated: the PSBT or message sheet failing to draw, or
    answering the page while it draws.
- Docs: `docs/ARCHITECTURE.md` (dApps); `docs/IOS-UI.md` (Dapps).
- Total: 26 .swift files changed (4 new), +804 −55 lines; resource files:
  `resources/strings/` (3 changed); `make lint` and `make check-ui` passing;
  tests passing in `make test-ios` 120 → 126; `make test-mac` stopped before
  its tests (no provisioning profile for `com.precipite.spectra` on the development machine), and an unsigned macOS `build-for-testing` succeeded.

## Beta 281: Rewrite README intro and tidy doc spelling

- **The docs link spectra-core and spectra-android and read like theirs**
  (`README.md`, `docs/ARCHITECTURE.md`, `docs/OPEN-ITEMS.md`,
  `docs/SWIFT-BINDINGS.md`, `docs/IOS-UI.md`, `scripts/README.md`)
  - `README.md` introduces the app in one paragraph and links spectra-core's
    product direction (before: a copy of spectra-core's Product direction), and
    links spectra-android, this repository's `docs/ARCHITECTURE.md` and its
    CHANGELOG.
  - spectra-core's `AGENTS.md`, `docs/ARCHITECTURE.md`, `docs/OPEN-ITEMS.md`,
    `docs/FFI-BOUNDARY.md` and `scripts/` are links to them on GitHub (before:
    names without links).
  - `ARCHITECTURE.md` spells dApp as spectra-core's docs do.
  - `IOS-UI.md` spells "colour", "behaviour" and "centre", as the rest of the
    docs do.
- Docs: `README.md` (intro, Development); `docs/ARCHITECTURE.md` (intro,
  dApps); `docs/OPEN-ITEMS.md` (intro); `docs/SWIFT-BINDINGS.md` (intro);
  `docs/IOS-UI.md` (intro, Product decision, Design baseline, macOS);
  `scripts/README.md` (intro).
- Total: No code changed.

## Beta 280: Remove false Cardano note from setup summary

- **A Cardano wallet's setup summary no longer says that ADA beside native
  tokens cannot pay** (`WalletSetupSummaryCard.swift`, `resources/strings/`)
  - The card has no explanation for that limit, which core no longer reports
    (a Cardano send spends outputs holding native assets, so it was false).
  - The string tables are synced from spectra-core, without that sentence and the
    refusal of a Zcash shielded send from a wallet with a custom HMAC key.
- Total: 1 .swift file changed (0 new), +0 −1 lines; resource files:
  `resources/strings/` (3 changed); `make lint` and `make check-ui` passing;
  tests passing in `make test-ios` 120 → 120 and `make test-mac` 115 → 115.

## Beta 279: Rename Keychain services and add Cardano dapp browser

- **The Keychain services are under `com.precipite.spectra`**
  (`SecureStores.swift`)
  - The services are `com.precipite.spectra.seed`, `.privatekey`, `.wallet` and
    `.seed.masterkey`, and the enclave key's tag is
    `com.precipite.spectra.seed.masterkey.wrapping` (before: under
    `com.spectra`, a domain that is not Spectra's).
  - Items saved under the old service names are not read.
- **A CIP-113 token's page lists what its issuer can do**
  (`AssetGroupDetailView.swift`, `resources/strings/`)
  - An Issuer Controls card for each network the token is held on, with the
    terms core reads from that network's CIP-113 registry when the page
    opens (`cip113TokenTerms`), or why they could not be read.
  - The string tables are synced from spectra-core, with the card's title, the
    terms and the refusal of a token the registry does not list.
- **A Cardano stake key delegates its vote to a DRep** (`app/Staking/`,
  `CoreModels.swift`)
  - Delegate Vote is a staking action: its picker lists DReps
    (`fetchStakingValidators(chainId:action:)`, which now takes the action),
    its field, picker button and review name a DRep, and its history row
    reads "Delegate vote".
  - The picker's list is read again when the action changes between a stake
    and a vote delegation (before: read once per page).
  - A position shows the DRep its key delegates its vote to.
  - A vote delegation started from a position leaves the DRep field empty
    rather than filled with the position's pool.
  - The string tables are synced from spectra-core, with the vote delegation
    labels and core's Cardano staking and signing refusals.
- **A Cardano wallet's NFTs list and send** (`WalletNftsView.swift`)
  - CIP-25 and CIP-68 are labelled; a Cardano NFT shows its policy id and
    asset name, without the `#` of an EVM token id.
  - The send review shows the ADA sent with the NFT, and the note that a
    contract recipient must accept the token shows for an EVM NFT only.
  - The string tables are synced from spectra-core, with "Asset Name", "Policy
    ID" and the NFT refusals.
- **A Cardano wallet opens dapps in Spectra's browser and approves what they
  ask it to sign** (`WalletDappsView.swift`, `DappBrowserView.swift`,
  `DappBrowserState.swift`, `DappApprovalView.swift`,
  `WalletActionsViews.swift`, `WalletDetailView.swift`, `resources/strings/`)
  - The wallet's Dapps action opens a page with an https address field and
    the sites core has connected, each opened again or disconnected
    (`dappConnections`, `disconnectDapp`).
  - The browser injects core's CIP-30 provider at document start into each
    page's main frame and hands each call to `dappRequest` with the origin
    WebKit reports for the frame; a call from any other frame is refused.
  - A link the page opens in a new window opens in the browser instead.
  - Connecting, signing a transaction and signing data show core's review in
    a sheet, one request at a time in the order the page asked; a signature
    authenticates the device owner and takes the wallet password where the
    wallet has one (`approveDappRequest`).
  - Declining, dismissing the sheet and closing the browser answer the page
    with core's decline (`declineDappRequest`).
  - The web view's website data store is non-persistent.
  - While Tor is on, a site does not open, and the page says why
    (`dappBrowserOpens`).
  - Tor turning on closes an open browser, declining what waits and
    unloading its page at once.
  - The string tables are synced from spectra-core, with the dapp pages' words.
- **`fullPageCover` shows a page over the whole screen** (`PlatformChrome.swift`):
  a full-screen cover on iOS, a sheet the size of a browser window on a Mac.
- **The Mac app may accept incoming connections, as core's embedded Tor does
  for its SOCKS5 proxy on 127.0.0.1** (`Spectra.macOS.entitlements`:
  `com.apple.security.network.server`; before: the sandbox refused a bind on
  127.0.0.1 with `EPERM`).
- **The unreadable-store test settles before its directory goes**
  (`StoreStatusTests.swift`)
  - It waits for the write its log queues (before: that write could open the
    store again once the file was gone, and core made a new store there).
  - It checks that the unreadable file stays as it was.
- Tests: 5 new
  - dapp browser 3: a page's call answered other than once, an approval
    shown out of the order the page asked or left waiting when the browser
    closes, an http page reaching the wallet, or an address other than an
    https page's opened.
  - dapp render 1: the Dapps page, the browser (on iOS) or an approval
    sheet failing to draw, or answering the page while it draws.
  - loopback listener 1: the app's sandbox refusing a listener on
    127.0.0.1, where core's embedded Tor serves its proxy.
- Docs: `IOS-UI.md` (Dapps, the macOS helpers table), `ARCHITECTURE.md`
  (Dapps).
- Total: 22 .swift files changed (7 new), +1040 −39 lines; config files:
  `app/Spectra.macOS.entitlements`;
  resource files: `resources/strings/` (3 changed);
  `make lint` and `make check-ui` passing; tests passing in `make test-ios`
  115 → 120 and `make test-mac` 110 → 115.

## Beta 278: Draw hairline on badges

- **Every badge draws a hairline inside its disc or tile** (`CoinBadge`,
  `SpectraLayout.badgeEdge` and `badgeEdgeWidth`): 0.5 pt of `.primary` at
  0.08 (before: a white or near-black disc or tile had no visible edge on a
  page of the same tone).
- Measured: 2026-12-01, iOS simulator, Add Wallet's chain list in light
  and dark: the white and near-black tiles show their edge along the
  continuous corner.
- Docs: `IOS-UI.md` ("Coin and chain badges": the hairline).
- Total: 2 .swift files changed (0 new), +21 −1 lines;
  `make ios` building, `make lint` and `make check-ui` passing;
  `make test-ios` not run.

## Beta 277: Add 49 token icons

- **49 token icons synced from spectra-core** (`app/Assets.xcassets/crypto/`):
  the marks of 49 of the 64 tokens spectra-core's catalog adds.
- Total: 0 .swift files changed; resource files:
  `app/Assets.xcassets/crypto/` (49 imagesets new); `make lint` and `make check-ui` passing;
  `make test-ios` not run.

## Beta 275: Drop stale send reads and unify address display

- **A send's progress never goes back** (`SendSession.refresh`; before: a
  read that started before a sign or a rebroadcast and landed after it
  replaced the newer progress)
  - A read whose artifact revision is older than the one held is dropped.
  - Of two reads of one revision, the one that started first does not
    replace the other's (the staking page's own read after a broadcast or a
    recheck raced the page's).
- **A Tor reconnect's answer no longer replaces a newer status**
  (`TorState.reconnect`; before: the status core gave when asked overwrote
  one the refresh observer delivered while the reconnect ran). It is kept
  only if the observer delivered nothing meanwhile.
- **A wallet password is typed on the page that holds its action**
  - Signing a send: the field sits under the review while core's next step
    is Sign, which waits for it, and "Sign this transaction?" only confirms
    (`SendView`; before: the field was in the alert). It is forgotten once
    that send is signed, let go or replaced.
  - Signing a staking action: the page's field signs, and Sign Transaction
    waits for it (`WalletStakingView`, `StakingTransactionView`; before: the
    alert asked again for a resumed review, behind a condition its own first
    keystroke turned false).
  - Showing the seed phrase: the field and Show Seed Phrase sit in the
    Security section, with the hint as its footer (`WalletAdvancedDetailsView`;
    before: Show Seed Phrase (Password) opened a sheet).
    `SecretRevealState.isShowingPasswordPrompt` is gone.
- **What a page opens to read, pick from or fill in is pushed** (before: a
  sheet)
  - The payment proof, from a transaction's details (`TransactionDetailView`,
    `MoneroPaymentProofView`, whose Done is gone).
  - The validators, from the staking page (`StakingValidatorPicker`, whose
    Done is gone). Choose Validator waits until the list is read, and the
    page keeps its form while the list covers it.
  - Adding an endpoint, from a network's setup summary
    (`WalletSetupSummaryCard`, whose Cancel is gone).
  - The form for adding a wallet to another network, from its network's row
    (`WalletCopyView`, whose Cancel and half-height detent are gone); it goes
    back to the list once the wallet is added.
- **A message cannot change while it is signed** (`WalletMessageView`;
  before: a signature that arrived after an edit showed under the new text)
  - The editor is disabled while signing.
  - A signature for text that has since changed is dropped.
- **A degraded network's notice opens that network's endpoints**
  (`AppNoticeAction.openEndpoints(Chain)`, `EndpointCatalogSettingsView(chain:)`;
  before: every network's, about 100 sections). A network's diagnostics page
  opens them the same way.
- **The endpoints page searches, and says when it is loading or empty**
  (`EndpointCatalogSettingsView`)
  - A search keeps the networks core's `chainMatchesSearch` names and the
    endpoints whose address holds it.
  - A spinner shows until the directory is read, and a filter or search that
    keeps nothing says so (before: a blank form for both).
- **Receive's error and reserve** (`ReceiveView`)
  - The error and Retry stand in a box at least as tall as the code and
    taller when the text needs it (before: a fixed 216×216 frame that clipped
    at large text sizes).
  - The reserve a new account needs uses the reader's decimal separator.
- **Every address on screen is in groups of four, in core's display form**
  (`readableAddress` in the address book, the save-contact sheet, the funds
  finder, used accounts, the copy and import previews, saved sends, the send
  recipient line and every wallet tool; before: `Text(verbatim:)` or
  `breakableAnywhere` there)
- **Every copy control is a `CopyButton`**
  - The coins, payment proof and message signature rows lose their own
    copy buttons (`WalletCoinsView`, whose checkmark never cleared,
    `MoneroPaymentProofView`, `WalletMessageView`).
  - The shielded and MWEB addresses copy from their row, with the checkmark
    and VoiceOver's "Copied" (`WalletShieldedFundsView`, `WalletMwebFundsView`;
    before: Copy Address said nothing).
- **A sheet's Cancel is `.cancellationAction` and its Done
  `.confirmationAction`** (`SendQRScannerSheet`, the seed phrase and key
  export sheets; before: `.barLeading` and `.barTrailing`, which a Mac does
  not answer to Esc and Return)
- **Notices and a replacement's progress in plain words**
  (`AppState+Dashboard.swift`, `SendView`, `AppState+SendFlow.swift`;
  `resources/strings/` synced from spectra-core)
  - "Fiat Rates Degraded Mode" is "Exchange Rates May Be Out of Date", and
    "%@ Degraded Mode" is "%@ May Be Out of Date".
  - "Preparing replacement/cancel context..." is "Preparing to speed up or
    cancel the transaction…", and "Unable to prepare replacement context: %@"
    is "Could not prepare to speed up or cancel the transaction: %@".
- **A degraded network's notice says once when it was last updated**
  (`AppNoticesView`, `ChainDegradedBanner`; before: its message ended "Last
  good sync: %@." and the card added "Last known healthy sync: %@")
  - The card's line and `AppNoticeItem.timestamp` are gone.
  - The message's last sentence is "Last updated: %@.", or "Not updated
    yet." (before: "No prior successful sync yet.").
- **The chain pickers show the catalog's name** (`ChainSelectionDescriptor`;
  before: it looked the name up as a string key). The 20 chain-name rows
  that lookup read are gone from the tables, with "Show Seed Phrase
  (Password)" and "Reveal Seed Phrase".
- **Diagnostics finds a chain as the pickers do** (`DiagnosticsHubView`, core's
  `chainMatchesSearch`; before: its own match on the title and keywords).
  `Chain.searchKeywords` is gone.
- **One source filter and one source label** (`SourceFilter` and `SourceLabel`
  in `app/Components/SourceFilter.swift`; the endpoints page's string tags,
  `TokenRegistrySourceFilter` and `TokenSourceTag` are gone). The endpoints
  page and a network's setup summary draw the label as the known tokens do
  (before: plain secondary text).
- Measured: 2026-11-29, iOS simulator, `SendSessionTests` with the
  revision and read-order guard removed: both new tests fail (3 issues).
- Tests: 4 new
  - send session 2: a progress read overtaken by a sign, or by a later read
    of the same revision, replacing the newer progress.
  - Tor 2: a reconnect's answer replacing a status the observer delivered
    while it ran, or not showing when none did.
- Docs: `IOS-UI.md` (Chrome, Pages and sheets, Wallet passwords, Addresses,
  Hashes and payloads, Source, the helpers list); `ARCHITECTURE.md` (Sends).
- Total: 45 .swift files changed (2 new), +416 −362 lines; resource files:
  `resources/strings/` (3 tables); dependencies unchanged; `make lint` and
  `check-ui` passing; tests passing in `make test-ios` 111 → 115;
  `make test-mac` 106 → 110.

## Beta 274: Use core wording for import formats; confirm discard

- **A staged transaction's fields are core's** (`SendStagesView`; before: the
  page passed the artifact's `preparedDetails` back to core's
  `preparedFields` to have it split into rows)
- **Import formats are worded by core** (`AddWalletEntryView`, `SetupView`,
  `WalletSecretStep`, `WalletKeyExportView`; `WalletSecretFormat.title` is
  removed, which wrote each format's word counts, lengths and prefixes here)
- **Discarding a multisig transaction asks first** (`WalletMultisigView`;
  before: Discard deleted the session and the signatures it had collected
  at once)
- **A wallet page whose actions cannot be read says so** (`WalletDetailView`;
  before: the failure removed the Send and Receive bar and every tool)
  - The actions read before stay, and the error shows with Retry.
  - Pulling down, or Refresh on a Mac, reads the actions again.
- **A network's setup summary that cannot be read says so**
  (`WalletSetupSummaryCard`; before: the card disappeared). The summary read
  before stays, and the error shows with Retry.
- **The Mac's copy says click** (`PlatformCopy` in `PlatformChrome.swift`;
  `DashboardView`, `WalletSecretStep`, `DonationsView`; before: "Pull down
  to read balances again.", "Tap to Reveal" and "Tap an address to copy it."
  on a Mac too)
- **The Next of the import flow is the send composer's** (`SetupView`, the
  "Next" key; `import_flow.next` is gone)
- **A price alert's asset picker names an asset as the alert does**
  (`PriceAlertsView`, `common.assetOnChainFormat`; "%@ on %@" is gone)
- **The Tor footer says explorer links open in the browser**
  (`resources/strings/` synced from spectra-core; before: "in Safari"), with the
  rest of spectra-core's string changes.
- Docs: `IOS-UI.md` ("macOS": `PlatformCopy`).
- Total: 16 .swift files changed (0 new), +112 −51 lines; resource files:
  `resources/strings/` (3 tables); dependencies unchanged; `make lint` and
  `check-ui` passing; tests passing in `make test-ios` 111 → 111;
  `make test-mac` 106 → 106.

## Beta 273: Follow wallet tool broadcasts like sends

- **A wallet tool's broadcast is followed as a send's is**
  (`SendArtifactStageSections`, `AppState.handleBroadcastCompletion`;
  before: only the transaction projection was refreshed, so revoking an
  approval, sending an NFT, closing an account or token accounts, merging
  coins, refunding storage, deleting a key, changing a trust line and Zcash
  shielded and MWEB sends started no Live Activity, asked no notification
  permission and ran no refresh after the send)
- **Rechecking a transaction that is still failed says so**
  (`AppState+TransactionActions.swift`, `resources/strings/` synced from
  spectra-core; before: "Transaction is confirmed.")
- Total: 2 .swift files changed, +10 −5 lines; resource files:
  `resources/strings/` (3 tables); dependencies unchanged; `make lint` and
  `check-ui` passing; tests passing in `make test-ios` 111 → 111;
  `make test-mac` 106 → 106.

## Beta 272: Ask device owner before turning off protections

- **Turning off Use Face ID, Auto Lock or Confirm Sends asks the device
  owner first** (`SettingsView`, `AppState.setDeviceProtection`; before: each
  was a plain switch, so whoever held the unlocked device could turn off what
  guards signing, deleting and resetting)
  - A switch the device owner did not allow off stays on, and the section's
    footer says why. Turning one on asks nothing.
- **A send composer out of sight keeps its staged send** (`SendView`;
  before: leaving it let the session go and kept the form, so on a Mac a
  broadcast send came back from another tab on its Review page, ready to be
  built, signed and broadcast again)
- **A key export is shown only on a page still on screen and in the
  foreground** (`WalletKeyExportView`, `AppState.exportWalletKey`; before: an
  export finishing after the page was left, or after the app went to the
  background, was shown on return)
  - `SeedPhraseRevealState` is `SecretRevealState<Secret>`, which the seed
    phrase reveal and the key export share, and `SeedPhraseRevealError` is
    `SecretRevealError`.
  - An export whose wallet is deleted meanwhile is not shown, and one on
    screen closes when its wallet goes.
  - A failed read of the keys a wallet exports shows its error and Retry
    (before: an empty list).
- **A Mac window is shareable again only once its last secret leaves**
  (`SecretShield`; before: each secret's marker restored the sharing it had
  found, so the first of two to leave made the window capturable while the
  other was still on screen)
- **A secret copied on a Mac is marked concealed and transient**
  (`copySecretToPasteboard`: `org.nspasteboard.ConcealedType` and
  `TransientType` on the item, so clipboard managers mask it and keep it out
  of their history)
- **Hide Balances covers notifications, the send Live Activity and three
  wallet tools** (`PlatformNotifications`, `WalletHeldTokensView`,
  `WalletCoinObjectsView`, `WalletTrustLinesView`)
  - A large-movement notification states only the percentage while balances
    are hidden (before: the value too).
  - A send Live Activity started or finished while balances are hidden shows
    the mask in place of the amount.
  - Held tokens and Sui coin objects show their balance with the reader's
    decimal separator, and all three tools as `BalanceText` (before: always
    shown, the first two as core wrote them).
- **String tables synced from spectra-core** (`resources/strings/`: "Authenticate
  to turn off a security setting", "Your portfolio rose by %@ since the last
  sync." and "Your portfolio fell by %@ since the last sync.", new)
- Tests: 0 new
  - Updated: secret pasteboard also guards against a Mac copy without the
    concealed and transient markers.
  - Renamed: `SeedPhraseRevealStateTests` is `SecretRevealStateTests`.
- Total: 19 .swift files changed (0 new, 2 renamed), +234 −123 lines;
  resource files: `resources/strings/` (3 tables); dependencies unchanged;
  `make lint` and `check-ui` passing; tests passing in `make test-ios` 111 →
  111; `make test-mac` 106 → 106.

## Beta 270: Remove a retired endpoint string

- **String tables synced from spectra-core** (`resources/strings/`: "Endpoint is
  not one of this network's" removed; core no longer gives it, as each
  endpoint's network is checked once, before any request goes to it)
- Total: no Swift changed; resource files: `resources/strings/` (3 tables);
  dependencies unchanged; `make lint` and `check-ui` passing; tests passing
  in `make test-ios` 111 → 111; `make test-mac` 106 → 106.

## Beta 269: Note where a wallet's kept history starts

- **History says where a wallet's history starts when its network's nodes
  no longer keep older blocks** (`HistoryView`,
  `HistoryPagingState.historyKeptSince`; core's
  `TransactionSnapshot.truncatedHistory`)
  - A note under the list, "History before <date> isn't kept by the
    network's nodes.", names the latest such date among the wallets in view.
- Tests: 1 new
  - history paging 1: the note naming another date than the latest cut among
    the wallets in view, or showing for wallets whose nodes keep all of it.
- Total: 4 .swift files changed, +42 −6 lines; resource files:
  `resources/strings/` (3 tables); dependencies unchanged; `make lint` and
  `check-ui` passing; tests passing in `make test-ios` 110 → 111;
  `make test-mac` 105 → 106.

## Beta 266: Offer own wallets in send Contacts menu

- **The send composer's Contacts menu offers the user's other wallets on the
  network** (`AddressEntryRow.ownWallets`, `SendRecipientPage`; core's
  `ownWalletRecipients`)
  - They are listed in a "Your wallets" section over the contacts, each at the
    address core gives it, and picking one fills the recipient field.
  - Contacts is dimmed only when the network has neither a saved contact nor
    another wallet (before: no saved contact).
- Docs: `IOS-UI.md` (Addresses).
- Total: 2 .swift files changed, +46 −13 lines; resource files:
  `resources/strings/` (3 tables); dependencies unchanged; `make lint` and `check-ui` passing; tests
  passing in `make test-ios` 110 → 110; `make test-mac` 105 passing.

## Beta 265: Fix send Next button; open Receive on address

- **The send composer's Next turns on as soon as core accepts the recipient**
  (`SendFlowState.currentRecipient`; before: the form a resolution answered
  was kept unobserved beside it, so the composer, which read the recipient
  while it was unresolved, never heard the answer, and Next stayed disabled
  beside "Valid address for this network" until something else redrew it)
- **Receive from a wallet's page opens on that wallet's address**
  (`AppState.beginReceive`, `ReceiveFlowState.opensOnAddress`, `ReceiveView`;
  before: with several wallets, the list asking which wallet to receive into)
  - An asset's Receive opens on the address of the one wallet on its
    networks, and on the wallet list when several are (`AssetGroupDetailView`;
    before: the list whenever several wallets could receive anything).
- **A recipient field's buttons sit under it** (`AddressEntryRow`; the send
  composer, a contact and the wallet tools that send)
  - The field takes the whole width, with Paste, Scan and Contacts as
    capsules of one height on a line below: Paste the system control, filled
    in the accent, and Scan and Contacts glass (before: a filled paste circle
    and plain scan and contact icons beside the field, on its first line).
  - Scan and Contacts show dimmed where there is no camera or no saved
    contact on the network (before: hidden); the contact page still offers
    no Contacts button.
  - On a card the row boxes the field itself (`isOnCard`) and the buttons sit
    under the box (before: the send composer and the contact page boxed the
    whole row, buttons included).
- **The recipient card's label starts at the card's padding while the address
  names no wallet or contact** (`SendRecipientPage`,
  `SendRecipientIdentityView`; before: the identity row's empty container
  took a spacing step above the label)
- **A seed phrase's Advanced Options is a page pushed from the navigation
  bar's slider button** (`WalletSecretStep`, `WalletDerivationOptionsView`;
  before: a sheet with Done, opened from a card under the import's entry or
  a row in the new phrase's card)
  - The button takes the warning colour once an option is changed, and
    "Customized: …" under the phrase names what was changed and opens the
    page (before: the card or row said so, and named the length and wordlist
    in effect otherwise).
  - A revealed new phrase is covered again on return from the page, as on
    leaving the step any other way (before: it stayed revealed under the
    sheet).
- **Add Wallet's setup pages and Send's steps show their title alone**
  (`WalletSetupPage.title(mode:)` in place of `WalletSetupPageCopy`,
  `SendFromPage`, `SendRecipientPage`; before: a line under each title that
  restated it or what the form below asks)
- **String tables synced from spectra-core** (`resources/strings/`: the three
  Advanced card subtitles and the 13 page subtitles removed)
- Tests: 2 new
  - send composer 1: a recipient resolved after a view read it unresolved
    never reaching that view.
  - receive flow 1: a named or only wallet opening on the wallet list, or an
    unnamed one of several opening on an address.
- Docs: `IOS-UI.md` (Sheets and refresh, Addresses); `AGENTS.md` (Platform
  constraints: a pushed page rather than a sheet).
- Total: 17 .swift files changed (1 new), +292 −224 lines; resource files:
  `resources/strings/` (3 tables); dependencies unchanged; `make lint` and
  `check-ui` passing; tests passing in `make test-ios` 108 → 110; `make mac`
  builds; `make test-mac` not run.

## Beta 264: Reorder pinned assets by drag and search

- **Pinned Assets lists the pins in Home's order, and a search pins more**
  (`PinnedAssetsView`; core's `DashboardPins` and `moveDashboardAssetPin`;
  before: every pinnable asset as a switch, the pins first by symbol)
  - A pin is dragged into another place and swiped away to unpin; VoiceOver
    moves it with Move Up and Move Down.
  - A search lists every asset in symbol order with a check on the pinned
    ones, and a tap pins or unpins it without moving the row.
  - With nothing pinned, the page says so and points to the search.
  - A catalog asset's row shows its symbol alone (before: with the network
    of one of its deployments).
  - The search field stays on screen (`.alwaysVisible`).
- **The chain picker filters by ZK Rollup, Cosmos and Staking**
  (`ChainTag.title`; core's `ChainTag.zkRollup`, `cosmos` and `staking`)
- **History says when a wallet's history could not be read** (`HistoryView`,
  `HistoryPagingState`; core's `walletsWithFailedHistory`)
  - A visible wallet whose last read failed shows Unable to load history with
    Retry, in place of No activity yet (before: No activity yet with Load
    more).
  - Load more shows only for a wallet with a page read and pages left, as
    core now reports.
  - Every history run re-reads the transaction snapshot (before: only one that
    stored a record, or Load more).
- **Launch runs a foreground refresh, as a return to the app does**
  (`ContentView.handleAppActivity`; before: skipped since Beta 191,
  whose engine tick reads balances alone, so history and pending sends
  waited for a pull to refresh)
- **String tables synced from spectra-core** (`resources/strings/`: seven sentences
  and `Cosmos` and `ZK Rollup` new, the page's footer replaced; `Pinned
  Assets` and `Pin Assets` reworded in Chinese)
- Tests: 0 new
  - history paging (`onePageFetchRunsAtATime` extended): a wallet core names
    as failed to read not reported, or one it does not name reported.
- Total: 10 .swift files changed, +145 −63 lines; resource files:
  `resources/strings/` (3 tables);
  dependencies unchanged; `make lint` and `check-ui` passing; tests passing in
  `make test-ios` 108 → 108 and `make test-mac` 103 → 103.

## Beta 263: Add Tokens Held page to wallets

- **A wallet's page has Tokens Held** (`WalletHeldTokensView` new,
  `WalletAction.heldTokens`; core's `walletHeldTokens`)
  - It lists every token the address holds: a tracked one by its symbol, any
    other as Unknown Token by its contract.
  - Add to Known Tokens opens the token form with the network, standard and
    contract fixed and the places the network reported filled in
    (`AddCustomTokenView`'s `held`, `HeldTokenDraft`).
- **String tables synced from spectra-core** (`resources/strings/`: eight
  sentences new; `Aggressive`, `Balanced` and `Conservative` removed)
- Total: 5 .swift files changed (1 new), +113 −14 lines; resource files:
  `resources/strings/` (3 tables); dependencies unchanged; `make lint` and
  `check-ui` passing; tests passing in `make test-ios` 108 → 108 and
  `make test-mac` 103 → 103.

## Beta 262: Draw chain badges as rounded squares

- **A chain or wallet badge is a rounded square, a coin or token badge a
  disc** (`CoinBadge.Kind`, `kind: .chain` wherever the mark is a chain's)
  - A chain badge draws spectra-core's `icons/chain/` from the `chain` asset group
    (before: the native coin's disc from `crypto`).
  - A badge with no artwork falls back to its letter on its own shape
    (before: always a circle).
- **Send's review shows the network's mark beside the network's name**
  (`SendAmountSummaryView`; before: the coin's mark in review, the
  network's while sending)
- **`scripts/export-swift-icons.sh` syncs and checks spectra-core's
  `icons/chain/` into a `chain` asset group with a namespace**
- **Icons synced from spectra-core** (`app/Assets.xcassets/`: `chain/` new, 92
  icons; `arc`, `robinhood` and `ton` removed from `crypto/`)
- Docs: `AGENTS.md` (Icons), `IOS-UI.md` (Design baseline, Corner radii),
  `scripts/README.md` (Icons).
- Total: 17 .swift files changed, +41 −24 lines; resource files:
  `app/Assets.xcassets/chain/` (92 icons, new), 3 icons removed from
  `crypto/`; config files: `scripts/export-swift-icons.sh`; `make lint`,
  `check-ui`, `make ios` and `make mac` passing; tests passing in
  `make test-ios` 108 → 108; `make test-mac` not run.

## Beta 261: Remove Crypto Wiki and add chain info page

- **Crypto Wiki removed** (`app/Wiki/`, Settings' Help & About row; a
  coin's description is on its Known Tokens page, a chain's on its network
  page in Add Wallet)
- **A network's page in Add Wallet has an info button that opens what the
  chain is** (`ChainDetailView` new, `WalletSetupMethodsView`)
  - The page shows core's description, tags, family, consensus and state
    model from `ChainEntry`; a testnet shows its mainnet's.
  - The button is on the Add Keys page a watched wallet opens too.
- **Known Tokens lists core's `CommittedState.knownTokens`**
  (`TokenPreferencesState.tokens`, `TokenRegistrySettingsView`,
  `TokenRegistryDetailView`, `SettingsTokenComponents.swift`)
  - Native coins and test coins are listed, one row per token (before:
    contract tokens only, grouped by token id here).
  - The Network filter lists every network (before: networks that host
    tokens), and a Tag filter offers Stablecoin and Meme.
  - A token's page shows its description, tags and circulation model, and a
    native deployment's standard reads "Native".
  - A token's badge takes the token's colour (before: its network's).
- **A native coin's page on Home has the Token Details button too**
  (`AssetGroupDetailView`; before: tokens with a contract deployment only)
- **The chain picker's Chain Info button and its gas-token sheet removed**
  (`AllChainsSelectionView`, in Add Wallet and a contact's network picker)
- **String tables synced from spectra-core** (`resources/strings/`:
  `knownTokens.onChains` replaces `wiki.asset.onChains`, `Network Details`
  new; `Crypto Wiki`, `Filter by tag`, `Search coins and chains` and the
  seven strings of the chain picker's Chain Info sheet removed)
- Tests: 0 new
  - token screens: the render test also draws a native coin's page and a
    chain's page.
- Docs: `AGENTS.md` (Swift conventions), `ARCHITECTURE.md` (Presentation),
  `IOS-UI.md` (Examples in the app).
- Total: 20 .swift files changed (1 new, 3 removed), +223 −506 lines;
  resource files: `resources/strings/` (3 tables); config files unchanged;
  `make lint` and `check-ui` passing; tests passing in `make test-ios`
  108 → 108 and `make test-mac` 103 → 103.

## Beta 260: Export app icon from core's icon sources

- **The app icon is exported from spectra-core's `icons/appicon/`**
  (`scripts/export-swift-icons.sh`; `icons/appicon/` removed)
  - The sources come from the checkout `SPECTRA` names, and the script
    refuses one without them (before: this repository's `icons/appicon/`).
  - A PNG is written when its rendering's bytes differ from the catalog's
    (before: when its SVG was newer, which compares file times across two
    checkouts).
  - Renderings have no PNG time chunks, so one source always renders to the
    same bytes.
- **Core's package is linked from `core-apple/`** (`Spectra.xcodeproj`'s
  local package reference and release-package check, `.gitignore`; before:
  `SpectraCore/`; the package, product and module stay `SpectraCore`)
- **The test target tests what the app owns** (`tests/`; 46 tests removed,
  with `AssetPrecisionBridgeTests.swift`, `CoinBadgeArtworkTests.swift` and
  `WalletSetupPageCopyTests.swift`)
  - 26 sent a rule core decides through the bridge (catalog and registry
    facts, setup methods, derivation, settings and contacts, diagnostics),
    which core's own tests check.
  - 2 rules move to new core tests in spectra-core: which setup methods ask for a
    restore height, and a label and description for every endpoint
    capability in every locale.
  - 5 move to `make lint`: the four asset-catalog icon tests to
    `export-swift-icons.sh --check`, and the locale-manifest test to
    `unused-strings.py`.
  - 3 bridge round trips other tests already make, and 1 page-title test
    `unused-strings.py` already covers, go.
  - 9 restated a `switch`, a field or a two-line helper, or asserted
    `!isEmpty` on `AppLocalization.string`, which returns the key it
    misses; they go.
- **`anUnparsedOverrideAsksForNoQuote` and
  `aComposerOffScreenSchedulesNoRequests` fail without the guard they test**
  (`SendPreviewAdoptionTests`; before: no holding was chosen, so another
  guard returned first, and the second checked before the 350 ms pause)
- **`make lint` fails when the asset catalog's crypto icons differ from core's
  library** (`scripts/export-swift-icons.sh --check`, `Makefile`; the app
  icon is not checked, since another ImageMagick may render other bytes)
- **`make lint` fails when the locale manifest and the string tables
  disagree** (`scripts/unused-strings.py`: a declared locale with no table, or
  a table the manifest does not declare)
- **`make ios-release` and `make mac-release` are the Release builds**
  (`Makefile`; before: `make iosr` and `make macr`)
- Measured: 2026-11-27, ImageMagick `compare` of the ten exported PNGs with
  Beta 259's: 0 pixels differ; a second export writes none.
- Measured: 2026-11-28, on the development machine with the guards they target removed:
  both rewritten `SendPreviewAdoptionTests` fail (3 issues); with an icon
  changed, one removed and one added, `--check` names all three; with a
  manifest declaring `ja` and not `zh-Hant`, `unused-strings.py` names both.
- Tests: 1 new
  - chain picker 1: a search with test networks hidden that shows one beside
    its mainnet, or answers "No Results" for one it names alone (before: part
    of the Peercoin picker test).
- Docs: `AGENTS.md` (Repositories, CHANGELOG, Platform constraints, Icons),
  `IOS-UI.md` (Design baseline: Logo), `README.md` (Building),
  `SWIFT-BINDINGS.md` (The core package, Changing the Rust API, Common
  errors), `scripts/README.md` (Code and resource checks, Icons).
- Total: 17 .swift files changed (3 removed), +58 −795 lines; resource files:
  `icons/appicon/` (3 removed); config files: `Spectra.xcodeproj/project.pbxproj`,
  `.gitignore`, `Makefile`; scripts
  `scripts/export-swift-icons.sh`, `scripts/test-source-scan.py`,
  `scripts/unused-strings.py`; `make lint` and `check-ui` passing; tests
  passing in `make test-ios` 153 → 108 and `make test-mac` 146 → 103.

## Beta 259: Replace Aerodrome's icon with Aero's; remove Blast's

- **AERO draws Aero's token mark** (`app/Assets.xcassets/crypto/`:
  `aero.imageset` replaces `aerodrome.imageset`; spectra-core's catalog lists the
  Aero token in place of the legacy Aerodrome AERO)
- **Blast's and USDB's icons are removed** (`app/Assets.xcassets/crypto/`:
  `blast.imageset`, `usdb.imageset`; spectra-core no longer catalogues Blast,
  which shut its L2 down on 2026-11-04)
- Total: no .swift files changed; resource files:
  `app/Assets.xcassets/crypto/` (1 new, 3 removed); `make lint`,
  `check-ui` and `make test-mac` (146) passing; tests passing in `make
  test-ios` 153 → 153.

## Beta 258: Sync string tables with a script

- **The string tables are spectra-core's, synced by a script**
  (`scripts/export-swift-strings.sh`, `resources/strings/`)
  - `scripts/export-swift-strings.sh` copies spectra-core's `strings/` tables, in
    the checkout `SPECTRA` names, into `resources/strings/`, and removes a
    table spectra-core no longer has (before: the tables were edited here, and
    spectra-android copied them by hand).
  - "Approve", "Sort and Filter", "This wallet has no password." and the
    unknown-outcome sentences for a submission and a rebroadcast are
    translated (before: shown in English in Chinese).
- Docs: `AGENTS.md` (Docs table, a new Strings section), `scripts/README.md`
  (introduction, a new Strings section).
- Total: no .swift files changed; resource files:
  `resources/strings/RuntimeStrings.en.json`, `.zh-Hans.json`,
  `.zh-Hant.json`; script `scripts/export-swift-strings.sh` (new); `make lint`
  passing; `make test-ios` not run.

## Beta 257: Update endpoint message translations

- **Core's endpoint messages are translated as core now words them**
  (`resources/strings/RuntimeStrings.*.json`)
  - "Endpoint is not one of this network's" (before: "Endpoint is not this
    network's indexer").
  - "no check for this API and its declared capabilities" (before: "no health
    check for the declared capabilities").
  - "no explorer serves this chain's transaction history" is deleted; core no
    longer gives it.
- **The capability-label test reads a catalog service's endpoint directory**
  (`tests/AppStateTests.swift`; before: the test's service built with no
  endpoints, whose directory core now leaves empty).
- Total: 1 .swift file changed, +2 −1 lines; resource files:
  `resources/strings/RuntimeStrings.en.json`, `.zh-Hans.json`,
  `.zh-Hant.json`; tests passing in `make test-ios` 153 → 153.

## Beta 256: Add CHANGELOG and Total rules to AGENTS.md

- Docs: `AGENTS.md` "CHANGELOG" (many changes, many sub-items; how a
  behaviour-keeping refactor was shown goes under `Measured:`; Measurements;
  a dependency in `Total:` only when one was added or removed).
- Total: No code changed.

## Beta 254: Add thirty-four token icons

- **Thirty-four icons** (`app/Assets.xcassets/crypto/`: `1inch`, `apecoin`,
  `asi`, `axieinfinity`, `bat`, `cbeth`, `cetus`, `compound`, `crvusd`,
  `decentraland`, `deepbook`, `eigen`, `gala`, `gmx`, `gnosis`,
  `helium`, `immutable`, `jito`, `just`, `nexo`, `notcoin`, `quant`, `render`,
  `safe`, `sandbox`, `sun`, `synthetix`, `thegraph`,
  `trustwallet`, `virtuals`, `walrus`, `wbeth`, `weeth`, `wormhole`), exported
  from core's library: 34 of the 44 tokens core's catalog adds (the other
  ten name no artwork).
- Total: no .swift files changed; resource files: `app/Assets.xcassets/crypto/`
  (34 new); tests not run (`make check-ui` passing).

## Beta 253: Give the Live Activity extension the app's version

- **The Live Activity extension's version follows the app's**
  (`extensions/SpectraLiveActivityExtension/Info.plist`, `Spectra.xcodeproj`)
  - The extension's `CFBundleShortVersionString` is `$(MARKETING_VERSION)`
    (before: `1.0.0`).
  - `MARKETING_VERSION` is a project setting every target inherits (before: set
    on the app target alone).
- **The source scans match a test module whose `#[path]` leaves its directory
  with `..`** (`scripts/source_scan.py`; before: such a path did not equal the
  listed file, and only a `tests/` directory in it marked the file as test
  code). The real-file check in `scripts/test-source-scan.py` follows
  spectra-core's substrate tests to `core/src/api/tests/substrate_json_rpc.rs`.
- Total: no .swift files changed; config files: `Spectra.xcodeproj/` (1),
  `scripts/source_scan.py`, `scripts/test-source-scan.py`,
  `extensions/SpectraLiveActivityExtension/Info.plist`; tests passing in
  `make test-ios` 153 → 153.

## Beta 252: Label fees by fee asset; add 25 icons

- **A network fee is labelled with the asset it is paid in**
  (`Chain.feeSymbol`; `app/Models/AmountPresentation.swift`
  `formattedNetworkFee`, `compactNetworkFee`; `app/Send/SendNetworkStep.swift`):
  core's `ChainEntry.fee_symbol`, VTHO on VeChainThor (before: the coin's
  symbol, VET).
- **The new import formats and derivation profiles have titles**
  (`WalletSecretFormat.title`, `DerivationProfile.title`): Algorand's 25-word
  mnemonic, Tezos's `edsk` key, a Stark key, Hedera's DER key, and the ECDSA
  and EVM profiles, in all three languages.
- **Twenty-five icons** (`app/Assets.xcassets/crypto/`: `akash`, `algorand`,
  `allora`, `astar`, `babylon`, `band`, `celestia`, `cosmos`, `digibyte`,
  `dydx`, `dymension`, `ecash`, `filecoin`, `fractalbitcoin`, `hedera`,
  `injective`, `kusama`, `osmosis`, `qtum`, `saga`, `starknet`, `terra`,
  `tezos`, `vechain`, `vtho`), exported from core's library: 24 of the 25
  mainnets core adds (Kava's icon was already there) and VTHO.
- **The named-account hint names no NEAR term**
  (`app/Wallets/WalletSecretStep.swift`): the import checks that the key
  controls the account (before: "one of its full-access keys"), as Hedera's
  named accounts also use the field.
- **Core's 35 new sentences are translated** (`resources/strings/`): the
  refusals and import messages of the 25 mainnets core adds, and the text
  memo's per-network length.
- **A test no longer carries a removed test's doc comment**
  (`tests/AppStateTests.swift`
  `aRenameThatLandsAfterADeleteDoesNotResurrectTheWallet`; before: the
  comment of `aWalletAnswersForItsOwnChainsAndNoOthers`, removed in Beta
  248).
- Tests: 0 new; `ImportMethodTests` also guards Hedera offering no created
  phrase.
- Docs: `CHANGELOG.md` (the sections from Beta 244 to Beta 251, matched to
  their commits).
- Total: 24 .swift files changed, +52 −41 lines; data and resource files:
  `resources/strings/` (3), `app/Assets.xcassets/crypto/` (25 new); tests passing
  in `make test-ios` 153 → 153.

## Beta 251: Add TON comment field and sixteen network icons

- **A TON payment takes a comment** (`app/Send/SendPaymentMemoField.swift`
  `PaymentMemoKind.comment`): the memo field core offers on TON is titled
  Comment and types text; "Comment", core's comment length rule and its
  refusal of a scanned code with a message body are translated.
- **Sixteen network icons** (`app/Assets.xcassets/crypto/`: `0g`, `arc`,
  `chiliz`, `flare`, `kaia`, `katana`, `kava`, `manta`, `megaeth`, `merlin`,
  `metis`, `peaq`, `robinhood`, `somnia`, `stable`, `xdc`), exported from
  core's library for the sixteen EVM mainnets core adds.
- Tests: 0 new; `SendPaymentMemoTests` also guards TON's memo kinds.
- Total: 4 .swift files changed, +9 −7 lines; resource files:
  `resources/strings/` (3), `app/Assets.xcassets/crypto/` (16 new); test
  functions unchanged at 153.

## Beta 250: Consolidate models and mask balances on more pages

- **Builds, tests and screenshots use one iOS simulator alone**
  (`AGENTS.md` "Verification"): its UDID, what to do when it is missing,
  asking before a second device, and backing up its store before an
  experiment on the wallet it may hold.
- **An address hint is built from core's `addressPrefixHint` on every chain
  that has one** (`app/Settings/AddressBookState.swift`
  `addressBookAddressValidationMessage`)
  - The hint for an empty or invalid address has no per-chain sentence
    (before: 11 chains read `addressHint.<chain id>.empty` or `.invalid`
    first); the 22 keys are removed in all three languages.
  - `scripts/unused-strings.py` takes a key's namespace up to its first dot
    and counts the key reached through `"<namespace>.\(…)"` alone (before: up
    to its first dot or underscore, and through `"<namespace>_\(…)"` too).
- **The transaction page draws its rows with the shared components**
  (`app/History/TransactionDetailView.swift`)
  - The hash, a technical identifier and the From and To addresses copy
    through `CopyButton(value:padded:row:)`, whose `padded: false` suits a
    detail card's rows (before: a private `CopyableValueRow` repeating its
    glyph, reset, haptic and hint).
  - Technical Details is a `DisclosureGroup` in the `.spectra` style, its
    chevron in the accent colour (before: a toggle of its own with a tertiary
    chevron).
  - An identifier in a `SpectraValueRow`, and the page's From and To
    addresses, are in groups of four with the first and last primary, as
    `groupedAddress` draws them (before: `emphasizedEnds`, ungrouped with its
    first four or six and last four characters primary; deleted).
- **Both funds scans are one `FundsScanRun`**
  (`app/Wallets/FundsScanRun.swift` new, `FundsFinderView.swift`,
  `UsedAccountsSheet.swift`)
  - Funds Finder and Find Used Accounts begin the scan off the main actor,
    read its batches, cancel and word a failed scan through the run (before:
    a loop in each screen, and eight `@State` scan fields in Funds Finder).
  - Closing Find Used Accounts stops its scan (before: it read on to the
    end).
  - A found account's import is set up by
    `WalletImportDraft.configure(foundAccount:words:passphrase:)` and Import
    All's commit by
    `WalletImportDraft.importCommit(foundAccount:words:passphrase:password:)`;
    choosing an account in Find Used Accounts calls the `derive(as:)` both
    use (before: three copies, in `importHit`, `importCommit` and
    `readRow`).
  - Funds Finder's import of a TON account found at a wallet version takes
    that version (before: only the profile and account).
  - Find Used Accounts sets a TON account's profile and account when it has
    them (before: only the version).
- **Words are read through `AppLocalization` alone**
  (`app/Models/StaticContentCatalog.swift`, `CoreModels.swift`)
  - Screens read their dotted keys directly (before: through
    `SettingsContentCopy`, `DiagnosticsContentCopy`, `ImportFlowContent`,
    `CommonLocalizationContent`, `DonationsContentCopy` and
    `EndpointsContentCopy`, deleted).
  - A transaction's title is keyed by its English sentence for every kind:
    `Sent %@`, `Received %@`, `Stake %@`, `Unstake %@`, `Withdraw %@` and
    `Claim %@ Rewards`, renamed in all three languages (before:
    `common.transactionSentTitleFormat`,
    `common.transactionReceivedTitleFormat` and `transaction.title.*`).
  - Seven sentences with values are formatted in `AppLocalization.locale`
    through `AppLocalization.format` (before: `String(format:)` with no
    locale, six in `CoreModels.swift` and one in
    `WalletDiagnosticsState.swift`); `DiagnosticsViews.swift`'s `formatCopy`
    is replaced by it.
  - A component takes finished text and its caller localizes it:
    `SpectraValueRow`, `spectraDetailCard`, `SpectraLoadingRow`,
    `SpectraEmptyStateCard`, `SpectraEmptyStateContent`, `spectraPageHeader`,
    `FlowPageHeading`, `CopyButton`'s title, `WalletToolEmptySection` and the
    pages' own row and header helpers (before: each looked its text up as a
    key, so text already localized was looked up again, among it a node's
    own failure message on the transaction timeline).
- **Hide Balances masks the balances the send, staking and wallet tool pages
  showed** (`BalanceText`, `LabeledContent(_:balance:isHidden:)`,
  `SpectraValueRow(…, isHidden:)`)
  - Masked: each asset's balance on Send's asset page; Available to Send and
    the wallet balance under it; Available on the staking page; the MWEB
    page's Spendable and Pending, and the shielded page's with Transparent,
    to Shield; the network account's Balance, Spendable, Free, Reserved,
    Frozen, Transferable, Locked Stake and Rewards; the coins page's maturing
    amount, coins and address balances; and a staking position's staked,
    unbonding, withdrawable and reward amounts (before: shown while Hide
    Balances was on).
  - `BalanceText` takes the sentence a balance sits in and masks the balance
    alone; VoiceOver hears "Hidden" in its place.
- **One model per fact on core's records** (`app/Models/CoreModels.swift`)
  - `AssetHolding.holdingKey` and the `chain` aliases of `AssetHolding`,
    `WalletState` and `TransactionRecord` are removed: callers read `id` and
    `chainId`.
  - `WalletState.networkTitle` is `chainName`, as on the other records, and
    `AssetHolding.isEVMChain` is removed.
  - The receive page starts on the asset `isNativeCoin` names (before: the
    first without a contract address).
  - `HistoryQueryFilter` and `FiatCurrency` list their cases in a `static let
    allCases`, as `PriceAlertCondition`, `DiagnosticLogLevel` and
    `ResetScope` do (before: a retroactive `CaseIterable`).
  - The endpoint catalog by chain and the donation addresses are
    `CoreReferenceTables.endpointGroups(for:)` and `.donationDestinations`,
    read once (before: `AppEndpointDirectory`, and `donationDestinations()`
    called on every read).
- **The Report a Problem address is a constant in `SettingsView`** (before:
  `resources/AppLinks.json`, read through `AppLinks`, which stopped the app if
  the file was missing; both deleted).
- **Notification permission is asked with the async API**
  (`PlatformNotifications.requestPermission`): a failure is logged under
  Notifications (before: a completion handler that dropped it).
- **The Tor indicator has no stopped state** (`DashboardView`
  `TorToolbarIndicator`): the toolbar holds it only while Tor runs, connects
  or fails, so its stopped colour, with a macOS branch, and the "Tor off"
  string in all three languages are removed.
- **The send-authentication preference is `authenticateSends`**
  (`AppUserPreferences`; before: `requireBiometricForSendActions`, a name
  without Touch ID, Optic ID or the passcode): it is stored under
  `settings.platform.authenticateSends`, so a value stored under the old key
  is not read and the preference starts on.
- **The app adopts core's narrower state and its new answers** (`AppState`,
  `DashboardView`, `ReceiveView`, `WalletRefreshObserver`,
  `AddCustomEndpointView`)
  - A command, the store opening, a reset and each portfolio snapshot give
    the app a `CommittedState`, read with `committedState()` (before: the
    whole `ResidentState`, through `appState()`); the quote notices come from
    the snapshot's `quotes`.
  - The dashboard reads whether its total is still being read, or has no
    figure yet, from `QuotedTotal.unreadWalletCount` and `isUnread`
    (before: `portfolioWalletsReadingBalances` and `portfolioTotalIsUnknown`,
    which the app derived from each wallet; both deleted).
  - The receive screen asks `walletAccountReserve(walletId:)` and shows what
    it answers (before: it checked the chain and the native balance itself,
    through `Chain.requiresAccountReserve`, now deleted).
  - The refresh observer's `onBalanceRefreshed` re-reads the portfolio only
    after a balance landed (before: `onBalanceUpdated`, with a `WalletState`
    it ignored).
  - The custom-endpoint form sends the chosen API as `EndpointApi` (before:
    the option's string id).
  - The reset and TON version lists are core's `resetScopes()` and
    `tonWalletVersions()` (`ResetScope.allCases`,
    `TonWalletVersion.allCases`; before: written out in Swift).
- Tests: 5 new
  - Found-account import 5: a scanned account imported with a changed phrase,
    passphrase or password, or deriving elsewhere than it was found; choosing
    a used account disturbing the rest of the form.
- Docs: `IOS-UI.md` "Design baseline" (balances) and "Examples in the app"
  (the label/value row's identifiers); `ARCHITECTURE.md` "Presentation"
  (`CoreReferenceTables`, localization and finished text); `AGENTS.md`
  "Verification".
- Total: 95 .swift files changed (2 new, 1 deleted), +930 −992 lines; data
  and config files: `resources/strings/RuntimeStrings.en.json`,
  `resources/strings/RuntimeStrings.zh-Hans.json`,
  `resources/strings/RuntimeStrings.zh-Hant.json`, `resources/AppLinks.json`
  (deleted), `scripts/unused-strings.py`; test functions 148 → 153.

## Beta 249: Share diagnostics bundles instead of keeping them

- **A diagnostics bundle is shared, not kept or imported**
  (`app/Diagnostics/AppState+DiagnosticsExport.swift`,
  `DiagnosticsViews.swift`; `DiagnosticsExportsBrowserView.swift` deleted)
  - The export is written to the temporary directory and handed to the share
    sheet (before: kept in `Documents/Diagnostics Bundles`, which no reset
    cleared).
  - Bundles already kept there stay on disk, and nothing lists or deletes
    them.
  - "Import Diagnostics Bundle", which showed a date and dropped the rest,
    and the "Past Exports" browser are removed, with their six strings in all
    three languages.
  - The notice reads "Diagnostics bundle ready to share." (before:
    "Diagnostics exported to %@").
- **Detail, review, fee and wiki rows are one `SpectraValueRow`**
  (`app/Components/SpectraValueRow.swift`; before: `TransactionDetailRow`,
  `SendSummaryRow`, `WalletDetailRow` and the private `valueRow`,
  `amountRow`, `reviewRow` and `wikiStatRow`)
  - The staking review and a wallet's Details section put a label and its
    value side by side while both fit (before: the label always above its
    value); their values stay selectable.
  - The send page's preview rows and a chain wiki page's facts put the value
    under the label when both do not fit (before: always side by side).
  - Each row is one VoiceOver element (before: only `SendSummaryRow`'s).
  - A staking position's amounts and unlock times are rows at the detail
    size (before: caption-size rows).
  - The network account page's amounts are `LabeledContent` rows, as on the
    other wallet tool pages (before: a row of its own, with each section's
    last amount emphasised).
- **One divider weight, `SpectraLayout.dividerOpacity`**
  (`app/Components/SpectraLayout.swift`, `scripts/check-design-tokens.py`)
  - Every divider in a card is at 0.4 (before: 0.25 in row groups, on Home,
    the funds finder and a wallet's pages; 0.3 on the send pages; full
    opacity between staking positions).
  - `make check-ui` refuses a `Divider()` given a literal opacity.
- **The device-check preference is `useDeviceAuthentication`**
  (`AppUserPreferences`; before: `useFaceId`, a name without Touch ID, Optic
  ID or the passcode): it is stored under
  `settings.platform.useDeviceAuthentication`, so a value stored under the old
  key is not read and the preference starts on.
- **Files and test suites are named for what they hold**
  - `SettingsViews.swift` is `SettingsView.swift`, `EndpointsViews.swift`
    `EndpointCatalogSettingsView.swift`, `ChainWikiViews.swift`
    `ChainWikiDetailView.swift` (its `ChainWikiEntry.face` moved to
    `CryptoWikiViews.swift`), `ReceiveFlowViews.swift` `ReceiveView.swift`
    and `WalletSetupViews.swift` `SetupView.swift`; `ImageRendering.swift`
    splits into `CoinBadge.swift` and `SpectraLogo.swift`.
  - The suites are `StakingStateTests`, `MoneroSyncStateTests`,
    `BalanceRefreshTests`, `SpectraSecretStoreAdapterTests` and
    `AppStateTests`, with the files `MoneroSyncStateTests.swift`,
    `BalanceRefreshTests.swift` and `SpectraSecretStoreAdapterTests.swift`
    (before: `StakingViewModelTests`, `MoneroSyncViewModelTests`,
    `WalletRefreshPlannerTests`, `SecureSeedStoreTests` and
    `AppStatePlatformBridgeTests`, four named for view models, a refresh
    planner and a seed store that do not exist).
- **`scripts/swift-shell-literals.py` names nothing that does not exist**
  - It has no allowlist (before: one entry for a `"Base"` literal no file
    holds).
  - Its docstring names `AmountPresentation` (before: two functions that do
    not exist).
- **`docs/LocalizationGlossary.json` is deleted**: no script read it.
- **The app's architecture is documented here** (`docs/ARCHITECTURE.md`):
  the Mac build, `AppState` and its domains, `SendFlowState` and
  `SendSession`, the presentation catalogs and the rules that keep the shell
  thin, moved from spectra-core's `docs/ARCHITECTURE.md`.
- Tests: 0 new; the diagnostics bundle test also fails an export kept
  outside the temporary directory, and reads the file as JSON (before:
  through the deleted import).
- Docs: `ARCHITECTURE.md` (new); `IOS-UI.md` "Design baseline" (dividers),
  "Corner radii" (the design-token check, the shared helpers), "Examples in
  the app" (the label/value row, the renamed files); `SWIFT-BINDINGS.md`
  "Common errors" (the `Codable` and key-path rows); `scripts/README.md`
  (`check-design-tokens.py`); `AGENTS.md` "Docs" and "Resources";
  `README.md` (the Rust toolchain).
- Total: 51 .swift files changed (2 new, 1 deleted, 9 renamed), +565 −731
  lines; data and config files:
  `resources/strings/RuntimeStrings.en.json`,
  `resources/strings/RuntimeStrings.zh-Hans.json`,
  `resources/strings/RuntimeStrings.zh-Hant.json`,
  `docs/LocalizationGlossary.json` (deleted), `scripts/check-design-tokens.py`,
  `scripts/swift-shell-literals.py`; test functions unchanged at 148.

## Beta 248: Adopt core's WalletState model

- **Send warnings no longer word three address-format cases**
  (`app/Models/DisplayFormatting.swift` `HighRiskSendWarning.localizedText`):
  core's enum no longer has `nonEvmOnEvm`, `ethOnUtxo` or
  `foreignAddressFormat`, and their strings are removed in all three
  languages.
- **Derivation overrides reach core exactly as typed**
  (`app/Wallets/WalletImportDraft.swift` `resolvedDerivationOverrides`): the
  passphrase and HMAC key go in a `WalletDerivationOverrides` directly, and
  core reads a blank one as none (before: through core's
  `parseWalletDerivationInput`).
- **Tests put wallets in core through its import**
  (`tests/AppStateTests.swift` `importWalletForTesting`,
  `tests/RefreshPlannerTests.swift`; before: an `upsertWallet` state command
  with a `WalletState` built by `WalletView.walletState()`, deleted from
  `tests/CoreModelsTestSupport.swift`)
  - A wallet is imported from a phrase core generates in the chain's format;
    the watch round-trip test watches an address derived that way, and the
    refresh test a fixed EVM address.
  - The send composer test hands its funded wallet to the snapshot as view
    state.
  - No test sends `mergeBuiltInTokens`; the token screens test reads
    `appState()`.
- **`AGENTS.md`'s Git rule says to tidy the CHANGELOG before a commit.**
- **An export counts as reached only by production Swift**
  (`scripts/unreachable-exports.py`; `docs/SWIFT-BINDINGS.md` "Callers")
  - The CLI's calls no longer keep an export alive: core's CLI links core as
    Rust.
  - The allowlist adds `tor_status`, which the Tor test reads because a
    test's `AppState` installs no `RefreshObserver`, and drops two names no
    longer in core.
  - Tests stop calling exports only they reached: the pinned-assets test
    drops its `dashboardPinOptions` read, the pending-sweep bridge test is
    removed, and the colour test lists `listAllBuiltinTokenDeployments`.
- **A wallet is core's `WalletState`, with one `address`** (before:
  `WalletView` with a slot-keyed `addresses` map, read through
  `address(on:)`; `Chain.addressSlot` is removed)
  - The wallet detail, message and send confirmation read `wallet.address`.
  - A wallet's path is named from `wallet.derivationProfile` (before:
    `derivationProfileOfPath`).
- **A transaction's direction, submission and history source are the
  record's** (`app/Models/CoreModels.swift`, `AmountPresentation.swift`)
  - The badge colour, amount sign and colour read `direction`, and the
    detail timeline and Live Activity read `submitted` (before: core exports
    asked per record, and the badge colour by kind, so a send of nothing was
    red).
  - The history source row names `historySource`'s indexer; the
    `%@ providers` string is removed in all three languages.
- **A staking action is confirmed and reviewed as a send is**
  (`WalletStakingView`, `StakingTransactionView`)
  - Its signing confirmation is
    `sendSigningConfirmationMessage(artifact:amounts:action:)`, which adds the
    network fee and the review warnings (before: the action, amount,
    validator and recipient only).
  - Its review lists core's warnings (`app/Components/ReviewWarnings.swift`,
    shared with `SendStagesView`).
- **Exact amounts read in the reader's decimal separator everywhere**
  (`AmountPresentation.exactAmount(_:symbol:)`)
  - The MWEB, shielded, network-account and coins pages format through it
    (before: core's string with a `.`).
  - The Monero payment proof names its chain's symbol (before: `XMR`).
- **The token form, the phrase lengths and the chain search follow core**
  (`AddCustomTokenView`, `TokenPreferencesState`, `WalletImportDraft`,
  `ChainSelectionDescriptor`)
  - A custom token sends its decimals only where its standard fixes none;
    `decimalsRequired` reads "Enter the token's decimal places." in all
    three languages.
  - A created phrase's lengths are `createdPhraseLengths`.
  - The import marks a created wallet `created` instead of asking
    `newWalletRestoreHeight`.
  - A chain row matches `chainMatchesSearch` or its localized name and tag
    titles (before: its own name, symbol, keyword and tag match).
- **Send, staking and wallet-tool pages share their stage parts**
  (`app/Send/SendStageComponents.swift`: `SendStatusLabel`,
  `BroadcastNodePicker`, `SubmissionResults`, `TransactionHashRow`)
  - Each page shows core's `SendProgress.status` (before: the send page
    worked out its title, symbol and colour three times from the stage and
    the nodes' answers, and the staking page in a fourth way).
  - The node picker and the submission results are one each (before:
    written in `SendStagesView`, `StakingTransactionView` and
    `SendArtifactStageSections`).
  - A wallet tool's and a staking page have the picker's explanation and
    empty-selection warning.
  - Their transaction hash is the hash row, with its copy button (before:
    selectable text).
  - Each node's answer details are behind a disclosure, on a wallet tool's
    page too (before: not shown there, and always shown on a staking page).
  - A wallet tool's page names the status once submitted and says its
    submitted text only until the chain settles it.
  - A wallet tool's "Broadcast To" heading is the picker's own, and its
    string is removed in all three languages.
- **Two runtime strings core no longer produces are removed**
  (`resources/strings/`) in all three languages: "Missing Aptos chain id"
  and "Missing Aptos gas limit".
- Tests: 2 new, 3 removed
  - Wallet edit 1: a rename dropping the wallet's other settings, such as its
    portfolio inclusion (replaces the test that the edit kept seeded
    holdings).
  - Wallet tool stages 1: a tool's stage sections that select nodes or change
    the transaction when drawn.
  - The pending-sweep async bridge test and the EVM family address test are
    removed: what they reached is core's, and core tests it.
- Docs: `AGENTS.md` "Git", "Docs" (table, "Keep them
  true"); `SWIFT-BINDINGS.md` "Callers"; `IOS-UI.md`
  "Additional constraints"; `scripts/README.md` (`unreachable-exports.py`).
- Total: 63 .swift files changed (2 new), +543 −549 lines; data and config
  files: `resources/strings/RuntimeStrings.en.json`,
  `resources/strings/RuntimeStrings.zh-Hans.json`,
  `resources/strings/RuntimeStrings.zh-Hant.json`,
  `scripts/unreachable-exports.py`; test functions 149 → 148.

## Beta 247: Build the core package in spectra-core

- **The core package is built in spectra-core and copied here** (`Makefile`,
  `Spectra.xcodeproj`; `AGENTS.md`, `README.md`, `SWIFT-BINDINGS.md`)
  - `make core` and `make clean` are gone, and no build or test target
    builds core first.
  - spectra-core's `make apple` writes `target/SpectraCore/`, which a developer
    copies to this repository's root keeping modification times (`cp -Rp`,
    `ditto` or a Finder drag), so Xcode recompiles no Swift when the FFI is
    unchanged.
  - The Release-build check names `make apple PROFILE=release` (before:
    `make core PROFILE=release`).
- **The icon export refuses a crypto library with no SVGs**
  (`scripts/export-swift-icons.sh`; before: it removed the asset group).
- Docs: `AGENTS.md` "Repositories"; `README.md`; `SWIFT-BINDINGS.md`;
  `scripts/README.md`.
- Total: no .swift files changed; data and config files: `scripts/` (1),
  `.gitignore`, `Makefile`, `Spectra.xcodeproj/` (1); test functions unchanged
  at 149.

## Beta 245: Link core as a prebuilt SpectraCore Swift package

- **The app links core as a `SpectraCore/` Swift package that
  `make core` builds; Xcode compiles no Rust** (`Makefile` `core`,
  `SPECTRA`, `PROFILE`, `PLATFORMS`;
  `Spectra.xcodeproj/project.pbxproj`)
  - `make core` runs core's `scripts/build-apple-package.sh` on the checkout
    `SPECTRA` names, stamped with the app's minimum iOS and macOS versions
    from the project; every build and test target runs it first.
  - The package holds core as an XCFramework, its FFI header as its own
    module, and the generated bindings as the `SpectraCore` module; every
    Swift file that uses core says `import SpectraCore`, and conformances on
    core types are `@retroactive`.
  - A Release build refuses a dev package.
  - The source scans and the icon export read the same checkout; each
    refuses to run without `SPECTRA`, as `make core` does.
  - `scripts/build-apple.sh` and `apple-rust-build-env.sh` are deleted.
- Docs: `SWIFT-BINDINGS.md` ("The core package", "Changing the Rust API",
  common errors); `AGENTS.md` "Repositories"; `README.md`; `OPEN-ITEMS.md`;
  `scripts/README.md`.
- Total: 166 .swift files changed, +198 −31 lines; data and config files:
  `scripts/` (5), `.gitignore`, `Makefile`,
  `Spectra.xcodeproj/` (1); test functions unchanged at 149.

## Beta 244: Remove make verify; add Swift bindings guide

- **`make verify` is removed** (`Makefile`, `AGENTS.md`, `README.md`): the
  targets are each run by name, and AGENTS.md says which a change needs.
- Docs: `AGENTS.md`; `README.md`;
  `scripts/README.md`; `SWIFT-BINDINGS.md` (new: building core, regenerating
  bindings, callers, common errors).
- Total: 3 .swift files changed, +3 −3 lines; data and config files:
  `Makefile`; test
  functions unchanged at 149.

## Beta 243: Run the app on macOS from one target

- **The app runs on macOS from the same target and sources**
  (`app/Spectra.macOS.entitlements`, Mac app icons in `AppIcon.appiconset`;
  `README.md`, `IOS-UI.md` "macOS")
  - Views name the platform through `PlatformChrome.swift`
    (`inlineNavigationTitle`, `clearNavigationBar`, `hidesTabBar`,
    `.barLeading`/`.barTrailing`, `pageSheet`, `pageRefreshable` with a
    Refresh button and ⌘R on the Mac, `formRowButtonStyle`); `#if os(macOS)`
    is kept for AppKit views, the camera and the pasteboard (`PlatformImage`,
    `PlatformPasteboard`, `MacInputTraits`, `TextFocus`).
  - One window with the tabs as a sidebar, ⌘, opening settings; pages stop at
    `SpectraLayout.pageMaxWidth`; forms grouped and fields unbezelled.
  - The Mac app is away, and auto-lock locks, when it is hidden, minimized,
    the display sleeps or the session is switched (`SceneCover.swift`; losing
    focus is not leaving).
  - Battery state for core's refresh policy comes from `DeviceBattery.swift`.
  - A window showing a secret is marked unshareable (`SecretShield.swift`).
  - A copied secret stays off Universal Clipboard and is cleared after a
    minute unless something else was copied (`SecretPasteboard.swift`).
  - Seed words and addresses are AppKit text views with typing aids off
    (`SecretWordField.swift`, `AddressInput.swift`).
  - The QR scanner uses the Mac camera (`SendQRScannerSheet.swift`).
  - Sharing opens the system menu (`ActivityItemSheet.swift`).
  - No send Live Activity on a Mac: a send is followed by its notification
    alone (`PlatformNotifications+SendLiveActivity.swift`,
    `SendLiveActivityAttributes.swift`).
- **The Keychain is used through the Security framework directly**
  (`SecureStores.swift`)
  - Every item names the data protection keychain; items stay accessible when
    a passcode (a Mac login password) is set, this device only.
  - Failures report the `OSStatus` (`KeychainStoreError.keychain`).
  - The KeychainAccess Swift package is removed.
- **New targets `make test-mac`, `make mac`, `make macr`** (`Makefile`):
  `test-mac` needs the app signed with its keychain access group.
- **Core builds for the Mac too** (`scripts/build-ios.sh` becomes
  `build-apple.sh`; `apple-rust-build-env.sh` replaces
  `ios-rust-build-env.sh`).
- **`scripts/export-swift-icons.sh` also writes the light icon in the Mac's
  shape and sizes.**
- **Render tests share a window helper that works on both platforms**
  (`tests/RenderWindow.swift`).
- **The Live Activity and shell-boundary tests are nested in their suites**
  (`SendLiveActivityContentTests.swift`, `ShellBoundaryTests.swift`).
- Docs: `IOS-UI.md` "macOS" and the chrome, flow and sheet rules; `AGENTS.md`
  (iOS 26 and macOS 26 from one target, `PlatformChrome.swift`, `test-mac`);
  `README.md` (the Mac app, signing); `OPEN-ITEMS.md` (walk the Mac flows by
  hand, review default-styled buttons); `scripts/README.md`.
- Total: 102 .swift files changed (7 new), +2199 −1010 lines; data and config
  files: `app/Assets.xcassets/` (8), `scripts/` (4), `resources/strings/`
  (3), `Spectra.xcodeproj/` (2), `Makefile`,
  `app/` (1); dependencies: removed KeychainAccess 4.2.2 (Swift package,
  `Package.resolved`); test functions unchanged at 149.

## Beta 242: Boot simulator before iOS tests

- **`make test-ios` boots its simulator first and keeps it up** (`Makefile`
  `IOS_TEST_SIM`, a UDID; before: a name, and xcodebuild booted and shut it
  down each run).
- **The bindings generator builds unoptimized** (`scripts/build-ios.sh`;
  before: `--release`).
- Total: no .swift files changed; data and config files: `Makefile`,
  `scripts/build-ios.sh`; test functions unchanged at 149.

## Beta 241: Reorganise AGENTS.md; add check-ui to make verify

- **`AGENTS.md` is reorganised** into Rule 0 (with what it does not license,
  now including "Widening a change unasked"), Docs (a table of which doc
  covers what, and how to keep them true), Architecture, Funds and keys, a
  Verification table matched to the kind of change, and the Swift, resource
  and icon conventions; no test is expected to fail.
- **`make verify` adds `check-ui`** (`Makefile`).
- **`Store+AddressPresentation.swift` and `Store+Formatting.swift` are renamed
  `AddressPresentation.swift` and `DisplayFormatting.swift`**; behaviour
  unchanged.
- Docs: `AGENTS.md`; `README.md` (chain support, tests and scripts);
  `IOS-UI.md`; `OPEN-ITEMS.md`; `scripts/README.md`.
- Total: 2 .swift files changed, +0 −0 lines; data and config files:
  `Makefile`; test functions unchanged at 149.

## Beta 240: Move send composer requests onto SendFlowState

- **The send composer's requests live on `SendFlowState`**
  (`SendFlowState.swift`, `SendFlowState+Preview.swift`, `SendSession.swift`;
  before: `@State` tasks in the view, with a polling loop)
  - Recipient resolution and quoting start when the form changes and typing
    pauses, run only while the composer is on screen, and adopt only the
    latest answer.
  - A quote is current only for the form it answered.
  - A refused recipient offers Retry only when the network could not be
    reached or read.
- **Core decides the next step** (`SendNextStep+Presentation.swift` replaces
  `SendExecutionAction.swift`; `SendSession.swift`, `StakingState.swift`,
  `StakingTransactionView.swift`)
  - Every staged send and staking transaction arrives with core's
    `SendProgress`, which names its next step (sign, broadcast, retry, done),
    whether staking repair is allowed and the review warnings.
  - The signing confirmation carries every warning and states the fee and
    whether it is an upper bound.
- **A scanned payment code fills the amount and memo it asks for**
  (`SendFlowState`, new `SendQRScannerSheet.swift`): read by core against the
  network and the asset.
- **Wallet tool sheets share one build-and-review form** (new
  `WalletOperationSheet.swift`; the access-key, approval, coin-object, MWEB,
  network-account, NFT, shielded, token-account, token-storage and trust-line
  views).
- **Copy feedback, address shortening and the recipient field each have one
  implementation** (`CopyButton.swift`, `Store+AddressPresentation.swift`
  `shortAddress`, `AddressEntryRow`).
- **One screen per file**: `DashboardViews.swift` splits into `DashboardView`,
  `AssetGroupDetailView`, `AppNoticesView`, `PinnedAssetsView` and
  `PortfolioWalletSelectionView`; `WalletFlowViews.swift` into
  `WalletDetailView`, `WalletAdvancedDetailsView`, `WalletCardView` and
  `WalletDerivationOptionsView`; `SendPrimarySectionsView.swift` and
  `SendFlowViews.swift` into `SendView`, `SendFromPage`, `SendRecipientPage`,
  `SendAmountPage`, `SendAssetContextView`, `SendRecipientIdentityView` and
  `SendComposerPresentation`; plus `QRCodeImage`, `TransactionStatusBadge`,
  `ActivityItemSheet`.
- Tests: 8 new, 13 removed
  - Composer requests 2: a quote adopted for a form it did not answer; an
    off-screen composer scheduling requests.
  - Next step 2: a step core did not name running; staking repair offered
    before core allows it.
  - Signing confirmation 3: the summary rounding the amount, cutting the
    recipient, dropping a warning, or omitting the fee or its bound.
  - Transfer terms 1: token-term warnings worded with other than core's
    amounts (replaces four per-term tests).
  - Removed: the Swift next-action tests, which core now owns.
- Docs: `IOS-UI.md` examples; `OPEN-ITEMS.md` (the iOS technical-debt items
  removed).
- Total: 68 .swift files changed (20 new, 4 deleted), +3139 −3192 lines; data
  and config files: `resources/strings/RuntimeStrings.en.json`,
  `resources/strings/RuntimeStrings.zh-Hans.json`,
  `resources/strings/RuntimeStrings.zh-Hant.json`; test functions 154 → 149.

## Beta 239: Port source scan scripts to Python

- **Source scans are Python** (`scripts/unreachable-exports.py`,
  `unused-strings.py`, `swift-shell-literals.py`, `check-design-tokens.py`
  replace their `.sh` versions as modules on `source_scan.py`). No app code
  changed.
- Docs: `IOS-UI.md`, `scripts/README.md` (script names).
- Total: no .swift files changed; data and config files: `scripts/` (10),
  `Makefile`; test functions unchanged at 154.

## Beta 238: Drop raw signed payload from transaction detail

- **A transaction's detail no longer shows its raw signed payload or payload
  format** (`TransactionDetailView.swift`, `CoreModels.swift`): core's record no
  longer carries them.
- Total: 5 .swift files changed, +12 −45 lines; data and config files:
  `resources/strings/RuntimeStrings.en.json`,
  `resources/strings/RuntimeStrings.zh-Hans.json`,
  `resources/strings/RuntimeStrings.zh-Hant.json`; test functions unchanged at
  154.

## Beta 237: Replace bindings only when their text changes

- **Regenerated bindings replace a file only when its text changed**
  (`scripts/build-ios.sh`): generation writes to a scratch directory and copies
  over `app/generated/` file by file, so a core edit that leaves the FFI
  unchanged does not recompile the whole app.
- Docs: `scripts/README.md` (`build-ios.sh`).
- Total: no .swift files changed; data and config files:
  `scripts/build-ios.sh`; test functions unchanged at 154.

## Beta 236: Remove strings for three retired core messages

- **The strings for three core messages the "one fact, two readers" work
  retired are removed** (`resources/strings/`).
- Total: no .swift files changed; data and config files:
  `resources/strings/RuntimeStrings.en.json`,
  `resources/strings/RuntimeStrings.zh-Hans.json`,
  `resources/strings/RuntimeStrings.zh-Hant.json`; test functions unchanged at
  154.

## Beta 235: Use core TokenStandard enum for token standards

- **Token standards are core's `TokenStandard` enum** (`RegistryModels.swift`
  `TokenStandard.name`, `AssetHolding.standardLabel`;
  `AddCustomTokenView.swift`, `TokenPreferencesState.swift`,
  `SettingsTokenComponents.swift`, `TokenRegistrySettingsView.swift`,
  `DashboardViews.swift`, `WalletFlowViews.swift`)
  - Names come from core's `tokenStandardName`.
  - A native coin's label is the localized "Native" (before: core's "Native"
    string).
- Total: 12 .swift files changed, +29 −19 lines; data and config files:
  `resources/strings/RuntimeStrings.en.json`,
  `resources/strings/RuntimeStrings.zh-Hans.json`,
  `resources/strings/RuntimeStrings.zh-Hant.json`; test functions unchanged at
  154.

## Beta 233: Remove strings for two retired core messages

- **The strings for two core messages the network-identity work retired are
  removed** (`resources/strings/`: "Missing confirmed nonce", "The Aptos
  endpoint is on another network.").
- Total: no .swift files changed; data and config files:
  `resources/strings/RuntimeStrings.en.json`,
  `resources/strings/RuntimeStrings.zh-Hans.json`,
  `resources/strings/RuntimeStrings.zh-Hant.json`; test functions unchanged at
  154.

## Beta 231: Read the chain catalog once; rename view models to state

- **One file and two types are renamed**: `SendPreviewTypes.swift` becomes
  `SendPreviewStore.swift`, `StakingViewModel` `StakingState`,
  `MoneroSyncViewModel` `MoneroSyncState`. Behaviour unchanged.
- **`Chain` reads core's `listAllChains()` catalog once**
  (`Chain+Registry.swift`; before: `chainIdentities()` joined with it) and
  gains `faucetURL`; `ChainTypes.swift` deleted.
- **`make test-ios` uses the first available iPhone simulator unless one is
  named** (`Makefile` `IOS_TEST_DEST`; before: iPhone 17 Pro).
- **The Rust build compiles core itself as the static library**
  (`scripts/build-ios.sh`, `scripts/unused-strings.sh`; before: the `ffi`
  crate).
- Docs: `OPEN-ITEMS.md` "Technical debt" (iOS app).
- Total: 29 .swift files changed (1 deleted), +97 −124 lines; data and config
  files: `scripts/` (3), `Makefile`; test functions unchanged at 154.

## Beta 230: Correct Aptos and NEAR staking copy

- **Staking copy follows core's corrected figures** (`resources/strings/`)
  - Aptos's lockup cycle is about 14 days (before: ~30).
  - NEAR's 4-epoch unbonding takes about 1–1.5 days (before: ~52h).
- Total: no .swift files changed; data and config files:
  `resources/strings/RuntimeStrings.en.json`,
  `resources/strings/RuntimeStrings.zh-Hans.json`,
  `resources/strings/RuntimeStrings.zh-Hant.json`; test functions unchanged at
  154.

## Beta 229: Remove string for a retired node message

- **The string for core's removed "node returned no transaction identifier"
  message is deleted** (`resources/strings/`).
- Total: no .swift files changed; data and config files:
  `resources/strings/RuntimeStrings.en.json`,
  `resources/strings/RuntimeStrings.zh-Hans.json`,
  `resources/strings/RuntimeStrings.zh-Hant.json`; test functions unchanged at
  154.

## Beta 228: Read send preview as one record

- **A send preview is one record** (`SendNetworkStep.swift`,
  `SendFlowState.swift`, `AppState+SendFlow.swift`, `CoreModels.swift`)
  - Core's `SendPreview` carries the fee, spendable balance, maximum and its
    `terms` (EVM fee terms, UTXO inputs and change, or flat) in place of a
    per-chain enum plus `SendPreviewDetails`.
  - The fee card no longer lists Monero's priority, Sui's gas budget and
    reference price, or Aptos's gas amount and unit price.
- Total: 8 .swift files changed, +44 −71 lines; data and config files:
  `resources/strings/RuntimeStrings.en.json`,
  `resources/strings/RuntimeStrings.zh-Hans.json`,
  `resources/strings/RuntimeStrings.zh-Hant.json`; test functions unchanged at
  154.

## Beta 227: Keep glass on tall cards; fold hidden holdings

- **A card taller than the GPU texture limit keeps its glass**
  (`SpectraLayout.swift` `CardGlass`): inside a scroll view the glass is at
  most twice the viewport's height and slides along the card as it scrolls
  (before: a card past about 2,700pt, such as Add Wallet's chain list, lost
  its glass).
- **A wallet's holdings are a row group whose hidden holdings fold under a
  footer button** (`WalletFlowViews.swift`; before: a card with the hidden
  holdings in a disclosure group).
- Total: 2 .swift files changed, +97 −43 lines; test functions
  unchanged at 154.

## Beta 226: Remove unused wiki lookups and transaction count

- **`BEHAVIOUR-CHANGES.md` is no longer referenced** (`AGENTS.md` drops the
  rule to record each behaviour change there; `README.md`, `OPEN-ITEMS.md`).
- **Unused code is removed** (`CoreReferenceTables.swift`, `AppState.swift`,
  `WalletDerivationOptionsView.swift`): the wiki lookup dictionaries,
  `AppState.transactionCount`, and the store `WalletDerivationOptionsView`
  took.
- Docs: `AGENTS.md`; `README.md`; `OPEN-ITEMS.md`.
- Total: 7 .swift files changed, +7 −23 lines; data and config files: none;
  test functions unchanged at 154.

## Beta 225: Show wallet breakdown on asset page

- **An asset's page shows a wallet breakdown instead of where the coin lives**
  (`DashboardViews.swift` `AssetWalletBreakdownCard`; `AssetPlacesCard.swift`
  deleted): for a known token an info button opens its Known Tokens detail.
- Docs: `AGENTS.md` (Git: "Do not git commit or push unless I said so"
  replaces the longer rule).
- Total: 5 .swift files changed (1 deleted), +84 −148 lines; data and config
  files: `resources/strings/RuntimeStrings.en.json`,
  `resources/strings/RuntimeStrings.zh-Hans.json`,
  `resources/strings/RuntimeStrings.zh-Hant.json`; test functions unchanged at
  154.

## Beta 223: Log failures only and remove unused code

- **The app's log lines are failures only**
  (`DiagnosticsState.appendOperationalLog`,
  `AppState+OperationalTelemetry.swift`, `LogsView.swift`): the level, wallet
  id, transaction hash and metadata arguments are gone; every line Swift
  writes is an error, and core logs the rest. The logs view no longer shows or
  searches by wallet.
- **Unused code removed** (`Chain.isTestnet`, `TransactionRecord.statusText`,
  `ImportDraft.isWatchOnlyMode`, the fee-with-fiat formatter,
  `DiagnosticsState.reset`, the `ContentView` preview, the `xxl` spacing step,
  several unused view parameters); `Date.appFormatted` takes only a time
  style.
- **The icon export syncs only the crypto group**
  (`scripts/export-swift-icons.sh`; the fiat group is gone).
- **The app-icon export skips a PNG newer than its SVG**
  (`scripts/export-swift-icons.sh`; before: an MD5 sentinel).
- Docs: `OPEN-ITEMS.md` (finished "Single-wallet setup" and "Wallet details"
  items deleted, 67 lines); `AGENTS.md` (crypto icons only; no generator
  patch); `README.md` (`check-ui` by hand); `IOS-UI.md`; `scripts/README.md`.
- Total: 36 .swift files changed, +65 −123 lines; data and config files:
  `resources/strings/` (3), `scripts/` (2), `.gitignore`, `Makefile`; test
  functions unchanged at 154.

## Beta 222: Keep seed reveal answered during Face ID

- **A seed reveal answered during Face ID shows on return**
  (`SeedPhraseRevealState.swift`): an inactive scene is not one the app left,
  so a phrase or error that arrives while the authentication sheet is up waits
  and is shown when the scene is active again (before: it was dropped); going
  to the background still drops it.
- **A custom token names its standard where the network has several**
  (`AddCustomTokenView.swift`, `TokenPreferencesState.addCustom(standard:)`):
  the form picks from the network's `tokenStandards` (Tron's TRC-10 and
  TRC-20, Aptos's coin type and fungible asset), each with its own identifier
  prompt; core refuses a missing or unsupported standard in words.
- **Reset Wallet opens as a page pushed from its Settings row**
  (`ResetWalletWarningView.swift`, `SettingsViews.swift`; before: a sheet with
  a Cancel button).
- Tests: 5 new, 1 removed
  - Seed reveal 4: a phrase or error during Face ID lost or shown while
    inactive; a waiting answer shown after the background; a removed wallet's
    phrase shown (replaces the hidden-scene test).
  - Custom tokens 1: a Tron token added without a standard, or a TRC-10 ID
    stored as TRC-20.
- Total: 8 .swift files changed, +204 −84 lines; data and config files:
  `resources/strings/RuntimeStrings.en.json`,
  `resources/strings/RuntimeStrings.zh-Hans.json`,
  `resources/strings/RuntimeStrings.zh-Hant.json`; test functions 150 → 154.

## Beta 221: Show logo at launch until store loads

- **Launch shows the logo until core has read the store**
  (`AppState.storeStatus`, new `StoreStatus` in `AppStateTypes.swift`,
  `ContentView.swift` `SpectraLogoScreen`): the tabs are drawn only once core
  answers, with the wallets already read (before: Home showed the no-wallet
  welcome first, then the wallets or the unreadable cover). A store that fails
  to open for another reason is logged and opens; only unreadable data gets
  the discard cover, and a discarded store starts again from the launch
  screen.
- **Receive lists wallets as Home does** (`ReceiveFlowViews.swift`,
  `WalletFlowViews.swift`, new `FlowPageHeading.swift` from
  `SendFlowPageHeading`): network, holdings and watch-only state on each row
  under "Choose a wallet to receive into"; watching is said on the network
  line.
- **A wallet's page closes when the wallet is deleted under it**
  (`DashboardViews.swift`).
- Tests: 2 new
  - Store status 2: a readable store opening without its wallets or through
    the welcome; unreadable data not recognised as such.
- Total: 11 .swift files changed (2 new), +185 −120 lines; data and config
  files: `resources/strings/RuntimeStrings.en.json`,
  `resources/strings/RuntimeStrings.zh-Hans.json`,
  `resources/strings/RuntimeStrings.zh-Hant.json`; test functions 148 → 150.

## Beta 220: Apply app-wide UI rules across screens

- **App-wide UI rules, applied across the screens** (`IOS-UI.md`; new
  `SecretShield.swift`, `SecretWordField.swift`, `BalanceText.swift`,
  `AddressEntryRow.swift` (from `SendAddressInput.swift`, now
  `AddressInput.swift`), `CopyButton.swift`, `KeyboardAnchor.swift`,
  `SpectraDisclosureStyle.swift`, `SendCostRows.swift`,
  `WalletToolSections.swift`, `DeviceBiometry.swift`)
  - A phrase or key on screen is blurred while the screen is recorded or
    shared, and a screenshot is answered with a warning; seed words are typed
    in a field with every keyboard aid off.
  - Every hideable amount goes through `BalanceText`, which masks it and tells
    VoiceOver; prices are never masked.
  - Every recipient field is an `AddressEntryRow`: typed, pasted, scanned
    (read by core against the network, so a payment URI yields its address and
    another network's code is refused) or picked from contacts.
  - Flows put their primary action in a bottom bar that rides the keyboard
    over the content, hide the tab bar, and step back one page at a time; tool
    sheets that send close with Cancel until a node accepted, then Done.
  - Hashes and payloads wrap without hyphens and copy whole; dates and numbers
    are formatted in the app's language.
  - Wallet tool pages share loading, error and empty sections; the unlock
    button names the device's biometry.
- **Home** (`DashboardViews.swift`, `AppState+Dashboard.swift`)
  - Rows worth less than core's small-balance threshold fold behind one row
    (new "Hide small balances" preference, on by default).
  - A total with no balance read yet shows as loading, and one that leaves
    wallets or unpriced assets out says so under the figure.
  - Notices open where they are fixed (retry, endpoints) or can be dismissed.
  - An asset's page shows its value, where it is held, Send/Receive from
    wallets that can, and where it lives.
- **History** (`HistoryView.swift`, `MainTabView.swift`)
  - Rows older than yesterday are grouped by month (before: one "Older"
    group).
  - Each row names what the transaction did (a stake reads as a stake).
  - Search runs after typing pauses and keeps old rows dimmed until the answer
    lands.
  - The filter button shows when a filter is on and offers Clear Filters.
  - Speed Up and Cancel open the composer over the transaction.
  - The History tab badges sends still waiting on their network, and the tab
    bar minimizes on scroll.
- **Receive** (`ReceiveFlowViews.swift`)
  - A payment request takes an amount in the network's coin and a memo where
    the network takes one, encoded by core's payment code.
  - The address shows in core's display form (checksummed EVM case).
  - Sharing sends the text with the QR image.
  - A watched address carries a warning.
- **Send** (`SendFlowViews.swift`, `SendPrimarySectionsView.swift`,
  `SendFlowState+Preview.swift`, `SendStagesView.swift`)
  - Fee overrides start from the quote's own terms, and an unparsed override
    asks for no quote.
  - A failed quote is shown apart from build and broadcast errors, and nothing
    builds without a fee.
  - Core's recipient warnings (never sent to, no history) show before the
    build.
  - The signing confirmation states the reviewed network fee.
  - The composer is pushed on the tab it was opened from.
- **Funds Finder imports every found account at once**
  (`FundsFinderView.swift`, `AppState.importWallets`): one optional password,
  each import in turn with core's answer; importing one account opens over the
  results, which stay for the next.
- **An unreadable store has a recovery screen** (`ContentView.swift`
  `UnreadableStoreCard`, `discardUnreadableStore`): after authentication the
  store and its wallets' secrets are discarded and the app starts on an empty
  one.
- **Settings** (`SettingsViews.swift`)
  - Glass cards grouped by what the user looks after, with the display
    currency chosen in place.
  - The send-confirmation switch and the Report a Problem link sit on the tab
    itself; the Advanced, Pricing and Report a Problem pages are deleted
    (`AdvancedSettingsView.swift`, `PricingSettingsView.swift`,
    `ReportProblemView.swift`).
- **The Face ID and photo-library usage descriptions are reworded**
  (`Info.plist`).
- Tests: 6 new, 1 removed
  - Send 4: an override starting blank or losing what was typed; an unparsed
    override asking for a quote; the signing summary without the reviewed fee;
    an accepted submission offered a retry (replaces the inspect-or-retry
    test).
  - Seed entry 1: several words in one slot not filling the slots after it.
  - Staking 1: a failed build dropping the password or showing the error away
    from the form.
- Docs: `IOS-UI.md` (row groups and sections, empty states, flows, secrets,
  balances, addresses, disclosures, keyboard, hashes, dates and numbers,
  unavailable totals).
- Total: 114 .swift files changed (10 new, 3 deleted), +4159 −2018 lines; data
  and config files: `resources/strings/RuntimeStrings.en.json`,
  `resources/strings/RuntimeStrings.zh-Hans.json`,
  `resources/strings/RuntimeStrings.zh-Hant.json`, `app/Info.plist`; test
  functions 143 → 148.

## Beta 219: Fix crash when closing a wallet form

- **Closing a wallet form no longer crashes on a created phrase**
  (`WalletImportSession.swift`, `WalletSecretStep.swift`): each form gets a new
  draft and the closing pages keep theirs (before: the draft was cleared in
  place, emptying the phrase under its grid during the pop transition); the
  phrase and backup cells draw the word they were given rather than an index
  into the list.
- Tests: 1 new
  - Import session 1: dismissal clearing the draft a closing page still shows,
    or the next form inheriting it.
- Total: 3 .swift files changed, +29 −6 lines; data and config files: none;
  test functions 142 → 143.

## Beta 218: Add watch and import methods and a multisig page

- **New watch and import methods** (`WalletImportDraft.swift`,
  `SetupFlow.swift`, `WalletSetupViews.swift`, `AddWalletEntryView.swift`,
  `WalletSecretStep.swift`)
  - Watch with View Key: a Monero wallet's primary address and private view
    key, with a restore height; the sync screen notes that a view key does not
    see spends.
  - Watch Multisig takes the network's own policy format
    (`watchMultisig(policy:)`): a `sortedmulti` descriptor, Sui's weighted
    public keys, Aptos's MultiKey, a Cardano native script or a Substrate
    threshold with signatories; the field's prompt comes from core's setup
    descriptor.
  - Substrate phrase imports take an optional junction path (`//hard`,
    `/soft`).
  - The account public-key field's prompt lists the network's prefixes from
    core (`Chain.accountKeyPrefixes`; before: xpub/ypub/zpub).
  - The restore-height card is shared (new `RestoreHeightCard.swift`).
- **Multisig on every network that has one, from the wallet's page** (new
  `WalletMultisigView.swift`): the page shows the account's address, signers
  with weights and thresholds, and what else can move or block its funds;
  sessions are built, read from another signer, signed, handed on and
  submitted once enough have signed. Core decides who may sign and how a
  session reaches the network.
- Total: 20 .swift files changed (2 new), +572 −43 lines; data and config
  files: `resources/strings/RuntimeStrings.en.json`,
  `resources/strings/RuntimeStrings.zh-Hans.json`,
  `resources/strings/RuntimeStrings.zh-Hant.json`; test functions unchanged at
  142.

## Beta 217: Add NEAR storage refunds and Cardano stake address

- **NEAR token storage deposits can be refunded** (new
  `WalletTokenStorageView.swift`, Token Storage action): lists the token
  contracts holding a deposit the account can have back and unregisters one
  through the send stages; history names Refund Token Storage.
- **A Cardano wallet's network page shows its stake address**
  (`WalletNetworkAccountView.swift`): stake address, rewards, delegated pool and
  voting delegation, with a notice when the stake key is not registered.
- Total: 5 .swift files changed (1 new), +157 −5 lines; data and config files:
  `resources/strings/RuntimeStrings.en.json`,
  `resources/strings/RuntimeStrings.zh-Hans.json`,
  `resources/strings/RuntimeStrings.zh-Hant.json`; test functions unchanged at
  142.

## Beta 216: Add XRP destination tag and Stellar send memo

- **Sends carry an XRP destination tag or a Stellar memo** (new
  `SendPaymentMemoField.swift`; `SendFlowState.swift`,
  `SendPrimarySectionsView.swift`, `SendStagesView.swift`,
  `SendTransferPartiesView.swift`)
  - The composer offers the kinds core's `paymentMemoKinds(chain:)` names
    (destination tag, text memo, ID memo); the value goes to core with the
    send and shows on the review; choosing another holding clears it.
  - Closing an XRP or Stellar account into another takes one too
    (`WalletNetworkAccountView.swift`).
- **A NEAR token send that registers its recipient says so**
  (`SendStagesView.swift`, `SendFlowState+Execution.swift`): the review shows
  the registration deposit, and the signing confirmation states it.
- Tests: 2 new
  - Payment memo 1: a memo offered where core names no kind, or kept after the
    holding changes.
  - Recipient registration 1: a NEAR registration deposit not confirmed before
    signing.
- Total: 12 .swift files changed (2 new), +172 −12 lines; data and config
  files: `resources/strings/RuntimeStrings.en.json`,
  `resources/strings/RuntimeStrings.zh-Hans.json`,
  `resources/strings/RuntimeStrings.zh-Hant.json`; test functions 140 → 142.

## Beta 215: Add shielded funds, NFTs and trust lines views

- **Private funds on Zcash and Litecoin** (new
  `WalletShieldedFundsView.swift`, `WalletMwebFundsView.swift`,
  `ScanRun.swift`)
  - A Zcash wallet's page scans its shielded pools through lightwalletd from
    the restore height, shows its unified address, shields transparent funds
    and pays from the shielded pool; history names Shield.
  - A Litecoin wallet's page does the same for MWEB (scan, stealth address,
    peg-in, payment).
  - Scans run one core batch at a time and resume where a cancelled run
    stopped.
  - A restored scanning wallet asks for a restore height (before: Monero
    only).
- **EVM NFTs** (new `WalletNftsView.swift`): an EVM wallet lists its ERC-721
  and ERC-1155 tokens from Blockscout and sends one through the send stages;
  token images are not loaded.
- **XRP and Stellar trust lines** (new `WalletTrustLinesView.swift`): list the
  wallet's issued assets, trust another asset and remove an empty line;
  history names Trust Asset and Remove Trust Line.
- **A token's transfer terms are confirmed before signing**
  (`SendStagesView.swift`, `SendFlowState+Execution.swift`,
  `AssetTransferTerms`): the review shows a Token-2022 fee and what the
  recipient receives, the ADA a Cardano native asset carries, and a
  transfer-hook program; the signing confirmation repeats them.
- **Custom tokens use the network's identifier prompt and its fixed decimals
  where the protocol sets them** (`AddCustomTokenView.swift`).
- Tests: 3 new, 1 removed
  - Transfer terms 2: a token fee or carried ADA not confirmed before signing.
  - Restore height 1: a restore height asked outside a restored scanning
    wallet (replaces the Monero-only test).
- Total: 19 .swift files changed (5 new), +1046 −19 lines; data and config
  files: `resources/strings/RuntimeStrings.en.json`,
  `resources/strings/RuntimeStrings.zh-Hans.json`,
  `resources/strings/RuntimeStrings.zh-Hant.json`; test functions 138 → 140.

## Beta 214: Move wallet actions and staking onto wallet page

- **A wallet's page is its home, drawn from core's `WalletActions`**
  (`WalletFlowViews.swift`, new `WalletActionsViews.swift`)
  - Send, Receive and this wallet's History start from the page
    (`beginReceive(walletId:)`, `HistoryListView` for one wallet); the
    network's own actions are listed one row each with what they do, and the
    network's limits from the setup summary appear when there are any.
  - The address opens in the network's explorer (`explorers()` with address
    templates; Explorer settings show them).
- **The Staking tab is removed; staking starts from the wallet**
  (`StakingView.swift` → `WalletStakingView.swift`, `MainTabView.swift`): a
  wallet on a staking network shows its positions and actions on its page.
- **Monero's sync moves from Send to the wallet's page**
  (`MoneroSyncView.swift` `WalletBlockScanView`, `SendFlowViews.swift`).
- **New wallet actions** (new views under `app/`)
  - Add this wallet's key to another network (`WalletCopyView`): core reads
    the sealed secret and runs the target network's import; each target
    previews its address.
  - Give a watched wallet its keys (`WalletSetupMethodsView` with `upgrading`,
    `walletUpgradeMethods`, `beginWalletUpgrade`): the network's phrase or key
    methods bound to that wallet.
  - Export keys in the network's formats (`WalletKeyExportView`) and sign or
    verify a message (`WalletMessageView`), behind Face ID and the wallet
    password; the app-lock reason `revealSeedPhrase` becomes `secretMaterial`.
  - Bitcoin family: owned addresses and unspent outputs (`WalletCoinsView`).
    EVM: token approvals with revoke (`WalletApprovalsView`). Solana: close
    empty token accounts (`WalletTokenAccountsView`). Sui: merge coin objects
    (`WalletCoinObjectsView`). NEAR: access keys with deletion of
    function-call keys (`WalletAccessKeysView`).
  - Tron resources, XRP and Stellar reserves with account closing, TON
    contract state, Polkadot/Bittensor balance parts, ICP principal and
    test-network faucets (`WalletNetworkAccountView`).
  - The transactions these pages build are signed and broadcast through shared
    stage sections (`SendArtifactStageSections.swift`).
- **A Monero send's detail offers its payment proof** (new
  `MoneroPaymentProofView.swift`, `TransactionDetailView.swift`): transaction,
  tx key and address, checkable with `check_tx_key`.
- Docs: `OPEN-ITEMS.md` "Wallet details" (the plan, with its finished items
  checked; Cardano base addresses and XRP/Stellar destination tags open).
- Total: 38 .swift files changed (12 new), +2146 −220 lines; data and config
  files: `resources/strings/RuntimeStrings.en.json`,
  `resources/strings/RuntimeStrings.zh-Hans.json`,
  `resources/strings/RuntimeStrings.zh-Hant.json`; test functions unchanged at
  138.

## Beta 213: Add TON wallet version choice at import

- **TON imports choose the wallet version** (`ImportDraft.tonWalletVersion`,
  `WalletSecretStep.swift`, `CoreModels.swift` `TonWalletVersion`): a
  segmented W5/v4R2 picker on TON's phrase and key pages, W5 by default, sent
  with the commit when core's setup option asks for it; the used-accounts scan
  sets the version it found used, and the wallet detail names its version.
- **Addresses in the setup preview wrap without layout hyphens and are not
  selectable** (`WalletAddressPreviewCard.swift`; `breakableAnywhere` moved to
  `SpectraLayout.swift`).
- **`make test-ios` runs with `-collect-test-diagnostics never`**
  (`Makefile`).
- Total: 8 .swift files changed, +87 −32 lines; data and config files:
  `Makefile`, `resources/strings/RuntimeStrings.en.json`,
  `resources/strings/RuntimeStrings.zh-Hans.json`,
  `resources/strings/RuntimeStrings.zh-Hant.json`; test functions unchanged at
  138.

## Beta 212: Choose network first in Add Wallet setup

- **Add Wallet chooses the network first, then how to add it**
  (`AddWalletEntryView.swift` `WalletSetupMethodsView`,
  `AllChainsSelectionView.swift`, `SetupFlow.forMethod`,
  `WalletImportDraft.swift`, `WalletSetupViews.swift`)
  - Add Wallet is the network picker, with Find Lost Funds above the list; a
    network's page lists the methods core's `walletSetupDescriptor` offers
    there (create, phrase, private key, watched addresses, account xpub), each
    with the formats it accepts (before: a fixed list of five entries, then a
    chain picker).
  - Every setup creates one wallet on one network; the multi-chain selection,
    the chain page and the per-method `SetupFlow`s are gone, and the pages
    follow from the method.
  - The phrase grid follows the network's own formats
    (`SeedPhraseEntry.chain`, `seedPhraseLengths(chain:)`): Monero's 25-word
    seed and Polyseed, TON's mnemonic, BIP-39 elsewhere; created phrases are
    in the network's format; new problems are worded (ambiguous language,
    encrypted or unsupported Polyseed).
  - The private-key page names the network's expected key format; NEAR's page
    asks for a named account.
  - Seed imports pick a per-network derivation profile and account index
    (before: Standard/Account 1/Account 2 presets for every chain).
- **The setup shows what it will store and what the wallet will do** (new
  `WalletAddressPreviewCard.swift`, `WalletSetupSummaryCard.swift`)
  - Each page previews the address core will store, derived by the same
    planning as the import and refreshed after typing settles; nothing is sent
    or stored.
  - The last page lists the network's capabilities and limits from core
    (history, token discovery, staking) and the endpoints the first refresh
    will read, with "Use only my endpoints" before the address is sent
    anywhere.
- **Used accounts are found on request** (new `UsedAccountsSheet.swift`;
  `FundsFinderView.swift`)
  - A network's page can scan its profiles at the first accounts after naming
    the endpoints that will receive the addresses; choosing a used account
    sets the import's profile and account.
  - A Funds Finder hit opens the single-wallet import prefilled with network,
    phrase, profile and account (before: the scan ended at the result).
- **A copied seed phrase stays on this device for a minute** (new
  `SecretPasteboard.swift` `copySecretToPasteboard`): local-only and expiring,
  used by the create page and a new Copy button on the wallet's seed sheet.
- **Monero's restore height is set at import** (`MoneroSyncView.swift`,
  `MoneroSyncViewModel.swift`): the sync screen no longer asks for it.
- **Receive warns about a reserve network's first payment**
  (`ReceiveFlowViews.swift`, `accountReserve`): while an XRP- or Stellar-style
  account holds nothing, the page states the minimum it must first receive.
- **The wallet detail names its derivation path by profile and account when
  core reads it as one** (`WalletFlowViews.swift`, `derivationProfileOfPath`;
  before: by the network's name).
- Tests: 15 new, 7 removed
  - Setup methods 9: a network offering a method it cannot do or no phrase; a
    method walking another's pages; the commit missing the profile, account or
    method's data; the preview deriving from an incomplete secret or carrying
    the password; a named account asked on the wrong network; creation on more
    than one network; a restore height asked outside a restored Monero wallet;
    a cleared form still on a network (replace four multi-chain offer tests).
  - Seed formats 2: the grid or a created phrase not in the network's format.
  - Pasteboard 1: a copied secret not reading back as text.
  - Copy and refusals 3: watch-page and edit-page titles; a private key on a
    chain without key derivation refused in English (replace the two-chain
    tests).
- Docs: `OPEN-ITEMS.md` "Single-wallet setup" (the plan, with its finished
  items checked; TON W5 open).
- Total: 39 .swift files changed (5 new), +1371 −752 lines; data and config
  files: `resources/strings/RuntimeStrings.en.json`,
  `resources/strings/RuntimeStrings.zh-Hans.json`,
  `resources/strings/RuntimeStrings.zh-Hant.json`; test functions 130 → 138.

## Beta 211: Split AppState domains into observable objects

- **`AppState`'s domains are their own observable objects** (new
  `AddressBookState.swift`, `TokenPreferencesState.swift`,
  `PriceAlertsState.swift`, `TorState.swift`, `HistoryPagingState.swift`,
  `SendFlowState+Execution.swift`, `SendFlowState+Preview.swift`; the
  state-command queue moved from `AppState+CoreStateStore.swift` into new
  `StateCommandQueue.swift`; `AppState+Notifications.swift` and
  `AppState+SendLiveActivity.swift` renamed to `PlatformNotifications.swift`
  and `PlatformNotifications+SendLiveActivity.swift`;
  `AppState+ChainActions.swift`, `AppState+Diagnostics.swift` and
  `AppState+DiagnosticsEndpoints.swift` merged into new
  `AppState+ChainDiagnostics.swift`; the other `AppState+…` extensions the new
  types replace deleted): views read the domain object rather than the store.
  Behaviour unchanged.
- Tests: 1 new
  - History paging 1: two page fetches running at once.
- Docs: `OPEN-ITEMS.md` (the `AppState` split item removed).
- Total: 62 .swift files changed (10 new, 10 deleted), +996 −812 lines; data and
  config files: none; test functions 129 → 130.

## Beta 210: Adopt single core type names; drop validator APY

- **Core types have one name** (`CoreModels.swift`, `ChainTypes.swift`,
  `RegistryModels.swift`, `DashboardViews.swift` and their callers): the nine
  Swift typealiases are gone and the app uses the binding names (`Coin` →
  `AssetHolding`; `CorePersistedTransactionRecord` → `TransactionRecord`;
  `SeedDerivationPreset`, `TransactionDirection`, `DashboardAssetGroup` without
  `Core`); behaviour unchanged.
- **The send fee card no longer lists sequence, last-ledger, TTL-slot or
  sequence-number rows for XRP, Stellar, Cardano and TON**
  (`SendNetworkStep.swift`; core deleted those fields, which nothing wrote).
- **The validator picker no longer shows APY** (`StakingPositionsView.swift`;
  core deleted `StakingValidator.apy`).
- Docs: `OPEN-ITEMS.md` (record-field and type-naming items removed).
- Total: 32 .swift files changed, +87 −116 lines; data and config files:
  `resources/strings/RuntimeStrings.en.json`,
  `resources/strings/RuntimeStrings.zh-Hans.json`,
  `resources/strings/RuntimeStrings.zh-Hant.json`,
  `scripts/unused-strings.sh`; test functions unchanged at 129.

## Beta 209: Run source scans in make lint

- **Source scans run in `make lint`** (`Makefile` `SOURCE_SCANS`): unreachable exports, unused strings and
  `swift-shell-literals.sh` (the app may not spell chain names or amount
  precision itself).
- Docs: `AGENTS.md` verification; `README.md` targets;
  `scripts/README.md` scans.
- Total: no .swift files changed; data and config files:
  `Makefile`; test functions unchanged at 129.

## Beta 208: Use core TokenTag for wiki coin filter

- **Coin tags are core's `TokenTag`** (new `app/Components/TokenTag.swift`,
  `CryptoWikiViews.swift`): the wiki filter is one typed list of coin tags
  (Stablecoin, Meme) and chain tags, titled by the app (before: tag strings).
- Total: 2 .swift files changed (1 new), +42 −12 lines; data and config files:
  `resources/strings/RuntimeStrings.en.json`,
  `resources/strings/RuntimeStrings.zh-Hans.json`,
  `resources/strings/RuntimeStrings.zh-Hant.json`; test functions unchanged at
  129.

## Beta 207: Use core ChainTag for wiki chain tags

- **The wiki's chain tags are core's `ChainTag`, the same the chain picker
  uses** (new `app/Components/ChainTag.swift`, moved from
  `ChainSelectionDescriptor.swift`; `CryptoWikiViews.swift`,
  `ChainWikiViews.swift`): tags are titled by the app; chain search also matches
  consensus and state model.
- Tests: 1 new
  - Chain tags 1: the wiki and the picker showing different tags for a chain.
- Total: 5 .swift files changed (1 new), +40 −24 lines; data and config files:
  none; test functions 128 → 129.

## Beta 206: Add Peercoin presentation tests

- **Core's new Peercoin and Peercoin testnet need no app code**; only tests
  change (`PresentationCatalogTests.swift`,
  `AssetPrecisionBridgeTests.swift`).
- Tests: 1 new
  - Peercoin 1: Peercoin missing from the picker or wiki, drawn without its
    mark, its testnet listed as a mainnet, or wrong native precision.
- Total: 2 .swift files changed, +30 −0 lines; data and config files: none;
  test functions 127 → 128.

## Beta 205: Add staking operations and rebuild send composer

- **The staking tab stakes** (`StakingView.swift`, `StakingViewModel.swift`; new
  `StakingOperations.swift`, `StakingPositionsView.swift`,
  `StakingTransactionView.swift`; before: information and validator lists only)
  - A chain's page shows its mechanics card, a wallet picker for wallets with an
    address on the chain, and a watch-only note for wallets that cannot sign.
  - Positions are read from core (`fetchStakingPositions`, with the wallet
    password where the chain's rules require it, plus an optional extra pool);
    each lists staked, unbonding, withdrawable and reward amounts, unlock time
    or epoch, and the actions core allows on it.
  - A stake, unstake, withdraw or claim is built by core (`buildStaking`) from a
    validator (typed or picked from a searchable list with commission and APY),
    an amount where allowed and an ICP dissolve delay.
  - The review shows action, amount, validator, position, fee (or its upper
    bound), refundable deposit and delayed-payout notes; signing and
    broadcasting are separate confirmed steps, broadcast goes to the nodes the
    user selects.
  - Pending staking transactions can be rechecked, an interrupted ICP neuron
    repaired with a new review, and saved staking transactions resumed without
    building or signing again.
- **History and transaction detail know staking kinds** (`CoreModels.swift`,
  `HistoryView.swift`, `TransactionDetailView.swift`): stake, unstake, withdraw
  and claim rewards have titles; the amount's sign and colour come from core's
  `transactionKindDirection` (neutral for unstake), and "Created/Broadcast" from
  `transactionKindIsSubmitted` (before: send versus receive in Swift).
- **The send composer is rebuilt** (`SendPrimarySectionsView.swift`,
  `SendStagesView.swift`, `SendConfirmationStep.swift`, `SendFlowViews.swift`;
  new `SendAddressInput.swift`, `SendAmountSummaryView.swift`,
  `SendTransferPartiesView.swift`, `SendExecutionAction.swift`)
  - Each page has a heading; the asset and exact wallet network stay visible;
    the recipient shows who core says holds it (your wallet, saved contact).
  - The address field wraps by character without hyphens and grows to show the
    whole address at any text size; amounts wrap rather than truncate.
  - From and To parties and fee rows share one card; the signed amount comes
    from the reviewed artifact, not a new quote.
  - The stage action (build, sign, broadcast, retry the same transaction, view
    in explorer, done) is derived from core's artifact and history record; a
    node's acceptance is not shown as confirmation, and retry is offered only
    when core allows a rebroadcast.
  - The signing confirmation lists amount, chain, full recipient and core's
    warnings, including self-send.
- **The private-key import copy allows a 64-byte Cardano extended key**
  (`WalletSecretStep.swift`, `import_flow.privateKeyPrompt`): the field reads
  "Private key hex (64 or 128 characters)" (before: 32-byte hex only).
- **`scripts/export-swift-icons.sh` removes an asset group whose source folder
  has no SVGs.**
- **Strings follow the new staking and send screens** (`resources/strings/`):
  staking copy is added under `staking.*`; the information-only staking copy
  and the "stuck after retries" failure wording are removed.
- **Source scans count production code only** (new `scripts/source_scan.py`
  and `scripts/test-source-scan.py`; `scripts/unused-strings.sh`): test
  fixtures no longer keep a string reachable.
- Tests: 20 new, 1 removed
  - Staking view model 10: an old wallet's or late position read replacing a
    newer one; closing during authorization still using the key or signing;
    build, sign and broadcast without separate intent or with a different review
    digest; a broadcast lost on closing; a status recheck changing the
    operation; resuming rebuilding or re-signing; a neuron repair without a
    fresh review.
  - Send actions 7: build, sign and broadcast merged; a confirmed or foreign
    receipt not finishing the send; retry offered without core's capability; the
    signing summary rounding the amount or cutting the recipient.
  - Rendering 3: send composer and stage screens, and staking screens, across
    appearances and large type (one stage-render test replaced).
- Docs: `scripts/README.md` (`source_scan.py`).
- Total: 32 .swift files changed (13 new, 1 deleted), +3030 −720 lines; data
  and config files: `scripts/` (4),
  `resources/strings/` (3); test functions 108 → 127.

## Beta 204: Drop stale detail reads and MWEB send badge

- **Detail screens drop a read the screen has moved past**
  (`TransactionDetailView.swift` `loadTransactionDetailProjection`,
  `DiagnosticsViews.swift`, `EndpointsViews.swift`): the transaction and its
  endpoints are read as one projection and adopted only if the task was not
  cancelled, so a late read cannot replace a newer status or address holder;
  diagnostics and the endpoint directory likewise ignore results of a cancelled
  task.
- **The "MWEB · Privacy Send" badge on the send recipient field is removed**
  (`SendPrimarySectionsView.swift`).
- **Core's new `executionFailed` reason reads "The transaction failed during
  on-chain execution."** (`CoreModels.swift`).
- Tests: 3 new
  - New EVM chains 2: a Plasma, Monad or World Chain import losing its chain or
    address across the bridge; a new chain missing from the picker or drawn with
    another chain's identity. The badge test also covers World Chain and Ether
    on it.
  - Transaction detail 1: a cancelled read replacing a newer status or holder,
    or starting an endpoints read.
- Total: 10 .swift files changed (1 new), +156 −26 lines; data and config
  files: `resources/strings/RuntimeStrings.en.json`,
  `resources/strings/RuntimeStrings.zh-Hans.json`,
  `resources/strings/RuntimeStrings.zh-Hant.json`; test functions 105 → 108.

## Beta 203: Remove hard-coded chain from token and contact forms

- **Custom tokens and contacts have no hard-coded chain**
  (`AddCustomTokenView.swift`, `AddressBookContactViews.swift`): a new token
  starts on core's first token-hosting chain (before: Ethereum), the chain may
  be unset, Save stays disabled until one is chosen, and an address is checked
  only once a chain is ("Select a chain first."); editing a token whose chain
  cannot hold tokens says so (before: the form fell back to Ethereum).
- **Crypto icons for Gram and WETH** (`app/Assets.xcassets/crypto/`).
- **Strings for core's Aptos gas-limit and gas-budget refusals**
  (`resources/strings/`).
- Total: 2 .swift files changed, +19 −12 lines; data and config files:
  `app/Assets.xcassets/` (4), `resources/strings/` (3); test functions
  unchanged at 105.

## Beta 202: Use core chain names in comment and test

- **A doc comment and the network-title test use core's chain names**
  ("Bitcoin Testnet 4", "BNB Smart Chain"; `Chain+Registry.swift`,
  `AppStateTests.swift`).
- Total: 2 .swift files changed, +2 −2 lines; data and config files: none;
  test functions unchanged at 105.

## Beta 201: Scope seed reveal and Monero sync per screen

- **A seed-phrase reveal belongs to the screen that asked for it** (new
  `app/Wallets/SeedPhraseRevealState.swift`, `WalletFlowViews.swift`): a reveal that
  completes after the screen disappeared, the app went to the background or the
  wallet was removed is dropped and does not show the phrase or an error;
  backgrounding invalidates the request; the password field is cleared as the
  prompt closes.
- **A Monero sync run has its own lifetime** (new
  `app/Wallets/Tools/MoneroSyncViewModel.swift`, `MoneroSyncView.swift`): each run carries a
  request id, so a cancelled or replaced run cannot update the status or report
  an error.
- **Crypto icons for Monad and Plasma** (`app/Assets.xcassets/crypto/`).
- Tests: 7 new, 1 removed
  - Seed reveal 4: a late phrase or error shown on a hidden, dismissed or
    backgrounded screen, or after the wallet was removed; an old cleanup ending
    a new reveal.
  - Monero sync 2: a cancelled run overwriting a restarted scan or submitting
    after its task was queued.
  - Amount presentation 1: a partial total not shown as the valued figure alone
    (moved from `AppStateTests`).
- Total: 12 .swift files changed (4 new), +363 −126 lines; data and config
  files: `app/Assets.xcassets/` (4), `Makefile`, `scripts/` (1); test functions
  99 → 105.

## Beta 200: Add five crypto icons

- **Crypto icons for Lombard Bitcoin, Peercoin, Pyth Network, Raydium and Rocket
  Pool ETH** (`app/Assets.xcassets/crypto/`).
- Total: no .swift files changed; data and config files:
  `app/Assets.xcassets/` (10); test functions unchanged at 99.

## Beta 199: Surface core refusal reasons on screen

- **Rule 0 moves into `AGENTS.md`, and no doc references `PLAN.md`**
  (`AGENTS.md`, `README.md`, `OPEN-ITEMS.md`)
  - README says core owns domain state and decisions (before: the migration
    into Rust was underway).
  - `AGENTS.md`: "Prefer deleting unnecessary Swift code over moving it into
    core" (before: "…Swift files over porting them").
- **Core's refusal reasons reach the screen**
  (`AppState+TokenPreferences.swift`, `WalletImportDraft.swift`)
  - A token save shows core's message and logs the error (before: "This token
    could not be saved.").
  - The wallet-password minimum length comes from core's `tooShort` (before:
    4, written in the string).
- **An invalid diagnostics bundle reads "That file is not a Spectra
  diagnostics bundle."** (`AppState+DiagnosticsExport.swift`).
- **The Tor cache directory lookup moves from `AppState+TorLifecycle.swift`
  into `WalletServiceBridge.swift`.**
- Docs: `AGENTS.md` "Rule 0", "Architecture"; `README.md`; `OPEN-ITEMS.md`.
- Total: 8 .swift files changed, +21 −15 lines; data and config files:
  `resources/strings/RuntimeStrings.en.json`,
  `resources/strings/RuntimeStrings.zh-Hans.json`,
  `resources/strings/RuntimeStrings.zh-Hant.json`; test functions unchanged at
  99.

## Beta 198: Localize core messages by template and split wiki

- **Core's sentences are translated by template** (`CoreMessage.localizedText`
  in `app/Models/Store+Formatting.swift`, `AppLocalization.format(_:arguments:)`)
  - A refused or failed call's English template is the string-table key and
    its `args` fill it in.
  - About 230 of core's sentences are added in all three languages (wallet
    import, derivation and send refusals among them).
  - `scripts/unused-strings.sh` fails on a core sentence with values that the
    tables do not translate.
- **Decimal fields reach core with a point**
  (`AmountPresentation.canonicalDecimalInput`): the send amount, EVM fee
  overrides and the price-alert target replace the region's decimal separator
  (before: only the price alert did).
- **Prices and exchange rates are core's to refresh**
  (`AppState+PricingFiat.swift`)
  - The app no longer refreshes fiat rates at launch or after a currency change;
    core's engine fetches prices and rates in its sweep. The currency picker
    sends `updateSetting(.fiatCurrency)` like any other setting (before:
    `setFiatCurrency` plus a forced rate refresh).
  - Core reports why stored quotes were kept (`QuoteRefreshFailure`: no usable
    quote, unreachable) and the app words it ("… Showing the last known
    prices/rates."; before: core's text shown as is).
- **The wiki lists coins and chains in two sections** (`CryptoWikiViews.swift`,
  `ChainWikiViews.swift`): chains come from `CoreReferenceTables.chainWiki` and
  open their own page; search and tags cover both. A coin's page no longer lists
  where it is deployed (Known Tokens does), and a chain's page no longer has the
  derivation-paths card.
- **The Funds Finder reports a chain it could not read**
  (`FundsFinderView.swift`): the first failure per chain shows as "%@ addresses
  could not be checked", and "no funds found" is not shown while any chain went
  unread (before: a read error replaced the scan's error).
- **Save Recipient asks core who holds the address**
  (`SendConfirmationStep.swift`, `addressHolder`): hidden when the recipient is
  one of the user's wallets, "Recipient Already Saved" for a contact, rechecked
  when the address book changes (`canSaveRecipientToAddressBook` removed).
- **Control limits come from core's `inputBounds()`**
  (`CoreReferenceTables.bounds`; `AddCustomTokenView.swift`,
  `LargeMovementAlertsSettingsView.swift`): the custom-token decimals stepper
  and the large-movement percent range (before: 0…30 and 1…90 in Swift).
- **Diagnostics state no longer keeps a persistence error**
  (`WalletDiagnosticsState.swift`): a failed diagnostics read or write is
  dropped, and the next read adopts what core kept.
- **`DiagnosticsExportsBrowserModel` removed**
  (`DiagnosticsExportsBrowserView.swift`): the exports browser reads the
  store.
- Tests: 3 new
  - Decimal input 1: a comma-decimal amount reaching core unconverted.
  - Core messages 2: a templated core sentence shown untranslated or with its
    values lost; a two-chain private-key import refused in English.
- Docs: `OPEN-ITEMS.md` (new: tasks and known limitations); `README.md` doc
  list.
- Total: 32 .swift files changed, +280 −266 lines; data and config files:
  `resources/strings/RuntimeStrings.en.json`,
  `resources/strings/RuntimeStrings.zh-Hans.json`,
  `resources/strings/RuntimeStrings.zh-Hant.json`,
  `scripts/unused-strings.sh`; test functions 96 → 99.

## Beta 197: Store core-sealed secrets and add welcome card

- **Core seals seeds and private keys; the app only stores them and wraps core's
  device key** (`app/App/SecureStores.swift` `SpectraSecretStoreAdapter`,
  `DeviceKeyWrapping`)
  - The Swift envelope (`SigningMaterialEnvelope`, `SealedSigningStore`,
    `SecureStore`) is removed: core seals signing material under its device key
    before it reaches the adapter and decides when that key is minted, reused or
    refused.
  - The adapter maps each `SecretClass` (seed, private key, generic, device key)
    to its Keychain service and implements the new
    `wrapDeviceKey`/`unwrapDeviceKey` with the Secure Enclave P-256 key (before:
    `MasterKeyWrapping` wrapped a Swift-held master key).
  - Keychain errors collapse to `keyWrapping` (before: `masterKeyUnavailable`,
    `sealFailed`, `openFailed`).
- **Network choice is per chain, not per family** (`AppState+Networks.swift`
  deleted; `AppState.selectedChain(forFamily:)` removed): diagnostics, endpoint
  probes, derivation options and send use the chain itself; watched addresses
  are checked with core's `isValidWatchOnlyAddress`.
- **Errors on screen are sentences** (`userErrorMessage` in
  `app/Models/Store+Formatting.swift`, used wherever `localizedDescription` was
  shown): core's `InvalidInput`/`Failure` messages are shown capitalized,
  network and decode failures get fixed sentences, other UniFFI errors
  "Something went wrong. Try again."; failed state commands also go to the
  operational log (`reportCommandError`).
- **Core follows wallet changes on its own** (`AppState.swift`,
  `AppState+DerivedState.swift`, `AppState+PricingFiat.swift`): the app no
  longer calls `reconcileWallets` after a wallet change or schedules a refresh
  after an import; `walletIdentityRevision` comes from core's snapshot (before:
  computed in Swift by comparing wallets without balances).
- **Before the first wallet the dashboard is a welcome card**
  (`DashboardWelcomeCard` in `DashboardViews.swift`): logo, "Welcome to Spectra"
  and Add Wallet, without the total, Send/Receive and the assets card.
- **The Tor toolbar indicator shows only while Tor is not stopped**
  (`DashboardViews.swift`).
- **Send reads core's answers** (`SendFlowViews.swift`,
  `SendPrimarySectionsView.swift`, `SendStagesView.swift`,
  `SendNetworkStep.swift`)
  - The recipient check keeps core's resolution, and the recipient field shows
    "Resolved ENS … to …" from it; continuing to confirm no longer resolves
    again (`verifySendDestination` call removed).
  - Sent amounts are named by core's `artifact.symbol` (before: looked up from
    the wallet's holdings by contract).
  - The UTXO fee card is gone: a UTXO preview uses the generic fee card, with
    rate, size, inputs and change as detail rows.
- **Lists keep core's order** (`TokenRegistrySettingsView.swift`,
  `WalletFlowViews.swift`): Known Tokens groups and a wallet's holdings are no
  longer re-sorted in Swift.
- **History paging no longer caps a page at 200 rows** (`HistoryView.swift`);
  core caps it, and the loop follows core's cursor.
- **Transaction status notifications are sent only when core's change says
  `notify`** (`AppState+Notifications.swift`; before: gated by the app setting
  in Swift); every change still updates the Live Activity.
- **Appearance defaults to System** (`AppUserPreferences.swift`; before:
  Dark).
- **The backdrop is neutral, with three faint clouds in the accent colour and
  one cool hue** (`SpectraBackdrop.swift`; before: four saturated hues over a
  blue-tinted gradient).
- **The app icon gains a tinted variant** (`SpectraLogo-Tinted`).
- **The seed-length message lists core's lengths** (`SeedPhraseEntry.swift`;
  before: "12, 15, 18, 21 or 24" written in the string).
- **The private-key row no longer counts characters toward 64**
  (`WalletSecretStep.swift`).
- Tests: 6 new, 15 removed
  - Secret store 5: a class stored in another's Keychain service, a missing
    value not reported as not found, a deleted value still readable, the device
    key stored unwrapped, a corrupt wrapped key read as absent (replace the
    envelope tests).
  - Send stages 1: a token send summarized by its contract instead of core's
    symbol.
  - Removed: the per-family network-name tests, the endpoint-screens window test
    and the staking-table tests.
- Docs: `IOS-UI.md` "Design baseline" (backdrop).
- Total: 59 .swift files changed (3 deleted), +364 −636 lines; data and config
  files: `app/Assets.xcassets/` (2), `icons/appicon/` (1), `resources/strings/`
  (3), `scripts/` (1); test functions 105 → 96.

## Beta 196: Share one seed-phrase grid across import and finder

- **One seed-phrase grid for import and the Funds Finder** (new
  `app/Wallets/SeedPhraseEntry.swift` and
  `app/Wallets/SeedPhraseEntryView.swift`; `WalletImportDraft.swift`,
  `FundsFinderView.swift`, `WalletSecretStep.swift`)
  - `SeedPhraseEntry` holds the slots, wordlist and length override and asks
    core's `checkSeedPhrase` once per grid; the draft's grid code moved into it.
  - The Funds Finder scans only a phrase core judges checksum-valid (before: any
    12 or more words) and uses the import page's grid (before: its own
    12/24-slot grid).
  - Custom word counts are gone: the length override offers Auto and the BIP-39
    lengths only (before: any typed count from 1 to 48).
  - Core's `SeedPhraseProblem` cases are worded by the app (non-standard length,
    wrong word count, invalid checksum).
- **The staking tab reads its chain table from core**
  (`CoreReferenceTables.stakingChains` from `listStakingChains()`,
  `StakingView.swift`): APY estimate, mechanic, unbonding, minimum and
  explanation come from `StakingChainEntry`; the Swift `StakingChainDescriptor`
  copy and `Chain.stakingChains`/`supportsStaking` are removed; the badge tint
  is the chain's catalog colour.
- **A watch-only import has one address field, for the chain it is on**
  (`WalletImportDraft.watchOnlyInput`, `WalletSetupViews.swift`; before: one
  field per address slot, with EVM chains sharing Ethereum's): watching an EVM
  layer two now imports a wallet on it (before: addresses were keyed to Ethereum
  and core refused the import). The xpub field appears on any chain that
  `acceptsAccountXpub`.
- **Send failure reasons show the amount as a localized decimal**
  (`AppState+SendExecution.swift`).
- Tests: 4 new, 2 removed
  - Watch-only 1: an EVM layer-two watch import refused or landing on Ethereum.
  - Seed phrase 2: a core problem without app wording; a created phrase judged
    at the wrong length.
  - Staking 1: a core staking row with no detail page (replaces the two
    descriptor-coverage tests).
- Total: 17 .swift files changed (2 new), +460 −731 lines; data and config
  files: `resources/strings/RuntimeStrings.en.json`,
  `resources/strings/RuntimeStrings.zh-Hans.json`,
  `resources/strings/RuntimeStrings.zh-Hant.json`; test functions 103 → 105.

## Beta 194: Animate backdrop and restyle Known Tokens pages

- **The backdrop's colour clouds drift** (new
  `app/Components/SpectraBackdrop.swift`, moved out of `ImageRendering.swift`)
  - Each of the four clouds follows its own slow closed path and swells
    slightly; position is a function of wall-clock time, so every instance
    agrees across tabs and pushed screens.
  - Clouds are radial gradients rather than live blurs, redrawn at most 30 times
    a second.
  - It holds still under Reduce Motion, in Low Power Mode and in the background.
- **Known Tokens and the token detail are glass pages over the backdrop**
  (`TokenRegistrySettingsView.swift`, `TokenRegistryDetailView.swift`,
  `SettingsTokenComponents.swift`; before: system `Form`s)
  - A token row reads like the wiki's: name, then symbol and its one chain or
    its chain count, a "Custom" tag and a chevron.
  - The detail page has a hero card with a Built-In/Custom tag, a price-sources
    card, a networks card (chain, standard tag, decimals, identifier) and a
    glass Remove Token button.
  - Core's refusal shows as a dismissible notice (`TokenPreferenceErrorNotice`);
    an empty filter or search shows a `ContentUnavailableView`; New Token is a
    "+" toolbar button.
- Docs: `IOS-UI.md` "Design baseline" (backdrop motion).
- Total: 5 .swift files changed (1 new), +285 −109 lines; data and config
  files: none; test functions unchanged at 103.

## Beta 193: Push each wallet-setup page as its own screen

- **Known Tokens no longer has a per-token discovery toggle**
  (`app/Settings/TokenRegistrySettingsView.swift`,
  `app/AppState+TokenPreferences.swift`): each row is a plain link to the
  token's detail; `setTokenPreferenceEnabled`/`setTokenPreferencesEnabled` and
  their `setTokenPreferencesEnabled` state command are gone, and Advanced
  settings no longer shows "Known token checks enabled".
- **Each wallet-setup page is its own pushed screen**
  (`app/Wallets/WalletSetupViews.swift` `SetupView`, `app/Wallets/SetupFlow.swift`):
  the system back button and swipe step back one page at a time (before: one
  screen with a custom Back button that walked the pages and left the flow from
  the first); entering backup verification draws its challenge as the page is
  pushed; `SetupFlow.previous(before:)` removed.
- **Chinese strings call known tokens "已知代币"**
  (`RuntimeStrings.zh-Hans.json`, `RuntimeStrings.zh-Hant.json`; before:
  "已跟踪代币").
- Total: 6 .swift files changed, +21 −75 lines; data and config files:
  `resources/strings/RuntimeStrings.en.json`,
  `resources/strings/RuntimeStrings.zh-Hans.json`,
  `resources/strings/RuntimeStrings.zh-Hant.json`; test functions unchanged at
  103.

## Beta 192: Detect seed phrase wordlist and add chain filters

- **Seed-phrase import detects length and wordlist while typing**
  (`WalletImportDraft.swift`, `WalletSecretStep.swift`; `CoreReferenceTables`
  lists every BIP-39 wordlist)
  - The grid grows to the length core judges the phrase at; pasting 24 words
    fills 24 slots, "More words" steps to the next standard length, and clearing
    returns to the starting length.
  - Word count and wordlist default to Auto and can be fixed in the derivation
    options (`WalletDerivationOptionsView.swift`); a fixed length keeps every
    pasted word and refuses the phrase rather than cutting it short.
  - The status line reports what core read: valid with wordlist and length,
    words not on the chosen list, or words in no BIP-39 list (before:
    English-only messages and a length picker); the keyboard is the default one
    so CJK wordlists can be typed.
- **Import method is chosen on Add Wallet before the chains**
  (`AddWalletEntryView.swift`: "Import Seed Phrase" and "Import Private Key";
  `WalletSecretImportMode` removed): private-key and watch-only imports pick one
  chain and list only the chains they can use (a key that derives an address
  there, or a chain that can be watched); a seed phrase import can pick several.
- **The chain picker filters by tag and sorts by popularity or name**
  (`AllChainsSelectionView.swift`; new `ChainSelectionDescriptor.swift`,
  `ChainSelectionRow.swift`): tags such as Layer 1, Layer 2, EVM, UTXO, Move,
  Substrate and Testnet come from core's `listChainTags()`, with "Selected" for
  multi-select; a testnet follows its mainnet (before: fixed Bitcoin family,
  EVM, L2, other and testnet sections).
- Tests: 9 new
  - Import method 4: a private-key import offering chains a key cannot derive
    on; a watch import offering chains that cannot be watched; a seed import not
    offering every chain or several at once; a chain the method cannot use
    staying selected.
  - Seed entry 4: pasting 24 words not growing the grid; a fixed length dropping
    pasted words instead of refusing; "More words" not stepping to the next
    standard length; clearing not resetting the grid.
  - Setup copy 1: a single-chain import not asking for one chain.
- Total: 16 .swift files changed (4 new), +774 −497 lines; data and config
  files: `resources/strings/RuntimeStrings.en.json`,
  `resources/strings/RuntimeStrings.zh-Hans.json`,
  `resources/strings/RuntimeStrings.zh-Hant.json`; test functions 94 → 103.

## Beta 191: Migrate iOS tests to Swift Testing

- **iOS tests use Swift Testing** (`tests/`; new `IsolatedAppState.swift`
  replacing `IsolatedAppStateTestCase.swift`, new `SuspensionGate.swift`):
  `@Test`, `#expect` and `#require` replace XCTest, tests run in parallel, and a
  test that needs an `AppState` uses `@Suite(.isolatedAppState)`; the duplicate
  shared test plan is removed and code coverage is off in `Spectra.xctestplan`.
- **Balance ticks no longer invalidate unchanged views**
  (`AppState+DerivedState.swift`, `AppState+PricingFiat.swift`): each snapshot
  field is assigned only when it changed, and `walletsRevision` becomes
  `walletIdentityRevision`, bumped only when a wallet changes in something other
  than its balances, so history rows and transaction details are not re-read on
  every balance during a sweep.
- **String tables reload when the locale changes**
  (`StaticContentCatalog.swift`, observing
  `NSLocale.currentLocaleDidChangeNotification`) instead of comparing a language
  signature on every read.
- **Launch reads core's state from the already-open database**
  (`bridge.ready().appState()` instead of a second `openState()`).
- **The first activation after launch no longer runs a foreground refresh**
  (`ContentView.swift`): the engine's first tick is the launch refresh, so
  launch only reconciles send Live Activities left from a previous run.
- Tests: 0 new, 1 removed
  - Removed: the testnet symbol prefix test.
- Docs: `AGENTS.md` "Swift conventions" (Swift Testing, parallel tests,
  `.serialized` suites, `IsolatedAppStateSuite`).
- Total: 36 .swift files changed (2 new, 1 deleted), +1075 −1034 lines; data and
  config files: `Spectra.xcodeproj/xcshareddata/xctestplans/Spectra.xctestplan`,
  `Spectra.xctestplan`; test functions 95 → 94.

## Beta 190: Add scene cover window and singular plural strings

- **The lock screen and app-switcher cover sit in their own window above
  everything** (new `app/App/SceneCover.swift`; `ContentView.swift`): sheets,
  alerts and dialogs no longer show on top of the cover, the app's view tree is
  not rebuilt when the cover comes and goes, and the window exists only while a
  cover is shown. The snapshot cover wins while the app is not active and lifts
  on return without asking anything.
- **Passing through `.inactive` no longer locks the app**
  (`AppState+Lifecycle.swift`): the Face ID sheet, Control Center and the app
  switcher used to lock it behind every authentication it asked for; auto-lock
  applies on entering the background.
- **Core's refresh events are adopted one at a time in the order sent**
  (`WalletRefreshObserver.swift`, `AppState+BalanceRefresh.swift`): a stream
  that holds neither the state nor core's engine alive.
- **Notifications and price-alert editing moved into their own files** (new
  `AppState+Notifications.swift`, `AppState+PriceAlerts.swift`;
  `Store+Notifications.swift` deleted); core decides what is worth telling the
  user and the app posts it.
- **Plural strings use a singular `#one` form** ("1 asset", "1 confirmation", "1
  path with funds found" and others; `AppLocalization.format(_:count:)`):
  `path(s)`-style text is gone, and `scripts/unused-strings.sh` fails a singular
  form without its key. Fiat currency names come from the system's localized ISO
  4217 names rather than twelve entries in the string tables.
- **Funds Finder derives candidate addresses off the main actor**
  (`FundsFinderView.swift`).
- **`AGENTS.md` sets the Swift floor**: iOS 26 and Swift 6 idioms only (no
  `#available` fallbacks, `@Observable`, `NavigationStack`, async/await), and no
  `@unchecked Sendable`, `nonisolated(unsafe)` or `@preconcurrency` without a
  stated reason.
- Docs: `AGENTS.md` "Platform constraints".
- Total: 70 .swift files changed (3 new, 1 deleted), +749 −717 lines; data and
  config files: `resources/strings/RuntimeStrings.en.json`,
  `resources/strings/RuntimeStrings.zh-Hans.json`,
  `resources/strings/RuntimeStrings.zh-Hant.json`, `scripts/unused-strings.sh`;
  test functions unchanged at 95.

## Beta 187: Use Chain enum instead of chain id strings

- **Chains cross the FFI as the `Chain` enum, not an id string**
  (`CoreModels.swift`, `Chain+Registry.swift`, `AppState+Networks.swift` and
  callers): records' `chainId` fields are `Chain`, so `chain`, `family` and
  `familyName` are no longer optional and `Chain.displayName(forId:)` is
  removed; `selectChainForFamily` and `resolveDerivationPath` take a `Chain`. An
  unknown network can now only come from stored data or a file.
- **Gas prices are shown exactly as core states them**; only the compact fee row
  rounds (`AmountPresentation.swift`).
- Total: 65 .swift files changed, +342 −358 lines; data and config files:
  none; test functions unchanged at 95.

## Beta 184: Read donation addresses from core catalog

- **Donation addresses come from core's catalog, validated when it loads**
  (`StaticContentCatalog.swift` `donationDestinations()`;
  `resources/Donations.json` deleted).
- **Endpoint capabilities are a typed enum** (`EndpointCapability`, labelled
  through `endpointCapabilityId`; `AddCustomEndpointView.swift`,
  `EndpointsViews.swift`), replacing strings.
- Tests: 0 new, 1 removed
  - Removed: the Swift donation-address validity test (core validates the
    catalog).
- Total: 5 .swift files changed, +17 −28 lines; data and config files:
  `resources/Donations.json`; test functions 96 → 95.

## Beta 183: Add Explorers settings page

- **New Explorers settings page** (new `app/Settings/ExplorerSettingsView.swift`,
  linked from `SettingsViews.swift`): a read-only list of the explorer each
  network's transactions open in, with its URL pattern; the footer states that
  Spectra links to explorers but never sends them requests.
- **Explorer links come from core** (`TransactionRecord.explorerLink` via
  `transactionExplorerLink`; the Swift URL builder in
  `AppEndpointDirectory.swift` removed): the button reads "Open In <explorer>"
  on the transaction detail and send confirmation.
- **Endpoint rows always show their API with capabilities**
  (`EndpointsViews.swift`; an endpoint's API is no longer optional).
- Total: 9 .swift files changed (1 new), +49 −31 lines; data and config files:
  `resources/strings/RuntimeStrings.en.json`,
  `resources/strings/RuntimeStrings.zh-Hans.json`,
  `resources/strings/RuntimeStrings.zh-Hant.json`; test functions unchanged at
  96.

## Beta 182: Use one in-app signing note on fee cards

- **Every chain's fee card says Spectra signs and broadcasts its transfers
  in-app** (`SendNetworkStep.swift`; `Chain.sendBroadcastMode` removed): the
  "prepares … using the configured backend fee quote" variant is gone.
- Total: 2 .swift files changed, +3 −16 lines; data and config files:
  `resources/strings/RuntimeStrings.en.json`,
  `resources/strings/RuntimeStrings.zh-Hans.json`,
  `resources/strings/RuntimeStrings.zh-Hant.json`; test functions unchanged at
  96.

## Beta 181: Remove fee priority picker and Swift diagnostics

- **Fee priority picker removed** (`SendNetworkStep.swift`,
  `DiagnosticsViews.swift`; `feePriority(forChainId:)`, `setFeePriority`
  removed): the send composer and the chain diagnostics settings no longer offer
  Economy/Normal/Priority, and the preview's "Confirmation Preference" line is
  gone.
- **Diagnostics are recorded and bundled by core**
  (`WalletDiagnosticsState.swift`, `AppState+Diagnostics*.swift`,
  `DiagnosticsViews.swift`)
  - The app tracks only which runs are in flight per chain; history runs,
    endpoint checks, their errors and the per-chain document are read back from
    what core recorded on the family's current network.
  - Core assembles the diagnostics bundle; the app adds what only the platform
    knows and owns the files (before: Swift built the bundle from its own
    per-chain state).
  - Self-test result wording now comes from core's outcomes; the Swift strings
    for each check are removed.
- **Balances appear as each wallet lands** (`WalletRefreshObserver.swift`,
  `AppState+DerivedState.swift`): during a sweep the portfolio is re-read at
  most once per interval as core commits wallets, instead of only after the
  slowest chain finishes.
- **Monero local sync moved from its view into `AppState+MoneroSync.swift`**:
  the scan runs one core batch at a time and reports why it stopped; core
  persists every batch, so a cancelled scan resumes where it left off.
- **Generic secrets (a sealed wallet's salt and verifier, a Monero view key)
  live under the wallet Keychain service** (`SecureStores.swift`; the leftover
  `com.spectra.pricing` service name removed).
- **A chain without catalog decimals has no precision** (`Chain.nativeDecimals`
  optional; before: defaulted to 8); rates without a catalog precision show
  every digit.
- Tests: 2 new, 2 removed
  - Diagnostics 1: a chain's diagnostics screen differing from the bundle core
    writes.
  - Secrets 1: generic secrets stored under a leftover service name.
  - Removed: the two Swift bundle-table tests, with the table.
- Total: 30 .swift files changed (1 new), +263 −552 lines; data and config
  files: `resources/strings/RuntimeStrings.en.json`,
  `resources/strings/RuntimeStrings.zh-Hans.json`,
  `resources/strings/RuntimeStrings.zh-Hant.json`; test functions unchanged at
  96.

## Beta 180: Remove bridge tests that restated core rules

- **iOS bridge tests that restated core rules removed** (`tests/`): the
  token-preference, send-destination, EVM fee and nonce, storage, transport,
  send-amount and replaceable-send bridge test files are deleted; the tests kept
  are regrouped into `WalletServiceBridgeTests.swift`,
  `SendPreviewAdoptionTests.swift` and `TokenRegistryPresentationTests.swift`,
  and `EndpointDirectoryBridgeTests` and `SendStagesBridgeTests` become
  `EndpointScreensTests` and `SendStagesViewTests`.
- **Code comments and script headers trimmed to current behaviour**
  (`AppState+SendFlow.swift`, `AppState.swift`, `SecureStores.swift`, views;
  `scripts/check-design-tokens.sh`, `swift-shell-literals.sh`,
  `unreachable-exports.sh`, `unused-strings.sh`): history of earlier bugs
  removed; `register_owned_address` is no longer allowed as a test fixture
  export. Behaviour unchanged.
- Tests: 0 new, 37 removed
  - Removed: bridge tests for token preference rules, send destination
    resolution, fee and nonce parsing, exact amounts, storage opening and
    history reads, transport, staking, Monero sync, send stages, endpoints,
    alerts, keypool baselines and replacement fields across the binding.
- Total: 34 .swift files changed (3 new, 8 deleted), +248 −986 lines; data and
  config files: `scripts/check-design-tokens.sh`,
  `scripts/swift-shell-literals.sh`, `scripts/unreachable-exports.sh`,
  `scripts/unused-strings.sh`; test functions 133 → 96.

## Beta 179: Simplify wallet deletion and add Bitcoin testnet icons

- **Deleting a wallet holds no pending state between confirmation and
  authentication** (`AppState+ImportLifecycle.swift` `deleteWallet(_:)` replaces
  `confirmDeleteWallet` and `deletePendingWallet`; `walletPendingDeletion` and
  the unused dashboard delete alert removed): a refused Face ID leaves no
  half-started deletion behind.
- **The watch-only deletion warning reads "…unless you still have this
  address"** (`WalletFlowViews.swift`; was "until").
- **The Chain Breakdown and Holdings headers drop their count badges**
  (`DashboardViews.swift`, `WalletFlowViews.swift`).
- **Crypto icons `bitcoinsignet` and `bitcointestnet` added** (the Bitcoin mark
  on purple and green discs).
- Total: 5 .swift files changed, +9 −49 lines; data and config files:
  `app/Assets.xcassets/` (4), `resources/strings/` (3); test functions
  unchanged at 133.

## Beta 178: Make receive a wallet list pushing address page

- **Receive is a wallet list that pushes the address page**
  (`ReceiveFlowViews.swift`): choosing a wallet opens its address, and the
  navigation back button or swipe returns to the list (before: a two-step flow
  with a progress header and a Continue button); with one wallet the list is
  skipped. The address page names the chain and draws its mark rather than the
  gas token's.
- **The "Hide small amounts" menu item uses a checkmark** (`HistoryView.swift`,
  `.toggleStyle(.automatic)`): the app-wide switch style rendered it as a
  disabled item inside a menu.
- Total: 2 .swift files changed, +114 −205 lines; data and config files:
  `resources/strings/RuntimeStrings.en.json`,
  `resources/strings/RuntimeStrings.zh-Hans.json`,
  `resources/strings/RuntimeStrings.zh-Hant.json`; test functions unchanged at
  133.

## Beta 177: Show transactions with no known time

- **Transactions with no known time are shown as such** (`CoreModels.swift`
  `hasKnownDate`, `HistoryView.swift`): a pending record core stores without a
  date is grouped under "Unconfirmed" at the newest end of history, and any
  undated record reads "Unknown date" instead of a 1970 timestamp.
- Total: 2 .swift files changed, +14 −3 lines; data and config files:
  `resources/strings/RuntimeStrings.en.json`,
  `resources/strings/RuntimeStrings.zh-Hans.json`,
  `resources/strings/RuntimeStrings.zh-Hant.json`; test functions unchanged at
  133.

## Beta 176: Add hide small amounts toggle to history

- **History can hide small amounts** (`HistoryView.swift`): a "Hide small
  amounts" toggle passes `hideSmallAmounts` to core's history query, labelled
  with core's threshold ("Below …").
- **The portfolio total shows the figure alone**
  (`AmountPresentation.formattedQuotedTotal`): the "N without a price" suffix
  and the "Across N wallets" line are removed, since unpriced rows already show
  "—".
- **Switches take the accent through a root toggle style** (`SpectraApp.swift`
  `AccentSwitchToggleStyle`; before: `UISwitch.appearance()`, which SwiftUI
  overrode on re-render, turning switches green).
- **Small labels scale with Dynamic Type** (`DashboardViews.swift` Tor badge,
  `FundsFinderView.swift`/`WalletSecretStep.swift` word indexes use scaled
  metrics and monospaced digits).
- Docs: `IOS-UI.md` "Theme colour" (root toggle style).
- Total: 7 .swift files changed, +37 −35 lines; data and config files:
  `resources/strings/RuntimeStrings.en.json`,
  `resources/strings/RuntimeStrings.zh-Hans.json`,
  `resources/strings/RuntimeStrings.zh-Hant.json`; test functions unchanged at
  133.

## Beta 175: Label address holders and reorganize transaction detail

- **Reviewed addresses name who holds them** (new
  `app/Settings/EndpointHolderLabel.swift`, `app/Views/ReviewAddressBlock.swift`;
  `SendStagesView.swift`, `SendConfirmationStep.swift`,
  `TransactionDetailView.swift`): core's `addressHolder` names one of the user's
  wallets or a saved contact beside the address, and a send under review shows
  every character in groups of four with the first and last groups emphasized.
- **Transaction detail reorganized** (`TransactionDetailView.swift`): what moved
  and its status first, then the one action a pending send can take (speed up or
  cancel), the timeline, each end with its holder, and network, fee and hash;
  gas, paths and payload fold under "Technical Details". Token amounts take the
  symbol from the wallet's holding of that contract; long identifiers are cut in
  the middle with copy-in-full rows.
- **The app is covered whenever it is not active** (`ContentView.swift`), so the
  app-switcher snapshot never shows balances or addresses, independent of the
  app lock.
- **History reloads keep the rows already on screen** (`HistoryView.swift`): a
  refresh or an on-chain fetch no longer snaps the list back to its first page.
- **Asset detail drops the totals card**; the total amount sits under the value
  in the header (`DashboardViews.swift`).
- Total: 8 .swift files changed (2 new), +517 −247 lines; data and config
  files: `resources/strings/RuntimeStrings.en.json`,
  `resources/strings/RuntimeStrings.zh-Hans.json`,
  `resources/strings/RuntimeStrings.zh-Hant.json`; test functions unchanged at
  133.

## Beta 174: Separate sign and broadcast; group lists in cards

- **Signing and broadcasting are separate actions again**
  (`AppState+SendFlow.swift`, `SendFlowViews.swift`): confirming signs only, and
  a signed send waits for the user to pick the nodes that receive it (reverting
  the combined action of Beta 173); the primary button reads Build, Sign
  or Broadcast Transaction, and resumable sends show which stage they wait in
  ("Ready to sign", "Ready to broadcast", "Submitted").
- **Wallet name, recovery phrase, identifiers and deletion moved to an Advanced
  page** (`WalletFlowViews.swift`): the wallet details page shows only what the
  wallet holds; deleting from the Advanced page closes both pages.
- **Dashboard card header switches between Assets and Wallets**
  (`DashboardViews.swift`): each title shows its count and the selected page's
  action sits at the end (before: a segmented control above the card and a
  toolbar action); the total reads "Across N wallets".
- **Lists are rows in one card** (new `app/Components/SpectraRowGroup.swift`,
  `spectraRowPadding`; staking, Add Wallet, chain selection, receive, wiki and
  Funds Finder lists): a selectable list marks the choice with a trailing
  checkmark (before: a card per row).
- **Glass stops at the card** (`SpectraLayout.swift`
  `insetFill`/`spectraInsetFill`): inputs, address blocks, chips, tiles and icon
  backplates inside a card use a flat inset fill;
  `scripts/check-design-tokens.sh` fails on glass drawn with an inner or control
  radius, a circle or a capsule.
- Docs: `IOS-UI.md` "Cards", new "Glass stops at the card" and "Lists", "Corner
  radii", shared helpers and examples.
- Total: 19 .swift files changed (1 new), +541 −448 lines; data and config
  files: `resources/strings/RuntimeStrings.en.json`,
  `resources/strings/RuntimeStrings.zh-Hans.json`,
  `resources/strings/RuntimeStrings.zh-Hant.json`,
  `scripts/check-design-tokens.sh`, `Spectra.xcodeproj/project.pbxproj`;
  test functions unchanged at 133.

## Beta 173: Add theme colour, spacing scale and send layout

- **One theme colour, spacing scale and three radii** (`SpectraLayout.swift`,
  new `AccentColor.colorset`, `SpectraApp.swift`; every view)
  - The accent is the asset catalog's `AccentColor` (system orange), set
    globally and applied to switches through `UISwitch.appearance()`; views
    write `.tint` or `Color.accentColor`, warnings and pending states use
    `.spectraWarning`.
  - Spacing is `SpectraLayout.Space` (2, 4, 8, 12, 16, 24, 32 pt), and every
    scrolling page uses `spectraScreenPadding()` (screen inset 16 pt, was 14).
  - Radii are three steps: card 20 pt, inner 14 pt, control 10 pt (before: seven
    steps from 28 to 10).
  - `scripts/check-design-tokens.sh` also fails on numeric spacing and on a
    literal orange outside artwork marked `design-tokens: artwork`.
- **Confirming a send signs and broadcasts in one action**
  (`AppState+SendFlow.swift`, `SendFlowViews.swift`): when core chose where to
  submit, the one confirmation does both; only a send left signed, or whose
  broadcast failed, keeps a Broadcast step.
- **Send composer layout reworked** (`SendPrimarySectionsView.swift`,
  `SendConfirmationStep.swift`, `SendNetworkStep.swift`)
  - Assets are full-width rows; the recipient field wraps the whole address and
    treats Return as done; the keyboard Done toolbar is removed; the step header
    shows only "Step N of M".
  - Amount shortcuts show disabled until priced; the fiat value line is always
    present ("—" without a price); "Available to send" shows the fee-adjusted
    maximum at display precision.
  - Fee rows show compact fees with their fiat value and gas prices at four
    significant digits (`compactNetworkFee`, `compactGasPrice`); preview details
    list only what the fee rows and amount page do not.
  - Wallet rows name the network (e.g. Sepolia) rather than the family.
- **A recipient that is one of the user's own wallets says so** ("This address
  belongs to one of your wallets.") instead of funded or fresh warnings; a valid
  recipient reads "Valid address for this network".
- Docs: `IOS-UI.md` "Buttons", new "Theme colour" and "Spacing", "Corner radii"
  (three steps), examples.
- Total: 48 .swift files changed, +1029 −1000 lines; data and config files:
  `resources/strings/RuntimeStrings.en.json`,
  `resources/strings/RuntimeStrings.zh-Hans.json`,
  `resources/strings/RuntimeStrings.zh-Hant.json`,
  `scripts/check-design-tokens.sh`,
  `app/Assets.xcassets/AccentColor.colorset/Contents.json`,
  `Spectra.xcodeproj/project.pbxproj`; test functions unchanged at 133.

## Beta 172: Stop ignoring build/ in .gitignore

- **The iOS build compiles only the static library** (`scripts/build-ios.sh`
  uses `cargo rustc --lib --crate-type staticlib`; the ffi crate's cdylib is for
  Android); `build/` is no longer ignored in `.gitignore`.
- Total: no .swift files changed; data and config files: `.gitignore`,
  `scripts/build-ios.sh`; test functions unchanged at 133.

## Beta 171: Build simulator for arm64 only; rename build phase

- **One build script builds the Rust core and its Swift bindings from Xcode**
  (`scripts/build-ios.sh`, run by the "Build Rust Core" phase, formerly "Build
  Rust Derivation Core"; `scripts/bindgen-ios.sh` deleted)
  - It builds only the target being built (device, or arm64 simulator) into
    Xcode's temp directory and generates `app/generated/` from that same
    library, so a fresh clone needs no separate step; it must be run from the
    Xcode phase.
  - Simulators are arm64 only: x86_64 is excluded in the project and the lipo
    merge is gone.
- **Makefile targets removed**: `ios-artifacts`, `ios-artifacts-release`,
  `bindgen-ios`, `clean-generated` (folded into `clean`).
- Docs: `README.md` "The iOS app" (open and build; no `make ios-artifacts`);
  `scripts/README.md` build table.
- Total: no .swift files changed; data and config files: `scripts/` (3),
  `Spectra.xcodeproj/` (2), `Makefile`; test functions unchanged at 133.

## Beta 169: Move derivation options into a sheet

- **Derivation options are a sheet on the secret step, not a page of the setup
  flow** (new `app/Wallets/WalletDerivationOptionsView.swift`;
  `WalletSecretStep.swift`, `WalletSetupViews.swift`; `WalletSetupPage.advanced`
  removed)
  - The sheet holds the per-chain derivation paths and the passphrase and HMAC
    overrides; its entry on the secret step names any option moved off its
    default.
  - The Simple/Advanced setup mode choice is removed from Add Wallet
    (`SetupModeChoice`, `setupModePicker`; `beginWalletImport` and
    `beginWalletCreation` take no mode).
- **Unused views removed** (`SettingTextField.swift` deleted;
  `SpectraLoadingCard`).
- **`scripts/unused-strings.sh` reads only files a person wrote** (tracked or
  new, never ignored), so generated Swift bindings no longer make every check
  pass.
- Total: 13 .swift files changed (1 new, 1 deleted), +187 −299 lines; data and
  config files: `resources/strings/RuntimeStrings.en.json`,
  `resources/strings/RuntimeStrings.zh-Hans.json`,
  `resources/strings/RuntimeStrings.zh-Hant.json`, `scripts/unused-strings.sh`;
  test functions unchanged at 133.

## Beta 168: Wrap master key with Secure Enclave key

- **The envelope master key is wrapped by a Secure Enclave key**
  (`SecureStores.swift` `MasterKeyWrapping`): the Keychain holds the master key
  only encrypted to a P-256 enclave key that cannot leave the device, so a
  copied Keychain opens nothing (before: the master key sat in the Keychain
  beside the material it sealed, under the same access class). No user presence
  is required, so background work is unaffected; on the simulator the wrapping
  key is a software key.
  - An unreadable master key throws instead of reading as absent, so it is never
    replaced while seeds are sealed under it; a wrapped key whose enclave key is
    gone is unreadable, not absent.
  - Seeds and private keys share one store type, told apart by Keychain service
    (`SecureSeedStore`, `SecurePrivateKeyStore` merged).
- **Revealing a seed phrase always requires device authentication**, whatever
  the Face ID preferences (`DeviceAuthenticationAction.revealSeedPhrase`); an
  authentication failure is returned to the flow that asked (unlock, send,
  reset) rather than written into the send error.
- **Core's refresh engine owns both refresh loops** (new
  `WalletRefreshObserver.swift` replacing `WalletBalanceObserver.swift`;
  `AppState+Maintenance.swift`, `AppState+BalanceRefresh.swift`,
  `AppState+Lifecycle.swift`)
  - The app reports device conditions and the visible tab; core starts the loops
    in the foreground, stops them in the background, schedules its own ticks and
    reports Tor status changes, and each completed sweep says what changed so
    the app re-reads only those projections.
  - Removed: the Swift maintenance loop and plan, battery and condition polling
    helpers, the Tor status poll, and `DebouncedAction.swift`.
- **Every state change goes through one ordered command queue**
  (`AppState+CoreStateStore.swift` `enqueueStateCommand`); failures surface in
  `commandError` or the flow's own refusal field (contacts, tokens, alerts).
- **Reset is one core call that returns why it did not complete**
  (`AppState+Reset.swift`), shown on the reset sheet; the per-scope Swift steps
  are removed.
- **All screen copy lives in the `RuntimeStrings` tables**
  (`StaticContentCatalog.swift`)
  - The `CommonContent`, `DiagnosticsContent`, `DonationsContent`,
    `EndpointsContent`, `ImportFlowContent` and `SettingsContent` files are
    deleted and their text moved into `RuntimeStrings.<locale>.json`; screens
    read typed key names.
  - Donation addresses move to a locale-independent
    `resources/Donations.json`, titled by chain name.
  - `scripts/unused-strings.sh` is updated for the single string table.
- **Send destination checks run inside the preview request**
  (`AppState+SendPreview.swift`): the separate risk probe is removed.
- **`WalletServiceBridge` is reduced to the database binding, cache directory
  and secret store**; callers use core's API through `bridge.ready()`, and
  dozens of pass-through wrappers are removed.
- Tests: 10 new, 9 removed
  - Secrets 2: the master key stored unwrapped; a seed phrase revealed without
    authentication.
  - Strings and data 3: declared locales shipping different string tables;
    locale-independent data shipped more than once; a donation address invalid
    for its chain.
  - Refresh 3: device conditions not reporting the device and visible tab;
    core's refresh engine retaining `AppState`; a refresh re-reading projections
    core did not report as changed.
  - Binding 2: a contact refusal not reaching the form; an appended log losing
    fields across the binding.
  - Removed with the Swift code they covered: the maintenance plan,
    unreachable-network tick and maintenance-sleep tests, the per-file copy
    decoding tests, the log-trimming and contact-rejection tests now core's, the
    Testnet4 mainnet-address import test and the queued-readback refresh test.
- Docs: `AGENTS.md` "Resources" examples name `RuntimeStrings`.
- Total: 76 .swift files changed (1 new, 2 deleted), +1016 −1590 lines; data and
  config files: `resources/strings/` (21), `resources/` (1), `scripts/` (1);
  test functions 132 → 133.

## Beta 166: Drop money arithmetic and name chains by id

- **No money arithmetic in Swift: amounts are exact decimals and fiat figures
  arrive valued from core** (`AmountPresentation.swift`; `AppState.livePrices`,
  `fiatRatesFromUSD` and the USD conversion helpers removed)
  - Holding values, unit prices, alert targets and fees are read from
    `portfolioValuation` and core's quotes in the display currency, shown as "—"
    when core has none.
  - Compact amounts use core's places and cut rather than round up; detailed
    amounts show every digit the record holds, with only the locale's decimal
    separator applied.
  - Price alert targets are sent to core as typed, with the locale's decimal
    separator normalized; core parses the number.
- **Records name their chain by id, not display name** (`CoreModels.swift`,
  `Chain+Registry.swift`: `Chain(displayName:)` removed): holdings,
  transactions, contacts, fee priorities and chain actions take a `Chain` or a
  chain id; `chainName` is display text only.
- **Transaction detail ends come from core** (`TransactionDetailView.swift`,
  `TransactionEndpoints`): which From and To to show and whether each is the
  wallet's own (before: Swift worked it out from owned addresses); "Raw
  Transaction Hex" becomes "Raw Transaction".
- **Address validation and duplicate checks are core's**
  (`AppState+AddressBook.swift`; `AppState+AddressResolution.swift` deleted
  with `AddressValidation`; `isDuplicateAddressBookAddress` removed): core
  trims, validates, rejects duplicates and assigns the contact id.
- **Asset colours are keyed by deployment identity, never by ticker**
  (`AssetPresentationCatalog.swift`): a custom token calling itself `ETH` no
  longer takes Ether's colour.
- **Signing, revealing or scanning asks for a password when a wallet's secret
  state is unknown** (`AppState+SendExecution.swift`, `AppState+Wallets.swift`);
  the password goes to core as typed.
- **Donation destinations name chains by id** (`DonationsContent.*.json`
  `chainName` → `chainId`).
- **Token-preference commands moved to `AppState+TokenPreferences.swift`**.
- **Unused wrappers removed** (`refreshLivePrices`, `endpointHealth`, the
  endpoint-directory lookups in `AppEndpointDirectory.swift` and others); two
  degraded-provider strings removed.
- Tests: 9 new, 10 removed (mostly renamed with tightened guards)
  - Amounts 3: unavailable metadata inventing an amount or value; compact
    amounts not cut or detailed ones losing digits; a compact amount rounding
    up.
  - Values and identity 4: unvalued figures shown as zero or partial totals
    unlabelled; coin colours following the ticker instead of the deployment; a
    catalog capability without a localized label; a bundled chain without a
    distinct entry.
  - Binding 2: staking or receive refusals not crossing the async binding; the
    amount shortcut not floored exactly.
  - Removed: the Bitcoin Testnet4 unpriced test and the cached-identity test,
    with the code they covered.
- Total: 79 .swift files changed (1 new, 1 deleted), +995 −1566 lines; data and
  config files: `resources/strings/` (6); test functions 133 → 132.

## Beta 165: Move send, receive and import state from AppState

- **Send, receive and import flow state moved out of `AppState`** (new
  `SendFlowState.swift`, `ReceiveFlowState.swift`, `WalletImportSession.swift`;
  `AmountPresentation.swift` and `AssetPresentationCatalog.swift` take amount
  formatting and asset metadata out of `Store+Formatting.swift`).
- **A broadcast finishes even if the composer closed**
  (`AppState+SendExecution.swift`): the completed operation is resolved by its
  own id, so the app still refreshes and records the result without reopening
  the artifact (before: a broadcast completing after close was dropped).
- **Live Activities are reconciled by their stored transaction ids**
  (`AppState+SendLiveActivity.swift`): old records outside the recent window are
  found, a read failure keeps the activity for a retry, and a missing record
  ends it without a status.
- **Import submissions are tied to the form that sent them**
  (`WalletImportSession.submit`): an earlier success cannot close or clear a
  newer form, an earlier failure cannot overwrite its error, a failure keeps the
  form for retry, and dismissal clears entered secrets; inputs are snapshotted
  before core commits.
- **A refresh adopts each projection once** (`AppState+Maintenance.swift`):
  domain changes complete first and price alerts are evaluated before the final
  snapshot (before: alert adoption queued an extra portfolio read).
- **Asset identity and artwork are cached per deployment**
  (`AssetPresentationCatalog`): balance and ticker changes do not change them,
  the network does.
- Tests: 12 new, 1 removed
  - Presentation 4: unavailable metadata inventing an amount or exchange rate;
    compact and detailed amounts converging without an `AppState`; a stale
    precision snapshot adopted; cached identity or artwork changing with balance
    or ticker, or ignoring the network.
  - Send completion 3: a broadcast after close not returning its committed
    result (rewriting the earlier reopen test); a broadcast not refreshing the
    app after the composer is replaced; Live Activity reconciliation missing old
    records or dropping read failures.
  - Import session 3: an old success closing or clearing a new form; an old
    failure overwriting a new error; a failure losing the form or dismissal
    keeping secrets.
  - Refresh and history 2: a refresh adopting a projection twice; the history
    cursor not continuing across the binding and a reopen.
- Total: 57 .swift files changed (9 new), +1327 −994 lines; data and config
  files: `resources/strings/RuntimeStrings.en.json`,
  `resources/strings/RuntimeStrings.zh-Hans.json`,
  `resources/strings/RuntimeStrings.zh-Hant.json`; test functions 122 → 133.

## Beta 164: Let custom endpoints declare their capabilities

- **A custom endpoint declares which operations it serves**
  (`AddCustomEndpointView.swift`; `.addCustomEndpoint(capabilities:…)`): the
  form lists the capabilities core allows for the chosen API, each with a
  description, and Save needs at least one; only APIs with supported custom
  operations are offered, and core rejects an empty set. The endpoints list
  reloads when custom endpoints change.
- **Large-movement minimum is typed as a number**
  (`LargeMovementAlertsSettingsView.swift`: a decimal field with a keyboard Done
  button instead of a stepper in steps of 5); explanatory paragraphs removed
  here and on the price alerts screen.
- Total: 6 .swift files changed, +65 −37 lines; data and config files:
  `resources/strings/` (3); test functions
  unchanged at 122.

## Beta 163: Add typed custom endpoints screen

- **Custom endpoints are typed entries in one directory**
  (`EndpointsViews.swift`; new `AddCustomEndpointView.swift`;
  `endpointDirectory()`, `.addCustomEndpoint(chainId:api:endpoint:)`)
  - The endpoints screen lists core's directory per network, each row with its
    API, capabilities and built-in or custom source, filterable by source.
  - Adding an endpoint picks the network and API type from the directory and
    enters a URL; core rejects an invalid one and the form says so.
  - Removed: the per-chain custom RPC and backend fields on diagnostics pages,
    the custom Esplora add and clear controls, and the backend picker.
- **"Strict RPC Only (Disable Ledger Fallback)" toggle removed** from Advanced
  Settings.
- **Introductory notes removed** from the pricing and report-a-problem screens,
  with unused strings.
- **Verification guidance in `AGENTS.md` scales with the change**: targeted
  checks for small edits, the full suite for broad, domain, persistence,
  funds/key or FFI changes, and a report of which checks ran (before: every
  change ran all three suites).
- Tests: 2 new
  - Endpoints 2: a typed endpoint losing its source or network across the
    binding; the endpoint screens failing to render in a real window.
- Docs: `AGENTS.md` "Verification".
- Total: 14 .swift files changed (2 new), +213 −240 lines; data and config
  files: `resources/strings/` (12); test functions 120 → 122.

## Beta 162: Add custom token editing and token detail form

- **Custom tokens can be edited and carry a CoinPaprika price id**
  (`AddCustomTokenView.swift` with `editing:`; `.updateCustomToken` command;
  `addCustomTokenPreference(…coinpaprikaId:…editing:)`)
  - The token form is a Network section (picker and "Token Identifier" when
    adding, read-only when editing), the token fields, and an optional "Price
    Sources" section for CoinGecko and CoinPaprika ids; Save is a toolbar action
    that closes the form on success and shows core's refusal otherwise (new
    reason: a URL or name given as a price id).
  - The separate decimals-only update (`updateCustomTokenPreferenceDecimals`) is
    removed.
- **Token detail page is a form** (`TokenRegistryDetailView.swift`): header with
  built-in or custom, price sources, one card per network, Edit for custom
  tokens, and Remove with a confirmation; the page closes when its token is
  gone.
- **One toggle per token turns discovery on or off on every network**
  (`TokenRegistrySettingsView.swift`); the network and source filters move into
  a toolbar menu; core's token error is shown on the list.
- **Diagnostics actions moved off Advanced Settings**
  (`AdvancedSettingsView.swift`, `DiagnosticsViews.swift`)
  - "Run All Endpoint Checks" and the diagnostics bundle export, past exports,
    share and import now sit on the diagnostics hub.
  - Each chain's diagnostics page has "Refresh Balances and History" with its
    outcome, and Rescan wherever the chain supports deep UTXO discovery (before:
    a list of per-chain refresh buttons on Advanced Settings and UTXO-only
    action titles).
- Tests: 3 new
  - Token management 3: a custom token edit losing a price source or its
    identity; the token screens failing to render in a real window; one
    deployment's toggle not applying to every network.
- Total: 9 .swift files changed, +373 −307 lines; data and config files:
  `resources/strings/RuntimeStrings.en.json`,
  `resources/strings/RuntimeStrings.zh-Hans.json`,
  `resources/strings/RuntimeStrings.zh-Hant.json`; test functions 117 → 120.

## Beta 161: Split sends into build, sign and broadcast stages

- **Sends are built, signed and broadcast as separate stages of a durable
  artifact core keeps** (new `SendSession.swift`, `app/Send/SendStagesView.swift`;
  `AppState+SendExecution.swift` `submitSend`, `signPreparedSend`,
  `broadcastPreparedSend`, `resumeSend`; bridge `buildOwnedSend`, `signSend`,
  `broadcastSend`, `inspectSend`, `listSends`, `sendEndpoints`)
  - Confirm builds the transaction and shows its amount, asset, network, sender,
    recipient, prepared details, review digest and signing payload; Sign asks
    for device authentication and, for a sealed wallet, the password; Broadcast
    submits to the nodes the user ticks (before: one review then one execute
    call).
  - Each broadcast attempt is listed per node as accepted, rejected or
    uncertain, and a signed transaction can be retried as the same transaction;
    the on-chain status follows from the stored record.
  - Saved sends can be resumed from the From step ("Resume a transaction").
  - Session state is dropped when the composer closes, and a late build,
    endpoint, authentication or broadcast result from a closed session is
    ignored.
- **Monero sends offer a local wallet sync** (new `app/Wallets/Tools/MoneroSyncView.swift`;
  `moneroSyncStatus`, `syncMoneroWallet`): core scans on the device in persisted
  batches with an optional restore height, behind device authentication and the
  wallet password when sealed; cancelling keeps completed batches.
- **Core state is adopted by revision** (`AppState.applyCoreState` checks
  `CoreAppState.revision`; read epochs removed): a slower response with an older
  revision cannot overwrite a newer one, whatever order requests complete in.
- **History rows offer Recheck and Rebroadcast from core's per-transaction
  actions** (`HistoryView.swift`, `transaction.actions.*UnavailableReason`;
  Swift `supportsStatusRecheck` and `supportsSignedRebroadcast` removed).
- **Transaction times are Unix seconds throughout**
  (`TransactionRecord.createdDate` reads `createdAtUnix`; before: Swift
  reference seconds in the persisted payload).
- **Fiat currencies come from core's catalog** with their display rules
  (`FiatCurrency.allCases`, `displayRules`).
- **Watch-only entries are keyed by chain id**
  (`ImportDraft.watchOnlyEntriesByChainId`, replacing address slots and
  `addressSlotMap`).
- **The maintenance loop no longer keeps `AppState` alive**
  (`makeMaintenanceTask` holds a weak reference).
- Tests: 11 new
  - Send session 4: a late endpoint response mixing two resumed artifacts;
    closing during authentication still calling the signer; a closed build
    failure overwriting a new session's error; a broadcast after close reopening
    the artifact.
  - Send stages 3: stage storage and refusals failing across the async runtime;
    a signed stage not rendering its payload and chosen destinations; Monero
    sync status and authorization not crossing the bridge.
  - State and storage 4: an older core version winning by completion order; the
    fiat catalog lacking stable identity or display data; maintenance sleep
    retaining `AppState`; transaction actions and Unix times lost across the
    binding and a reopen.
- Total: 32 .swift files changed (5 new), +847 −385 lines; data and config
  files: `resources/strings/RuntimeStrings.en.json`,
  `resources/strings/RuntimeStrings.manifest.json`,
  `resources/strings/RuntimeStrings.zh-Hans.json`,
  `resources/strings/RuntimeStrings.zh-Hant.json`; test functions 106 → 117.

## Beta 160: Condense icon rules in AGENTS.md

- **Icon rules in `AGENTS.md` condensed** to two bullets (aligned source and
  asset-group names, the app icon's sources and their destination); the source
  table removed.
- **Links point to core's `docs/PLAN.md`** (before: its repository root) in
  `AGENTS.md` and `README.md`.
- Docs: `AGENTS.md` "Architecture" and "Icons"; `README.md` "Development".
- Total: No code changed.

## Beta 158: Remove API key settings and Cardano staking

- **API key settings removed** (`DiagnosticsViews.swift`): the Etherscan API key
  section and the backend API key field are gone, with their notes
  (`etherscanNote`, `backendAPIKeyNote`); the reset warning and quote-provider
  note no longer mention API keys.
- **Cardano removed from the staking page** (`StakingView.swift`, with its
  strings).
- **EVM diagnostics list only the chain's RPC endpoints**
  (`AppEndpointDirectory.evmRPCEndpoints`; explorer supplemental endpoints and
  `evmEndpointsWithSupplemental` removed).
- **Test-only helpers moved into the test target**
  (`CoreModelsTestSupport.swift`: `AssetHolding.makeCustom`,
  `awaitPendingCoreStateWrites`, `flushPendingPersistence`).
- **Unused `TokenHostingChain.forChainName` and the endpoints read-only
  footnote string removed** (`RegistryModels.swift`, `EndpointsContent`).
- Total: 12 .swift files changed, +41 −96 lines; data and config files:
  `resources/strings/` (12); test functions unchanged at 106.

## Beta 157: Decide device authentication per action

- **Device authentication is decided per action** (`AppState+AppLock.swift`
  `DeviceAuthenticationAction`)
  - Unlock, wallet deletion and data reset require Face ID whenever it is on;
    sends and rebroadcasts also need "require for sends" (before: every action
    needed both toggles, so turning off send authentication also turned off
    unlock, delete and reset).
  - Deleting a wallet or resetting data no longer proceeds when authentication
    is unavailable.
- **Tor runs in core; the app only shows its status**
  (`AppState+TorLifecycle.swift` `observeTorStatus`, `reconnectTor`;
  `configureNetworkRuntime(cacheDir:)`): stored transport settings take effect
  in core, and the Swift start, stop and status-polling lifecycle is removed.
- **A send quote is bound to its wallet, holding and network**
  (`SendPreviewTypes.swift` `OwnedSendPreview`,
  `ownedQuote(walletId:holdingKey:)`): amount shortcuts and preview details are
  read only for the matching wallet and holding, and a mainnet and its testnets
  no longer share a preview slot.
- **Destination activity is a typed verdict**
  (`chainRiskProbeMessages(…activity:)`: unused, empty but previously used,
  funded).
- **Import form completeness is checked in the draft**
  (`WalletImportDraft.swift` `canImportWallet`): the backup quiz is required
  only when creating a wallet; core still validates on import.
- **Endpoint rows show the API and localized capabilities** ("evm-json-rpc ·
  Balance · Fees · Broadcast", `AppEndpointDirectory.swift`).
- Tests: 4 new
  - Device authentication 1: disabling send authentication disabling unlock,
    delete or reset protection.
  - Transport 1: stored Tor settings not taking effect, or a reset not stopping
    Tor, without Swift lifecycle calls.
  - Send quote 1: a quote reused for another wallet, holding or network.
  - Wallet setup 1: the backup quiz required outside wallet creation, or skipped
    when creating.
- Total: 20 .swift files changed (2 new), +163 −170 lines; data and config
  files: `resources/strings/RuntimeStrings.en.json`,
  `resources/strings/RuntimeStrings.zh-Hans.json`,
  `resources/strings/RuntimeStrings.zh-Hant.json`,
  `scripts/unused-strings.sh`; test functions 102 → 106.

## Beta 156: List endpoint groups as core supplies them

- **The endpoints screen lists the catalog's groups as core supplies them**
  (`EndpointsViews.swift`)
  - The Swift per-network assembly of Esplora and EVM lists and the read-only
    footnote are removed.
  - Custom Esplora and backend URLs are shown as their own rows.
- **Diagnostics read a chain's service endpoints and backends from their own
  catalog fields** (`DiagnosticsViews.swift`;
  `AppEndpointDirectory.serviceEndpoints`, `backends`; before: the settings
  endpoint list).
- **A wallet's family and network are separate fields; behaviour unchanged**
  (`WalletView.familyName`, formerly `selectedChain`, and `networkTitle`;
  `selectedNetworkTitle(forFamilyName:)` and the record's `chainName` replace
  the three `displayChainTitle` overloads).
- **Network switching is one command method** (`AppState+Networks.swift`
  `selectChainForFamily`; `commitSelectedChain` removed).
- **`CachedCoreHelpers.swift` renamed `CoreReferenceTables.swift`**.
- **The unused `endpointCapability.read` string removed** (`RuntimeStrings`).
- Total: 22 .swift files changed, +104 −175 lines; data and config files:
  `resources/strings/RuntimeStrings.en.json`,
  `resources/strings/RuntimeStrings.zh-Hans.json`,
  `resources/strings/RuntimeStrings.zh-Hant.json`; test functions unchanged at
  102.

## Beta 155: Unify Id suffix and core helper naming

- **Naming made uniform across the app; behaviour unchanged**: `ID` suffixes
  become `Id` (`walletID` → `walletId`, `useFaceID` → `useFaceId`, `byChainID` →
  `byChainId`), endpoint lookups take a chain id rather than a "network id",
  and core helpers are called by their unprefixed names (`coreValidateAddress`
  → `validateAddress`, `appCoreChainEndpoints` → `chainEndpoints`).
  `scripts/swift-shell-literals.sh` reads the catalog's `chains` table (was
  `networks`).
- Total: 69 .swift files changed, +483 −481 lines; data and config files:
  `scripts/swift-shell-literals.sh`; test functions unchanged at 102.

## Beta 154: Store derivation paths per network

- **Derivation paths are stored per network, not per family**
  (`Chain+Registry.swift` `seedDerivationPathKey` is the chain's own id, not its
  mainnet's): a Bitcoin Testnet4 wallet keeps `m/84'/1'/0'/0/0` beside mainnet's
  `m/84'/0'/0'/0/0`.
- **Wallet detail and the setup derivation page show the wallet's actual
  network** (`WalletFlowViews.swift` reads `networkChainId`;
  `WalletSetupViews.swift` lists the selected network of each family).
- **Testnet symbols keep their lowercase `t` prefix**
  (`AllChainsSelectionView.swift` no longer upper-cases the symbol: `tBTC`,
  `tETH`).
- Tests: 1 new
  - Testnet symbols 1: a testnet's gas symbol not being `t` plus its mainnet's.
  - The Bitcoin Testnet4 import test now also checks both networks' paths and
    the `tBTC` holding.
- Total: 7 .swift files changed, +26 −16 lines; data and config files: none;
  test functions 101 → 102.

## Beta 153: Run iOS tests against an isolated store

- **iOS tests run against an isolated store** (new
  `tests/IsolatedAppStateTestCase.swift`,
  `tests/StorageBridgeTests.swift`)
  - Each test case gets its own temporary database, bridge and test secret
    store.
  - `AppState` can be built on an injected bridge without starting services
    (`AppState.init(bridge:startServices:)`,
    `WalletServiceBridge(databasePath:service:)`).
  - Storage and binding tests moved out of `SendAmountBridgeTests` and
    `ReplaceableSendBridgeTests`.
- **Endpoint capability labels split** (`RuntimeStrings`): "History" becomes
  native history, token transfers, token discovery and token balance
  (`endpointCapability.*`); `scripts/unused-strings.sh` accepts hyphenated
  catalog ids.
- **Secret-store registration is synchronous on a given bridge**
  (`SpectraSecretStoreAdapter.registerWithBridge(_:)`).
- **Unused helpers removed** (`refreshBalances`, `dashboardAssetGroups`).
- **History cursors read the bridge's own service** (`historyCursor`; the
  static sync service removed).
- **Endpoint lookups are keyed by network id**
  (`AppEndpointDirectory.swift`; the by-chain-name index removed).
- **Code comments shortened to state current behaviour** across
  `AppState+*.swift`, models and views; behaviour unchanged.
- **`make test-ios` takes an optional `IOS_TEST_DERIVED_DATA`** to isolate the
  derived-data path (`Makefile`).
- Tests: 4 new, 8 removed
  - Binding 3: a replacement's fields not crossing the async bridge; an offline
    refresh or rescan failing across the binding; a send executed without a core
    review (split from one test).
  - Copy 1: an endpoint token capability without a localized label.
  - Removed: the EVM-mainnet address test, three replaceable-send filter tests,
    three send-destination refusal tests (ENS off Ethereum, wrong family, TON
    checksum) and the combined refresh-and-confirmation test.
- Total: 60 .swift files changed (2 new), +710 −1173 lines; data and config
  files: `Makefile`, `resources/strings/RuntimeStrings.en.json`,
  `resources/strings/RuntimeStrings.zh-Hans.json`,
  `resources/strings/RuntimeStrings.zh-Hant.json`,
  `scripts/unused-strings.sh`; test functions 105 → 101.

## Beta 152: Remove Refresh Frequency setting and press effect

- **The Refresh Frequency setting is removed; core owns the automatic refresh
  cadence** (`BackgroundSyncSettingsView.swift` deleted;
  `SettingsViews.swift`; `AppState+BalanceRefresh.swift`)
  - The "Sync & Automation" settings section and its Refresh Frequency page
    are removed.
  - The app only forwards whether it is active, and no longer restarts the
    engine on a cadence change.
  - The network status line drops "Auto refresh: N min".
- **The press-scale effect on buttons and cards is removed**
  (`ViewExtensions.swift` `spectraPressable` and its modifier, and every use).
- **Wallet detail drops its stats card** (`WalletFlowViews.swift`): mode and
  asset count are gone, and First Activity moves into the wallet info form
  beside the wallet id and derivation paths.
- **History rows show the wallet name on one line as the subtitle**
  (`HistoryView.swift`).
- **Token settings rows show the chain's display name** instead of its id
  (`SettingsTokenComponents.swift`).
- Docs: new `scripts/README.md` describing every script: build
  and bindgen scripts, source and resource checks.
- Total: 19 .swift files changed (1 deleted), +19 −158 lines; data and config
  files: `resources/strings/RuntimeStrings.en.json`,
  `resources/strings/RuntimeStrings.zh-Hans.json`,
  `resources/strings/RuntimeStrings.zh-Hant.json`; test functions unchanged at
  105.

## Beta 151: Ask wallet password on send and page history

- **Sends from a password-protected wallet ask for the password at
  confirmation** (`SendFlowViews.swift`; `submitReviewedSend(_:password:)`,
  `executeOwnedSend(reviewID:input:password:)`): when core's review says
  `requiresWalletPassword`, the confirmation sheet shows a password field and
  Send stays disabled until it is filled; the password is cleared when the sheet
  closes.
- **Portfolio values come from one core snapshot**
  (`AppState+DerivedState.swift` `applyPortfolioSnapshot`;
  `WalletServiceBridge.portfolioSnapshot`)
  - Wallets, quotes, dashboard groups and valuation are adopted together, and an
    older snapshot cannot overwrite a newer state command.
  - A missing quote or fiat rate shows "—" instead of zero, and partial totals
    show how many holdings lack a price (`formattedFiatAmountOrUnavailable`,
    `formattedQuotedTotal`, `formattedWalletTotal`); Swift's `quotedTotal`,
    `currentPrice … ?? 0` and USD-fallback fiat rate are removed.
- **History is paged by core** (`HistoryView.swift` `loadPage`;
  `historyPage(HistoryQuery)`): wallet, filter, search and sort go to core 20
  records at a time (before: the app filtered and sorted its whole projection);
  the app keeps a bounded recent and pending projection (`transactionSnapshot`,
  `transaction(id:)`).
- **Send previews are tied to the exact form input**
  (`AppState+SendPreview.swift` `SendPreviewInputSnapshot`,
  `adoptSendPreviewResult`): a success or failure for an earlier edit, including
  invalid text that parses the same, is discarded.
- **Refresh reports partial failure** (`AdvancedSettingsView.swift`
  `refreshOutcomeMessage`; `performUserInitiatedRefresh` returns success):
  "Refresh failed or completed partially. See refresh errors." instead of always
  "completed".
- **Tor and other runtime effects follow committed settings**
  (`AppState+TorLifecycle.swift` `committedAppSettings`): an uncommitted toggle
  no longer starts or stops Tor, and a failed write restores the committed
  projection.
- **Chain self-tests run in core against the configured network and RPC**
  (`runConfiguredSelfTests(chainID:)`), replacing the Swift EVM RPC probe.
- **Wallet password checks return reasons the app words**
  (`WalletImportDraft.swift`; too short, confirmation mismatch), not English
  text from core.
- **Unpinning all dashboard assets is a reset command**
  (`.resetPinnedDashboardAssets`).
- **Transaction subtitles name the chain only when it is not the asset**
  (`CoreModels.swift`; "Solana • Main Wallet" instead of "Solana on Solana •
  Main Wallet"); `priceAlertTitleFormat` renamed `assetOnChainFormat`.
- **Import completion keeps a partial-success notice**
  (`finishWalletImportFlow(notice:)`).
- Tests: 13 new, 1 removed
  - Portfolio and settings 5: unpinning all assets not persisting; a missing
    fiat rate read as zero or a partial total unlabelled; Tor reacting to an
    uncommitted toggle; runtime using uncommitted settings; an older snapshot
    overwriting a newer command.
  - History and refresh 4: bounded history reads failing across the binding; a
    delayed older portfolio snapshot adopted; a partial import notice lost; a
    failed refresh claiming completion.
  - Send and diagnostics 3: a stale preview success or failure adopted after a
    form edit; password verdicts crossing as English; configured diagnostics
    failing across the async binding.
  - Copy 1: a transaction subtitle repeating the chain for a native asset.
  - Removed: the Swift unquoted-holdings total test, with the Swift total.
- Docs: `IOS-UI.md` "Numeric presentation boundary" (six significant digits
  capped at the asset's precision and eight places; unavailable values shown as
  "—", never zero).
- Total: 36 .swift files changed, +594 −590 lines; data and config files:
  `resources/strings/CommonContent.en.json`,
  `resources/strings/CommonContent.zh-Hans.json`,
  `resources/strings/CommonContent.zh-Hant.json`,
  `resources/strings/RuntimeStrings.en.json`,
  `resources/strings/RuntimeStrings.zh-Hans.json`,
  `resources/strings/RuntimeStrings.zh-Hant.json`; test functions 93 → 105.

## Beta 150: Take dashboard asset identity from core

- **Dashboard asset rows take their identity from core**
  (`DashboardViews.swift`, `DashboardAssetGroup.identity`)
  - Name, colour and price come from where most of the asset is held, or the
    catalog entry for a pinned asset held nowhere (before:
    `holdings.first?.coin`, with core synthesizing a holding that read as a
    place the user held it).
  - An asset held nowhere shows "No balance on any chain." instead of a
    breakdown.
- **Dashboard asset rows drop the chain summary line**
  (`DashboardAssetRowView`; "On Ethereum +2 more").
- **The per-chain breakdown draws each chain's badge** (before: the asset's mark
  on every row, so USDC on Ethereum and on Solana looked identical).
- **Transaction detail copy buttons report only their own copy**
  (`TransactionDetailView.swift`): copying From no longer marks To as copied,
  and the label clears after a moment.
- **About and transaction detail show the backdrop under a hidden navigation
  bar** (`AboutView.swift`, `TransactionDetailView.swift`).
- **Crypto icons added**: `cake`, `cbbtc`, `crv`, `ens`, `ethfi`, `gho`,
  `morpho`, `ondo`, `pendle`, `susde`, `susds`
  (`app/Assets.xcassets/crypto/`).
- Total: 4 .swift files changed, +121 −80 lines; data and config files:
  `app/Assets.xcassets/` (22), `resources/strings/` (3); test functions
  unchanged at 93.

## Beta 149: Rework address book and receive wallet selection

- **Address book is a list with separate add and contact pages**
  (`AddressBookView.swift`; new `AddressBookContactViews.swift`
  `NewAddressBookContactView`, `AddressBookContactView`)
  - The book opens on the saved contacts, with adding behind the toolbar `+`
    (before: a `Form` whose first section was a five-field new-contact form,
    pushing the contacts below the fold).
  - The new-contact page picks the chain from every mainnet through the shared
    chain picker, shows the chain's address hint as the placeholder, and judges
    the address only once something is typed.
  - Each contact opens a page to rename, copy or delete it (before: rename and
    delete were swipe actions only); core's refusal of a save is shown
    (`addressBookError`).
  - Rows elide the address in the middle on one line; "Copied" clears after a
    moment instead of staying for the screen's life.
- **Receive flow starts with no wallet chosen unless there is only one**
  (`AppState+ReceiveFlow.swift`; before: the first wallet was silently
  preselected without showing as selected).
- **Tapping a receive wallet row selects it** (`ReceiveFlowViews.swift`): the
  row shows as selected and Continue moves on (before: a tap went straight to
  the address step).
- **Receive wallet rows no longer show an address** (`ReceiveFlowViews.swift`):
  the stored address and copy button on each row are removed, since the address
  the next screen hands out is core's reserved receive address.
- **One bottom action bar for setup, send and receive** (new
  `SpectraBottomActionBar.swift`): glass that reaches the bottom edge (before:
  send and receive used an opaque material, setup's glass stopped short of the
  tab bar).
- **The single-select chain picker drops the selection count and "Clear all"**
  (`AllChainsSelectionView.swift`).
- Total: 8 .swift files changed (2 new), +683 −307 lines; data and config
  files: `resources/strings/RuntimeStrings.en.json`,
  `resources/strings/RuntimeStrings.zh-Hans.json`,
  `resources/strings/RuntimeStrings.zh-Hant.json`; test functions unchanged at
  93.

## Beta 148: Seal private keys and split AppState by domain

- **Private keys are sealed under the device master key like seeds**
  (`SecureStores.swift` `SigningMaterialEnvelope`, formerly
  `SeedMaterialEnvelope`): before, a private key reached the Keychain as core
  handed it over, base64 of the key when the wallet had no password.
- **Keychain read failures are errors, not absence** (`SecureStores.swift`,
  `SpectraSecretStoreAdapter`)
  - An envelope that will not open, a missing master key or a failed Keychain
    read throws (`openFailed`, `masterKeyUnavailable`), and core refuses rather
    than treating the wallet as watch-only; only an empty slot is `NotFound`.
  - The bucket holding a sealed wallet's salt and password verifier reads and
    writes with errors, so a read failure cannot tell core a sealed wallet is
    unsealed.
  - Revealing a sealed wallet's phrase is one core call that decrypts with the
    password (`AppState+Wallets.swift`).
- **Core settings are one `appSettings` value changed through commands**
  (`AppState.swift` `appSettings`, `updateSetting`, `settingBinding`;
  `Store+Settings.swift` deleted; new `app/Views/SettingTextField.swift`)
  - Replaces eighteen mirrored properties, each with a debounced commit and
    hand-written diff and adoption; an edit is shown at once by core's own
    applying rule, and core's committed settings replace it when the last edit
    in flight lands or fails.
  - String settings (custom RPC, proxy, backend URLs) edit a draft that is sent
    when typing pauses or focus leaves, so core's trimming and validation no
    longer rewrite text under the cursor.
  - Network switching and custom RPCs are single commands; core resets the
    family's derivation state and history feed with the switch and stores a
    custom RPC only once it is a valid URL.
- **Amounts and fees are priced by deployment, not symbol**
  (`Store+Formatting.swift`): USDC on Base no longer takes Ethereum USDC's
  quote, and a fee's fiat value uses its network's native deployment (before:
  the first `ETH` holding in the portfolio, possibly a mainnet price for a
  testnet fee).
- **Notifications and core reasons are fully localized**
  (`Store+Notifications.swift`, `AppState+Maintenance.swift`,
  `AppState+OperationalTelemetry.swift`, `StakingView.swift`)
  - Price alerts use one sentence per condition (before: the raw condition
    word inside Chinese text).
  - Large-movement notifications are worded per direction from the locale
    files.
  - Core's failure reasons are shown in the app's words.
  - Staking descriptions moved into the locale files.
- **Send warnings are exhaustive** (`highRiskSendMessages`,
  `evmRecipientMessages`): a new warning code fails to compile until it has
  words (before: a `default` dropped it from the confirmation sheet).
- **Refresh and maintenance follow core's plan** (`AppState+DerivedState.swift`,
  `AppState+Maintenance.swift`; `reconcileBalanceRefresh`)
  - The balance engine adopts the wallet list and refreshes only when what it
    fetches changed (before: every sweep's end synced entries, triggered a sweep
    and restarted the engine, so each sweep began the next).
  - Each maintenance tick and its cadence come from core; the loop stops when no
    wallets remain.
  - Core records history diagnostics rows and chain health itself, on scheduled
    refreshes too.
- **After a send, the notice reflects core's stored record**
  (`sendVerificationNotice`; before: every broadcast logged "Broadcast verified
  by provider.").
- **Transaction detail shows addresses as the record names them**
  (`TransactionDetailView.swift`)
  - An address end the record does not name is left out (before: the wallet's
    first known address was shown).
  - Addresses are normalized with core's rule (e.g. Sui's `0x`).
- **Balance updates are no longer printed to the device log**
  (`WalletBalanceObserver.swift`).
- **One operational-log record type** (`DiagnosticLog`, replacing two Swift
  copies that dropped rows failing a UUID parse).
- **The logs screen filters by core's levels** (`LogsView.swift`).
- **Funds Finder scan state moved into its screen** (`FundsFinderView.swift`;
  `AppState+FundsFinder.swift` deleted): leaving the screen cancels the scan.
- **`AppState` split into one `AppState+<Domain>.swift` file per domain** (new
  `AppState+AddressBook`, `+AppLock`, `+ChainActions`, `+Lifecycle`,
  `+Networks`, `+TransactionActions`, `+Wallets`; `DashboardStore` →
  `AppState+Dashboard`, `MaintenanceStore` → `AppState+Maintenance`,
  `PersistenceStore` → `AppState+Persistence`, `StoreLifecycleReset` →
  `AppState+Reset`, `StorePersistenceNormalization` → `AppState+DerivedState`
  and others; `ContentView.swift` and `SpectraApp.swift` under `app/`).
- **The address validation memo is removed**
  (`AppState+AddressResolution.swift` `AddressValidationCache`).
- **`scripts/unreachable-exports.sh` counts a bridge wrapper as a caller only
  while something calls it**, and a method export only through a receiver
  (before: an uncalled wrapper kept `wallet_private_key` reachable).
- Tests: 2 new, 2 removed
  - Private-key storage 2: a private key persisted as plaintext; a missing key
    reported as anything but missing.
  - Removed: the EVM pending-refresh recursion test and the `WalletChainID`
    display-name-and-symbol test, with the code they covered; degraded and
    healthy chain tests rewritten to assert core-recorded state.
- Total: 86 .swift files changed (10 new, 2 deleted), +1875 −3385 lines; data
  and config files: `resources/strings/RuntimeStrings.en.json`,
  `resources/strings/RuntimeStrings.zh-Hans.json`,
  `resources/strings/RuntimeStrings.zh-Hant.json`,
  `scripts/unreachable-exports.sh`; test functions unchanged at 93.

## Beta 147: Remove unused strings and hardcoded chain names

- **Unused shipped copy removed and gated** (`resources/strings/`; new
  `scripts/unused-strings.sh`)
  - `RuntimeStrings` go from 1389 to 833 keys per locale (575 removed, 19
    added); unread `DiagnosticsContent` keys removed, and the Ethereum- and
    Monero-specific endpoint notes replaced by generic ones (`customRPCNote`,
    `backendNote`, `backendAPIKeyNote`).
  - The script fails on a content key no `Decodable` field reads, a runtime key
    whose text appears nowhere that could produce it, or key sets that differ
    between locales.
- **New gate for chain names and fixed precision in the app** (new
  `scripts/swift-shell-literals.sh`): fails on a string literal that is exactly
  a catalog chain name or id, or a fixed `%.Nf` amount format, outside tests.
- **`scripts/unreachable-exports.sh` no longer counts tests as callers**, with
  `register_owned_address` and `core_wallet_state` allowed as test fixtures.
- **Network fees use core's amount precision for the chain's gas token**
  (`Store+Formatting.swift` `formattedNetworkFee`,
  `formattedNetworkFeeWithFiat`, `formattedGasPrice`): replaces `%.6f`, `%.8f`,
  `%.2f gwei` and `"%.8f ETH"` for every EVM chain whatever its gas token; the
  review sheet no longer prints fees like `2.1e-05 ETH`.
- **Send fee card is driven by the registry and core's preview enum**
  (`SendNetworkStep.swift`)
  - One card for non-UTXO, non-EVM chains, its sentence from
    `sendBroadcastMode` (before: twelve calls naming chains, with Bittensor
    missing a card).
  - Loading is shown for every UTXO chain (before: Dogecoin only).
- **Chain settings follow what a chain has, not its name**
  (`DiagnosticsViews.swift`, `EndpointsViews.swift`)
  - Every EVM chain's diagnostics screen offers a custom RPC URL (before:
    Ethereum only).
  - Fee priority and custom Esplora bases appear for any chain with Esplora
    bases; backend choice for any chain that sends through a backend, listed
    from the catalog (before: three hardcoded Monero backends, read by index).
  - Endpoint settings group per network for every multi-network family (before:
    separate Bitcoin, Ethereum and Dogecoin copies).
  - Diagnostics export records the selected network for any family with more
    than one (before: Bitcoin only).
- **Fee priority is core's `FeePriority` enum** (`ChainFeePriorityOption`
  removed); a pick is recorded as made, the default included.
- **Platform preferences live in `UserDefaults`** (`AppUserPreferences.swift`):
  hide balances, appearance, Face ID, auto-lock and biometrics for sends are
  read synchronously at launch (before: a JSON blob stored in core through
  `save_state`, so hidden balances showed until it loaded);
  `loadState`/`saveState` and the fresh-install marker removed.
- **Transaction ids are core's strings verbatim** (`TransactionRecord.id:
  String`; before: parsed as `UUID`, and a row that did not parse was
  dropped).
- **Send previews are stored per mainnet id**
  (`SendPreviewStore.slot(forChainNamed:)`), replacing nine per-chain typed
  accessors and `EVMChainContext`.
- **Seed phrase lengths and their entropy come from core**
  (`CachedCoreHelpers.standardSeedPhraseLengths`); mnemonic generation returns
  nothing for a length BIP-39 does not define (before: core substituted twelve
  words).
- **QR payloads are parsed by core** against the wallet's network
  (`SendFlowViews.swift`; the Swift candidate extraction and validation
  removed).
- **The seed envelope master key is minted by core** (`SecureStores.swift`,
  `newSeedEnvelopeMasterKey`); a generator failure throws instead of falling
  back, and a stored key of the wrong shape is kept and refused rather than
  replaced.
- **An unreadable endpoint catalog is reported, not fatal**
  (`AppEndpointDirectory.swift` `loadError`; before:
  `preconditionFailure`).
- **Catalog colours are typed** (`CatalogColor.color`, replacing
  `RegistryColorLookup.color(named:)` whose default drew the accent colour for
  unknown names).
- **Default derivation paths resolve through core, including testnets**
  (`Chain+Registry.swift` `defaultDerivationPath`; before: empty for every
  testnet).
- Docs: `docs/iosUI.md` renamed `docs/IOS-UI.md` (no iOS version named; "Glass
  variant" always `.regular`; the radius scale is fixed, not concentric);
  links updated in `AGENTS.md` and `README.md`.
- Total: 45 .swift files changed, +721 −967 lines; data and config files:
  `resources/strings/` (9), `scripts/` (4); test functions unchanged at 93.

## Beta 146: Add six crypto icons

- **Crypto icons `aerodrome`, `layerzero`, `lido`, `steth`, `worldcoin` and
  `wsteth` added** (`app/Assets.xcassets/crypto/`).
- Total: no .swift files changed; data and config files:
  `app/Assets.xcassets/` (12); test functions unchanged at 93.

## Beta 145: Add verification targets and iOS 26.0 minimum

- **Verification targets** (`Makefile`)
  - New targets: `verify` and `test-ios` (`xcodebuild test` on an iOS
    simulator); the `help` default goal is removed.
- **The contributor guide is rewritten** (`AGENTS.md`: Git, Architecture,
  Verification, Platform constraints, Swift conventions, Resources, Icons).
- **iOS minimum is 26.0 and the Rust C sources are built for it**
  (`project.pbxproj` `IPHONEOS_DEPLOYMENT_TARGET` 26.2 → 26.0, one value across
  targets; new `scripts/ios-rust-build-env.sh` sourced by `build-ios.sh`): the
  deployment target is read from the project and the iOS target caches are
  cleared when it changes, fixing "built for newer iOS version" link warnings.
- **Unsuffixed copies of localized content files removed**
  (`resources/strings/CommonContent.json`, `DiagnosticsContent.json`,
  `DonationsContent.json`, `EndpointsContent.json`, `ImportFlowContent.json`,
  `SettingsContent.json`): they shadowed the `.en` files and were never read.
- **Dashboard toolbar shows a Pin Assets button only on the Assets page**
  (`DashboardViews.swift`; before: a menu that was empty on the Wallets page).
- **History summary card removed** (`HistoryView.swift`: the Activity header
  with visible, pending and send counts).
- **Glossary adds "non-custodial", "recovery phrase" and "mnemonic"**
  (`docs/LocalizationGlossary.json`).
- Tests: 2 new, 1 removed
  - Localized content 2: a content file failing to decode in a locale the
    manifest declares (replacing a fixed locale list); an unsuffixed copy
    shadowing its `.en` file, or `AppLinks`/`BuyProviders` missing.
- Docs: `README.md` "Development" (AGENTS.md, iOS app bootstrap with `make
  ios-artifacts`, Verification table); `AGENTS.md` rewritten.
- Total: 6 .swift files changed, +66 −75 lines; data and config files:
  `resources/strings/` (12), `scripts/` (2), `Spectra.xcodeproj/` (2),
  `Makefile`, `docs/` (1); test functions 92 → 93.

## Beta 144: Start send Live Activity on broadcast

- **The send Live Activity now runs** (new `AppState+SendLiveActivity.swift`;
  `SendTransactionLiveActivityAttributes.transactionID`)
  - An activity starts when a broadcast is accepted, ends as Sent or Send failed
    when core reports a terminal status, and lingers five minutes; one that gets
    no update reads as stale after an hour (before: the widget extension shipped
    but nothing requested an activity).
  - Activities whose transaction finished or disappeared while the app was not
    running are ended at the next pending refresh.
  - Addresses and hashes are middle-truncated; the amount is formatted without
    its symbol (`formattedAssetAmountValue`).
- **Popular chains in the setup picker come from the catalog's `popular_rank`**
  (`WalletSetupViews.swift`; before: eight ids hardcoded).
- **Derivation path resolution returns only the path** (`Chain.resolve(path:)`;
  `SeedDerivationResolution`, `SeedDerivationFlavor`,
  `derivationResolution(for:chain:)` removed).
- **Unused state removed**: wallet-secret index caches, Tron last-send-error
  fields and diagnostic title, performance samples, `walletByIDString`, the
  duplicate `gasTokenSymbol` on setup chain rows.
- **`swift-collections` dropped** (`DequeModule` and `OrderedCollections`
  products removed from the project).
- Tests: 6 new
  - Send Live Activity content 6: a phase not naming itself and the chain; a
    generic line shown over a failure reason; the symbol inside the amount text;
    long identifiers losing an end; a hash shown before there is one; the timer
    not starting at the transaction's own time.
- Total: 26 .swift files changed (2 new), +366 −193 lines; data and config
  files: `resources/strings/` (7), `Spectra.xcodeproj/` (2);
  dependencies: removed swift-collections 1.4.1 (`Package.resolved`); test
  functions 86 → 92.

## Beta 143: Move record conversions into test support

- **Generated bindings are no longer patched** (`scripts/bindgen-ios.sh`):
  UniFFI 0.31.2 emits `nonisolated(unsafe)` on the callback `vtablePtr` statics
  itself, so the `sed` patch is removed and 0.31.2 is the stated floor; the
  bindgen tool is always built `--release` (2.4 s against 3.1 s per Xcode build,
  output byte-identical).
- **View-model-to-record conversions moved into the test target** (new
  `tests/CoreModelsTestSupport.swift`; `WalletView.walletState`,
  `TransactionRecord.persistedSnapshot` removed from `CoreModels.swift`): only
  tests convert in that direction.
- **Unused helpers removed**: `WalletView.bitcoinAddress`,
  `AppEndpointDirectory.bitcoinWalletStoreDefaultBaseURLs` and
  `AppEndpointExplorerEntry`.
- Total: 6 .swift files changed (1 new), +61 −64 lines; data and config files:
  `scripts/bindgen-ios.sh`; test functions unchanged at 86.

## Beta 142: Route sends through core review and adopt WalletView

- **Every send goes through a core-issued review**
  (`AppState+SendExecution.swift` `submitSend`, `submitReviewedSend`;
  `WalletServiceBridge.reviewOwnedSend`, `executeOwnedSend(reviewID:input:)`;
  `AppState.pendingSendReview`)
  - Tapping Send asks core for a review: amount, destination and network, the
    estimated fee, and core's warnings (high-risk reasons, EVM recipient checks,
    self-send), shown in the confirmation sheet; confirming executes that
    review.
  - Execution is refused when the inputs changed since the review ("Send inputs
    changed. Review the transaction again.") or when no review exists.
  - Warnings arrive as codes and the app supplies the words
    (`highRiskSendMessages`, `evmRecipientMessages` in
    `Store+Formatting.swift`); the Swift self-send bookkeeping and
    `highRiskSendReasons`/`evmRecipientPreflight` bridge calls are removed.
- **Refresh scheduling is one core call per intent** (`MaintenanceStore.swift`
  `performCoreRefresh(_:)`;
  `WalletServiceBridge.refreshApp(intent:conditions:)`)
  - User, foreground, scheduled, after-send, balances-updated, per-chain and
    deep-rescan refreshes pass an `AppRefreshIntent` and the device conditions;
    core returns the next poll interval, pending-status changes and failures,
    which are logged.
  - Removed: the background maintenance tick, foreground staleness rule, Swift
    history and pending refresh scheduling, `refreshChainBalances` and UTXO
    discovery and reservation refreshes.
  - The balance refresh engine is configured for the device state
    (`configureBalanceRefresh(appIsActive:)`) and restarted after the
    refresh-frequency setting is committed.
- **UTXO rescan is a core deep rescan** (`runUTXORescan`), logged as started,
  completed or partial.
- **Advanced UTXO send controls removed** (`SendNetworkStep.swift`;
  `sendAdvancedMode`, `sendUTXOMaxInputCount`, `sendEnableRBF`,
  `sendEnableCPFP`, `LitecoinChangeStrategy`): max-input cap, RBF/CPFP intent
  toggles and the Litecoin change strategy picker are gone from the composer.
- **Advanced derivation overrides reduced to passphrase and HMAC key**
  (`WalletImportDraft.swift`, `WalletSetupViews.swift`;
  `coreParseWalletDerivationInput`): the wordlist, PBKDF2 iteration count, salt
  prefix, curve, derivation and address algorithm, public-key format and
  script-type fields are removed; secret text is used exactly as entered, and
  core refuses unsupported overrides.
- **Wallets are core's `WalletView`** (`ImportedWallet` / `CoreImportedWallet` →
  `WalletView`, `WalletSummary` → `WalletState`): `wallets` is a read-only
  projection; asset names are `assetDisplayName` and artwork names come from
  core's `*ArtworkName` helpers.
- **Swift persistence shapes removed** (`PersistenceStore.swift`
  `PersistedCoin`, `Codable` conformances for derivation overrides and paths).
- Tests: 3 new, 4 removed
  - Core refresh 1: a refresh intent failing across the binding, or a send
    executed without a core-issued review.
  - Derivation input 1: whitespace in a passphrase being trimmed.
  - Network wiki faces 1: a network's wiki face drawing a letter instead of
    its mark (replacing the all-faces artwork test).
  - Removed: the diagnostics bundle-list table test and two setup-copy tests
    made redundant by the simplified switch.
- Total: 55 .swift files changed (1 deleted), +421 −1087 lines; data and
  config files: `resources/strings/RuntimeStrings.en.json`,
  `resources/strings/RuntimeStrings.zh-Hans.json`,
  `resources/strings/RuntimeStrings.zh-Hant.json`; test functions 87 → 86.

## Beta 141: Preview and execute sends through core

- **Sends are previewed and executed by core from the wallet and holding**
  (`AppState+SendExecution.swift`, `AppState+SendPreview.swift`;
  `WalletServiceBridge.previewOwnedSend`, `executeOwnedSend`;
  `AppState+SendRouting.swift` deleted)
  - One preview call per selection replaces the per-family previews (EVM,
    Bitcoin HD, UTXO, Dogecoin, Tron and simple chains); stale responses for
    changed input, nonce or fees are dropped and a failure clears the preview
    and shows the error.
  - One submit call replaces the per-chain submit branches, broadcast and
    record-keeping in Swift; EVM nonce and fee overrides are passed through, and
    the app re-reads the projection to find the sent record.
  - Removed: Tron error mapping, `isValidAddressForPolicy`, `mapEvmSendError`
    and the preview types in `SendPreviewTypes.swift`.
- **Speed Up and Cancel drafts come from core**
  (`replacementDraft(transactionID:cancel:)`): wallet, holding, destination,
  amount, nonce and bumped fees arrive filled (before: the app fetched the nonce
  and bumped fees itself).
- **Self-send confirmation is core's plan** (`selfSendConfirmation`), replacing
  the Swift plan builder.
- **Price alerts are core commands** (`AppState.editPriceAlert`;
  `PriceAlertsView.swift`): add, toggle and remove send `StateCommand`s; core
  rejects duplicates and keeps sub-cent targets, and the rejection is shown on
  the form (before: Swift checked duplicates and wrote the list).
- **Large-movement notifications are evaluated by core**
  (`MaintenanceStore.swift` `notifyPortfolioMovement`,
  `evaluatePortfolioMovement(appIsActive:)`; before: Swift compared portfolio
  totals and kept a baseline).
- **Staking is informational only** (`StakingView.swift`,
  `StakingViewModel.swift`; `StakingBridge.swift`, `StakingTypes.swift`
  deleted): the Actions section and the delegate, manage and claim flows are
  removed; validators load through `WalletServiceBridge.fetchStakingValidators`,
  and the page says it does not sign or submit staking transactions.
- **Every bridge call waits for core storage to open**
  (`WalletServiceBridge.readyService`): an open failure refuses the call and can
  be retried, instead of writing to an in-memory store; the bridge registers the
  Keychain secret store when it creates the service.
- **Receive address errors are shown** (`AppState+ReceiveFlow.swift`
  `receiveAddressError`): no address, or a failed request, is reported instead
  of an empty field; a superseded request is ignored.
- **Transaction rows name the network they happened on**
  (`displayChainTitle(for:)` uses the record's chain, not the wallet's current
  network).
- **Transaction artwork is drawn by deployment id**
  (`TransactionRecord.artworkName`, `coreDeploymentIconAssetName`).
- **Removed Swift writes to core's stores**: `recordWallets`, `clearAllWallets`,
  `recordTransactions`, `removeTransactions`, `clearAllTransactions`,
  `mergeAdoptedProjection`; launch reload adopts what core stored.
- **`scripts/unreachable-exports.sh` counts only calls**: declarations and
  comments are stripped before searching Swift and CLI sources for each export.
- **Unused import-flow titles and address-format strings removed**
  (`ImportFlowContent`, `CommonContent`).
- Tests: 8 new, 5 removed
  - Storage 2: a failed open writing in memory or not retryable; a cold bridge
    returning an imported wallet before it is persisted with its secret.
  - Core-owned flows 3: a preview for a missing wallet; portfolio movement,
    unsupported staking and a missing wallet's receive address not refused;
    price alerts losing sub-cent targets or accepting duplicates.
  - History title 1: a record's network title following the current network
    selection.
  - Artwork 2: catalog token identities and held deployments not loading their
    own artwork (replacing two symbol-based artwork tests).
  - Removed with the code they covered: projection adoption, the EVM-only
    preview test and the secret-callback import test.
- Total: 54 .swift files changed (3 deleted), +519 −2279 lines; data and config
  files: `resources/strings/` (11), `scripts/` (1); test functions 84 → 87.

## Beta 140: Key holdings by deployment id, unify history refresh

- **History refresh is one core call over a scope** (new
  `AppState+History.swift`;
  `WalletServiceBridge.refreshHistory(scope:loadMore:interval:)`;
  `StoreHistoryRefresh.swift` and `ChainRefreshDescriptors.swift` deleted)
  - Scheduled, per-chain, per-wallet "Load more" and diagnostics refreshes all
    pass a `HistoryRefreshScope`; core decides which chains are due and returns
    per-chain outcomes, and the app marks chains degraded or healthy and records
    diagnostics rows.
  - Removed: the per-family refresh functions (`refreshBitcoinTransactions`,
    `refreshMultiAddressUTXOTransactions`, `refreshEVMTokenTransactions`,
    `refreshNormalizedChainTransactions`), the per-chain descriptor table, and
    the bridge's history plan and cursor calls.
- **Reset is one core call** (`StoreLifecycleReset.swift`;
  `resetData(scopes:)`): the app waits for queued wallet and contact writes,
  then adopts the state and plan core returns (before: a sequence of
  Swift-driven cleanup steps).
- **Receive and owned addresses come from core for every chain**
  (`receiveAddress(walletID:chainId:reserve:)`, replacing `utxoReceiveAddress`;
  `discoverChainAddresses(chainId:)` per chain with per-wallet errors): receive
  and change index reservation, owned-address registration, live
  receive-address activation and `syncChainOwnedAddressManagementState` are
  removed from Swift.
- **Holdings, prices and dashboard pins are keyed by deployment id, not symbol**
  (`CoreModels.swift` `holdingKey` is the holding's id, e.g.
  `bitcoin-testnet-4:native`; `TransactionRecord.deploymentID`;
  `DashboardStore.swift`)
  - Pinned dashboard assets are core's `pinnedDashboardTokenIds` setting; asset
    groups and pin options are computed by core without the app passing prices.
  - Amount precision is looked up by deployment id
    (`formattedAssetAmount(_:symbol:deploymentID:)`); wiki entries are keyed by
    token id.
  - Chain icons use `network:<id>` identifiers; `WalletChainID` resolves through
    core and a ticker such as "ETH" no longer selects a network.
- **Testnets are never priced** (`coreUnpricedChainNames()`).
- **Price alerts are evaluated by core against its stored quotes**
  (`evaluatePriceAlerts()` with no arguments).
- **Endpoints come from core's catalog** (`WalletService.newCatalog()`): the
  bridge's endpoint payload builders and the Etherscan API key hand-off are
  removed.
- **Send affordability says when the fee cannot be estimated**
  (`sendAffordabilityMessage` `.unavailable` → "Unable to estimate network
  fee.").
- **Legacy storage names and Swift reset helpers removed**: Keychain account
  names `wallets.snapshot` and `wallets.core.snapshot.v1`, defaults keys for
  logs, keypool, owned-address map and sync state, `deleteWalletSecrets` and
  `clearAllWalletsDetached`.
- Tests: 1 new
  - Core-owned operations 1: history refresh, price alerts, address discovery,
    receive address for a missing wallet and reset failing across the async
    binding.
  - Existing tests updated to the deployment-id keys; `WalletChainID("ETH")`
    must not resolve.
- Total: 40 .swift files changed (1 new, 2 deleted), +306 −1384 lines; data and
  config files: none; test functions 83 → 84.

## Beta 139: Delegate pending-transaction maintenance to core

- **Pending-transaction maintenance is one core call**
  (`AppState+ReceiveFlow.swift`;
  `WalletServiceBridge.refreshPendingTransactions`, replacing
  `pendingMaintenanceChains`): core returns the chains with work, the status
  changes and per-chain failures, which are logged; core also prunes status
  trackers on its sweep (`pruneStatusTrackers` removed from reset).
- **A manual status recheck is done by core** (`AppState+SendFlow.swift`
  `retryUTXOTransactionStatus`; `recheckTransactionStatus(id:)`, replacing
  `resetStatusTracker`): core validates the transaction, rechecks it and commits
  the result; a missing transaction reports "Transaction not found" (before:
  Swift reset the tracker and re-polled the chain).
- **Chain refresh descriptors lose their pending-only hook**
  (`ChainRefreshDescriptors.swift` `executePendingOnly` removed): pending
  refresh goes through the core call.
- **Bitcoin account xpub derivation calls core's free function**
  (`deriveBitcoinAccountXpubTyped`), without a service.
- Tests: 2 new
  - Pending maintenance 2: the owned maintenance call failing across the async
    bridge; a recheck of a missing transaction reported as success.
- Total: 7 .swift files changed, +69 −76 lines; data and config files: none;
  test functions 81 → 83.

## Beta 138: Adopt core projections for wallets, balances and prices

- **Wallet changes are core commands; the app adopts the committed projection**
  (`AppState+CoreStateStore.swift` `changeWallet`, `removeWallet`;
  `AppState+ReceiveFlow.swift` `renameWallet`)
  - Rename, remove and portfolio inclusion send `StateCommand`s in order and
    re-read the stored wallets (before: the app wrote whole wallet records back,
    `updateWalletDetached`, `updateWalletsIfPresent`).
  - Deleting a wallet is the one `removeWallet` command (before: the app also
    deleted its secrets, relational data, transactions and keypool itself); when
    core refuses, the error is shown and the app's local cleanup does not run.
  - Import stores the seed or private key through core's registered secret store
    before the wallet is returned (`storeWalletSeedPhrase`,
    `storeWalletPrivateKey` and the per-wallet keypool and relational-data
    deletes removed from the bridge).
- **Balance refresh only reads back what core committed**
  (`AppState+BalanceRefresh.swift`): the Swift batch that applied balance
  summaries to holdings and `refreshKnownTokenBalances` are deleted; a read that
  overlaps a user change is discarded.
- **Prices and fiat rates are refreshed, stored and timestamped by core**
  (`AppState+PricingFiat.swift` `applyQuoteProjection`; `refreshOwnedPrices`,
  `refreshOwnedFiatRates`)
  - Core chooses which coins to price; a response older than the projected one
    is ignored, and fetch errors are shown (`quoteRefreshError`,
    `fiatRatesRefreshError`).
  - Removed: the `pricing.livePrices.v1` store, the six-hour fiat interval and
    60-second backoff in Swift, and `priceRequestCoins`.
- **Diagnostics state and operational logs moved into core**
  (`WalletDiagnosticsState.swift`; `diagnosticState`, `applyDiagnosticCommand`)
  - Degraded chains, last good sync and the log are core's `DiagnosticState`,
    changed through queued `DiagnosticCommand`s (append, healthy, synced,
    degraded, clear, reset); a write failure is kept in `persistenceError`.
  - Removed: the `chain.sync.state.v1` and `operational.logs.v1` keys and their
    debounced persistence.
- **Endpoint probes for every chain run in core** (`probeChainEndpoints`):
  Bitcoin and Monero use the catalog path too; the Swift HTTP and JSON-RPC
  probes are removed.
- **Funds Finder scans through core in batches** (`AppState+FundsFinder.swift`,
  `beginFundsScan`): progress, hits and errors come from `FundsScan.nextBatch`
  (before: Swift checked each candidate).
- **EVM send preview is built by core from the wallet and holding**
  (`previewOwnedEvmSend`, replacing `fetchEvmSendPreviewTyped`); a stale
  response for changed input is dropped.
- **Rebroadcast and pending-send records are core's**
  (`rebroadcastTransaction(id:)`; `rebroadcastSignedTransaction`,
  `recordPendingSentTransaction`, `decoratePendingSendTransaction` removed):
  after a send the app re-reads the projection to find the new record.
- **Pending-maintenance chains come from core** (`pendingMaintenanceChains`).
- **Built-in token list removed from Swift** (`StaticContentCatalog.swift`
  `TokenPreferenceEntry.builtIn`).
- **Wiki pages drop the rotating 3D coin** (`WikiCoinViews.swift`
  `WikiRotatingCoin`; chain and coin pages show a 52 pt badge instead of 38 pt
  beside a rotating coin).
- **Run action in the shared scheme builds Release** (`Spectra.xcscheme`
  LaunchAction `Debug` → `Release`).
- Tests: 1 new
  - Import 1: an imported wallet returned before its secret was stored, or its
    secret kept after removal.
  - The EVM preview test now guards a preview built for a missing wallet.
- Total: 26 .swift files changed, +296 −1313 lines; data and config files:
  `Spectra.xcodeproj/xcshareddata/xcschemes/Spectra.xcscheme`; test
  functions 80 → 81.

## Beta 137: Make send flow four steps, add design tokens

- **Send flow is four steps with inline checks** (`SendFlowViews.swift`; new
  `SendNetworkStep.swift`, `SendConfirmationStep.swift`;
  `SendPrimarySectionsView.swift`)
  - Steps are From, Recipient, Amount, Confirm with a "Step N of 4" progress
    bar; the fee and per-chain network options moved from their own step into
    the confirmation page.
  - The recipient is checked by core 350 ms after typing, showing "Checking
    recipient...", a verified label, or an error with Retry; Next waits for it.
  - Amount shortcuts are 10%, 50% and MAX of the fee-adjusted maximum core
    quotes (`sendAmountShortcut`, `quotedSendAmount`), enabled only when the
    quote matches the current input; an amount beyond the asset's precision is
    refused (`sendAmountIsValid`).
  - Confirm requires a current quote for the entered amount; a provisional quote
    can load before an amount is typed (`sendPreviewAmountInput`).
- **An ENS-resolved recipient must still match the address the user reviewed**
  (`AppState.reviewedSendDestination`;
  `resolveSendDestination(expectedAddress:)` calls core's
  `verifySendDestination`): a send whose name now resolves elsewhere is refused
  with "Review the resolved recipient address before sending."
- **Tracked-token edits are core commands** (`AppState.swift`
  `addCustomTokenPreference`, `setTokenPreferencesEnabled`,
  `removeCustomTokenPreference`, `updateCustomTokenPreferenceDecimals`;
  `AddCustomTokenView.swift`)
  - `tokenPreferences` is a read-only projection; tokens are addressed by chain
    and contract, and core's refusal reason (invalid contract for the chain,
    duplicate, more than 30 decimals, built-in token and others) is shown beside
    the form.
  - Removed: the Swift symbol, contract and duplicate checks, the seven-arm
    contract switch that assumed EVM by default, the `0…30` decimals clamp and
    `commitTokenPreferences`. Reset sends `resetTokenPreferences` to core.
- **Owned-address lookups distinguish failure from empty**
  (`AppState+SendFlow.swift` `knownUTXOAddresses`, `discoverUTXOAddresses`;
  `AppState+OperationalTelemetry.swift`)
  - A failed lookup returns `nil` and is logged; the Dogecoin self-send guard
    then asks the user rather than letting the send through.
  - A wallet whose discovery fails keeps its previous addresses; a failed
    owned-address registration is logged instead of dropped.
- **A network switch drops the chain's keypool and owned addresses in one core
  call** (`WalletServiceBridge.resetChainDerivationState`, replacing two
  separate deletes); failure is logged.
- **Secret-store registration is awaited at launch and its failure shown**
  (`SecureStores.swift` `registerWithBridge() async throws`,
  `AppState.secretStoreRegistrationError`, `DashboardStore.swift` "Secure
  Storage Unavailable" notice; before: a detached task with the error
  swallowed).
- **Reset steps run to completion and log failures**
  (`StoreLifecycleReset.swift` `runResetStep`; before: detached `try?` tasks).
- **Contact edits are applied in order** (`enqueueAddressBookCommand`): a read
  started before a write can no longer bring back removed contacts.
- **Swift derivation layer deleted** (`WalletDerivation.swift`,
  `WalletRustDerivationBridge.swift`), with per-chain balance-service enums and
  known-token tables for Solana, NEAR, Aptos, Sui and TON (`ChainTypes.swift`),
  history pagination helpers and other dead types.
- **History pages on demand, retries failed reads and rechecks pending rows**
  (`HistoryView.swift`)
  - Rows load 20 at a time with "Load more" (before: pages of 10 with
    prefetch).
  - A read error shows "Unable to load history" with Retry.
  - A pending or failed row with status recheck support gets a Recheck button.
- **Dashboard empty state has an Add Wallet button** (`DashboardViews.swift`).
- **The dashboard's Assets/Wallets picker moved into the header**
  (`DashboardViews.swift`).
- **The "Asset Hub" card on the asset detail page is removed**
  (`DashboardViews.swift`).
- **Receive screen warns to receive only on the shown network**
  (`ReceiveFlowViews.swift`), with the actions in a bottom bar.
- **Wallet setup page wording comes from one exhaustive switch**
  (`SetupFlow.swift` `WalletSetupPage.copy(_:mode:)`; secret step split into
  `WalletSecretStep.swift`): replaces two if-chains with three unreachable
  branches.
- **Corner radii and glass tints are named design tokens, checked by a
  script** (new `SpectraLayout.swift`, `scripts/check-design-tokens.sh`,
  `make check-ui`): seven named radii and two glass tints; the script fails a
  view that writes a numeric radius or white glass tint.
- **Copy notices use `SpectraTransientNotice`** (new
  `SpectraTransientNotice.swift`).
- **Shimmer and step transitions respect Reduce Motion**
  (`ViewExtensions.swift`, `SendFlowViews.swift`).
- **Haptic generators are reused and prepared** (`ViewExtensions.swift`).
- Tests: 14 new
  - Token preferences 4: a contract judged by the wrong chain family; an
    impossible precision clamped instead of refused; a built-in token removed;
    untracking deleting the row.
  - Setup page copy 5: a page with a blank title or subtitle in some mode; the
    secret page naming the wrong secret; editing falling through to the
    chain-picker title.
  - Send destination 3: an invalid TON checksum or test-only flag accepted;
    unopened storage polled as no pending transactions; a changed destination
    sent without a new review.
  - Send amount 1: a fee-adjusted shortcut not floored, or an overflow amount
    parsed.
  - Address book 1: an older read resurrecting removed contacts.
- Docs: `docs/iosUI.md` "Cards" tint steps and the radius table, now named
  tokens, plus the check script.
- Total: 55 .swift files changed (7 new, 2 deleted), +2514 −2096 lines; data and
  config files: `Makefile`, `resources/strings/RuntimeStrings.en.json`,
  `resources/strings/RuntimeStrings.zh-Hans.json`,
  `resources/strings/RuntimeStrings.zh-Hant.json`,
  `scripts/check-design-tokens.sh`; test functions 66 → 80.

## Beta 136: Resolve send destinations through core, ENS included

- **Send destinations are resolved by core, ENS included**
  (`AppState+SendFlow.swift` `resolveSendDestination`;
  `WalletServiceBridge.resolveSendDestination`;
  `AppState.cachedResolvedENSAddresses`, `isENSNameCandidate`,
  `resolveEVMRecipientAddress` removed)
  - Which chains resolve a name is core's `Chain::resolves_ens_names`, and the
    resolved-name cache is core's (before: `chainName == "Ethereum"` in three
    Swift call sites and a Swift cache).
  - The preview, the submit path and the destination probe all go through the
    one call; input core refuses clears the probe.
- **The destination risk probe names the wallet and holding; core identifies the
  asset** (`sendDestinationRisk(walletID:holdingKey:destination:)`): an asset
  core cannot identify is an error (before: the composer passed a token
  descriptor and showed nothing when it could not build one).
- **EVM send preview assembles the typed amount string**
  (`AppState+SendPreview.swift`; before: a `Double` was passed, so 1.1 assembled
  1100000000000000089 wei while the send signed 1100000000000000000).
- **NEAR token sends check core's gas reserve** (`AppState+SendExecution.swift`,
  `preflight.tokenSendGasReserve`; before: `0.001` NEAR hardcoded); Tron, Solana
  and NEAR gas balances are read by the chain's gas symbol from the catalog.
- **Receive address source is core's three-way rule**
  (`CachedCoreHelpers.receiveAddressSource`, replacing the 25-variant
  `receiveAddressResolver`): Bitcoin reads its stored account address, Dogecoin
  resolves none of its own, every other chain reads its stored address; the
  watch-address flag now reads the shown chain's address (before: always
  Dogecoin's). `dogecoinAddress` removed.
- **Token registry settings filter offers every hosting chain**
  (`TokenRegistrySettingsView.swift`): the filter is `TokenHostingChain?`
  (before: a Swift enum of 18 of the 28 chains).
- **Custom token contract validation accepts any EVM chain the registry marks**
  (`AppState.swift`, `addressValidationKind == "evm"`; before: twelve EVM chains
  hand-listed).
- **Dashboard default pinned assets come from core** (`DashboardStore.swift`,
  `dashboardDefaultPinnedAssets()`; before: `["BTC", "ETH", "USDT", "USDC"]` in
  Swift).
- **Price requests no longer carry a symbol** (`AppState+PricingFiat.swift`,
  `PriceRequestCoin(holdingKey:coinGeckoId:)`).
- **Icons `usat`, `usdt0`, `xaut0` added**
  (`app/Assets.xcassets/crypto/`).
- Tests: 5 new
  - Send destination 5: a typed address not normalized; an ENS name accepted off
    Ethereum; an empty field resolved to nothing; a risk probe for an unknown
    holding probing something else; an address from another family accepted.
  - The artwork test now fails a token or chain whose named mark does not load
    (before: tokens without artwork failed or passed alike).
- Total: 14 .swift files changed (1 new), +230 −179 lines; data and config
  files: `app/Assets.xcassets/` (6); test functions 61 → 66.

## Beta 135: Check seed phrases via core

- **Seed-phrase checking moved into core** (`WalletImportDraft.swift`
  `seedPhraseVerdict`, `coreCheckSeedPhrase`; `WalletSetupViews.swift`): the
  import grid reads one `SeedPhraseVerdict` from core with the words, invalid
  words, checksum, error and length warning (before: Swift's
  `WalletImportDraftValidation`, the `BIP39WordList` loader and
  `rustValidateMnemonic`).
- **Private-key import no longer derives an address in Swift**
  (`AppState+ReceiveFlow.swift`; `derivePrivateKeyImportAddress` and
  `WalletRustDerivationBridge.deriveFromPrivateKey` removed): the key's shape is
  checked on the form, and core derives from the secret at commit and refuses a
  key that derives nothing.
- **A failed history read is shown instead of read as empty**
  (`Store+Formatting.swift`, `StoreLifecycleReset.swift`, `HistoryView.swift`,
  `AppState.historyReadError`)
  - `normalizedHistory`, `earliestTransactionDates`,
    `activeWalletTransactionIDs` and `replaceableSends` throw across the bridge
    (before: an unopened store answered an empty list).
  - On failure the History screen shows "Unable to read transaction history.
    Existing records have been kept." and the existing records stay.
- **Send destination check says when an address's activity could not be
  verified** (`AppState+SendFlow.swift`): a failed risk probe shows "Unable to
  verify this address's activity. Try again later." (before: nothing).
- **Crypto icon `berausd` added** (`app/Assets.xcassets/crypto/`).
- Tests: 1 new
  - History bridge 1: an unopened history store returning an empty success.
- Total: 12 .swift files changed, +109 −218 lines; data and config files:
  `app/Assets.xcassets/` (2), `resources/strings/` (3); test functions 60 →
  61.

## Beta 134: Send tokens with core's resolved contract and decimals

- **Token sends use the contract and decimals core resolved**
  (`AppState+SendExecution.swift`; `AppState.solanaKnownTokens` removed)
  - Tron: decimals come from core's preflight (before: six hardcoded for every
    Tron token, wrong for the four 18-decimal tokens in the catalog).
  - Solana: the mint comes from core (before: a Swift token map that included
    disabled tokens, so a turned-off token could still be sent).
  - NEAR: a token core cannot resolve is refused (before: a Swift lookup fell
    back to six decimals).
- **A send on a chain that computes its own fee no longer needs a loaded
  preview** (`AppState+SendExecution.swift`): Stellar, XRP and Internet Computer
  were refused whenever no fee estimate had loaded; Internet Computer's separate
  arm that skipped the check is gone.
- **Litecoin MWEB peg-in output is priced by core's preview**
  (`fetchUtxoFeePreviewTyped(destinationAddress:)`): the extra-output arithmetic
  in Swift is removed.
- **Tron send preview follows core's asset routing**
  (`sendAssetRouting(...).previewKind == "tron"`; before: `TRX || USDT` written
  out in Swift).
- **Import passes no wallet ids; core mints them**
  (`AppState+ReceiveFlow.swift`, `plannedWalletIds: []`): the app no longer
  predicts the number of wallets a watch-only import creates, and no longer
  fills both EVM address slots itself.
- **String content lookup tries only the flat file name**
  (`StaticContentCatalog.swift`; before: three path shapes, of which only the
  flat one existed in the bundle).
- Total: 6 .swift files changed, +102 −168 lines; data and config files: none;
  test functions unchanged at 60.

## Beta 133: Use core history refresh

- **Pending-transaction polling moved into core**
  (`AppState+DiagnosticsEndpoints.swift`, `AppState+OperationalTelemetry.swift`
  `applyPendingStatusChanges`; `WalletServiceBridge.pollPendingTransactions`)
  - The app now calls core's `poll_pending_transactions` per chain and receives
    only what changed; the three Swift poll loops (UTXO status, address history,
    EVM receipt), the backoff questions to core and
    `PendingTransactionStatusResolution` are deleted.
  - The app keeps the localized operational event and the notification for each
    change.
- **Bitcoin and UTXO-chain history refresh moved into core**
  (`StoreHistoryRefresh.swift`; `WalletServiceBridge.refreshBitcoinHistory`,
  `refreshUTXOChainHistory`)
  - Bitcoin: the Swift xpub derivation from the Keychain seed (by cutting the
    account path out of the derivation path), stored-address and stored-xpub
    fallbacks, and `BitcoinHistoryPage` are replaced by
    `refresh_bitcoin_history`.
  - Other UTXO chains: per-address fetching, aggregation and merging are
    replaced by `refresh_utxo_chain_history` over core's keypool addresses.
- **Bitcoin history diagnostics run the real refresh**
  (`runBitcoinXpubHistoryDiagnostics`): the rows are the refresh's own report,
  the fetched page is merged instead of discarded, and the run is bounded at 20
  seconds (before: a second copy of the source selection fetched a page per
  wallet and threw it away).
- **Bitcoin and UTXO send previews are priced on the wallet's network**
  (`AppState+SendPreview.swift`;
  `fetchBitcoinHdSendPreviewTyped(chainId:xpub:)`): the chain id is resolved
  from the wallet (before: the family's mainnet was passed in, so a testnet send
  would read its balance and fee against mainnet).
- Total: 6 .swift files changed, +153 −447 lines; test functions unchanged at 60.

## Beta 132: Offer Speed Up and Cancel on EVM chains

- **Speed Up and Cancel are offered on every EVM chain, from core's list of
  replaceable sends** (`AppState+SendFlow.swift`
  `replaceableSendForSelectedWallet`, `prepareReplacementContext`,
  `openReplacementComposer`; `WalletServiceBridge.replaceableSends`;
  `SendFlowViews.swift`, `TransactionDetailView.swift`)
  - Which pending sends can be replaced now comes from core's
    `replaceable_sends`, adopted into `AppState.replaceableSends` with the
    transaction projection (before: two Swift filters over the projection that
    matched only the chain named "Ethereum", so a pending Arbitrum or Base send
    offered neither action).
  - The replacement composer moves to the pending send's own chain and its gas
    asset, and refuses with a message when the wallet has no gas holding there
    (before: it always moved to Ethereum).
  - A pending token transfer can be cancelled but not sped up (before: Speed Up
    composed a native transfer of the token's amount, e.g. 100 ETH for a 100
    USDC send).
  - The replacement fee is the chain's live EIP-1559 estimate, bumped; the fixed
    Ethereum defaults apply only when no estimate loads.
  - Strings and the detail card name the chain ("%@ Mempool Actions") instead of
    Ethereum.
- **Custom EIP-1559 fees and a manual nonce apply on every EVM chain**
  (`AppState+SendFlow.swift`; `useCustomEthereumFees` → `useCustomEvmFees`,
  `ethereumManualNonce` → `evmManualNonce` and related): typed fees and nonce
  are cleared when the selection leaves the EVM family (before: they were
  parsed only for the chain named "Ethereum", so on the other 22 EVM chains
  they were shown as applied and dropped).
- **Addresses are read from what core stored at import, not re-derived from the
  seed** (`AppState+AddressResolution.swift` `resolvedAddress(for:chainName:)`)
  - The per-chain descriptor table and resolvers (`resolvedEVMAddress`,
    `resolvedTronAddress`, `resolvedCardanoAddress`, `resolvedMoneroAddress` and
    others) are gone; the address is the one core stored for the wallet's
    network slot, with the EVM family sharing Ethereum's slot.
  - A wallet answers only for chains it was imported for (before: any chain in
    the catalog was derived from its seed), and a password-sealed wallet on a
    testnet shows its testnet address (before: the mainnet one).
- **Balance refresh entries are built by core**
  (`AppState+BalanceRefresh.swift`; `WalletServiceBridge.syncRefreshEntries`
  replaces `setRefreshEntriesTyped`): the app no longer resolves addresses and
  hands over `(chain, wallet, address)` triples, so a sealed wallet is no longer
  dropped from refresh.
- **History refresh is planned, fetched and merged by core**
  (`StoreHistoryRefresh.swift`; `WalletServiceBridge.refreshChainHistory`,
  `refreshEVMChainHistory`): the Swift planning, address grouping, paging,
  record building and merging are deleted, and the app keeps the
  degraded-chain banner and the EVM diagnostics rows.
- **Diagnostics run through one generic path per chain**
  (`AppState+DiagnosticsEndpoints.swift` `runHistoryDiagnostics(for:)`,
  `runEndpointDiagnostics`; `AdvancedSettingsView.swift`)
  - The eight-row `chainDiagDescriptors` table and per-chain endpoint functions
    (Ethereum, BNB, NEAR, Polkadot) are removed; Bitcoin keeps its xpub history
    read, Bitcoin and Monero their own endpoint probes.
  - "Run All" iterates `Chain.mainnets` (before: a hand-written list of 22 calls
    that missed Base, Polygon, Zcash, Kaspa, Dash, Decred, Bitcoin SV, Bitcoin
    Gold, Dogecoin, Sei and newer rollups).
- **Chain self-tests are offered on every chain's diagnostics screen**
  (`AppState+SendFlow.swift` `runSelfTests(for:)`, `DiagnosticsViews.swift`):
  core's offline suite runs for any chain, plus an RPC identity probe on EVM
  chains; `runEthereumSelfTests` and its JSON-shape and portfolio probes are
  removed (before: the button sat in the UTXO block, with a separate Ethereum
  button).
- **Keypool reads throw instead of defaulting**
  (`WalletServiceBridge.keypoolState`, `AppState.keypoolState`,
  `chainKeypoolDiagnostics`): an invalid baseline is shown as an error on the
  diagnostics screen rather than becoming index zero.
- **Tor settings and fiat rates moved into core** (`AppState.swift`,
  `Store+Settings.swift`, `AppState+PricingFiat.swift`,
  `PersistenceStore.swift`)
  - Tor on/off, custom proxy, proxy address and kill switch are core settings
    pushed and adopted like the others (before: `UserDefaults` keys `tor.*`);
    core validates the SOCKS5 address and enforces the kill switch.
  - Fiat rates are fetched, merged and stored by core
    (`refreshFiatRatesViaRust`) and adopted from core state; the SQLite key
    `pricing.fiatRatesFromUSD.v1` is no longer read.
- **Unused views removed** (`WalletSetupViews.swift` `primaryActionButton`,
  `privateKeyImportSection`; `ReceiveFlowViews.swift`
  `receiveAddressPlaceholder`; `AppState.storedPrivateKey`).
- Tests: 6 new, 1 removed
  - Replaceable sends 3: a non-EVM or non-pending row offered for replacement; a
    token transfer offered Speed Up.
  - Address resolution 1: a wallet answering for chains it was not imported for.
  - Bridge errors 2: an invalid keypool baseline read as index zero; an EVM
    preview with no endpoints returning defaults.
  - Removed: the diagnostics run-descriptor table test, with the table.
- Total: 27 .swift files changed (1 new), +640 −1083 lines; data and config
  files: `resources/strings/RuntimeStrings.en.json`,
  `resources/strings/RuntimeStrings.zh-Hans.json`,
  `resources/strings/RuntimeStrings.zh-Hant.json`; test functions 55 → 60.

## Beta 131: Name the wallet in send requests

- **A send names its wallet; core reads the keys, derivation path and source
  address** (`app/AppState+SendExecution.swift`; `SendExecutionRequest`
  carries `walletId` and `password` in place of `chainName`, `derivationPath`,
  `seedPhrase`, `privateKeyHex`, `fromAddress` and `derivationOverrides`)
  - Every send arm (ICP, Bitcoin, Dogecoin, Tron, Solana, NEAR, EVM and the
    shared plain-shape path) stops reading the seed phrase or private key from
    the Keychain and stops resolving the source address and derivation path in
    Swift.
  - The app-side refusals that went with that ("This wallet's seed phrase is
    unavailable.", "Unable to resolve this wallet's … address") are removed;
    core refuses instead.
- Tests: 1 new
  - Send request 1: a send for a wallet core does not hold reaching the secret
    store or the network.
- Total: 2 .swift files changed, +41 −120 lines; data and config files: none;
  test functions 54 → 55.

## Beta 130: Send typed amount string only, validate EVM nonce

- **A send request carries the typed amount string only**
  (`app/AppState+SendExecution.swift`, `AppState+SendFlow.swift`,
  `AppState+SendPreview.swift`; the `amount: Double` argument is removed from
  every send call)
- **A manual EVM nonce is parsed by core, and an invalid one stops the send**
  (core `parseEvmNonce`, `EvmNonceError`; `AppState.explicitEthereumNonce` now
  throws)
  - Before: an invalid manual nonce made `explicitEthereumNonce` return nil, so
    the send went ahead with the automatic nonce.
  - The three validation messages (empty, not a non-negative integer, too large)
    map from `EvmNonceError` (before: from `coreEthereumManualNonceValidation`
    codes).
- Tests: 3 new
  - EVM nonce 2: a large nonce truncated to 32 bits across the binding; an
    invalid manual nonce silently replaced by the automatic one.
  - Send amount 1: an amount with too many decimals, a negative, NaN or
    non-ASCII digits reaching signing material.
- Total: 5 .swift files changed (2 new), +70 −21 lines; data and config files:
  none; test functions 51 → 54.

## Beta 129: Parse custom EVM fees via core

- **Custom EIP-1559 fees are parsed by core with typed refusals**
  (`app/Send/AppState+SendFlow.swift` `parsedCustomEthereumFees`; core
  `parseEvmCustomFees`, `EvmCustomFeeError`; before:
  `coreEthereumCustomFeeValidation` returned a code and Swift parsed the two
  gwei fields with `Double(...)` itself)
- **Token colours come from the built-in token catalog**
  (`app/Models/RegistryModels.swift`, core `listAllBuiltinTokens`;
  `TokenVisualRegistryEntry` removed); a native chain colour still wins for a
  shared symbol.
- **Unused code and copy removed**: `app/LoadingTaskRegistry.swift`,
  `LocalizationCatalogReferenceKeeper`, and six keys across `CommonContent`,
  `DiagnosticsContent`, `DonationsContent` and `ImportFlowContent` in every
  locale (`rpcErrorFormat`, `crossChainSectionTitle`, `heroTitle` and three
  import-flow descriptions).
- Tests: 4 new
  - EVM custom fees 2: parsed fees changing across the binding; a fee refusal
    arriving as an untyped error.
  - Presentation catalog 2: coin colours bypassing the catalog or missing an
    untrimmed/lowercase symbol; bundled copy failing to decode in a locale.
- Total: 6 .swift files changed (2 new, 1 deleted), +87 −125 lines; data and
  config files: `resources/strings/` (16); test functions 47 → 51.

## Beta 128: Add buy-crypto provider list and pin Swift packages

- **"Where can I buy crypto?" lists on-ramps and exchanges from one file** (new
  `resources/BuyProviders.json`, `app/Settings/BuyCryptoHelpView.swift`,
  `StaticContentCatalog.swift`)
  - Five on-ramps (Banxa, MoonPay, Onramper, Ramp Network, Transak) and fourteen
    exchanges, alphabetical (before: four on-ramps whose URLs sat in
    `AppLinks.json` and names/descriptions in `SettingsContent`).
  - New copy explains the two kinds: on-ramps send to an address you enter,
    exchanges hold funds until you withdraw; Spectra takes no fee
    (`buyOnrampNote`, `buyExchangeNote`, `buyListingNote`; per-provider
    descriptions removed).
  - The rows are built once per process; before, each settings re-render minted
    new row ids and a tapped link could be torn down before it fired.
- **Swift package versions are pinned in the repository**
  (`Spectra.xcodeproj/project.xcworkspace/xcshareddata/swiftpm/Package.resolved`:
  KeychainAccess 4.2.2, swift-collections 1.4.1); `.gitignore` shortened.
- Docs: `README.md` rewritten (product direction; development pointers to
  PLAN.md, ARCHITECTURE.md, FFI-BOUNDARY.md, iosUI.md); `docs/iosUI.md`
  condensed ("Examples in the app", "Additional constraints").
- Total: 2 .swift files changed, +69 −48 lines; data and config files:
  `resources/strings/` (4), `resources/` (2), `.gitignore`,
  `Spectra.xcodeproj/` (1); test functions unchanged at 47.

## Beta 127: Resolve coin artwork by symbol, share broadcast routine

- **Coin artwork is resolved by core from the coin's own symbol**
  (`app/Components/ImageRendering.swift` `CoinBadge`, core `coreIconAssetName`;
  `RegistryModels.swift` drops the native-icon and token-fragment tables)
  - A coin held off its home chain now draws its mark (before: 31 of the wiki's
    66 coins, and ETH on its nine rollups, drew a letter).
  - USDB artwork added (`app/Assets.xcassets/crypto/usdb.imageset`).
- **Sends share one broadcast routine** (`app/AppState+SendExecution.swift`)
  - The concurrent-send check and the in-flight flag are set with no suspension
    between them (before: two sends on one chain could both pass the check).
  - A Dogecoin send now applies its verification status and refreshes the
    balance after broadcast (before: the balance stayed stale until the next
    scheduled refresh).
  - After a send on a UTXO testnet (Bitcoin Testnet, Testnet4, Signet, Litecoin,
    Bitcoin Cash, Bitcoin SV and Dogecoin testnets) the pending poll runs, as on
    mainnet (before: a history refresh).
- Tests: 5 new
  - Coin artwork 5: a coin on a chain other than its home drawing a letter; a
    held token and its wiki row drawing different marks; a wiki face whose mark
    does not load; a chain badge no longer drawing the chain; an unknown coin
    not falling back to its letter.
- Docs: `docs/iosUI.md` path to `app/Components/ViewExtensions.swift`.
- Total: 24 .swift files changed (1 new), +354 −322 lines; data and config
  files: `app/Assets.xcassets/crypto/usdb.imageset/Contents.json`,
  `app/Assets.xcassets/crypto/usdb.imageset/usdb.svg`; test functions 42 → 47.

## Beta 126: Describe catalog endpoints and handle Bittensor previews

- **Endpoint settings say what each catalog endpoint is**
  (`app/Settings/EndpointsViews.swift` `endpointRow`,
  `AppEndpointDirectory.tagSummary`, core `appCoreEndpointTag`): a line under
  each URL such as "Node · Balance · Fees · Broadcast"; a user-typed endpoint
  shows the URL alone. 11 kind and capability strings added in each locale.
- **Bittensor send previews are handled** (`AppState+SendRouting.swift`,
  `SendPreviewTypes.swift`: `bittensor` case in the preview kind and fee
  accessors).
- **Unused members removed** across `AppState.swift`, `CoreModels.swift`,
  `ChainTypes.swift`, `StorePersistenceNormalization.swift` and others
  (maintenance interval constants, `accentMarks`, `primaryAddress`, known SPL
  token metadata, Monero backend defaults keys, `deriveSeedPhraseAddress`).
- Total: 13 .swift files changed, +31 −113 lines; data and config files:
  `resources/strings/RuntimeStrings.en.json`,
  `resources/strings/RuntimeStrings.zh-Hans.json`,
  `resources/strings/RuntimeStrings.zh-Hant.json`; test functions unchanged at
  42.

## Beta 125: Seal seed with wallet password, word send affordability

- **EVM pending sends are polled by transaction receipt in core**
  (`app/AppState+DiagnosticsEndpoints.swift`, `WalletServiceBridge.swift`)
  - A mined-and-reverted send is classified as failed; no receipt yet stays
    pending.
  - Before: the EVM arm of `refreshPendingTransactions(chainName:)` called
    itself with the same argument.
- **The wallet password seals the seed in core**
  (`AppState+ImportLifecycle.swift`, `SecureStores.swift`)
  - Import passes the password to core, which encrypts under it and stores a
    verifier; a wallet without a password is stored unsealed.
  - Revealing a seed is one core call that decrypts with the password (before:
    the password was checked against a verifier stored beside a plaintext
    phrase).
  - The Swift password-verifier store is removed.
- **UTXO address discovery and receive-index reservation run in core**
  (`AppState+ReceiveFlow.swift`): core reads the seed, path, keypool bound,
  balance and history, so the phrase no longer crosses for it; reserve, derive
  and record are one call.
- **Send affordability is decided by core; the app only words it**
  (`app/Models/Store+Formatting.swift` `sendAffordabilityMessage(SendAffordability)`,
  replacing `AppState.validateSendBalance`); the separate "…to cover the network
  fee" variant is dropped.
- **A recipient balance probe for a token asks the token's balance**
  (`AppState+SendFlow.swift`; before: three arms reported the chain's native
  balance as the token's); the zero-balance warnings name the asset ("zero %@
  balance").
- **The Etherscan key field says which chains still need it**
  (`DiagnosticsContent`: BNB Chain, Linea, Sei, Sonic, opBNB, Hyperliquid and
  Base; Cronos and X Layer have no history provider); label "Etherscan API Key
  (7 chains)".
- Tests: 1 new, 2 removed
  - Pending refresh 1: an EVM pending refresh that never terminates.
  - Removed 2: the Swift password-verifier save/delete tests, with the store
    they covered.
- Total: 12 .swift files changed, +316 −474 lines; data and config files:
  `resources/strings/` (7); test functions 43 → 42.

## Beta 124: Show receive QR inline, remove platform snapshot export

- **EVM wallets get an address for balance refresh again**
  (`app/AppState+AddressResolution.swift`)
  - The EVM branch was unreachable behind the generic descriptor lookup, so all
    23 EVM mainnets resolved to nil and their wallets were dropped from the
    refresh engine's entries; their balances never loaded.
  - Refresh targets resolve only wallets on the chain being refreshed
    (`StoreHistoryRefresh.swift`; before: every wallet, each resolution
    reading the seed and deriving).
- **Ownership checks derive only the wallet's own chain address**
  (`AppState+ImportLifecycle.swift`; before: seventeen per-family derivations
  on every send and transaction open).
- **Receive shows the QR code inline** (`app/Receive/ReceiveFlowViews.swift`):
  the address step has Share QR Code and Save QR Code, and the bottom bar's
  action is Copy Address (before: "Show QR"); the separate full-screen QR
  sheet and the "Open Full QR" button are removed.
- **Platform snapshot export removed** (`app/Platform.swift` deleted, with its
  envelope and per-model snapshot types).
- Tests: 1 new, 1 removed
  - Address resolution 1: an EVM mainnet wallet resolving no address.
  - Removed 1: the platform snapshot envelope export test, with the export.
- Total: 13 .swift files changed (1 deleted), +151 −488 lines; data and config
  files: `resources/strings/RuntimeStrings.en.json`,
  `resources/strings/RuntimeStrings.zh-Hans.json`,
  `resources/strings/RuntimeStrings.zh-Hant.json`; test functions unchanged at
  43.

## Beta 123: Turn Chain Wiki into Crypto Wiki with coins

- **Chain Wiki becomes Crypto Wiki, covering coins as well as chains** (new
  `app/Wiki/CryptoWikiViews.swift`, `WikiCoinViews.swift`,
  `AssetPlacesCard.swift`; `ChainWikiViews.swift` cut down; Settings route
  `cryptoWiki`)
  - The library lists coins and chains with search ("Search coins and chains")
    and a filter; a coin page shows its prose and a "Lives On" card: each chain,
    token standard and contract, or native.
  - The held-asset detail on the dashboard uses the same places card (before:
    the wiki had the prose without contracts and the detail had contracts
    without prose).
  - The rotating coin moved to `WikiCoinViews.swift`; wiki lookups are cached
    per process (`CachedCoreHelpers` `wiki.*`).
- **Renaming a wallet after deleting it no longer brings it back**
  (`app/App/AppState+CoreStateStore.swift`: the detached rename and
  portfolio-toggle write is `updateWalletIfPresent`, before `upsertWallet`).
- **The unread cache revision counter is removed** (`AppState.swift`:
  `cachesRevision`, `batchCacheUpdates`).
- **Coin colours come from the chain or token catalog only**
  (`RegistryModels.swift`; four hardcoded symbols MATIC, ARB, TRX, USDT
  removed).
- Tests: 1 new
  - Wallet store 1: a rename landing after a delete resurrecting the wallet.
- Total: 19 .swift files changed (3 new), +799 −626 lines; data and config
  files: `resources/strings/RuntimeStrings.en.json`,
  `resources/strings/RuntimeStrings.zh-Hans.json`,
  `resources/strings/RuntimeStrings.zh-Hant.json`; test functions 42 → 43.

## Beta 122: Keep wallets imported during launch, split asset rows

- **A wallet imported while the launch load reads core is kept**
  (`app/App/AppState+CoreStateStore.swift` `mergeAdoptedProjection`,
  `PersistenceStore.swift`): wallets and transactions adopted at launch merge
  core's snapshot with local writes made during the read (before: a wholesale
  replace dropped the import until the next launch).
- **Supplemental explorer endpoints come from the registry**
  (`WalletServiceBridge.swift`, `Chain.supplementalEndpointSlot`; before: a
  sixteen-name table, twelve of them with no supplement and Hyperliquid
  missing).
- **A dashboard asset row is one token on one network**
  (`app/Dashboard/DashboardViews.swift`, `DashboardStore.swift`): the
  chain-breakdown list, "+N more" caption and "Networks" metric are removed;
  four strings removed in each locale.
- **Testnets are identified by the registry, not the `category` column**
  (`WalletSetupViews.swift` `SetupChainCategory(chain:)`, `DashboardStore.swift`
  pin options).
- Tests: 1 new
  - Launch adoption 1: a wallet written while the read was in flight being
    dropped or duplicated.
- Total: 10 .swift files changed, +130 −93 lines; data and config files:
  `resources/strings/RuntimeStrings.en.json`,
  `resources/strings/RuntimeStrings.zh-Hans.json`,
  `resources/strings/RuntimeStrings.zh-Hant.json`; test functions 41 → 42.

## Beta 121: Price from several providers, unify staking build call

- **Prices come from several providers at once, and an unquoted holding is left
  out of the total** (`app/Dashboard/AppState+PricingFiat.swift`,
  `Store+Formatting.swift`, `app/Dashboard/DashboardViews.swift`,
  `app/Views/PricingSettingsView.swift`)
  - The pricing-provider and fiat-rate-provider pickers are removed; the Pricing
    intro says quotes come from whichever public provider answers.
  - The portfolio total covers quoted holdings and says "N without a price"
    (before: missing quotes fell back to built-in reference prices, and
    USDC/USDT were pinned at $1.00).
  - Three error strings replaced in each locale ("No price provider
    answered.", "No price provider had a quote for these assets.", "No
    fiat-rate provider answered. …").
- **Staking actions go through one build call** (`app/StakingBridge.swift`,
  `app/Staking/StakingViewModel.swift`; before: 23 per-chain-per-action functions,
  repeated in the view model); staking endpoints are built for every chain the
  registry says can stake.
- **Diagnostics history runs share one path and write one row at a time**
  (`AppState+DiagnosticsEndpoints.swift`, `DiagnosticsStore.swift`; before: two
  wallets refreshing at once kept only the later map).
- **Transaction-status trackers are pruned by core** from its own table and each
  chain's poll shape (`AppState+DiagnosticsEndpoints.swift`,
  `AppState+ReceiveFlow.swift`, `StoreLifecycleReset.swift`:
  `pruneStatusTrackers`, before `retainStatusTrackers(ids:)`).
- **A known token is identified by its contract on its chain**
  (`RegistryModels.swift`, `app/Settings/TokenRegistrySettingsView.swift`,
  `TokenRegistryDetailView.swift`; before: a stored UUID regenerated on rebuild;
  `ChainTokenRegistryEntry` removed).
- **`scripts/unreachable-exports.sh` lists FFI exports no Swift or CLI code
  reaches**, exiting non-zero when any are found.
- Tests: 1 new
  - Portfolio total 1: an unquoted holding folded into the total at zero or an
    invented price.
- Total: 38 .swift files changed, +506 −1014 lines; data and config files:
  `resources/strings/` (7), `scripts/` (1); test functions 40 → 41.

## Beta 120: Fetch known-token balances on every hosting chain

- **Known-token balances are fetched for every token-hosting chain**
  (`app/App/AppState+BalanceRefresh.swift`): Tron, Sui, Aptos, TON and NEAR join
  the EVM chains and Solana; contract addresses are normalised by core (before:
  `normalizeEVMAddress`, which would corrupt a case-significant TON jetton
  address).
- **Core decides how many decimals an amount shows**
  (`app/Models/Store+Formatting.swift`, core `assetAmountDisplay`); the Decimal
  Display settings screen is removed
  (`app/Views/DecimalDisplaySettingsView.swift` deleted).
- **"Tracked Tokens" is renamed "Known Tokens"** (`app/Settings/SettingsViews.swift`
  route `knownTokens`; strings in each locale).
- **A custom Dogecoin derivation path is honoured when resolving its address**
  (`AppState+AddressResolution.swift`; Bitcoin and Dogecoin share one
  network-aware resolver).
- **A Tron token send uses the token's own decimals**
  (`AppState+SendExecution.swift`; before: 6 for every Tron token, where BTT,
  TUSD, USD1 and USDD have 18); a Tron token not in the catalog is refused.
- **Diagnostics JSON decoding and record construction moved to core**
  (`AppState+DiagnosticsEndpoints.swift`: `diagnosticsHistorySummary`,
  `diagnosticsMakeEvm*`, `diagnosticsParseJsonrpcProbe`); private-key detection
  uses `corePrivateKeyHex`.
- Total: 44 .swift files changed (1 deleted), +535 −877 lines; data and config
  files: `resources/strings/RuntimeStrings.en.json`,
  `resources/strings/RuntimeStrings.zh-Hans.json`,
  `resources/strings/RuntimeStrings.zh-Hant.json`; test functions unchanged at
  40.

## Beta 119: Derive seed-import addresses on commit and localize hints

- **A seed import derives its addresses in core on commit**
  (`app/Receive/AppState+ReceiveFlow.swift`; before: Swift built a path table, added
  Ethereum's path whenever any EVM chain was selected, and called core once per
  chain).
- **A zero-amount send is allowed wherever core allows it**
  (`AppState+SendFlow.swift`; before: only ETH and BNB, so AVAX, HYPE, ETC, POL,
  MNT, S, BERA, CELO, CRO, SEI and OKB were refused after core permitted them).
- **Address-field hints are localized copy keyed by chain id** (`RuntimeStrings`
  `addressHint.<chain>.empty|invalid` for eleven chains); other chains fall back
  to a template built from the catalog's address-prefix example.
- **Core resolves transaction statuses and stale failures and writes the
  records** (`app/App/AppState+OperationalTelemetry.swift`); the app keeps the
  localized operational event and the notification.
- **An address is judged against the network its chain is on** for every chain
  with a network choice, using the wallet's own network where it has one
  (`AppState+AddressResolution.swift`; a Dogecoin-only wallet-scoped variant
  removed).
- **Thirteen unused error formats removed from `CommonContent`** in each locale
  (`invalidAmountFormat`, `signingFailedFormat`, `broadcastFailedFormat` and
  others).
- Total: 33 .swift files changed, +439 −1061 lines; data and config files:
  `resources/strings/` (7); test functions unchanged at 40.

## Beta 118: Read per-chain settings lists from the registry

- **Per-chain lists in settings and send views come from the registry**
  (`app/Settings/AddressBookView.swift`, `AdvancedSettingsView.swift`,
  `DecimalDisplaySettingsView.swift`, `SendFlowViews.swift`,
  `ChainWikiViews.swift`)
  - Address-book and advanced-settings chain lists and the decimal-display
    examples cover all mainnets (before: 21–22 hardcoded names).
  - Every EVM chain shows the send network card (before: 13 named EVM chains).
  - Wiki accent colour and token settings icon slug read from the registry
    (hardcoded switches removed).
- **History-narrating doc comments removed** across the Swift sources; no
  behaviour change.
- Total: 35 .swift files changed, +40 −344 lines; data and config files: none;
  test functions unchanged at 40.

## Beta 117: Allow a custom RPC for every EVM chain

- **Every EVM chain can be pointed at a custom RPC, held by core**
  (`app/App/AppState.swift`, `AppUserPreferences.swift`,
  `app/Settings/EndpointsViews.swift`; before: only Ethereum, via
  `ethereumRPCEndpoint`); the placeholder reads "Custom RPC URL" in each locale.
- **Resetting app settings goes through core** (`StoreLifecycleReset.swift`,
  `StateCommand::ResetAppSettings`); the app resets only the five settings it
  owns.
- **"Retry status" is offered by the registry's poll rule**
  (`app/Models/CoreModels.swift`; before: a five-name list, so a received Litecoin
  transaction could not be rechecked).
- **Address-slot mapping is one helper** (`CoreModels.swift`; two identical fold
  functions merged; the list variant concatenates EVM entries that share a
  slot).
- Total: 28 .swift files changed, +288 −254 lines; data and config files:
  `resources/strings/EndpointsContent.json`,
  `resources/strings/EndpointsContent.en.json`,
  `resources/strings/EndpointsContent.zh-Hans.json`,
  `resources/strings/EndpointsContent.zh-Hant.json`; test functions
  unchanged at 40.

## Beta 116: Hold per-chain fee priority and share send submission

- **Endpoint probes follow the catalog's role for every chain**
  (`app/AppState+DiagnosticsEndpoints.swift`): JSON-RPC for an `rpc` endpoint,
  GET otherwise (before: NEAR and Polkadot decided from hand-written endpoint-id
  lists in `ChainTypes`).
- **Fee priority is one per-chain preference held by core** (`AppState.swift`,
  `Store+Settings.swift`; before: Bitcoin and Dogecoin each had a settings field
  and enum, the rest a dictionary the app persisted).
- **Token contract normalisation is core's** (`StaticContentCatalog.swift`;
  before: a Swift copy that trimmed TON jetton addresses where core lowercased
  them).
- **Generic-shape send submission and post-broadcast recording are shared**
  (`AppState+SendExecution.swift` `recordSuccessfulBroadcast`,
  `Chain::uses_generic_send_submit`).
- Total: 28 .swift files changed, +347 −589 lines; data and config files: none;
  test functions unchanged at 40.

## Beta 115: Count all address slots and unify recipient hints

- **All 24 stored address slots count as the wallet's own**
  (`app/Wallets/AppState+ImportLifecycle.swift`; before: seventeen, missing TON,
  Zcash, Bitcoin Gold, Decred, Kaspa, Dash and Bittensor).
- **"Has this address been used" is one question for all deep-UTXO chains,
  testnets included** (`AppState+SendFlow.swift` `hasUTXOOnChainActivity`):
  any balance, UTXO or history (before: Bitcoin checked UTXOs and balance
  only; Bitcoin Cash, Bitcoin SV, Litecoin and Dogecoin checked balance and
  history only).
- **Recipient-address hints are one table** (`AppState+SendFlow.swift`;
  before: two fourteen-arm switches, one for an empty field and one for an
  invalid address).
- **Address resolution and EVM endpoint checks read the registry**
  (`AppState+AddressResolution.swift` descriptor reduced to three flags;
  `AppState+DiagnosticsEndpoints.swift` one EVM check builder).
- Total: 16 .swift files changed, +404 −499 lines; data and config files:
  none; test functions unchanged at 40.

## Beta 114: Import Monero from seed, drive pickers from registry

- **A Monero wallet can be imported from a seed**
  (`app/Receive/AppState+ReceiveFlow.swift`): Monero is no longer skipped for having
  no derivation path (before: the import then demanded a typed address only the
  watch-only page could take). Only the watch-only form is refused, by
  `supports_watch_only_import`.
- **The staking tab's chains come from the registry** (`Chain.stakingChains`,
  `app/Staking/StakingView.swift`; `StakingSupportedChain` enum removed): the
  picker offers mainnets only; per-chain copy stays in Swift.
- **Every EVM chain gets a format-specific recipient hint**
  (`AppState+SendFlow.swift`; before: thirteen names, the other ten got "Enter
  an address for the selected chain.").
- **Watch-only import has one address field per registry address slot**
  (`app/Wallets/WalletSetupViews.swift`; before: eighteen hand-written
  sections that covered eleven of the twenty-eight watchable chains, with no
  field for Zcash, Bitcoin Gold, Decred, Kaspa, Dash or Bittensor).
- **Pending-status polling reads the registry** (`StoreHistoryRefresh.swift`,
  `Chain::pending_status_poll`); a received Litecoin transaction is rechecked.
- **Endpoint probes take one `publish` callback**
  (`AppState+DiagnosticsEndpoints.swift`); Dogecoin's probe uses the shared one.
- **Unused types removed**: `app/Identifiers.swift` (typed id wrappers),
  `DashboardDetailRow`, `BundleTokenImage`, `ChainToggleLabel`,
  `SendPrimarySectionsView`; watch-only per-chain address guards in
  `WalletImportDraft.swift` (core validates).
- Tests: 4 new
  - Recipient hint 1: an EVM chain falling back to the generic hint.
  - Staking chains 3: a staking chain with no descriptor; a descriptor for a
    chain the tab does not offer; a testnet in the picker.
- Total: 29 .swift files changed (1 new, 1 deleted), +582 −827 lines; data and
  config files: none; test functions 36 → 40.

## Beta 113: Move app settings and send preflight to core

- **App settings and maintenance planning are held by core** (new
  `app/Store+Settings.swift`; `MaintenanceStore.swift`,
  `AppUserPreferences.swift`)
  - Settings are sent as state commands and survive into a fresh `AppState`.
  - Core returns the maintenance plan with its cadence; an unreachable network
    stops the background tick.
- **A private-key import derives one address, through core**
  (`AppState+ReceiveFlow.swift`): the chain list is
  `coreSupportedPrivateKeyChainNames` (Decred added; twelve chains core cannot
  derive from a key dropped); an EVM key fills both the shared EVM slot and
  Ethereum Classic's.
- **Send preflight and routing are core's** (`AppState+SendFlow.swift`,
  `AppState+SendExecution.swift`)
  - Core reads the wallet, holding, balance and token list itself; the route is
    `preflight.submitKind`.
  - An untracked NEP-141 token routes nowhere and is not sent (before: Swift
    checked chain, standard and contract itself and sent it).
  - Core makes the EVM contract-code probes for recipient warnings and judges
    first-time destinations from its own store.
- **`scripts/bindgen-ios.sh` is the single owner of `app/generated/`**; the
  Xcode phase calls it, and only the `vtablePtr` patch remains.
- Tests: 3 new, 5 removed
  - Settings 1: a setting not surviving into a fresh `AppState`.
  - Maintenance 2: the plan not reporting this device or returning no cadence; a
    background tick running with the network unreachable.
  - Removed 5: the Swift refresh-planner tests (maintenance plan, background
    run, chain and history plans), with the planner that moved to core.
- Total: 35 .swift files changed (1 new), +1082 −1180 lines; data and config
  files: `scripts/bindgen-ios.sh`, `Spectra.xcodeproj/project.pbxproj`;
  test functions 38 → 36.

## Beta 112: Generate one chain type from the registry

- **The app has one chain type, generated from core's registry** (new
  `app/Models/Chain+Registry.swift`, `coreChainIdentities`): it replaces
  `SpectraChainID`, `SeedDerivationChain`, `AppChainID` and
  `StandardDiagnosticsChain`; id, name, symbol and EVM membership are catalog
  columns.
- **Plain-shape native sends go through one dispatch**
  (`AppState+SendExecution.swift`, `Chain::send_execution_shape`; ten per-chain
  arms merged); Monero signs from stored key material, and a missing derivation
  path on other chains is refused rather than sent blank.
- **Send previews for the simple chains go through one function**
  (`AppState+SendPreview.swift`; eleven merged); Polkadot refuses a preview
  without a seed phrase.
- **Owned receive addresses are reported to core** (`AppState.swift`): before,
  the loop used diagnostics titles ("Bitcoin Diagnostics") as chain names and
  did nothing; it now skips EVM chains other than Ethereum and addresses core
  already has.
- **Diagnostics use shared EVM and UTXO descriptors and the hub's chain list
  from core** (`AppState+DiagnosticsEndpoints.swift`,
  `app/Diagnostics/DiagnosticsViews.swift`); the UTXO deep rescan is one keyed function.
- Tests: 0 new, 3 removed
  - Removed 3: diagnostics-table checks over `StandardDiagnosticsChain` (view
    dispatch, registry ids, title resolution), with the enum; two remaining
    checks now test the hub's chain list.
- Total: 35 .swift files changed (1 new), +942 −1824 lines; data and config
  files: none; test functions 41 → 38.

## Beta 111: Use registry chain ids for networks and dashboard

- **A network is a registry chain id** (`app/ChainTypes.swift`,
  `AppState.swift`, `CoreModels.swift`)
  - `CoreBitcoinNetworkMode`, `CoreDogecoinNetworkMode` and the Swift Ethereum
    mode enum are replaced by one per-family selection (`selectNetworkChain`),
    held by core; a wallet carries `networkChainID`.
  - Network titles ("Bitcoin Testnet4") and the networks offered per family are
    registry lookups.
  - Import stores the mainnet-derived address; the displayed address is
    re-derived for the selected network.
- **Pending-status polling and refresh steps come from the registry**
  (`AppState+DiagnosticsEndpoints.swift`, `ChainRefreshDescriptors.swift`;
  eighteen per-chain pending wrappers and a 24-row table removed); Bitcoin and
  Dogecoin keep their own history fetch.
- **Dashboard asset rows are computed by core** (`app/Dashboard/DashboardStore.swift`:
  grouping, ordering by value, pinned first).
- **Chains without a diagnostics descriptor use the shared history-count and
  catalog-probe path** (`AppState+DiagnosticsEndpoints.swift`).
- Tests: 2 new, 1 removed
  - Diagnostics tables 2: a descriptor naming a chain the enum dropped; a chain
    on the shared path whose name does not resolve in the registry.
  - Removed 1: one-descriptor-per-chain check, no longer the rule.
- Total: 24 .swift files changed, +419 −770 lines; data and config files:
  none; test functions 40 → 41.

## Beta 110: Mirror more core-held domain state in the app

- **More domain state is held by core and mirrored in the app**
  (`app/App/AppState.swift`, `PersistenceStore.swift`,
  `Store+Notifications.swift`, `WalletServiceBridge.swift`)
  - Owned addresses and the keypool baseline (`StoreLifecycleReset.swift`;
    reporting the keypool records nothing).
  - Chain operational events, capped and persisted by core.
  - Price alerts, with core-assigned string ids and core's rule that a target
    must be positive.
  - The selected network per family (`SelectNetworkChain`); which chains are
    testnets and unpriced.
- **Tests can wait for pending core writes** (`awaitPendingCoreStateWrites`); a
  failed write settles its epoch instead of waiting forever.
- Total: 19 .swift files changed, +356 −447 lines; data and config files:
  none; test functions unchanged at 40.

## Beta 109: Remove convention comments from AppState

- **Convention comments removed from `app/App/AppState.swift` and
  `app/Models/Store+Formatting.swift`** (task capture, file naming, testability); the
  file points to AGENTS.md. No behaviour change.
- Total: 2 .swift files changed, +2 −73 lines; data and config files: none;
  test functions unchanged at 40.

## Beta 108: Correct core state store comment

- **Comment in `app/App/AppState+CoreStateStore.swift` corrected**: core is the
  canonical store for wallets, transactions and the address book; the arrays are
  projections. No behaviour change.
- Docs: `README.md` pointer wording for PLAN.md and ARCHITECTURE.md.
- Total: 1 .swift file changed, +9 −6 lines; data and config files: none; test
  functions unchanged at 40.

## Beta 107: Key diagnostics state by chain

- **Diagnostics state is keyed by chain**
  (`app/Diagnostics/WalletDiagnosticsState.swift`, `DiagnosticsStore.swift`):
  self-tests, endpoint health and history run flags each one keyed table
  (before: three stored properties per chain); the two endpoint-row types are
  one.
- **Diagnostics JSON and history records come from core**
  (`StoreDiagnosticsExport.swift` `coreDiagnosticsJson`; ten history record
  types are one).
- **Derivation is one core call whatever the chain**
  (`app/WalletRustDerivationBridge.swift`; the 212-line per-chain switch
  removed).
- Tests: 4 new
  - Diagnostics tables 4: a diagnostics chain without a run descriptor or view
    dispatch entry; the bundle list and chain enum disagreeing; a chain id not
    resolving in the registry.
- Total: 12 .swift files changed (1 new), +693 −1693 lines; data and config
  files: none; test functions 36 → 40.

## Beta 106: Validate watch-only addresses and fail loudly on Keychain

- **Watch-only addresses are validated and normalised by core, which keeps the
  valid ones** (`app/Receive/AppState+ReceiveFlow.swift`, `ImportNetworks`)
  - Invalid entries are reported in `rejectedAddresses` (before: one bad line
    refused the whole import); an import with nothing left still fails.
  - The Swift 16-row validation table, Bitcoin address/xpub guard and EVM guard
    are removed.
- **Keychain seed storage fails loudly** (`app/App/SecureStores.swift`)
  - Writes throw; a master key that cannot be read throws instead of reading as
    absent (which would have overwritten the key existing seeds are sealed
    under); a wrong-length key is reported as corruption.
  - A seed is never stored in plaintext when encryption fails; a read never
    creates a master key.
  - `hasPassword` answers yes on a read failure, so the password check before
    revealing a seed is not dropped.
- **EVM chain facts come from the registry** (`app/Send/SendPreviewTypes.swift`
  `EVMChainContext` is a struct from `coreEvmChainContext`): Sei, Celo, Cronos,
  opBNB, zkSync Era, Sonic, Berachain, Unichain, Ink and X Layer are EVM chains
  to the app (before: `isEVMChain` was false for them).
- **The unbuilt `app/StakingView.swift` copy is deleted** (added in Beta
  92, never in the Xcode target).
- Tests: 4 new
  - Chain table 2: a bundled chain that does not resolve or collides with
    another; a bundled chain missing from the switch.
  - Seed store 2: a private key not round-tripping; a deleted seed still
    readable or not reported missing.
- Total: 13 .swift files changed (1 deleted), +566 −1688 lines; data and
  config files: none; test functions 32 → 36.

## Beta 105: Mirror core-owned wallets and transactions as projection

- **Core owns wallets, transactions, the address book and app-level settings;
  the app keeps a projection** (`app/App/AppState+CoreStateStore.swift`,
  `WalletServiceBridge.swift`, `PersistenceStore.swift`,
  `StorePersistenceNormalization.swift`)
  - Launch opens core's state (`openState`); changes are commands
    (`applyStateCommand`, `applyTransactionCommand`) and the projection updates
    first for responsiveness.
  - Fiat currency, pinned dashboard assets and token preferences are set through
    core, which normalises them.
  - Contacts are added through core, which rejects invalid and duplicate
    entries.
  - A balance-refresh result updates only wallets core still holds (before: a
    refresh landing after a delete re-created the wallet).
  - Swift wallet and address-book persistence and the persistence-delta
    computation are removed.
- **The confirmation-poll backoff schedule is core's**
  (`StorePersistenceNormalization.swift`); polling continues if core is
  unreachable.
- Tests: 5 new
  - Core-owned state 5: a currency change bypassing core or not normalised; the
    currency not surviving into a fresh `AppState`; a contact not persisting; an
    invalid or duplicate contact accepted; a transaction status change not
    persisted.
- Docs: `README.md` new "Architecture" section (one Rust core, the CLI and the
  apps as front ends; the app still owns state that belongs in core).
- Total: 29 .swift files changed, +1097 −930 lines; data and config files:
  none; test functions 27 → 32.

## Beta 104: Key wallet addresses by slot, add wiki coin

- **A wallet stores its addresses in one map keyed by core's address slot**
  (`app/Models/CoreModels.swift` `addresses`, `address(forChainNamed:)`,
  `setAddress`; core `coreAddressSlot`)
  - Replaces 27 per-chain fields on the record; per-chain accessors read through
    the map, and every EVM chain shares Ethereum's slot.
  - A watch-only wallet with any stored address survives loading (before: only
    fourteen chains were checked, so one on Kaspa, Dash, Zcash, TON, ICP, Aptos,
    Bitcoin Cash, Bitcoin SV, Bitcoin Gold, Decred or Bittensor was dropped on
    load).
- **Only the selected chain's send preview crosses to core, tagged with its
  shape** (`app/Send/SendPreviewTypes.swift` `taggedPreview`): every EVM chain uses
  the Ethereum preview (before: Base, Polygon, Linea, Scroll, Blast, Mantle and
  newer rollups were not matched).
- **Import paths loop over the selected chains** (`AppState+ReceiveFlow.swift`):
  Ethereum's path is added when any EVM chain is selected, as answered by
  `coreIsEvmChain` (before: six named EVM chains).
- **The diagnostics bundle carries per-chain JSON as one chain-keyed map**
  (`StoreDiagnosticsExport.swift`).
- **The chain wiki shows an interactive rotating coin**
  (`app/Wiki/ChainWikiViews.swift`, `ChainWikiRotatingCoin`).
- Tests: 1 new
  - Wallet persistence 1: a watch-only wallet on a chain outside the old
    fourteen dropped on load.
- Total: 16 .swift files changed, +897 −783 lines; data and config files:
  `resources/strings/RuntimeStrings.en.json`,
  `resources/strings/RuntimeStrings.zh-Hans.json`,
  `resources/strings/RuntimeStrings.zh-Hant.json`,
  `Spectra.xcodeproj/project.pbxproj`; test functions 26 → 27.

## Beta 103: Use a system Form for Settings; add transaction timeline

- **Settings is a system `Form`** (`app/Settings/SettingsViews.swift`;
  before: the glass-card layout of Beta 101), with the Tor row showing
  its status badge.
- **Transaction detail shows a timeline**
  (`app/History/TransactionDetailView.swift`): created/recorded,
  broadcast/detected, awaiting hash, pending, confirmed or failed, with the
  current step marked.
- **Shared empty-state card and press feedback** (`app/Components/ViewExtensions.swift`
  `SpectraEmptyStateCard`, `spectraPressable`) used on the dashboard, history,
  address book, price alerts, receive, send and staking.
- Total: 12 .swift files changed, +379 −173 lines; data and config files:
  none; test functions unchanged at 26.

## Beta 102: Turn Send and Receive into step flows

- **Send and Receive are step flows** (`app/Send/SendFlowViews.swift`,
  `SendPrimarySectionsView.swift`, `ReceiveFlowViews.swift`): send is From →
  Recipient → Amount → Network → Confirm → Result; receive is Wallet → Address.
- **History has a header with counts and filter capsules**
  (`app/History/HistoryView.swift`: visible, pending and sends; wallet, type and
  sort).
- **The asset detail page has an Asset Hub card** (`app/Dashboard/DashboardViews.swift`:
  networks, contracts, symbol, pinned).
- **Shared loading indicators** (`app/Components/ViewExtensions.swift`
  `SpectraLoadingGlyph`, `SpectraLoadingRow`, `SpectraLoadingCard`) replace
  spinners in send, receive and staking.
- **Settings toggles bind to preferences and show the Tor status**
  (`app/Settings/SettingsViews.swift`).
- **A sent transaction stores core's opaque rebroadcast payload**
  (`AppState+SendExecution.swift`: `result.rebroadcastPayload`, before
  `result.resultJson`).
- Total: 14 .swift files changed, +1478 −216 lines; data and config files:
  none; test functions unchanged at 26.

## Beta 101: Turn Settings and Donations into glass cards

- **Settings and Donations are glass cards instead of `Form`**
  (`app/Settings/SettingsViews.swift`, `DonationsView.swift`); top-level cards
  elsewhere move to a 24-point radius.
- **`make ios` builds the app** (`Makefile`): `ios`/`iosr` run `xcodebuild` for
  a Debug/Release simulator build; the standalone Rust libraries and bindings
  move to `ios-artifacts`/`ios-artifacts-release`; `make` with no target prints
  help.
- **`scripts/build-ios.sh` builds the simulator libraries again**
  (aarch64-apple-ios-sim and x86_64-apple-ios, lipo-merged), reversing Beta
  80.
- Docs: `docs/LiquidGlassUI.md` replaced by `docs/iosUI.md` (product decision to
  put content on glass, design baseline, corner radii, source map, patterns,
  don'ts).
- Total: 11 .swift files changed, +196 −163 lines; data and config files:
  `Makefile`, `scripts/build-ios.sh`; test functions unchanged at 26.

## Beta 100: Carry a list of derivation paths per chain

- **A chain carries a list of derivation paths** (`app/Models/RegistryModels.swift`,
  `CachedCoreHelpers.swift`; core `ChainDerivationPathEntry`: tag, path with an
  `{account}` placeholder, default flag, note)
  - The wiki lists every path with a Default badge and its note, or "Not
    user-configurable in Spectra's current UI." (before: one default and one
    alternate path).
  - The default path is the entry marked default, with `{account}` set to 0.
- Total: 4 .swift files changed, +55 −26 lines; data and config files: none;
  test functions unchanged at 26.

## Beta 99: Complete runtime strings in every locale

- **Runtime strings are complete in every locale**
  (`resources/strings/RuntimeStrings.*.json`: 1334 keys each, from 1112 English
  and 1155 Chinese); hardcoded view text (chain info sheet, fee messages,
  Cardano TTL line) goes through `AppLocalization`.
- **The chain wiki drops the SLIP-44 row and the Technical Notes card**
  (`app/Wiki/ChainWikiViews.swift`); chains and tokens carry a `comment`
  shown under the wiki title and searched.
- Total: 8 .swift files changed, +110 −95 lines; data and config files:
  `resources/strings/RuntimeStrings.en.json`,
  `resources/strings/RuntimeStrings.zh-Hans.json`,
  `resources/strings/RuntimeStrings.zh-Hant.json`; test functions unchanged at
  26.

## Beta 98: Apply compact layout metrics to dashboard and history

- **Dashboard and history use compact layout metrics**
  (`app/Components/ImageRendering.swift` `SpectraLayout`; the same edits land in
  the unbuilt `app/StakingView.swift`): smaller padding, rows, icons and a
  24-point card radius; the portfolio total uses `.title` instead of
  `.largeTitle`.
- **Send previews are cleared in one call** (`app/Send/SendPreviewTypes.swift`
  `resetAll()`).
- Docs: `docs/LiquidGlassUI.md` radii and surfaces for compact tabs.
- Total: 9 .swift files changed, +91 −81 lines; data and config files: none;
  test functions unchanged at 26.

## Beta 97: Lock-guard process-wide caches and drop lookup memoisation

- **Process-wide caches are lock-guarded** (`app/Models/StaticContentCatalog.swift`
  `LockedValue`): resource, localization and BIP-39 wordlist caches (before:
  `nonisolated(unsafe)` statics).
- **Memoisation of icon and chain lookups and derivation paths removed**
  (`RegistryModels.swift`, `CachedCoreHelpers.swift`); those lookups call core
  each time.
- Total: 5 .swift files changed, +64 −89 lines; data and config files: none;
  test functions unchanged at 26.

## Beta 96: Pass typed amount string with every send

- **Every send passes the typed amount string to core alongside the number**
  (`app/AppState+SendExecution.swift`: `amountStr` from the preflight).
- Total: 1 .swift file changed, +27 −25 lines; data and config files: none;
  test functions unchanged at 26.

## Beta 95: Restyle send and receive into cards

- **After each balance cycle the app fetches token balances and prices**
  (`app/WalletBalanceObserver.swift`, `AppState+BalanceRefresh.swift`)
  - ERC-20 balances for every EVM wallet and SPL balances for Solana wallets are
    merged into holdings (`refreshEVMTokenBalances`,
    `refreshSolanaTokenBalances`).
  - Live prices refresh right after (before: up to the next maintenance tick).
  - The refreshing flag is cleared on every cycle (before: an all-error cycle
    left it set and blocked later refreshes).
  - Refresh entries are set synchronously; `print` logging added on the refresh
    path.
- **Tor is off by default** (`app/App/AppState.swift` `torEnabled`).
- **Receive lists every wallet as a card** with address, copy and a QR button
  opening a sheet with share and save (`app/Receive/ReceiveFlowViews.swift`).
- **Send screen restyled into cards** (`app/Send/SendFlowViews.swift`,
  `SendPrimarySectionsView.swift`; network, fee priority and preview content as
  card sections).
- **Dashboard: the Tor indicator opens Tor settings; "Customize Assets" becomes
  "Pin Assets" on a pushed page** (`app/Dashboard/DashboardViews.swift`).
- **Buy-crypto providers are localized** (`resources/BuyCryptoProviders.json`
  deleted; URLs in `AppLinks.json`, names and descriptions in `SettingsContent`
  per locale).
- Total: 10 .swift files changed, +1165 −671 lines; data and config files:
  `resources/strings/` (7), `resources/` (2); test functions unchanged at 26.

## Beta 94: Support ten BIP-39 languages for seed entry

- **Seed phrases can be entered in ten BIP-39 languages**
  (`app/Wallets/WalletSetupViews.swift` wordlist picker;
  `ImportDraft.seedPhraseLanguage`; `BIP39WordList.words(for:)` from core
  `bip39Wordlist(language:)`): word validation uses the chosen list.
  `resources/BIP39EnglishWordList.txt` deleted.
- **Funds Finder takes the seed in 12 or 24 word slots**
  (`app/Wallets/FundsFinderView.swift`): pasting a phrase fills the slots, more
  than twelve words opens all 24.
- **Seed and backup-verification word fields are smaller and monospaced**
  (`WalletSetupViews.swift`).
- Total: 4 .swift files changed, +140 −41 lines; data and config files:
  `resources/BIP39EnglishWordList.txt`; test functions unchanged at 26.

## Beta 93: Add Funds Finder seed scan

- **Funds Finder scans a seed's derivation paths for balances** (new
  `app/AppState+FundsFinder.swift`, `app/Wallets/FundsFinderView.swift`; entry
  "Find Lost Funds" on Add Wallet)
  - Core generates the candidates from the seed and optional passphrase
    (`coreGenerateFundsFinderCandidates`); the app checks native balances four
    at a time with progress, and lists each path that holds funds with chain,
    path, balance and address.
  - A candidate whose balance request fails is skipped.
- **`StakingBridge.swift` and `StakingViewModel.swift` (added in Beta 89)
  join the Xcode target** (`Spectra.xcodeproj/project.pbxproj`); the
  seven Swift staking-client stubs leave it.
- **Endpoint health rows use core's record types**
  (`AppState+DiagnosticsEndpoints.swift`, `WalletDiagnosticsState.swift`,
  `DiagnosticsStore.swift`: `EndpointHealthRow`, `EvmEndpointHealthRow`).
- Total: 9 .swift files changed (2 new), +613 −97 lines; data and config files:
  none; test functions unchanged at 26.

## Beta 92: Add staking action sheets and core diagnostics bundle

- **The diagnostics bundle is a core record**
  (`app/Diagnostics/StoreDiagnosticsExport.swift`; struct definitions and serialization in
  core `diagnostics/export.rs`); the app collects data and does file I/O.
- **New `app/StakingView.swift` with per-action input sheets** (amount,
  validator, dissolve delay; builds the action preview for each of the seven
  chains) and ICP claim maturity (`StakingBridge`, `StakingViewModel`); the file
  is not in the Xcode target, and the built screen stays
  `app/Staking/StakingView.swift`.
- **Logging on price and balance paths removed** (`AppState+PricingFiat.swift`,
  `AppState.swift`: `NSLog` lines, telemetry and perf loggers).
- **Token categories come from catalog tags** (`StaticContentCatalog.swift`,
  `DashboardStore.swift`; untagged tokens fall to custom).
- Total: 11 .swift files changed (1 new), +1136 −190 lines; data and config
  files: none; test functions unchanged at 26.

## Beta 91: Pass chain ids to core as string slugs

- **Chain ids crossing to core are string slugs**
  (`app/App/WalletServiceBridge.swift` `SpectraChainID`: `"bitcoin"`,
  `"bitcoin-cash"`, `"internet-computer"`, `"bnb"`; before: `UInt32` 0–29);
  every bridge, history, diagnostics, staking and send call takes a `String`
  chain id, and `listTokens(chainId: "")` lists all.
- Total: 13 .swift files changed, +97 −98 lines; data and config files: none;
  test functions unchanged at 26.

## Beta 89: Load staking validators from core

- **Staking chain pages load validators from core** (new
  `app/StakingBridge.swift`, `app/Staking/StakingViewModel.swift`;
  `app/Staking/StakingView.swift`; core `StakingService`)
  - On open the page lists up to five validators with commission and APY, and
    shows errors in an alert; a preview sheet exists for built actions.
  - Action buttons reload validators (before: a "Coming soon" alert); positions
    are not yet loaded.
  - The seven per-chain Swift staking clients, which threw `NotYetImplemented`,
    are deleted; the two new files are not yet in the Xcode target.
- Total: 11 .swift files changed (2 new, 7 deleted), +546 −163 lines; data and
  config files: none; test functions unchanged at 26.

## Beta 88: Load chain metadata and validation from core

- **Chain metadata comes from core's chain list** (`listAllChains`;
  `app/Models/RegistryModels.swift`, `app/Wiki/ChainWikiViews.swift`,
  `app/Wallets/WalletSetupViews.swift`, `DashboardStore.swift`)
  - `resources/ChainVisualRegistry.json` and the four `ChainWikiEntries` files
    (base, en, zh-Hans, zh-Hant) are deleted; wiki text is no longer per-locale.
  - The setup chain list (mainnets and testnets), dashboard pin options (each
    chain's native asset plus enabled stablecoins), token standards, contract
    prompts and chain-id resolution (`coreResolveChainId`) read core.
  - The default derivation path is core's; the per-chain path preset options are
    empty.
- **Derivation calls a per-chain core function**
  (`app/WalletRustDerivationBridge.swift`: `deriveBitcoin`, `deriveEthereum`,
  …, and `derive…FromPrivateKey`; the Bitcoin script type is read from the
  path); the request-compilation presets are removed.
- **Wallet password and seed-phrase length are validated by core**
  (`app/Wallets/WalletImportDraft.swift`: `coreValidateWalletPassword`,
  `coreValidateSeedPhraseWordCount`); the private-key chain list is
  `coreSupportedPrivateKeyChainNames`.
- **The chain wiki detail is glass cards** (`app/Wiki/ChainWikiViews.swift`).
- Docs: `resources/strings/LOCALIZATION_GUIDE.md` deleted.
- Total: 11 .swift files changed, +586 −690 lines; data and config files:
  `resources/ChainVisualRegistry.json`,
  `resources/strings/base/ChainWikiEntries.json`,
  `resources/strings/en/ChainWikiEntries.en.json`,
  `resources/strings/zh-Hans/ChainWikiEntries.zh-Hans.json`,
  `resources/strings/zh-Hant/ChainWikiEntries.zh-Hant.json`; test functions
  unchanged at 26.

## Beta 87: List all chains in picker, complete wiki entries

- **The all-chains picker is a list with each chain's gas token**
  (`app/Components/AllChainsSelectionView.swift`; before: a three-column grid): an
  info sheet explains gas tokens and L2 native tokens; Arbitrum and Optimism
  (and their Sepolia testnets) show ETH.
- **Monero and Litecoin join the popular chains in setup**
  (`app/Wallets/WalletSetupViews.swift`); the staking chain picker is a list
  (`app/Staking/StakingView.swift`).
- **English and Chinese wiki entries cover all 46 chains**
  (`resources/strings/en|zh-Hans|zh-Hant/ChainWikiEntries.*.json`; from 30
  English and 24 Chinese).
- **The icon export renders app icon PNGs at 1152 dpi**
  (`scripts/export-swift-icons.sh`; it rebuilds when the SVG is newer, and the
  MD5 sentinels are removed).
- **Appearance preference is read at property initialisation**
  (`app/App/AppUserPreferences.swift`).
- Total: 6 .swift files changed, +171 −76 lines; data and config files:
  `resources/strings/` (3), `scripts/` (1); test
  functions unchanged at 26.

## Beta 86: Add appearance setting and icon export script

- **Appearance setting: Dark (default), Light or System** (new
  `app/Settings/AppearanceSettingsView.swift`;
  `AppUserPreferences.appearanceMode` in UserDefaults; applied with
  `preferredColorScheme`).
- **Icons are synced into named asset groups by a script** (new
  `scripts/export-swift-icons.sh`): core's `icons/crypto/` → `crypto/`,
  `icons/appicon/` SVG → 1024-pixel `AppIcon` PNG.
- **Confirmations before removing a price alert or a custom token**
  (`app/Settings/PriceAlertsView.swift`, `app/Settings/SettingsTokenComponents.swift`).
- **Interface polish** (`app/Components/ViewExtensions.swift`): haptics on taps and
  sends, shimmer placeholders while the receive address resolves,
  `ContentUnavailableView` for empty history, shared hint text and status
  colours; the wallet-setup step counter and custom back button are removed.
- Total: 18 .swift files changed (1 new), +371 −186 lines; data and config
  files: `app/Assets.xcassets/` (1), `scripts/` (1); test functions
  unchanged at 26.

## Beta 85: Build the app in Swift 6 language mode

- **The app builds in Swift 6 language mode**
  (`Spectra.xcodeproj/project.pbxproj`: `SWIFT_VERSION` 5.0 → 6.0; default
  MainActor isolation and approachable concurrency removed; previews disabled);
  Sendable and isolation annotations added across 17 files.
- **The Xcode Rust build phase follows the build configuration** (Release builds
  the core with `--release`) and patches only `vtablePtr` to
  `nonisolated(unsafe)`; `scripts/bindgen-ios.sh` applies the same patch.
- Total: 17 .swift files changed, +31 −31 lines; data and config files:
  `scripts/bindgen-ios.sh`, `Spectra.xcodeproj/project.pbxproj`; test
  functions unchanged at 26.

## Beta 84: Debounce token-preference saves and persist history deltas

- **Token-preference saves are debounced** (`app/App/AppState.swift`: 50 ms,
  skipped when unchanged).
- **History persistence writes only new records**
  (`app/App/StorePersistenceNormalization.swift` `persistTransactionsDelta`;
  before: every record on each change); a status change to an existing record
  is no longer written.
- **The app creates `AppState` once and passes it to `ContentView`**
  (`app/Components/ViewExtensions.swift`).
- **Seed-phrase word fields use an ASCII keyboard**
  (`app/Wallets/WalletSetupViews.swift`).
- Total: 7 .swift files changed, +17 −13 lines; data and config files: none;
  test functions unchanged at 26.

## Beta 83: Rework nonisolated concurrency annotations

- **Concurrency annotations reworked** (`nonisolated` moved off model extensions
  and onto Codable members and `DebouncedAction`) across 12 files; no behaviour
  change.
- Total: 12 .swift files changed, +136 −135 lines; data and config files:
  none; test functions unchanged at 26.

## Beta 82: Make core bridge a MainActor class

- **The bridge to core is a MainActor class**
  (`app/App/WalletServiceBridge.swift`; before: an `actor`); many bridge calls
  become synchronous.
- **Core callbacks are protocols the app implements**
  (`app/App/SecureStores.swift` `SpectraSecretStoreAdapter: SecretStore`,
  `WalletBalanceObserver: BalanceObserver`; before: subclasses of generated
  `…Impl` classes).
- **The Xcode build phase no longer rewrites the generated bindings** (the
  UniFFI 0.29 Swift 6 sed patch is removed).
- Total: 10 .swift files changed, +77 −91 lines; data and config files:
  `Spectra.xcodeproj/project.pbxproj`; test functions unchanged at 26.

## Beta 81: Add chain icons

- **The catalog's coin and chain icons come to 72 imagesets**
  (`app/Assets.xcassets/crypto/`): 19 added.
- **Icons load with `UIImage(named:)`** (`app/Components/ImageRendering.swift`);
  `BundleImageLoader` and its memory cache are removed.
- Total: 4 .swift files changed, +12 −60 lines; data and config files:
  `app/Assets.xcassets/` (39),
  `Spectra.xcodeproj/` (1); test functions unchanged at 26.

## Beta 80: Add Change Validator action and Tor lifecycle file

- **`scripts/build-ios.sh` builds the device target only** (simulator targets
  commented out); `make iosr` and `make androidr` build release.
- **Staking actions include Change Validator** (`app/StakingTypes.swift`).
- **Refresh entries are handed to core on a background queue**
  (`app/App/WalletServiceBridge.swift`).
- **`app/AppState+TorLifecycle.swift` (added in Beta 79) joins the
  Xcode target** (`Spectra.xcodeproj/project.pbxproj`).
- Total: 17 .swift files changed, +183 −137 lines; data and config files:
  `Makefile`, `scripts/build-ios.sh`; test functions unchanged at 26.

## Beta 79: Add Tor settings and Litecoin MWEB send support

- **Tor routing with a built-in Arti client or a custom SOCKS5 proxy** (new
  `app/AppState+TorLifecycle.swift`, `app/Settings/TorSettingsView.swift`; core
  `torStart`, `torStop`, `torStatus`, `torActivateCustomProxy`)
  - Settings → Tor: on/off, reconnect, custom proxy address (default
    `socks5://127.0.0.1:9150`), status with bootstrap percent, and a Kill Switch
    toggle that is stored but read by nothing yet.
  - On by default; the choices persist in UserDefaults, Tor starts at launch
    when enabled, and status is polled every second.
  - A dashboard toolbar indicator shows off, connecting with percent, on or
    error.
- **Litecoin MWEB sends are recognised**
  (`app/Send/SendPrimarySectionsView.swift`, `AppState+SendPreview.swift`):
  an `ltcmweb1`/`tmweb1` recipient shows an "MWEB · Privacy Send" badge and the
  fee preview adds 1017 vbytes.
- **Diagnostics runners are table-driven**
  (`AppState+DiagnosticsEndpoints.swift`, `app/Diagnostics/DiagnosticsViews.swift`); UTXO
  rescan state and pending preview refreshes are keyed by chain; send previews
  are read from `sendPreviewStore` directly.
- **The dashboard asset stats card drops its "Chains" row**
  (`app/Dashboard/DashboardViews.swift`).
- Total: 12 .swift files changed (2 new), +1057 −700 lines; data and config
  files: none; test functions unchanged at 26.

## Beta 78: Collapse per-chain send flags and tables

- **Send and preview busy state is two sets of chain names**
  (`app/App/AppState.swift` `sendingChains`, `preparingChains`; 32 per-chain flags
  removed).
- **Per-chain repetition collapsed into tables**
  (`AppState+AddressResolution.swift`, `ChainRefreshDescriptors.swift`,
  `PersistenceStore.swift`, `app/Diagnostics/DiagnosticsViews.swift`,
  `WalletImportDraft.swift`, `RegistryModels.swift`, `CachedCoreHelpers.swift`);
  post-send refresh picks the pending or history poll from the descriptor table.
- **Wiki ids match the chain registry**
  (`resources/strings/base/ChainWikiEntries.json`: `bitcoin-gold`, `zksync-era`,
  `x-layer`).
- Total: 19 .swift files changed, +912 −1568 lines; data and config files:
  `resources/strings/base/ChainWikiEntries.json`,
  `Spectra.xcodeproj/project.pbxproj`; dependencies: added
  swift-collections 1.4.1 (`OrderedCollections`, Swift package in
  `Spectra.xcodeproj/project.pbxproj`); test functions unchanged at 26.

## Beta 77: Start balance refresh early, merge holdings in Swift

- **Balance refresh starts as soon as wallets are known**
  (`app/App/AppState+BalanceRefresh.swift`, `AppState.swift`): setting refresh
  entries triggers an immediate refresh, and launch refreshes balances again
  after the SQLite reload; the price-refresh interval has a 60-second floor.
- **Every chain's refresh address comes from the generic resolver**
  (`resolvedAddress(for:chainName:)`; before: a 21-chain switch, others returned
  nil).
- **Holdings from a balance summary are merged in Swift**
  (`holdingsAppliedFromSummary`, keyed by chain and contract or symbol; new
  zero-amount holdings are not added), replacing
  `corePlanApplyHoldingsFromSummary`.
- **The app no longer pushes wallet summaries to core**
  (`initWalletStateDirect`, `upsertWalletDirect` and
  `ImportedWallet.walletSummary` removed); after an import a full
  `refreshBalances()` runs instead of per-chain imported-wallet descriptors.
- **Chain visuals for Kaspa, Bittensor, Sonic, Berachain, X Layer and zkSync
  Era** (`resources/ChainVisualRegistry.json`).
- Total: 9 .swift files changed, +38 −124 lines; data and config files:
  `resources/ChainVisualRegistry.json`; test functions unchanged at 26.

## Beta 76: Add Info.plist and app icon; fix chain icon lookup

- **App metadata and icon** (new `app/Info.plist`; `icons/appicon/`)
  - `Info.plist`: en, zh-Hans and zh-Hant localizations, camera, Face ID and
    photo-library usage descriptions, Live Activities, portrait-only iPhone.
  - The app icon's SVG sources are in `icons/appicon/`.
  - The two-string `Localizable.strings` files are deleted.
- **Chain icons are looked up from the visual registry by raw asset identifier**
  (`app/Components/ImageRendering.swift`, `RegistryModels.swift`; registry entries
  gain `symbol` and `chainName`): a token like "ETH on zkSync Era" no longer
  shows Ethereum's icon; chains with an icon but no wiki entry (Dash, Decred,
  Sei) get theirs; a native asset missing from the registry shows no icon.
- **Three English import-flow strings added**
  (`resources/strings/RuntimeStrings.en.json`: "Choose Chains", its subtitle,
  "Name Your Wallet").
- Total: 3 .swift files changed, +26 −3 lines; data and config files:
  `icons/appicon/` (2), `app/Assets.xcassets/` (3), `resources/` (1),
  `resources/strings/` (1), `app/` (1), `Spectra.xcodeproj/` (1); test
  functions unchanged at 26.

## Beta 75: Add chain visuals

- **Chain visuals for Bitcoin Gold, Dash, Decred, Zcash, Sei, Ink and Celo**
  (`resources/ChainVisualRegistry.json`); Avalanche and Internet Computer
  artwork names become `avalanche` and `internetcomputer`.
- Total: no .swift files changed; data and config files:
  `resources/` (1); test functions unchanged at 26.

## Beta 74: Unify EVM tracked-token lookup

- **Tracked tokens are looked up through one helper for every EVM chain**
  (`app/App/AppState.swift` `enabledEVMTrackedTokens(for:)`,
  `TokenTrackingChain.forChainName`; twelve per-chain helpers removed):
  sending a tracked Arbitrum token is recognised (before: Arbitrum's token
  list was empty in `supportedEVMToken`), and Avalanche history fetches
  include tracked tokens.
- **Load-more history loops over the UTXO and EVM chain lists**
  (`app/StoreHistoryRefresh.swift`); behaviour unchanged.
- Total: 4 .swift files changed, +27 −131 lines; data and config files: none;
  test functions unchanged at 26.

## Beta 73: Remove derivation checklist docs

- Docs: `DerivationChecklist.md` and `DerivationTestingFormat.md`
  deleted.
- Total: No code changed.

## Beta 72: Fold Dogecoin transaction fields and delete unused code

- **Dogecoin-only transaction fields folded into the shared ones**
  (`TransactionRecord` in `app/Models/CoreModels.swift`;
  `AppState+SendExecution.swift`, `AppState+OperationalTelemetry.swift`,
  `AppState+DiagnosticsEndpoints.swift`)
  - `dogecoinConfirmations`, `dogecoinFeePriorityRaw`,
    `dogecoinUsedChangeOutput` and `dogecoinRawTransactionHex` are gone;
    Dogecoin sends fill `confirmationCount`, `feePriorityRaw`,
    `usedChangeOutput` and `signedTransactionPayload`.
  - Dogecoin rebroadcast reads the raw transaction from
    `signedTransactionPayload` (`AppState+SendFlow.swift`).
- **Advanced-mode override names are resolved in core**
  (`app/WalletRustDerivationBridge.swift`): curve, derivation algorithm,
  address algorithm, public-key format and script-type names pass through as
  `*OverrideName` request fields (before: Swift tables turned them into wire
  values).
- **Unused code deleted**: `LiveActivityManager.swift`
  (`SendTransactionLiveActivityManager`, no callers), `ActionResult.swift` (no
  callers), `ManagedTaskRegistry.swift` with `AppState.backgroundTasks`, and
  four unused wallet/transaction mutation helpers in
  `AppState+CoreStateStore.swift`.
- Total: 12 .swift files changed (3 deleted), +46 −367 lines; data and config
  files: `.gitignore`; test functions unchanged at 26.

## Beta 71: Merge derivation, registry and image helper files

- **Small Swift files merged; behaviour unchanged**
  - `Presets.swift` and `WalletDerivationLayer.swift` into
    `WalletDerivation.swift`; `ChainBackendModels.swift` into
    `RegistryModels.swift`; `SendPreviewStore.swift` into
    `SendPreviewTypes.swift`; `BundleImageLoader.swift` and `IconUIHelpers.swift`
    into `ImageRendering.swift`.
  - Renamed: `ContentView.swift` to `ViewExtensions.swift`,
    `AppState+RustObserver.swift` to `WalletBalanceObserver.swift`.
- Total: 10 .swift files changed (4 deleted), +211 −200 lines; data and config
  files: none; test functions unchanged at 26.

## Beta 69: Make testnets first-class chains

- **Testnets are first-class chains picked from the chain list**
  (`SeedDerivationChain` in `app/Models/CoreModels.swift`; "Testnets" category
  in `app/Wallets/WalletSetupViews.swift`)
  - 32 testnet chains: Bitcoin Testnet, Testnet4 and Signet; Litecoin, Bitcoin
    Cash, Bitcoin SV, Dogecoin, Zcash, Decred, Kaspa and Dash testnets; Ethereum
    Sepolia and Hoodi; Arbitrum, Optimism and Base Sepolia; BNB Chain Testnet;
    Avalanche Fuji; Polygon Amoy; Hyperliquid Testnet; Ethereum Classic Mordor;
    Tron Nile; Solana Devnet; XRP Ledger, Stellar, Sui, Aptos, TON and NEAR
    testnets; Cardano Preprod; Polkadot Westend; Monero Stagenet.
  - The separate derivation network argument (`WalletDerivationNetwork`,
    `networkPresets`) is removed: the chain identity carries mainnet or testnet;
    Bitcoin and Dogecoin address resolution pick the testnet chain from the
    wallet's network mode.
  - Advanced setup no longer has Bitcoin, Ethereum and Dogecoin network
    sections.
  - A testnet chain stores its derivation path in its mainnet counterpart's
    slot.
- Total: 12 .swift files changed, +187 −192 lines; data and config files:
  `Spectra.xcodeproj/` (1); test functions unchanged at 26.

## Beta 68: Add 16 chains to wallet setup and import

- **16 chains added to wallet setup and import** (descriptors in
  `app/Wallets/WalletSetupViews.swift`; `SeedDerivationChain` in
  `app/Models/CoreModels.swift`; `AppState+AddressResolution.swift`,
  `AppState+ReceiveFlow.swift`, `app/Wallets/WalletImportDraft.swift`)
  - Bitcoin family: Bitcoin Gold, Decred, Dash; EVM L1: Sei, Celo, Cronos,
    Sonic, Berachain; EVM L2: opBNB, zkSync Era, Unichain, Ink, X Layer; other:
    Zcash, Kaspa, Bittensor.
  - Each has address resolution, receive-address lookup, import selection, a
    stored derivation-path slot and an entry in
    `resources/strings/base/ChainWikiEntries.json` (not in the `en` or Chinese
    files).
- **Setup pages defined once as an ordered list** (new
  `app/Wallets/SetupFlow.swift`): step count, next and back come from the list;
  the advanced page is a side route outside the count.
- **All-chains picker with search, grouped by category** (new
  `app/Components/AllChainsSelectionView.swift`, split out of
  `WalletSetupViews.swift`)
- **Known Solana token metadata comes from core's built-in token list**
  (`knownTokenMetadataByMint` in `app/ChainTypes.swift`; before: nine
  mint addresses written out in Swift)
- **Wallet-derived caches assigned as one value** (new
  `app/App/WalletDerivedCache.swift`); new helpers `DebouncedAction`,
  `LoadingTaskRegistry`, `ManagedTaskRegistry`; `ActionResult` and typed
  identifiers (`Identifiers.swift`) added without callers.
- Total: 24 .swift files changed (8 new), +1743 −550 lines; data and config
  files: `resources/strings/base/ChainWikiEntries.json`; test functions
  unchanged at 26.

## Beta 67: Persist alerts, address book and history as records

- **Price alerts, the address book and history records persist as typed core
  records** (`app/App/WalletServiceBridge.swift` `loadPriceAlertStore`,
  `savePriceAlertStore`, `loadAddressBookStore`, `saveAddressBookStore`,
  `upsertHistoryRecords([HistoryRecord])`;
  `app/PersistenceStore.swift`): core's JSON encode/decode exports for
  these stores are gone.
- **EVM send overrides and results cross as typed records**
  (`app/AppState+SendExecution.swift`): nonce and custom fees go as
  `EvmSendOverridesInput` (before: a JSON fragment from
  `buildEvmOverridesJsonFragment`); the result is read from `result.evm`
  (before: decoded from `resultJson`).
- **Asset, contract and wallet detail screens restyled**
  (`AssetGroupDetailView`, `AssetContractsDetailView` in
  `app/Dashboard/DashboardViews.swift`; `WalletDetailView` in
  `app/Wallets/WalletFlowViews.swift`): backdrop, hero and stats cards, stat
  rows led by an orange SF Symbol.
- Docs: `docs/LiquidGlassUI.md` design baseline (backdrop on detail
  destinations, hero/content opacity bands, stat-row pattern, orange and red
  button tints) and corner-radius inventory.
- Total: 8 .swift files changed, +383 −259 lines; data and config files: none;
  test functions unchanged at 26.

## Beta 66: Add staking tab with per-chain screens

- **Staking tab lists the chains with protocol staking and opens a screen per
  chain** (`chainPickerCard`, `ChainStakingDetailView` in
  `app/Staking/StakingView.swift`)
  - Chains: Solana, Cardano, Sui, Aptos, NEAR, Polkadot, Internet Computer.
  - Stake, unstake, withdraw, restake and claim-rewards actions show a "Coming
    soon" alert (before: the tab was a "Staking (Coming Soon)" page).
- **Staking client stubs per chain** (new `app/`): every method throws
  `StakingError.NotYetImplemented`; the shared types (`StakingActionKind`,
  `StakingPosition`, `StakingValidator`, `StakingActionPreview`) come from
  core's bindings, with Swift display names.
- Total: 9 .swift files changed (8 new), +503 −25 lines; data and config files:
  none; test functions unchanged at 26.

## Beta 65: Add six EVM chains and group chain picker

- **Six EVM chains added: Polygon, Base, Linea, Scroll, Blast, Mantle**
  (`EVMChainContext` in `app/Send/SendPreviewTypes.swift`;
  `app/Models/CoreModels.swift`, `ChainRefreshDescriptors.swift`,
  `StoreHistoryRefresh.swift`; `resources/ChainVisualRegistry.json`;
  `ChainWikiEntries`)
  - EVM chain IDs 137, 8453, 59144, 534352, 81457 and 5000, derivation path
    `m/44'/60'/0'/0/0`.
  - Balance and history refresh, "load more" history, tracked tokens, wiki
    entries (base and `en` files) and chain visuals for each.
  - Stored seed derivation paths gain the six keys; a wallet stored without them
    loads with each chain's default path.
- **Wallet setup chain picker grouped into Bitcoin family, EVM L1, EVM L2 and
  Other** (`SetupChainCategory` in `app/Wallets/WalletSetupViews.swift`)
- **Fiat-rate refresh waits 60 s after a failed attempt**
  (`fiatRatesRetryBackoff` in `app/Dashboard/AppState+PricingFiat.swift`; before:
  a failure was retried on every maintenance tick, since only success stamped
  the time); the fiat-rate `NSLog` lines removed.
- Total: 21 .swift files changed, +680 −192 lines; data and config
  files: `resources/ChainVisualRegistry.json`,
  `resources/strings/base/ChainWikiEntries.json`,
  `resources/strings/en/ChainWikiEntries.en.json`; test functions unchanged at
  26.

## Beta 64: Remove marketDataId from coins and stored wallets

- **`marketDataId` removed from coins, tokens and stored wallets** (`Coin` in
  `app/Models/CoreModels.swift`; `RegistryModels.swift`,
  `PersistenceStore.swift`, `DashboardStore.swift`,
  `app/Wallets/WalletImportDraft.swift`); the token detail no longer shows
  "Market Data ID".
- Total: 14 .swift files changed, +90 −119 lines; data and config files: none;
  test functions unchanged at 26.

## Beta 63: Map CoinBadge asset identifier through a closure

- **`CoinBadge` maps its asset identifier through a closure instead of a method
  reference** (`app/Components/IconUIHelpers.swift`); behaviour unchanged.
- Total: 1 .swift file changed, +1 −1 lines; data and config files: none; test
  functions unchanged at 26.

## Beta 62: Remove CoinGecko API key and two pricing providers

- **CoinGecko API key setting removed**
  (`app/Views/PricingSettingsView.swift`, `app/App/AppState.swift`,
  `StoreLifecycleReset.swift`): prices are fetched without a key
  (`fetchPricesTyped(provider:coins:)`); the `coingecko.api.key` keychain entry
  is no longer read, written or cleared.
- **Binance and Coinbase Exchange removed as pricing providers**
  (`PricingProvider` in `app/Dashboard/AppState+PricingFiat.swift`)
- **The Etherscan API key is handed to core when set** (`setEtherscanAPIKey` in
  `app/App/WalletServiceBridge.swift`)
- **Fiat-rate refresh skips when one is already running**
  (`isRefreshingFiatRates`); `NSLog` lines added around price and fiat-rate
  refresh.
- **Chain wiki, asset detail and settings lists restyled** (`app/`)
  - The chain wiki is a searchable list (`ChainWikiViews.swift`).
  - The asset detail is a form (`DashboardViews.swift`).
  - Decimal-display and token-registry settings use the system search field.
  - The address-book intro text is removed.
- Tests: 0 new, 14 removed
  - Removed: `tests/ChainSupportTests.swift` (wiki entry for every
    registered chain, NEAR history parsing, Tron, Bitcoin Cash and XRP preset
    flavours, Bitcoin Testnet4 and Solana derivation outputs, preset
    listings).
- Total: 17 .swift files changed (1 deleted), +326 −611 lines; data and config
  files: `resources/strings/SettingsContent.json`,
  `resources/strings/SettingsContent.en.json`,
  `resources/strings/SettingsContent.zh-Hans.json`,
  `resources/strings/SettingsContent.zh-Hant.json`; test functions 40
  → 26.

## Beta 61: Move Donate into Settings and drop icon styles

- **Donate moves from the tab bar into Settings**
  (`app/App/MainTabView.swift`, `SettingsViews.swift`; `MainAppTab.donate`
  removed)
- **Fee Priorities and Icon Styles settings removed**
  (`ChainFeePrioritySettingsView.swift`, `TokenIconSettingsView.swift` and the
  icon components in `SettingsTokenComponents.swift` deleted): a coin badge
  shows the bundled artwork or a circle with the symbol's first letter; custom
  photos and per-token icon styles are gone, and `Coin.mark` is removed.
- **Token visuals come from core's built-in token list**
  (`TokenVisualRegistryCatalog.loadEntries` reads `listBuiltinTokens`; before:
  `TokenVisualRegistry.json`).
- **The chain visuals list more chains** (`resources/ChainVisualRegistry.json`);
  they and the buy-crypto providers are read from the bundle.
- **The report-a-problem URL is `https://spectrawallet.org/bug/`** (new
  `resources/AppLinks.json`; before: an example.com placeholder in
  `SettingsContent.json`)
- **Liquid Glass restyle** across Dashboard, History, Donations, Chain Wiki,
  wallet setup and wallet screens (system text styles, semantic colours, glass
  cards over `SpectraBackdrop`).
- **Wallet setup shows "Step N of M"; finishing an import returns to the
  dashboard** (`WalletSetupViews.swift`; `AppState+ReceiveFlow.swift` also pops
  the Add Wallet page)
- **Lock screen strings filled in** (`content.locked.*` in
  `RuntimeStrings.en.json` were their own keys).
- Docs: `docs/LiquidGlassUI.md` added: Apple's design principles and
  where Spectra departs, design baseline, corner-radius inventory.
- Total: 30 .swift files changed (2 deleted), +357 −773 lines; data and config
  files: `resources/strings/` (7), `resources/` (2); test functions unchanged
  at 40.

## Beta 60: Stop background work when there are no wallets

- **Background work stops when there are no wallets** (maintenance loop in
  `app/Send/AppState+SendFlow.swift`; `StorePersistenceNormalization.swift`)
  - The maintenance loop does not start without wallets and exits when the last
    wallet is removed; adding a wallet starts it and the balance refresh engine.
  - Removing the last wallet stops the balance refresh engine.
- **In the foreground, the maintenance loop polls every 30 s only while
  pending transactions need watching**
  (`app/Send/AppState+SendFlow.swift`); otherwise it sleeps one
  price-refresh interval (before: every 30 s).
- **Balance updates batch per `AppState` instance** (`pendingBalanceUpdates`,
  `balanceFlushTask`; before: static); the balance observer no longer re-runs
  wallet side effects that the batch flush already triggers.
- **Visual pass** (most views): `.secondary` text instead of opacity ramps,
  system text styles, `SpectraBackdrop` behind Dashboard, History, Staking and
  Donations.
- **Dashboard wallets are rows** (`app/Dashboard/DashboardViews.swift`;
  before: a paged carousel)
- **The About hero animation stops when the view disappears**
  (`app/Settings/AboutView.swift`)
- Total: 18 .swift files changed, +463 −529 lines; data and config files:
  none; test functions unchanged at 40.

## Beta 59: Split user preferences out of AppState

- **User preferences split out of `AppState` into `AppUserPreferences`** (new
  `app/App/AppUserPreferences.swift`, reached as `store.preferences`): hide
  balances, Face ID, auto-lock, strict RPC, biometric for sends,
  price/transaction/large-movement notifications, refresh frequency and
  large-movement thresholds; views that read only preferences are not
  invalidated by wallet or balance changes; persistence still goes through
  `AppState`.
- **Pure core calls memoized for view bodies** (new
  `app/Models/CachedCoreHelpers.swift`; `AddressValidationCache` in
  `AppState+AddressResolution.swift`): grouping keys, display decimals,
  stablecoin fallback prices, receive-address resolvers, private-key-hex checks
  (capped at 128 entries) and address validation.
- **Balance refresh follows the refresh-frequency preference**
  (`restartBalanceRefreshForCurrentConfiguration` in
  `AppState+BalanceRefresh.swift`): the interval is
  `automaticRefreshFrequencyMinutes` (default 5, at least 1) (before: fixed 30
  s); the engine stops while the app is inactive and restarts on activation and
  on a frequency change.
- **Icon cache bounded** (`app/Views/BundleImageLoader.swift`): 64 images and
  16 MB total cost (before: 256 images, no cost limit).
- **Dashboard and History split into smaller subviews**
  (`DashboardPortfolioHeader`, `DashboardActionButtons`,
  `HistoryControlsCard`)
- Total: 51 .swift files changed (2 new), +847 −514 lines; data and config
  files: none; test functions unchanged at 40.

## Beta 58: Add per-wallet derivation overrides to advanced setup

- **Advanced setup sets derivation overrides per wallet** (advanced page in
  `app/Wallets/WalletSetupViews.swift`; `resolvedDerivationOverrides` in
  `app/Wallets/WalletImportDraft.swift`; `CoreWalletDerivationOverrides` from
  core)
  - Ten optional fields: passphrase, mnemonic wordlist, PBKDF2 iteration count,
    salt prefix, HMAC master key, curve, derivation algorithm, address
    algorithm, public-key format, script type; a blank field keeps the chain
    preset's value.
  - With overrides set, import derives each chain's address one at a time with
    them (without overrides: one batch derivation with preset defaults, as
    before).
  - The overrides are stored on the wallet (`derivationOverrides` in
    `app/PersistenceStore.swift`; a wallet stored without them loads
    with none) and passed to every `executeSend`.
- **Simple or Advanced is chosen on the Add Wallet page** (segmented picker in
  `app/Wallets/AddWalletEntryView.swift`; `beginWalletImport(setupMode:)`,
  `beginWalletCreation(setupMode:)`): setup no longer opens on a "Choose Setup
  Type" page; watch-only always uses Simple.
- **Wallet-collection observation guards its continuation with an atomic flag**
  (`AtomicFlag` in `app/App/AppState.swift`), since `onChange` can fire from
  any actor.
- Total: 13 .swift files changed, +895 −409 lines; data and config files:
  none; test functions unchanged at 40.

## Beta 57: Take more send and pricing rules from core

- **More send, pricing and status rules now come from core**
  (`app/Send/AppState+SendFlow.swift`, `AppState+OperationalTelemetry.swift`,
  `Store+Notifications.swift`, `AppState+BalanceRefresh.swift`,
  `AppState+DiagnosticsEndpoints.swift`)
  - Ethereum custom-fee and manual-nonce validation, send-error classification
    (`EthereumSendErrorCode`, localized in Swift) and EVM recipient preflight
    warnings.
  - Price-alert evaluation, built-in token preference merge, and whether a
    live-price change rebuilds the dashboard.
  - Pending-transaction status polling: whether to poll, success and failure
    updates, stale pending failures, applying resolved statuses.
  - Operational event append, merging holdings from a balance summary, chain
    keypool state and its baseline.
- **History rows are computed directly from the store**
  (`app/History/HistoryView.swift`; before: cached `@State` rebuilt on change)
- **Token icon preferences observed through `TokenIconPreferences.shared`**
  (`app/Components/IconUIHelpers.swift`; before: `@AppStorage`)
- Tests: 1 new, 16 removed
  - Chain wiki 1: a registered chain without a wiki entry (replaces the
    per-chain wiki-presence tests).
  - Removed: EVM-context default and import-selection tests for Ethereum
    Classic, Avalanche, Hyperliquid, Aptos and ICP, per-chain wiki-presence
    tests, and the Solana mint-address and address-validator tests
    (`SolanaBalanceTests.swift` deleted); `NetworkClientTests.swift` renamed
    `ChainSupportTests.swift`.
- Docs: `DerivationTestingFormat.md` (typed UniFFI records
  replace the JSON payloads).
- Total: 33 .swift files changed (1 deleted), +689 −910 lines; data and config
  files: none; test functions 55 → 40.

## Beta 56: Split settings screens into one file each

- **Settings screens split into one file each** (from
  `app/Settings/SettingsViews.swift` into 18 new view files such as
  `PricingSettingsView.swift`, `PriceAlertsView.swift`, `AddressBookView.swift`,
  `LogsView.swift`; `MainTabView.swift`; send primary sections into
  `SendPrimarySectionsView.swift`); behaviour unchanged.
- **Built-in tokens read as typed records** (`listBuiltinTokens` returning
  `TokenEntry`; before: JSON parsed in `app/Models/StaticContentCatalog.swift`)
- **`Coin` reports its chain family** (`chainID`, `isUTXOChain`, `isEVMChain`,
  `isNativeCoin` in `app/Models/CoreModels.swift`, from the endpoint directory)
- **Hand-written send and receive `Binding` accessors removed**
  (`AppState+SendFlow.swift`, `AppState+ReceiveFlow.swift`)
- **Resetting custom token icons bumps an observable revision**
  (`TokenIconImageRevision`; before: deleted a UserDefaults key)
- Total: 32 .swift files changed (20 new), +1938 −1888 lines; data and config
  files: none; test functions unchanged at 55.

## Beta 55: Receive balances and history as typed records

- **Balance, history and preview data arrive from core as typed records**
  (`app/App/WalletServiceBridge.swift`, `app/ChainTypes.swift`,
  `StoreHistoryRefresh.swift`, `AppState+SendPreview.swift`,
  `AppState+SendFlow.swift`)
  - `fetchNativeBalanceSummary`, `fetchBitcoinHistorySnapshots`,
    `deriveBitcoinHdAddressStrings`, `fetchEvmHasContractCode` replace the JSON
    calls; the Swift JSON field decoders (`RustBalanceDecoder` field readers,
    `decodeRustHistoryJSON`) are gone.
  - The `…Json` variants of the app-core catalog, derivation and self-test
    exports are removed from the bindings; only state-persistence blobs stay
    JSON.
- **Chain names map to IDs in core** (`coreChainIdForName`; before: a Swift
  table in `SpectraChainID`); endpoint IDs, transaction explorer URLs and
  rebroadcast payloads also come from core.
- **The `RustStringEnum` protocol is removed**
  (`app/ChainTypes.swift`): the core enums behind `BitcoinNetworkMode`
  and the other typealiases conform to `RawRepresentable`, `CaseIterable`,
  `Codable` and `Identifiable` directly.
- **The balance observer receives the updated wallet summary**
  (`app/App/AppState+BalanceRefresh.swift`): core applies the balance to its
  store first and Swift only merges holdings (before: raw balance JSON).
- **Chain diagnostics screens are table-driven** (`StandardDiagnosticsChain`
  keyed by `AppChainID` in `app/Diagnostics/DiagnosticsViews.swift`; before: a
  per-chain view factory).
- **Views call `AppLocalization.string` and use `@Bindable` directly**
  (per-file localization wrappers and hand-written bindings removed)
- **4 English runtime strings added** for the operational events and
  owned-address management headings and empty states
  (`resources/strings/RuntimeStrings.en.json`)
- Total: 37 .swift files changed, +1621 −1931 lines; data and config files:
  `resources/strings/RuntimeStrings.en.json`; test functions unchanged at 55.

## Beta 54: Adopt Swift Observation and reformat sources

- **App state uses Swift Observation** (`@Observable` on `AppState`,
  `WalletDiagnosticsState`, `WalletChainDiagnosticsState`, `WalletImportDraft`
  and the other observable stores; before: `ObservableObject` with `@Published`
  and Combine)
  - Views hold the store as a plain property; `ViewRefreshSignal` removed.
  - Wallet-collection side effects run from an observation task (before: a
    debounced Combine sink); diagnostics persistence is debounced with a `Task`
    (before: `DispatchWorkItem`).
- **The Swift sources reformatted** (140 columns,
  4-space indent)
- **Derivation JSON entry points removed**
  (`WalletDerivationLayer.derive(jsonData:)` and `derive(jsonString:)`, with
  their refusals of custom iteration counts and HMAC keys)
- **Endpoint catalog uses core's typed records** (`AppEndpointRecord =
  AppCoreEndpointRecord`, `appCoreEndpointRecordsForChain` in
  `app/Settings/AppEndpointDirectory.swift`; before: JSON decoded
  in Swift).
- **Unused `ChainEndpointReliability` removed** (UserDefaults-backed endpoint
  success counters with no callers), with core's
  `coreOrderEndpointsByReliability` and `coreRecordEndpointAttempt`.
- **A coin's colour is derived from its symbol** (`Coin.color`; the stored
  colour and per-holding overrides removed from `CoreModels.swift` and
  `DashboardStore.swift`)
- Total: 62 .swift files changed, +9561 −4453 lines; data and config files: none; test functions unchanged at 55.

## Beta 53: Return wallet and transaction ownership to AppState

- **Wallets, transactions and the address book are owned by Swift again**
  (`app/App/AppState.swift`, `AppState+CoreStateStore.swift`,
  `AppState+RustObserver.swift`)
  - The `@Published` arrays are canonical and persist through
    `PersistenceStore.swift` into core's SQLite store (before: mirrors of a core
    store, written through `storeWallets*`, `storeTransactions*`,
    `storeAddressBook*` and refreshed by an `AppStateObserver` callback).
  - Derived caches (wallet lookup, portfolio holdings, send and receive
    availability, token preferences) are stored on `AppState` (before: kept in
    core behind the `caches*` exports).
  - Scalar UI state is stored on `AppState` (before: core's `AppShellState`).
  - Core's state store, caches, shell state and observer exports are gone from
    the bindings; only the balance-refresh observer remains.
- **`WalletRustAppCoreBridge` removed; callers use the `corePlan*` exports
  directly** (`app/RustBridge/WalletRustAppCoreBridge.swift` deleted)
- **User-facing messages built in Swift** (`AppState+SendFlow.swift`,
  `AppState+SendExecution.swift`, `AppState+PricingFiat.swift`): Ethereum
  send-error mapping, EVM contract-preflight reasons, send-balance validation
  messages and fiat currency names (before: returned as strings by
  `coreMapEthereumSendError`, `coreEvmPreflightContractReasons`,
  `coreValidateSendBalance`, `coreFiatCurrencyDisplayName`).
- **Self-test results are typed outcomes localized in Swift**
  (`ChainSelfTestOutcome.displayMessage` in
  `app/DiagnosticsStore.swift`); `selfTestsRunEthereumRpc` added.
- **Tabs are built eagerly again** (`LazyTab` removed from
  `app/Settings/SettingsViews.swift`).
- **Add Wallet pushes the importer** (`navigationDestination` to `SetupView` in
  `app/Wallets/AddWalletEntryView.swift`).
- Total: 23 .swift files changed (1 deleted), +682 −1080 lines; data and
  config files: none; test functions unchanged at 55.

## Beta 52: Isolate send previews and tab selection from AppState

- **Send previews live in their own observable store** (new
  `app/Send/SendPreviewStore.swift`; `AppState` forwards): preview updates no
  longer invalidate every view observing `AppState`.
- **Tab selection lives in its own observable** (`AppTabSelection` in
  `app/App/AppStateTypes.swift`); `AppState` no longer forwards the
  diagnostics states' `objectWillChange`.
- **Dashboard, history and wallet rows are `Equatable` views; long stacks are
  `LazyVStack`** (`DashboardViews.swift`, `HistoryView.swift`,
  `SettingsViews.swift`, `SendFlowViews.swift`)
- **Decoded icons cached in memory** (`NSCache` of 256 images in
  `app/Views/BundleImageLoader.swift`; 128 custom token images in
  `IconUIHelpers.swift`)
- **Risk-probe settings for Litecoin, Dogecoin, Solana, XRP Ledger, Monero, Sui
  and Aptos come from core** (`coreSimpleChainRiskProbeConfig`; before: balance
  field and divisor per chain in Swift); fiat currency names from
  `coreFiatCurrencyDisplayName`.
- **`Localizable.strings` added for `en`, `zh-Hans` and `zh-Hant`** with
  "Language" and "Settings"
- Total: 31 .swift files changed (1 new), +330 −218 lines; data and config
  files: `resources/en.lproj/Localizable.strings`,
  `resources/zh-Hans.lproj/Localizable.strings`,
  `resources/zh-Hant.lproj/Localizable.strings`; test functions
  unchanged at 55.

## Beta 51: Use core's derivation presets and endpoint directory

- **Derivation presets and the endpoint directory now ship in core**
  (`app/Derivation/DerivationPresets.json`,
  `DerivationRequestCompilationPresets.json`,
  `app/RustBridge/AppEndpointDirectory.json` deleted, moved to spectra-core's
  `core/embedded/`): the Swift preset structs and enums are replaced by core's
  types (`app/Presets.swift`).
- **More app logic now in core** (`AppState+AddressResolution.swift`,
  `AppState+ReceiveFlow.swift`, `RegistryModels.swift`,
  `Store+Formatting.swift`, `StoreLifecycleReset.swift`,
  `MaintenanceStore.swift`, `StorePersistenceNormalization.swift`)
  - Choosing the derived or stored address, with validation and normalization
    (`corePlanResolveDerivedOrStoredAddress`).
  - The receive-address resolver per chain (`corePlanReceiveAddressResolver`).
  - Icon identifiers, canonical chain components and display marks.
  - Which chains are priced, whether a wallet exists for a chain, the reset
    dispatch plan, earliest transaction dates, active wallet transaction IDs,
    the normalized history signature, the pending-refresh interval and the
    portfolio composition signature.
- Total: 15 .swift files changed, +261 −324 lines; data and config files:
  `app/Derivation/DerivationPresets.json`,
  `app/Derivation/DerivationRequestCompilationPresets.json`,
  `app/RustBridge/AppEndpointDirectory.json`; test functions unchanged at
  55.

## Beta 50: Move diagnostics state and operational logs to core

- **Chain diagnostics state and operational logs moved to core**
  (`app/Diagnostics/WalletDiagnosticsState.swift`)
  - The 24 per-wallet diagnostic dictionaries live in core's diagnostics
    registry; Swift accessors delegate to it and bump `diagnosticsRevision`.
  - Operational logs and chain sync state persist in core's SQLite store
    (`saveState`/`loadState`) and load at launch through `loadFromSQLite()`
    (before: UserDefaults keys `operational.logs.v1` and `chain.sync.state.v1`;
    the UserDefaults readers are removed).
- **Legacy Dogecoin keypool and owned-address UserDefaults readers removed**
  (`app/PersistenceStore.swift`): only the per-chain maps load.
- **Price merging and display rules now come from core**
  (`AppState+PricingFiat.swift`, `Store+Formatting.swift`,
  `DashboardViews.swift`, `StoreHistoryRefresh.swift`): live-price and fiat-rate
  merges, degraded-detail normalization and templates, fiat amount formatting,
  minimum visible amount, stablecoin fallback prices, dashboard grouping keys
  and supported-token entries, normalized refresh targets, EVM transaction
  record planning.
- **`AddressValidation` collapsed into `isValid(_:kind:networkMode:)` and
  `normalized(_:kind:networkMode:)`** (new
  `app/AppState+AddressResolution.swift`, with the address resolvers
  moved out of `AppState+SendFlow.swift`)
- **Swift files consolidated**: `AppEndpointDirectory.swift` into
  `AppEndpointDirectory.swift`; `AppLocalization` into
  `StaticContentCatalog.swift`; `SpectraSecretStoreAdapter` into
  `SecureStores.swift`; `PersistenceModels` into `PersistenceStore.swift`;
  `MaintenanceIntervals` and `RefreshPlan` into `MaintenanceStore.swift`;
  diagnostics files into `WalletDiagnosticsState.swift` and
  `DiagnosticsStore.swift`.
- Total: 54 .swift files changed (1 new, 21 deleted), +2070 −2426 lines; data
  and config files: none; test functions unchanged at 55.

## Beta 49: Share one send path for simple native chains

- **Simple native-chain sends share one path** (`submitSimpleNativeChainSend` in
  `app/AppState+SendExecution.swift`): Sui, Aptos, TON, NEAR, Polkadot,
  Stellar, XRP Ledger, Cardano and Monero.
- **Derivation-path parsing, private-key hex checks and large-movement
  evaluation now in core** (`coreParseDerivationPath`,
  `coreDerivationPathReplacingLastTwo`, `coreDerivationPathString`,
  `corePrivateKeyHexIsLikely`, `coreEvaluateLargeMovement`); Swift's
  `DerivationPathParser` and `PrivateKeyHex` removed.
- **Persistence and rebuilds debounced** (`app/App/AppState.swift`): price
  alerts and address book 100 ms, live prices 200 ms, token-preference rebuild
  and wallet-collection side effects 30 ms (before: on every change).
- **Settings setters publish only on a change** (`notifyIfChanged`; before:
  every set sent `objectWillChange`); keypool and owned-address maps persist
  only the chains that changed (before: all chains).
- **Per-chain `has…Wallets` properties replaced by `hasWalletForChain(_:)`**
  (`AppState+PricingFiat.swift`, `app/Fetch/WalletFetchLayer.swift`); Dogecoin
  owned addresses read the shared per-chain map (`dogecoinOwnedAddressMap`
  facade removed).
- **Unused `SeedPhraseSafety`, `SendPayloadBuilder` and `WalletAddressInventory`
  removed**
- Total: 22 .swift files changed (4 deleted), +322 −663 lines; data and config
  files: none; test functions unchanged at 55.

## Beta 48: Replace JSON with typed records across the bridge

- **Typed UniFFI records replace JSON across the core bridge**
  (`app/RustBridge/WalletRustAppCoreBridge.swift`,
  `WalletRustAppCoreBridgeTypes.swift`,
  `app/WalletRustDerivationBridge.swift`,
  `app/Fetch/SelfTests.swift`)
  - App-core catalogs (chain descriptors, backends, presets, endpoints, explorer
    entries, diagnostics checks), derivation (derive, signing material, all
    addresses), self-tests, asset decimals, high-risk send reasons and address
    validation take and return records.
  - The Swift mirror types (`WalletRust*`) and their `toFFI`/`toWalletRust`
    converters are deleted.
- **Sends go through one core call**
  (`WalletServiceBridge.executeSend(SendExecutionRequest)` in
  `app/AppState+SendExecution.swift`): Bitcoin, the other UTXO chains,
  EVM, Dogecoin, Tron, Solana, XRP Ledger, Stellar, Monero, Cardano, Sui, Aptos,
  TON, Internet Computer, NEAR and Polkadot; the balance check before sending is
  `coreValidateSendBalance` (before: per-chain `signAndSend*WithDerivation`
  calls).
- **Seed encryption and the seed password verifier run in core**
  (`app/App/SecureStores.swift`):
  `encryptSeedEnvelope`/`decryptSeedEnvelope` with the Keychain-held master key,
  `createPasswordVerifier`/`verifyPasswordVerifier` (before: AES-GCM with
  CryptoKit and PBKDF2 with CommonCrypto in Swift); Keychain storage stays in
  Swift.
- **Wallet import drafts are validated in core**
  (`coreValidateWalletImportDraft` from `app/Wallets/WalletImportDraft.swift`;
  before: per-chain watch-address checks in Swift).
- **Swift chain providers and the endpoint registry removed**
  (`app/ProviderCatalog/ChainProviders.swift`,
  `app/Fetch/ChainBackendRegistry.swift` deleted): Esplora,
  Blockchair/ActorForth, WhatsOnChain, Aptos, Monero, TON, Polkadot and Solana
  response types and URL builders; lookups go through `AppEndpointDirectory`
  backed by core's catalog.
- **Swift derivation wrappers removed** (`WalletDerivationEngine.swift`,
  `SeedPhraseAddressDerivation.swift`, `SeedPhraseSigningMaterial.swift`
  deleted); `WalletDerivationLayer` calls core's derivation directly;
  `WalletAddressResolver` folded into `AppState+SendFlow.swift`.
- **Persistence uses typed core records**
  (`app/PersistenceStore.swift`): app settings (`PersistedAppSettings`),
  keypool state, owned addresses, history records and wallet summaries (before:
  JSON strings).
  - Dogecoin keypool and owned addresses join the per-chain maps (before:
    separate Dogecoin maps).
  - The wallet core snapshot (legacy wallet-store migration and export,
    persisted snapshot, secret index) is removed, with core's
    `coreMigrateLegacyWalletStoreJson` and `coreExportLegacyWalletStoreJson`.
- **Shell-state setters publish only on a change** (`notifyIfChanged` in
  `app/App/AppState.swift`)
- Total: 51 .swift files changed (6 deleted), +1619 −4656 lines; data and
  config files: `Spectra.xcodeproj/project.pbxproj`; test functions
  unchanged at 55.

## Beta 47: Add Swift 6 concurrency annotations and per-locale strings

- **Swift 6 strict-concurrency annotations** across the bridges, derivation and
  models (`nonisolated`, `Sendable`); `scripts/bindgen-ios.sh` marks generated
  functions and initializers `nonisolated`.
- **Runtime strings load per locale** (`app/Views/AppLocalization.swift`):
  `RuntimeStrings.manifest.json` first, then `RuntimeStrings.<locale>.json` on
  demand from `strings/` (before: one `RuntimeStrings.json` with every locale).
- **Hard-coded UI text localized** (send, receive, dashboard, wallet setup,
  wallet flow, staking, add-wallet and history views); runtime strings `en` 1053
  → 1101, `zh-Hans` and `zh-Hant` 1104 → 1151.
- **Static JSON and the BIP-39 word list come from core first**
  (`loadFromRustCore` via `coreStaticResourceJson` in
  `app/Models/StaticContentCatalog.swift`; `bip39EnglishWordlist()`); bundle
  fallbacks use the new `strings/` paths.
- **Core planning calls no longer throw; the Swift fallbacks are gone**
  (`AppState+ImportLifecycle.swift`, `StorePersistenceNormalization.swift`,
  `StoreHistoryRefresh.swift`): owned-address aggregation, receive selection,
  transaction merge, derived-state and transfer-availability planning, history
  pagination.
- **Derived-cache rebuilds publish one revision** (`batchCacheUpdates` in
  `app/App/AppState.swift`)
- Total: 36 .swift files changed, +491 −489 lines; data and config files:
  `resources/strings/RuntimeStrings.en.json`,
  `resources/strings/RuntimeStrings.zh-Hans.json`,
  `resources/strings/RuntimeStrings.zh-Hant.json`, `scripts/bindgen-ios.sh`,
  `Spectra.xcodeproj/project.pbxproj`; test functions unchanged at 55.

## Beta 46: Split runtime strings by locale

- **Runtime strings split by locale** (no Swift change in this commit)
  - `RuntimeStrings.json`, which held every locale, split into
    `RuntimeStrings.en.json`, `RuntimeStrings.zh-Hans.json`,
    `RuntimeStrings.zh-Hant.json` and `RuntimeStrings.manifest.json`.
  - `TokenVisualRegistry.json` removed here; it moved to `core/embedded/` in
    the core repository.
- Total: no .swift files changed; data and config files: `resources/strings/`
  (4), `resources/` (1), `resources/Localization/` (1); test functions
  unchanged at 55.

## Beta 45: Share UTXO address discovery with Bitcoin and Dogecoin

- **Dogecoin uses the shared UTXO address discovery and receive reservation**
  (`app/ChainRefreshDescriptors.swift`, `AppState+SendFlow.swift`):
  address validation and the activity check (`balance_koin` or history from
  core) join Bitcoin Cash, Bitcoin SV and Litecoin.
- **Bitcoin refresh runs UTXO address discovery and receive reservation**; deep
  discovery no longer special-cases Bitcoin outside `supportsDeepUTXODiscovery`.
- **History-only refresh for Bitcoin, Bitcoin Cash, Bitcoin SV, Litecoin,
  Dogecoin, Ethereum Classic, Avalanche, Polkadot, Aptos and ICP**
  (`executeHistoryOnly`); Ethereum Classic history is now fetched on refresh and
  on a user refresh.
- **Avalanche "load more" history pages for the selected wallets**
  (`app/Fetch/WalletFetchLayer.swift`; before: `loadMore: false`)
- **Tabs other than Home are built on first selection** (`LazyTab` in
  `app/Settings/SettingsViews.swift`)
- **Litecoin-specific HTTP retry profiles removed from core**; diagnostics
  probes use `.diagnostics`.
- Total: 5 .swift files changed, +60 −23 lines; data and config files: none;
  test functions unchanged at 55.

## Beta 43: Consolidate provider files and type secret-store callbacks

- **Secret-store callbacks are typed by secret class and throw**
  (`app/Shell/SpectraSecretStoreAdapter.swift`; `SecretStoreImpl` in core's
  bindings)
  - `loadSecret`, `saveSecret`, `deleteSecret` and `listKeys` take a
    `SecretClass` (seed, private key, generic) and pick `SecureSeedStore`,
    `SecurePrivateKeyStore` or `SecureStore` by it (before: by key prefix
    `wallet.seed.` or `wallet.privatekey.`).
  - A missing secret throws `SecretStoreError.NotFound` and a seed Keychain
    failure throws `Backend` (before: `nil` or `false`).
- **`RustStringEnum` compares cases by name** (`app/ChainTypes.swift`),
  so `rawValue` and `==` no longer call each other.
- **`scripts/bindgen-ios.sh` writes its Swift 6 patch through a temp file
  outside the output folder**, so Xcode's synchronized group does not pick up a
  transient file.
- **Swift files consolidated**: eight provider files into
  `app/ProviderCatalog/ChainProviders.swift`; `ChainRefresh.swift` and
  `ChainRefreshRouter.swift` into `ChainRefreshDescriptors.swift`;
  `RefreshSignal.swift` into `RefreshPlan.swift`; `PortfolioStore.swift` into
  `AppState.swift`; `FlowStore.swift` renamed `AppState+Bindings.swift` and
  absorbs `ReceiveFlowStore.swift`; `MainAppTab.swift` into
  `AppStateTypes.swift`, `StoreLocalization.swift` into
  `Store+Formatting.swift` and `DiagnosticsTypeAliases.swift` into
  `StoreDiagnosticsTypes.swift`; empty Dogecoin and Litecoin balance test
  classes deleted.
- Docs: deleted `tests/TESTING_WORKFLOW.md`.
- Total: 31 .swift files changed (1 new, 18 deleted), +817 −802 lines; data
  and config files: `scripts/bindgen-ios.sh`,
  `Spectra.xcodeproj/project.pbxproj`; test functions unchanged at 55.

## Beta 42: Purge partial-download placeholders before the Rust build

- **The Rust build phase first deletes partial-download placeholder files**
  (`Spectra.xcodeproj/project.pbxproj`): `.!NNNN!name` copies under the source
  root, which Xcode would otherwise try to compile.
- Total: no .swift files changed; data and config files:
  `Spectra.xcodeproj/project.pbxproj`; test functions unchanged at 55.

## Beta 40: Observe core state and delete HTTP retry layer

- **Rust pushes wallet, transaction, address-book and diagnostics changes to the
  app** (new `app/AppState+RustObserver.swift`, `AppStateRustObserver`):
  `AppState` registers an implementation of the generated `AppStateObserver`
  trait in `init()`; each callback hops to the main actor and replaces the
  matching `@Published` mirror, or sends `objectWillChange` for diagnostics.
- **Swift HTTP retry layer deleted** (`app/Fetch/NetworkClient.swift`):
  `NetworkRetryProfile`, `NetworkRetryPolicy`, `NetworkResilience`,
  `LiveSpectraNetworkClient` and the queued stub client are removed; EVM
  endpoint diagnostics post JSON-RPC through the generated `httpPostJson`
  (`AppState+SendFlow.swift`).
- **`EthereumRPCProvider` deleted**
  (`app/ProviderCatalog/EthereumRPCProvider.swift`) with its JSON-RPC request
  and response types.
- **EVM replacement fees and contract preflight decided in Rust**
  (`app/Send/AppState+SendFlow.swift`)
  - Speed-up and cancel fees come from `coreEvmReplacementFeeBump` (defaults 4
    and 2 gwei; before: the same rule, +20 % with a 0.1 gwei floor, in Swift).
  - Send warnings about a contract recipient or a missing token contract come
    from `coreEvmPreflightContractReasons`, given the fetched bytecode (before:
    built in Swift).
- **Diagnostics compatibility shims deleted**
  (`app/Shell/DiagnosticsTypeAliases.swift`); call sites use the generated
  names (`walletId`, `coinGeckoId`, `bitcoinSvAddress`, `CoreCoin`) across
  shell, send and view files.
- Tests: 0 new, 2 removed
  - Removed: the network-client tests of queued stub responses (consumed in
    order, kept apart per HTTP method), with the stub client.
- Total: 41 .swift files changed (1 new, 3 deleted), +565 −1005 lines; data
  and config files: none; test functions 57 → 55.

## Beta 39: Rename WalletStore to AppState

- **`WalletStore` renamed `AppState`** (new `app/App/AppState.swift`,
  `AppStateTypes.swift`; `WalletStore+*.swift` → `AppState+*.swift`;
  `tests/AppStateTests.swift`)
- **Rust owns wallets, transactions and the address book; `AppState` keeps
  `@Published` mirrors** (new `app/App/AppState+CoreStateStore.swift`)
  - Every mutation goes through helpers (`setWallets`, `upsertWallet`,
    `removeWallet`, transaction and address-book equivalents) that call the
    generated `store*` functions first and then update the mirror.
  - Derived caches (portfolio, send- and receive-enabled wallets, token
    preferences, signing-material and password-protected wallet IDs, ENS
    results, dashboard pins, …) are replaced in Rust through `caches*` calls;
    keypool state and diagnostics are stored through `storeChainKeypoolState`
    and `storeDiagnostics`.
- **App model types are the generated Rust records**
  (`app/Models/CoreModels.swift`, `PersistenceModels.swift`,
  `RegistryModels.swift`, `app/ChainTypes.swift`): `Coin`,
  `ImportedWallet`, `TransactionKind`, `TransactionStatus`,
  `PriceAlertCondition`, `SeedDerivationPreset`, `SeedDerivationPaths`,
  `BitcoinNetworkMode`, `DogecoinNetworkMode` and the per-chain
  history-diagnostics structs become typealiases of `Core*` records with Swift
  extensions; new `app/Shell/DiagnosticsTypeAliases.swift` maps old names and
  field spellings.
- **Send parameters built by Rust** (`app/AppState+SendExecution.swift`,
  new `app/Send/SendPayloadBuilder.swift`): every chain's sign-and-send
  payload comes from a generated `build…SendPayload` function (amount conversion
  and JSON in Rust); before: JSON assembled by Swift string interpolation.
- **In-app chain self-tests run in Rust** (`app/Fetch/SelfTests.swift`,
  `selfTestsRunChainJson`, `selfTestsRunAllJson`): each chain suite returns
  Rust's results; a failed bridge call is reported as one failed check.
- Tests: 0 new, 10 removed
  - Removed: in-app self-test checks (Dogecoin and Ethereum address acceptance
    and rejection, checksum mutation, receive-address normalization, seed
    derivation, single-provider configuration, transfer pagination), moved to
    Rust.
- Total: 75 .swift files changed (8 new, 6 deleted), +4510 −5875 lines; data and
  config files: none; test functions 67 → 57.

## Beta 37: Add Makefile and iOS build scripts; pass typed records to core

- **Makefile and iOS build scripts** (new `Makefile`, `scripts/build-ios.sh`,
  `scripts/bindgen-ios.sh`)
  - `make ios` builds `libspectra_core.a` from the spectra-core checkout given by
    `SPECTRA` for device and simulator (simulator slices merged with `lipo` into
    `build/apple/`) and generates the Swift bindings into
    `app/generated/` with the Swift 6 isolation patch.
- **App-core bridge passes typed UniFFI records instead of JSON strings**
  (`app/RustBridge/WalletRustAppCoreBridge.swift`,
  `WalletRustAppCoreBridgeTypes.swift`): wallet import planning, maintenance and
  refresh plans, history normalization and merge, EVM and Dogecoin targets,
  transfer availability, derived state, receive selection, self-send
  confirmation and send routing convert through `toFFI()` and `toWalletRust()`;
  the maintenance, refresh, history, target, transfer, derived-state, receive,
  self-send, routing and merge planners stop throwing.
- **`Package.resolved` no longer tracked** (KeychainAccess stays referenced by
  the project)
- Total: 2 .swift files changed, +835 −114 lines; data and config files:
  `scripts/` (2), `Makefile`, `Spectra.xcodeproj/` (2); test functions
  unchanged at 67.

## Beta 36: Drop unused package dependencies and fold sub-stores

- **Swift package dependencies removed except KeychainAccess**
  (`Spectra.xcodeproj/project.pbxproj`, `Package.resolved`): `wallet-core`
  (WalletCore, WalletCoreSwiftProtobuf), `bdk-swift`, `BigInt` and
  `solana-swift` are dropped from the project.
- **Remaining per-chain balance services, providers and engine helpers deleted**
  (`app/*Balance.swift`, `EVMBalance.swift`,
  `RustBalanceDecoder.swift`; `app/ProviderCatalog/ChainProviderCatalog.swift`
  and the BlockCypher, Horizon, NEAR RPC, Rosetta, Sui RPC and XRPL providers;
  `UTXOAddressCodec.swift`, `UTXOEngineSupport.swift`, `UTXOEngineTypes.swift`,
  the EVM utility files); the types callers still use are gathered in new
  `app/ChainTypes.swift`.
- **Sub-stores folded into `WalletStore`** (`app/`,
  `app/Store/WalletStore.swift`): `DashboardState`, `FlowState`,
  `PortfolioState`, `RuntimeState`, `RuntimeStore`,
  `RuntimeSendPreparationStore`, `SendState`, `SendPreviewStore`,
  `SendExecutionStore`, `TransactionState` and `TransactionStore` are deleted;
  their properties are `@Published` on `WalletStore`.
- **Send layers become `WalletStore` extensions**
  (`app/WalletStore+SendExecution.swift`, `+SendPreview.swift`,
  `+SendRouting.swift` replace the `WalletSend*Layer.swift` files);
  `SendMachineDriver.swift`, never instantiated, is deleted.
- **History arrives as normalized records from Rust**
  (`app/StoreHistoryRefresh.swift`,
  `fetchNormalizedHistoryJSON`): Rust normalizes each chain's response and Swift
  maps it to `TransactionRecord` with source `rust`, including the Bitcoin and
  Dogecoin pages.
- **High-risk send reasons evaluated in Rust**
  (`app/Send/WalletStore+SendFlow.swift`,
  `coreEvaluateHighRiskSendReasonsJson`).
- **Bridge types split out** (new
  `app/RustBridge/WalletRustAppCoreBridgeTypes.swift`,
  `WalletRustDerivationBridgeTypes.swift`).
- Total: 82 .swift files changed (6 new, 47 deleted), +3525 −5293 lines; data
  and config files: `Spectra.xcodeproj/project.pbxproj`,
  `Spectra.xcodeproj/project.xcworkspace/xcshareddata/swiftpm/Package.resolved`;
  dependencies: removed wallet-core 4.6.0, bdk-swift 2.3.1, BigInt 5.7.0,
  solana-swift 5.0.0 (`Spectra.xcodeproj/project.pbxproj`;
  `Package.resolved` also drops secp256k1.swift 0.1.7, task-retrying-swift
  2.0.0, tweetnacl-swiftwrap 1.1.0), KeychainAccess 4.2.2 remains; test
  functions unchanged at 67.

## Beta 35: Save settings as one record in core

- **The build phase builds and links core's library under its new name,
  `libspectra_core.a`** (`Spectra.xcodeproj/project.pbxproj`; before:
  `libspectra_derivation.a`); the exported function set is unchanged.
- **Settings saved as one record in Rust SQLite**
  (`app/Store/WalletStore.swift`,
  `app/PersistenceStore.persistAppSettings`)
  - Each setting's `didSet` writes the whole `PersistedAppSettings` (pricing and
    fiat providers, RPC endpoints and API keys, Monero backend, network modes,
    Esplora endpoints, stop gap, fee priorities, privacy, notification and
    refresh settings) instead of its own `UserDefaults` key.
  - The SQLite reload also restores fiat rates and per-chain display decimals.
- **Transaction history persisted in Rust SQLite** (`PersistenceStore.swift`,
  `WalletServiceBridge` history-record calls): history loads from
  `fetchAllHistoryRecords` (one base64 payload per record); the Swift
  `HistoryDatabaseStore` is deleted (`app/Fetch/Support/HistoryStore.swift`).
- **Send previews for Solana, XRP, Stellar, Monero, Cardano, Sui, Aptos, TON,
  ICP, NEAR and Polkadot from one Rust call**
  (`app/Send/Layers/WalletSendPreviewLayer.swift`,
  `refreshSimpleChainSendPreview`, `fetchSimpleChainSendPreview`; before:
  separate fee-estimate and balance calls per chain).
- **Unused bridge wrappers removed** (`WalletRustAppCoreBridge.swift`:
  bootstrap, localized and static documents, state reducer, balance-refresh,
  balance-health, send-routing and UTXO planners)
- **Monero backend URL and API-key helpers removed**
  (`app/Fetch/Services/MoneroBalance.swift`)
- Total: 15 .swift files changed (1 deleted), +375 −799 lines; data and config
  files: `Spectra.xcodeproj/project.pbxproj`; test functions unchanged at
  67.

## Beta 34: Add a bundle image loader for token icons

- **Token icons are drawn through a bundle image loader** (new
  `app/Views/BundleImageLoader.swift`;
  `app/Components/IconUIHelpers.swift`): the artwork icon style draws
  from it.
- Total: 2 .swift files changed (1 new), +39 −1 lines; test functions
  unchanged at 67.

## Beta 33: Compact Swift sources and fold per-chain code paths

- **Swift sources compacted** (about 150 files across `app/` and `tests/`)
  - Blank lines and most comments removed; short bodies and declarations are
    written on fewer lines.
- **Per-chain code paths folded into shared helpers**
  (`app/Send/WalletStore+SendFlow.swift`,
  `app/Send/Layers/WalletSendExecutionLayer.swift`,
  `WalletSendPreviewLayer.swift`, `SendMachineDriver.swift`,
  `app/Store/WalletStore+DiagnosticsEndpoints.swift`,
  `app/Diagnostics/StoreDiagnosticsExport.swift`)
  - Sends go through `submitUTXOSatChainSend`, `submitSeedPubKeyChainSend` and
    `submitDualKeyChainSend`; UTXO previews through
    `refreshUTXOSatChainPreview`.
  - Diagnostics use shared runners for EVM, UTXO-style and Rust-history chains
    and shared JSON exporters.
  - The per-chain user-facing send-error formatters (Aptos, Cardano, ICP,
    Monero, NEAR, Polkadot, Stellar, Sui, TON, XRP) are removed.
- **Balance updates go through a wallet state held in Rust**
  (`app/App/WalletStore+BalanceRefresh.swift`,
  `app/App/WalletServiceBridge.swift`)
  - `applyRustBalance` sends each pushed balance to `updateNativeBalance` and
    merges the returned holding amounts; the per-chain `apply…Balance(s)`
    functions are replaced by `initialNativeHolding`, `mergeNativeHolding` and
    `applyEVMTokenHoldings`.
  - Imported wallets are upserted into the Rust state
    (`WalletStore+ReceiveFlow.swift`); keypool state and owned addresses are
    written to Rust SQLite as they change
    (`StorePersistenceNormalization.swift`).
- Tests: 0 new, 4 removed
  - Removed: the Bitcoin balance tests
    (`tests/Balance/BitcoinBalanceTests.swift` deleted): Blockstream
    balance, deterministic stub failures, Mempool fallback, Blockchair
    transaction status.
- Total: 158 .swift files changed (1 deleted), +7375 −35219 lines; data and
  config files: none; test functions 71 → 67.

## Beta 32: Refresh balances through the core's refresh engine

- **Balance refresh runs in a Rust engine that pushes results to the app** (new
  `app/Fetch/WalletBalanceObserver.swift`;
  `app/App/WalletStore+BalanceRefresh.swift`; generated
  `BalanceRefreshEngine`, `BalanceObserver`)
  - `setupRustRefreshEngine` registers the observer, hands the engine each
    wallet's chain and address, and starts a 30-second cycle.
  - `onBalanceUpdated` decodes the native amount per chain (sats, wei, lamports,
    drops, …) into the wallet's holdings; `onRefreshCycleComplete` clears the
    refreshing flag and records the time.
  - Every per-chain `refresh…Balances()` triggers an immediate Rust cycle; the
    Swift balance fetch layer is deleted (`WalletFetchBalanceRefresh.swift`,
    `WalletFetchRefreshScheduler.swift`, most of `WalletFetchLayer.swift`).
- **History pagination state kept in Rust**
  (`app/StoreHistoryRefresh.swift`,
  `app/Store/WalletStore.swift`): the per-chain cursor, page and
  exhausted-wallet properties leave `WalletStore`; the setting changes that
  cleared them call `resetHistoryForChain`.
- **Seed import derives every chain's address in one Rust call**
  (`app/Receive/WalletStore+ReceiveFlow.swift`,
  `WalletRustDerivationBridge.deriveAllAddresses`; before: one background
  derivation per chain).
- **Keypool state loads from Rust SQLite**
  (`app/PersistenceStore.swift`): when present it replaces the
  Dogecoin and per-chain keypool maps.
- **Bitcoin engine deleted; balance and history fetching leave the UTXO balance
  services** (`app/Send/Engines/BitcoinEngine.swift` deleted;
  `app/Fetch/Services/BitcoinCashBalance.swift`, `BitcoinSVBalance.swift`,
  `DogecoinBalance.swift` and `LitecoinBalance.swift` keep endpoint lists,
  diagnostics checks and transaction status, `BitcoinBalance.swift` its
  single-address balance and transaction status; most of
  `app/Fetch/Support/UTXOEngineSupport.swift` removed);
  `applyBitcoinRuntimeConfiguration` removed.
- **Rust send state machine driver added** (new
  `app/Send/Layers/SendMachineDriver.swift`): wraps `SendStateMachine` and
  routes fee-preview and submit effects per chain family; nothing instantiates
  it.
- Tests: 0 new, 3 removed
  - Removed: the Dogecoin balance test (BlockCypher payload) and two Litecoin
    balance tests (litecoinspace response, BlockCypher fallback), whose
    balance fetching was removed.
- Total: 31 .swift files changed (3 new, 3 deleted), +2341 −5915 lines; data
  and config files: none; test functions 74 → 71.

## Beta 31: Fetch tracked token balances and expose the Keychain

- **Tracked token balances for Sui, Aptos and TON fetched again**
  (`app/Fetch/Layers/WalletFetchBalanceRefresh.swift`,
  `fetchTokenBalancesJSON`): after the native balance, tracked coin types and
  jettons are fetched from Rust and non-zero balances join the holdings (before:
  these refreshes returned no token balances).
- **Keychain exposed to Rust** (new
  `app/Shell/SpectraSecretStoreAdapter.swift`): implements the
  generated `SecretStore` trait, routing `wallet.seed.*` keys to
  `SecureSeedStore`, `wallet.privatekey.*` to `SecurePrivateKeyStore` and others
  to `SecureStore`; `listKeys` returns nothing; registered with `WalletService`
  at app start.
- **Bridge gains Rust balance and history caches, a send state machine, and
  SQLite wallet-snapshot and app-settings storage**
  (`app/App/WalletServiceBridge.swift`); nothing calls them yet.
- **Remaining Swift provider clients removed**
  (`app/ProviderCatalog/`): the EVM explorer provider is deleted,
  and the Horizon, NEAR RPC, Rosetta, Sui RPC and XRPL providers keep only
  endpoint and diagnostics lists; `app/Send/Engines/UTXOChainPolicy.swift`
  deleted; send preview types gathered in new
  `app/Send/SendPreviewTypes.swift`, EVM types in new
  `app/Fetch/Services/EVMBalance.swift`.
- **TON TonCenter v3 secondary endpoints are passed to Rust** (chain ID offset
  100)
- Total: 24 .swift files changed (3 new, 2 deleted), +801 −973 lines; data and
  config files: none; test functions unchanged at 74.

## Beta 30: Delete Swift send engines and balance clients

- **Swift send engines and balance clients deleted; chain networking and signing
  go through Rust** (`app/Send/Engines/`, `app/Fetch/Services/`)
  - Deleted engines: Aptos, Bitcoin Cash, Bitcoin SV, Cardano, Dogecoin,
    Ethereum (`EthereumEngine.swift`, `+Account`, `+History`, `+Send`), ICP,
    Litecoin, Monero, NEAR, Polkadot, Solana, Stellar, Sui, TON, Tron, XRP,
    with `UTXOSpendPlanner.swift`; `BitcoinEngine.swift` remains.
  - The balance services for Aptos, Cardano, ICP, Monero, NEAR, Polkadot,
    Solana, Stellar, Sui, TON, Tron and XRP shrink to endpoint and diagnostics
    lists; Bitcoin's loses its xpub lookups.
  - History for every chain comes from `fetchHistory`
    (`app/StoreHistoryRefresh.swift`); endpoint diagnostics use
    `fetchBalance` and `fetchHistory`
    (`WalletStore+DiagnosticsEndpoints.swift`); UTXO transaction status from
    `fetchUtxoTxStatus`.
- **Built-in token list served by Rust** (`resources/BuiltInTokenRegistry.json`
  deleted; `app/Models/StaticContentCatalog.swift`,
  `listBuiltinTokensJson`).
- **Seed phrase checks in the import draft use Rust**
  (`app/Wallets/WalletImportDraft.swift`): checksum validation, the BIP39 word
  list and generation go through `WalletServiceBridge`; word count and the
  `xpub`/`ypub`/`zpub` prefix are checked inline (before: `BitcoinWalletEngine`
  helpers).
- Tests: 0 new, 11 removed
  - Removed: balance-service tests whose fetching moved to Rust: Cardano
    (stake-account balance, invalid address, alternate hash and timestamp
    fields), Monero, Sui and XRP (primary source, fallback source, invalid
    address), Solana (invalid address for balance and portfolio).
- Total: 58 .swift files changed (25 deleted), +1695 −19419 lines; data and
  config files: `resources/BuiltInTokenRegistry.json`; test functions 85 → 74.

## Beta 29: Sign and broadcast sends through the core

- **Sends sign and broadcast in Rust**
  (`app/Send/Layers/WalletSendExecutionLayer.swift`,
  `WalletServiceBridge.signAndSend*`; generated `WalletService`)
  - Bitcoin, Bitcoin Cash, Bitcoin SV, Litecoin, Dogecoin, Tron, Solana, XRP,
    Stellar, Monero, Cardano, Sui, Aptos, TON, ICP, NEAR, Polkadot, and EVM
    sends of ETH, ETC, BNB and supported tokens on chains in the Rust chain
    table: Swift derives the key from the seed (or takes the imported private
    key), puts the private key hex into a JSON parameter string, and calls
    `signAndSend` or `signAndSendToken`.
  - The transaction hash is read from the returned JSON, which is stored as the
    signed payload with format `<chain>.rust_json`; post-send verification
    status is always `.verified`.
  - UTXO sends pass only amount and fee (Bitcoin: preview fee rate, default 10
    sat/vB; BCH and BSV: preview fee, default 0.00001; Litecoin: default
    0.0001); max input count, RBF and the Litecoin change strategy are no longer
    passed.
  - Chain-specific user-facing send errors are replaced by the error's
    description.
  - Bitcoin SV and BNB Chain join the Rust chain-ID table.
- **Send fee previews from Rust**
  (`app/Send/Layers/WalletSendPreviewLayer.swift`): UTXO previews from
  `fetchUtxoFeePreview` (a zero rate asks Rust for a live one), EVM previews
  from Rust with custom max and priority fees applied in Swift, the Bitcoin HD
  preview from the xpub balance and a fee estimate at a fixed 250 vB.
- **Prices and fiat rates fetched in Rust**
  (`app/Dashboard/WalletStore+PricingFiat.swift`, `fetchPrices`,
  `fetchFiatRates`): the Swift `LivePriceService` (CoinGecko, Binance, Coinbase,
  CoinPaprika, CoinLore) and `FiatRateService` are deleted from
  `app/Views/PricingModels.swift`.
- **Bitcoin HD balance through an xpub in Rust**
  (`app/Fetch/Layers/WalletFetchBalanceRefresh.swift`,
  `WalletStore+ReceiveFlow.swift`): the stored xpub, or one derived at
  `m/84'/0'/0'`, goes to `fetchBitcoinXpubBalance`; single-address
  Blockstream/Mempool lookup is the fallback.
- **EVM balances, token balances, history, receipts, nonces, contract code and
  ENS through Rust** (`WalletStore+BalanceRefresh.swift`,
  `StoreHistoryRefresh.swift`, `WalletStore+PendingTxPolling.swift`,
  `WalletStore+SendFlow.swift`, `WalletStore+DiagnosticsEndpoints.swift`).
- **Mnemonic generation and validation in Rust**
  (`app/Shell/SeedPhraseSafety.swift`, `generateMnemonic`,
  `validateMnemonic`); the file no longer imports WalletCore.
- **Live prices, token preferences, price alerts and the address book also
  written to Rust SQLite** (`app/PersistenceStore.swift`,
  `Documents/spectra_state.db`): each `UserDefaults` write is mirrored, and
  after startup `reloadPersistedStateFromSQLite` replaces the in-memory values
  with the SQLite copies.
- **EVM address and contract helpers and UTXO engine types moved into new
  files** (`app/Send/Engines/EVM/EVMAddressUtils.swift`,
  `EVMContractUtils.swift`, `app/Send/Engines/UTXOEngineTypes.swift`)
- Total: 30 .swift files changed (3 new), +2054 −1397 lines; data and config
  files: `Spectra.xcodeproj/project.pbxproj`; test functions unchanged at
  85.

## Beta 28: Fetch single-wallet balances through WalletService

- **Single-wallet balance refresh fetches through a Rust `WalletService`** (new
  `app/App/WalletServiceBridge.swift`;
  `app/Fetch/WalletFetchLayer.refreshWalletBalance`)
  - `WalletServiceBridge` is an actor owning one `WalletService`, configured
    from the endpoint catalog keyed by a fixed chain-ID table (`SpectraChainID`)
    that mirrors Rust's; it exposes balance, history, fee-estimate and
    sign-and-send calls.
  - Bitcoin Cash, Litecoin, Ethereum, Ethereum Classic, Arbitrum, Optimism,
    Avalanche, Tron, Solana, Cardano, XRP, Stellar, Monero, ICP, Polkadot, Sui,
    Aptos, TON and NEAR read the native balance from Rust's JSON in base units;
    Bitcoin SV, BNB Chain and Hyperliquid keep the Swift services.
  - On those chains this path returns no token balances (before: tracked ERC-20,
    TRC-20, SPL, Sui, Aptos, jetton and NEAR tokens).
- **Owned-address aggregation, receive selection and self-send confirmation
  planned in Rust, Swift as fallback**
  (`app/Wallets/WalletStore+ImportLifecycle.swift`,
  `WalletStore+OperationalTelemetry.swift`; `coreAggregateOwnedAddressesJson`,
  `corePlanReceiveSelectionJson`, `corePlanSelfSendConfirmationJson`)
- **Timeout and seed-phrase access errors are English-only**
  (`app/Store/WalletStore.swift`; before: localized through
  `localizedStoreString`).
- **Unused endpoint constants, `futureIntegrationHeadline` and
  `AppEndpointDirectory.records` removed**
  (`app/Fetch/ChainBackendRegistry.swift`,
  `app/Settings/AppEndpointDirectory.swift`).
- Total: 10 .swift files changed (1 new), +729 −130 lines; data and config
  files: none; test functions unchanged at 85.

## Beta 27: Validate addresses and build signing material in core

- **Address validation and normalization run in Rust**
  (`app/Send/AddressValidation.swift`,
  `coreValidateAddressJson`, `coreValidateStringIdentifierJson`): each
  `isValid…Address` sends the chain kind, value and network mode; the normalized
  EVM, Sui, Aptos, TON, ICP and NEAR forms come from the same call
  (`app/Shell/WalletAddressResolver.swift`). Before: Swift prefix,
  alphabet and length checks, and the Bitcoin and EVM engines' and Dogecoin
  balance service's validators.
- **Signing material built in Rust**
  (`app/Send/SeedPhraseSigningMaterial.swift`,
  `WalletRustDerivationBridge.buildSigningMaterial`,
  `buildSigningMaterialFromPrivateKey`)
  - Address, private key, path, account, branch and index come back from Rust
    (before: `WalletDerivationEngine` plus Swift path parsing; private-key
    material took its address from a separate `deriveFromPrivateKey` call and
    fixed account, branch and index at 0).
  - The C request structs and their Swift-side buffer zeroization are removed
    from `WalletRustDerivationBridge.swift`.
- **Endpoint reliability ordering and counters computed in Rust**
  (`app/Fetch/EndpointReliability.swift`,
  `coreOrderEndpointsByReliabilityJson`, `coreRecordEndpointAttemptJson`): the
  counters kept in `UserDefaults` change to `UInt32` counts and an `Int64`
  timestamp; when the call fails, candidates keep their given order and the
  attempt is not recorded.
- **Bitcoin history merged in Rust**
  (`app/StoreHistoryRefresh.swift`,
  `coreMergeBitcoinHistorySnapshotsJson`): snapshots from several addresses are
  netted per txid there.
- **Balance-refresh health decided in Rust**
  (`app/Fetch/Layers/WalletFetchBalanceRefresh.swift`,
  `corePlanBalanceRefreshHealthJson`): healthy, degraded with detail text, and
  last-successful-sync come from attempted and resolved wallet counts, with the
  Swift rule as fallback; the separate Tron, Stellar and Polkadot sync notes are
  dropped.
- **Portfolio, price-request list and signing-material sets derived in Rust**
  (`app/App/StorePersistenceNormalization.swift`,
  `corePlanStoreDerivedStateJson`)
  - Included holdings, unique price-request coins, grouped portfolio totals and
    the signing-material and private-key-backed wallet sets come from one plan.
  - The Swift transfer-availability fallback is removed: a failed Rust plan
    asserts in debug builds and yields no send or receive assets.
- **Chain catalog fallback lists removed**
  (`app/Fetch/ChainBackendRegistry.swift`): a failed Rust load is a
  `preconditionFailure` again.
- **The `app/ContentView.swift` stub is deleted.**
- Docs: `DerivationTestingFormat.md` rewritten for the UniFFI exports and JSON
  request and response payloads; `VIEWS_STRUCTURE.md` location of
  `ContentView.swift`.
- Total: 14 .swift files changed (1 deleted), +596 −650 lines; data and config
  files: `Spectra.xcodeproj/project.pbxproj`; test functions unchanged at
  85.

## Beta 26: Call the core through UniFFI bindings

- **Rust core called through UniFFI-generated Swift bindings**
  (`WalletRustDerivationBridge.swift`, `WalletRustAppCoreBridge.swift`,
  `app/ProviderCatalog/WalletRustEndpointCatalogBridge.swift`)
  - The `@_silgen_name` C-ABI declarations are replaced by generated functions
    taking and returning JSON strings (`derivationDeriveJson`,
    `coreBootstrapJson`, `corePlanUtxoSpendJson`,
    `appCoreEndpointRecordsJson`, …); errors arrive as `SpectraBridgeError`.
  - The Xcode Rust build phase builds core from the spectra-core checkout given by
    `SPECTRA` into `PROJECT_TEMP_DIR` and runs `uniffi-bindgen` into
    `app/generated/`.
- **`Localizable.xcstrings` deleted; views read strings through
  `AppLocalization`** (`resources/strings/`; `HistoryView.swift`,
  `DiagnosticsViews.swift`, `WalletSetupViews.swift`, `ContentView.swift`, …):
  `NSLocalizedString`, `String(localized:)` and literal `Text` keys switch to
  `AppLocalization.string`, and format strings use `AppLocalization.locale`.
- **`StaticContentCatalog` is a bundle-file loader**
  (`app/Models/StaticContentCatalog.swift`): JSON and text
  resources resolve per preferred locale from the bundle (before: also from
  Rust-served resource paths); the 325-entry
  `LocalizationCatalogReferenceKeeper` list is emptied.
- **Chain catalog load failures fall back to built-in lists**
  (`app/Fetch/ChainBackendRegistry.swift`): a failed Rust
  chain-backend, live-chain or app-chain load returns a Swift list of 24 chains
  (before: `preconditionFailure`).
- **Derivation path load failures fall back to built-in default paths**
  (`app/Models/CoreModels.swift`; before: `fatalError`).
- **`ContentView.swift` moved to `app/Components/`**; `app/ContentView.swift`
  keeps a comment pointing there.
- **The `AddressValidation` validators are `nonisolated`.**
- Total: 49 .swift files changed (1 new), +810 −1590 lines; data and config
  files: `resources/Localization/Localizable.xcstrings`,
  `Spectra.xcodeproj/project.pbxproj`; test functions unchanged at 85.

## Beta 25: Load short UI strings from RuntimeStrings.json

- **Short UI strings come from a platform-neutral `RuntimeStrings.json`** (new
  `resources/Localization/RuntimeStrings.json`;
  `app/Views/AppLocalization.swift`)
  - `AppLocalization.string` looks a key up in the runtime catalog (preferred
    locales with fallbacks, then the source language) before the Apple bundles.
  - The catalog holds `en` (1,053 strings), `zh-Hans` and `zh-Hant` (1,104
    each), taken from `Localizable.xcstrings`.
  - Supported locales include the catalog's; preferred languages also read
    `Locale.preferredLanguages`; the empty-localization fallback is `en`
    (before: `Base`).
- Docs: `LOCALIZATION_GUIDE.md`: short strings belong in `RuntimeStrings.json`;
  new "Platform Strategy" and "Sync Workflow" sections.
- Total: 1 .swift file changed, +77 −8 lines; data and config files: none; test
  functions unchanged at 85.

## Beta 24: Plan UTXO spends, send routing and refresh targets in core

- **UTXO coin selection and fee previews for Bitcoin Cash, Bitcoin SV, Litecoin
  and Dogecoin come from Rust** (`app/Send/Engines/*Engine.swift`,
  `WalletRustAppCoreBridge.planUTXOSpend`, `planUTXOPreview`)
  - Each engine sends its UTXO values, target, fee rate and fee policy (sat/vB
    with minimum absolute fee, or per-kB for Dogecoin; dust threshold, relay
    minimum, maximum standard size, 148/34/10-byte input, output and overhead
    sizes) and maps the returned indices back to its UTXOs.
  - Rust error codes (`utxo.insufficientFunds`, `utxo.amountBelowDustThreshold`,
    `utxo.feeBelowRelayPolicy`, `utxo.transactionTooLarge`,
    `utxo.changeBelowDustThreshold`) map to each engine's errors.
  - Swift `UTXOSpendPlanner.buildPlan`, `UTXOSatVBytePolicy` and its plan
    validation are deleted; `UTXOSpendPlan` remains as the result type and
    `UTXOKilobyteFeePolicy` keeps only rate adjustment and per-kB fee
    estimation.
- **Send routing and submit preflight decided in Rust**
  (`app/Send/Layers/WalletSendRoutingLayer.swift`,
  `WalletSendExecutionLayer.swift`; `planSendPreviewRouting`,
  `planSendSubmitPreflight`)
  - Which fee preview a selected asset uses comes from Rust (before: a Swift
    `switch` over chain and symbol).
  - Submit checks (wallet and asset found, destination present, amount parses,
    not negative, not above balance) and the normalized destination come from
    Rust; its error text becomes the send error.
  - The native EVM fee symbol and whether the asset is the native EVM coin come
    from the preflight plan (before: hard-coded per chain).
- **Refresh targets planned in Rust, Swift as fallback**
  (`app/Fetch/Layers/WalletFetchBalanceRefresh.swift`,
  `app/StoreHistoryRefresh.swift`,
  `app/Fetch/WalletFetchLayer.swift`)
  - EVM balance and history refreshes pick wallets and group them by normalized
    address from `planEVMRefreshTargets`; Dogecoin refreshes pick wallets and
    addresses from `planDogecoinRefreshTargets`.
  - Single-wallet balance refresh routes by the `serviceKind` Rust returns
    (`bitcoinBulk`, `utxoSingleAddress`, `evmPortfolio`, `tronPortfolio`, …),
    with no Swift fallback: without a plan the wallet is not refreshed.
- **Send and receive availability per wallet from Rust, Swift as fallback**
  (`app/App/StorePersistenceNormalization.swift`,
  `planTransferAvailability`)
- **The Rust wallet snapshot carries a secret index**
  (`app/PersistenceStore.swift`,
  `app/Store/WalletStore.swift`)
  - On save, the migrated core state and what the keychain holds per wallet
    (seed phrase, private key, password) are built into the snapshot stored
    under `walletsCoreSnapshotAccount` (before: the migrated core state
    alone); the legacy `walletsAccount` blob is still written.
  - The snapshot's secret index (per-wallet keychain keys, signing-material,
    private-key-backed and password-protected wallet IDs) is cached on load and
    save; keychain lookups use its keys and fall back to the fixed account
    names.
  - Reset also deletes the snapshot; reset and deleting the last wallet clear
    the index.
- **Token, chain and buy-provider registries and the BIP39 word list load
  through Rust first**
  (`app/Models/StaticContentCatalog.swift`,
  `staticDocumentData`, `staticText`); the bundled files stay as fallback.
- Total: 21 .swift files changed, +1352 −634 lines; data and config files:
  `Spectra.xcodeproj/project.pbxproj`; test functions unchanged at 85.

## Beta 23: Load endpoint catalog and presets through the core

- **The endpoint catalog is a JSON file served through the Rust core** (new
  `app/RustBridge/AppEndpointDirectory.json` and
  `app/ProviderCatalog/WalletRustEndpointCatalogBridge.swift`;
  `AppEndpointDirectory.swift`, `app/Fetch/ChainBackendModels.swift`,
  `ChainBackendRegistry.swift`)
  - Endpoint records, settings groups, diagnostics probes, EVM RPC endpoints,
    explorer links, Bitcoin Esplora URLs, broadcast-provider options, chain
    backends and the live chain list come from `spectra_app_core_*_json` exports
    (before: Swift tables in those three files, which are deleted).
  - A failed catalog lookup stops the app (`preconditionFailure`).
- **Derivation presets, request-compilation presets, path resolution and
  per-preset path sets come from the Rust core**
  (`WalletRustAppCoreBridge.chainPresets`, `requestCompilationPresets`,
  `resolve`, `derivationPaths`; `app/Presets.swift`,
  `app/Models/CoreModels.swift`); a catalog load failure is fatal.
- **Wallet import is planned by the Rust core**
  (`WalletRustAppCoreBridge.planWalletImport`; `WalletStore+ReceiveFlow.swift`
  −541): the planned wallets and secret instructions replace the Swift per-chain
  import code, and a planning error is shown as the import error.
- **Refresh planning, history normalization and transaction merging call the
  Rust core** (`app/Shell/RefreshPlan.swift`,
  `Store+Formatting.swift`, `StorePersistenceNormalization.swift`): active and
  background maintenance, chain and history refresh plans fall back to the Swift
  rules when the call fails; a failed merge yields no result.
- **Wallets are also saved as a Rust core snapshot** (`PersistenceStore.swift`,
  keychain account `wallets.core.snapshot.v1`): loading prefers the snapshot
  exported back to the `PersistedWalletStore` shape and falls back to the legacy
  payload.
- **Localized content documents are read from the Rust core first, then from the
  bundle** (`StaticContentCatalog.loadResource`; ChainWikiEntries,
  CommonContent, DiagnosticsContent, DonationsContent, EndpointsContent,
  ImportFlowContent, SettingsContent).
- **The new `app/RustBridge/WalletRustAppCoreBridge.swift` also declares
  bootstrap and state-reducer calls** that nothing calls yet.
- **The Rust `target/debug` library search paths are removed from the Xcode
  project** (`project.pbxproj`).
- Total: 15 .swift files changed (2 new), +1880 −1552 lines; data and config
  files: `Spectra.xcodeproj/project.pbxproj`,
  `app/RustBridge/AppEndpointDirectory.json`; test functions
  unchanged at 85.

## Beta 22: Add Home wallet pager and add-wallet page

- **Home shows one wallet card at a time in a swipeable pager**
  (`app/Dashboard/DashboardViews.swift`): "Wallet N of M", previous and
  next buttons, and page dots.
- **Adding a wallet opens a page with three choices: Create New Wallet, Import
  Wallet, Watch Addresses** (new
  `app/Wallets/AddWalletEntryView.swift`; before: a menu on Home).
- **A custom seed-phrase word count from 1 to 48 can be entered**
  (`ImportDraft.applyCustomSeedPhraseWordCount`, `seedPhraseLengthWarning`;
  `WalletSetupViews.swift`): fewer than 12 words or a non-BIP-39 length shows a
  warning, and generating a new phrase is disabled for a non-standard length.
- **Per-chain derivation request settings moved from Swift switches to a JSON
  catalog** (new
  `app/Derivation/DerivationRequestCompilationPresets.json`,
  `WalletDerivationRequestCompilationPreset`;
  `WalletRustDerivationBridge.swift`): derivation algorithm, address algorithm,
  public-key format and script type per chain, with Bitcoin's script chosen by
  path purpose (44, 49, 84, 86); a missing or invalid catalog is fatal.
- Total: 6 .swift files changed (1 new), +370 −130 lines; data and config
  files: `app/Derivation/DerivationRequestCompilationPresets.json`; test
  functions unchanged at 85.

## Beta 21: Remove six tests and unify bridge response handling

- **Six tests deleted, and the Xcode project's leftover references to
  `TronBalanceTests.swift` removed** (`BitcoinBalanceTests.swift`,
  `CardanoBalanceTests.swift`, `NetworkClientTests.swift`).
- **The two Rust bridge calls share one response handler**
  (`WalletRustDerivationBridge.withRustResponse`,
  `WalletDerivationQuery(request:)`); behaviour unchanged.
- Tests: 0 new, 6 removed
  - Bitcoin balance 1 (Blockchair dashboard), Cardano 2 (Koios balance,
    stake-account history), Stellar import selection 1, and derivation with a
    curve the chain does not use 2 lose their coverage.
- Total: 7 .swift files changed, +50 −162 lines; data and config files: none;
  test functions 91 → 85.

## Beta 20: Remove Tron balance tests

- **`tests/TronBalanceTests.swift` deleted.**
- Tests: 0 new, 12 removed
  - Tron balance and history 12: TRX parsing and fallbacks across TronScan and
    TronGrid, token balances, and send classification for hex addresses lose
    their coverage.
- Total: 1 .swift file changed (1 deleted), +0 −337 lines; data and config
  files: none; test functions 103 → 91.

## Beta 19: Add simple and advanced wallet setup modes

- **Derivation presets moved from a JSON string in `Presets.swift` to a bundled
  file** (new `app/Derivation/DerivationPresets.json`; `Presets.swift`
  −289); the presets are unchanged.
- **The Rust bridge always sends the chain's catalog curve**
  (`WalletRustDerivationBridge`); the caller's curve is ignored.
- **Wallet setup starts with a choice of "Simple Setup" or "Advanced Setup"**
  (`app/Wallets/WalletSetupViews.swift`,
  `SetupPage.setupModeChoice`): Simple hides the Advanced page with derivation
  paths and networks; editing a wallet skips the choice.
- Total: 6 .swift files changed, +138 −300 lines; data and config files:
  `app/Derivation/DerivationPresets.json`; test functions unchanged at
  103.

## Beta 18: Derive private-key import addresses through the core

- **Private-key imports derive their address through the Rust core** (new FFI
  call `spectra_derivation_derive_from_private_key`,
  `WalletRustDerivationBridge.deriveFromPrivateKey`; used by
  `SeedPhraseAddressDerivation` and `UTXOAddressCodec`; before: WalletCore
  `PrivateKey` and `CoinType`); the key buffer is zeroized after the call.
- **Address validation no longer consults WalletCore**
  (`AddressValidation.swift`): the `CoinType.validate` checks are removed,
  leaving Spectra's own per-chain rules.
- **The legacy signing helper is renamed**
  (`ChainSeedPhraseAddressDerivation.swift` →
  `SeedPhraseAddressDerivation.swift`).
- Total: 4 .swift files changed, +131 −151 lines; data and config files:
  `Spectra.xcodeproj/project.pbxproj`,
  `resources/Localization/Localizable.xcstrings`; test functions unchanged at
  103.

## Beta 17: Split WalletStore into area extensions

- **`WalletStore.swift` split into `WalletStore.swift` and area extensions;
  behaviour unchanged** (`+BalanceRefresh`, `+DiagnosticsEndpoints`,
  `+ImportLifecycle`, `+OperationalTelemetry`, `+PendingTxPolling`,
  `+PricingFiat`, `+ReceiveFlow`, `+SendFlow`); `WalletDerivationLayer.swift`
  split into the facade over `WalletDerivationEngine` and
  `WalletAddressResolver.swift`.
- **Derivation tests follow the Rust-backed engine**
  (`NetworkClientTests.swift`): a key request with a curve the chain does not
  use is now expected to fail, an address request with one only to throw, the
  JSON request names the chain and passes an explicit iteration count, and
  presets are checked through `WalletDerivationPresetCatalog` path and network
  lists.
- Total: 14 .swift files changed (10 new, 1 deleted), +13616 −13546 lines;
  data and config files: none; test functions unchanged at 103.

## Beta 16: Derive every chain's seed addresses through the core

- **Xcode builds and links the Rust derivation core** (`project.pbxproj`: a
  "Build Rust Derivation Core" script phase building `libspectra_derivation.a`
  from the spectra-core checkout given by `SPECTRA` for simulator and device under
  `.rust-build/`, plus library search paths and linker flags).
- **Seed-phrase addresses and signing keys derive through the Rust core for
  every chain** (`SeedPhraseSigningMaterial`, `ChainSeedPhraseAddressDerivation`
  call `WalletDerivationEngine`;
  `app/Derivation/WalletCore/WalletCoreDerivationSupport.swift` deleted): FFI
  chain ids go from 3 to all 22 seed chains (`WalletRustFFIChain`); private-key
  imports and address validation still use WalletCore.
- **Derivation path helpers moved to new
  `app/Derivation/DerivationSupport.swift`** (`WalletDerivationPath`,
  `WalletDerivationBranch`).
- **`.gitignore` added** (Xcode user data, SwiftPM build output and
  `Package.resolved`, logs, `.env`, key files).
- Docs: new `DerivationTestingFormat.md` (C request and response structs and ids
  at the FFI boundary).
- Total: 10 .swift files changed (1 new, 1 deleted), +594 −478 lines; data and
  config files: `.gitignore`, `Spectra.xcodeproj/project.pbxproj`; test
  functions unchanged at 103.

## Beta 15: Derive through the core in the derivation engine

- **`WalletDerivationEngine` derives through the Rust core** (`deriveViaRust`;
  `WalletRustDerivationBridge.derive` calls `spectra_derivation_derive` and
  frees the reply with `spectra_derivation_response_free`): the WalletCore path
  inside the engine is removed, and a Rust error surfaces as `rustCoreFailed`.
  The request carries passphrase, PBKDF2 iteration count and HMAC key string;
  the seed phrase and other secret buffers are zeroized after the call.
- Total: 2 .swift files changed, +176 −270 lines; data and config files: none;
  test functions unchanged at 103.

## Beta 14: Add request-based seed derivation engine

- **Seed-phrase derivation goes through one request-based engine** (new
  `app/Derivation/WalletDerivationEngine.swift`, running on WalletCore): a
  request names chain, network (mainnet, testnet, testnet4, signet), derivation
  path, curve, passphrase and the outputs wanted (address, public key, private
  key), and has a JSON form.
  - Address and signing-key derivation moved out of each engine into
    `app/Send/ChainSeedPhraseAddressDerivation.swift` and
    `SeedPhraseSigningMaterial.swift`, and seed-phrase checks from
    `BitcoinWalletEngine` into `SeedPhraseSafety.swift`; the store derives
    addresses off the main thread (`deriveSeedPhraseAddressInBackground`).
  - An address request with a curve the chain does not use is refused
    (`unsupportedAddressCurve`); keys for another curve can still be derived.
- **Swift side of a C ABI to a Rust derivation core** (new
  `app/WalletRustDerivationBridge.swift`): frozen numeric ids for
  chain (Bitcoin, Ethereum, Solana), network, curve, outputs, derivation and
  address algorithms, public-key format and script type; nothing calls it, and
  the app does not link a Rust core yet.
- **Derivation presets moved from `CoreModels.swift` to `Presets.swift`**, with
  per-chain API presets (network, path, curve).
- **`AddressInventory.swift` renamed `WalletAddressInventory.swift`.**
- Tests: 7 new
  - Derivation engine 7: outputs beyond those requested returned (Bitcoin
    testnet4); Solana signing material missing; keys for a custom curve not
    derived, or an address for it not refused; the JSON request ignoring a
    custom path or curve; Bitcoin testnet4 native-SegWit and Solana legacy
    presets missing.
- Docs: new `DerivationChecklist.md` (the
  inputs that fix mnemonic → seed → key → address).
- Total: 36 .swift files changed (7 new), +2821 −687 lines; data and config
  files: `Spectra.xcodeproj/project.pbxproj`; test functions 96 → 103.

## Beta 13: Split WalletStore into fetch, send and derivation layers

- **`WalletStore.swift` split by concern; behaviour unchanged**
  - Fetch, send and address-resolution code moved out of `WalletStore.swift`
    (21,505 → 13,251 lines) into `WalletFetchBalanceRefresh.swift`,
    `WalletFetchLayer.swift`, `WalletFetchRefreshScheduler.swift`,
    `WalletSendExecutionLayer.swift`, `WalletSendPreviewLayer.swift`,
    `WalletSendRoutingLayer.swift`, `WalletSendLayer.swift` and
    `WalletDerivationLayer.swift`; history refresh, diagnostics export, reset
    and persistence normalization into new `Store*.swift` files.
  - New `ChainProviderCatalog.swift` filters `AppEndpointDirectory` records by
    role (broadcast, read, explorer).
- Total: 17 .swift files changed (16 new), +14793 −14909 lines; data and config
  files: none; test functions unchanged at 96.

## Beta 12: Reorganize store and backend files

- **Store and backend files reorganized; behaviour unchanged**: `ChainBackends.swift`
  split into `ChainBackendRegistry.swift` and
  `ChainBackendModels.swift`; `StaticContentCatalog.swift` split into
  `StaticContentCatalog.swift` and `AppLocalization.swift`; `ChainRefresh.swift`
  into `ChainRefreshDescriptors.swift` and `ChainRefreshRouter.swift`;
  `FlowStore`, `MaintenanceStore`, `RuntimeStore` and `SendStore` into
  `MaintenanceIntervals`, `ReceiveFlowStore`, `RuntimeSendPreparationStore`,
  `SendExecutionStore` and `SendPreviewStore`.
- Total: 15 .swift files changed (8 new), +1378 −1357 lines; data and config
  files: none; test functions unchanged at 96.

## Beta 11: Read endpoint lists from the endpoint directory

- **Settings endpoint lists and diagnostics reachability probes come from
  `AppEndpointDirectory`** (`settingsEndpoints(for:)`,
  `diagnosticsChecks(for:)`), replacing each provider's own list for Aptos,
  Stellar, NEAR, Polkadot, ICP, Solana, Sui, TON, Bitcoin Cash, Bitcoin SV, XRP,
  Cardano, Dogecoin, Litecoin and Tron.
- **`DogecoinEngine+Account`, `+Codec`, `+Network` and `+Send.swift` merged back
  into `DogecoinEngine.swift`**; behaviour unchanged.
- Total: 22 .swift files changed (4 deleted), +645 −699 lines; data and config
  files: none; test functions unchanged at 96.

## Beta 10: Add provider modules and endpoint directory

- **Chain HTTP clients moved into one module per provider** (new
  `app/ProviderCatalog/`: Esplora, BlockCypher, EVM explorer, Ethereum JSON-RPC,
  Solana RPC, Sui RPC, Aptos RPC, TONCenter, NEAR RPC, Polkadot, Rosetta for
  ICP, XRPL, Horizon for Stellar, Edge LWS for Monero, Bitcoin Cash and Bitcoin
  SV multi-source, and a shared `ProviderHTTP`); balance services and engines
  call them.
- **One endpoint directory lists every endpoint with its roles** (new
  `app/Settings/AppEndpointDirectory.swift`): read, balance, history, UTXO,
  fee, broadcast, verification, RPC, explorer or backend, with settings
  visibility and a probe URL per record.
- **UTXO spend planning and relay policy are shared by Litecoin, Bitcoin Cash,
  Bitcoin SV and Dogecoin** (new `app/Send/Engines/UTXOSpendPlanner.swift`,
  `UTXOChainPolicy.swift`, `UTXOAddressCodec.swift`): one coin selection and
  size estimate, sat/vB and per-kB fee policies, and change below the dust
  threshold refused.
- **Dogecoin reads balances, history, status, fee rates and UTXOs from
  BlockCypher alone** (`DogecoinBalance.swift`, `DogecoinEngine+Network.swift`;
  before: Blockchair, BlockCypher and Dogechain, reconciled across providers);
  Blockchair is dropped from Dogecoin's broadcast providers.
- **Dogecoin network choice (mainnet, testnet) is back on the import "Advanced"
  page**, the testnet served by BlockCypher; each wallet stores its network
  (`ImportedWallet.dogecoinNetworkMode`, persisted with a mainnet default),
  and Endpoints settings list Dogecoin endpoints by network.
- Tests: 2 new, 5 removed
  - Dogecoin balance 1: a BlockCypher balance payload misparsed (replaces the
    Dogechain payload test); the Dogechain → BlockCypher fallback test is
    removed.
  - In-app Dogecoin self-tests 1: Dogecoin endpoints not BlockCypher alone per
    network; the three multi-provider reconciliation checks are removed.
- Total: 77 .swift files changed (21 new), +4214 −3976 lines; data and config
  files: `resources/Localization/Localizable.xcstrings`; test functions 99 → 96.

## Beta 9: Require live fee sources for send previews

- **Send fees come from live sources or the preview fails; the fixed fallbacks
  are removed**
  - Bitcoin: no 2/5/10 sat/vB fallback when Esplora estimates are missing.
  - Bitcoin Cash: fee rate from Blockchair stats or ActorForth; Bitcoin SV: from
    WhatsOnChain chain info or Blockchair stats (before: fixed 1 sat/vB).
  - Cardano: fee from the current epoch's parameters (before: 0.2 ADA); ICP:
    from Rosetta construction metadata (before: 10,000 e8s); Solana: current
    lamports fee from RPC (before: 0.000005 SOL); Tron: TRX and TRC-20 fees from
    chain parameters (before: fixed TRX fee, energy price and bandwidth fee).
  - TON: the send preview always fails with "TON live fee estimation is
    unavailable with the current endpoint setup." (before: 0.005 TON).
- **Each wallet stores its own Bitcoin network**
  (`ImportedWallet.bitcoinNetworkMode`, persisted with a mainnet default;
  `BitcoinWalletEngine` derives and signs for the wallet's network); testnet4
  assets are not priced.
- **Dogecoin testnet removed again** (network choice, testnet Electrs reads and
  broadcast; `DogecoinBalance.swift` −383), along with Dogecoin
  provider-reliability ordering.
- **Diagnostics drop the broadcast-reliability section and the history-source
  confidence page** (`DiagnosticsViews.swift`; `historySourceConfidenceText`,
  `sourceConfidenceTag`, `sourceConfidenceScore` removed).
- Tests: 3 new
  - Bitcoin network per wallet 3: a testnet4 import not persisting its derived
    address; a wallet titled with the global rather than its own network;
    testnet4 assets getting a price.
- Total: 38 .swift files changed, +1106 −1569 lines; data and config files:
  `resources/strings/DiagnosticsContent.json`,
  `resources/Localization/Localizable.xcstrings`,
  `resources/strings/DiagnosticsContent.en.json`; test functions 96 →
  99.

## Beta 8: Add advanced import page and testnets

- **Wallet import has an "Advanced" page with network choice and
  derivation paths** (`WalletSetupViews.swift`, `ImportFlowContent.json`
  `advancedTitle`): Bitcoin network (mainnet, testnet, testnet4, signet),
  Ethereum network (mainnet, Sepolia, Hoodi), Dogecoin network (mainnet,
  testnet) and the per-chain path editor with presets; import uses the chosen
  preset and paths (before: defaults only).
- **Ethereum Sepolia and Hoodi** (`EthereumNetworkMode`,
  `EVMChainContext.ethereumSepolia` and `.ethereumHoodi`, chain ids 11155111 and
  560048, PublicNode RPCs; history through Etherscan v2 with the chain id),
  stored under `ethereum.network.mode`.
- **Bitcoin testnet4** (`BitcoinNetworkMode.testnet4`,
  `mempool.space/testnet4/api`).
- **Dogecoin testnet reads balance, history and status from a testnet Electrs
  server** (`DogecoinBalanceService.configureRuntime`,
  `doge-electrs-testnet-demo.qed.me`).
- **Wallet detail, asset rows and diagnostics titles show the selected network**
  (`WalletStore.displayNetworkName`, `displayChainTitle`); Endpoints settings
  list Bitcoin, Ethereum and Dogecoin endpoints grouped by network.
- **A Bitcoin wallet's address is derived from its seed for the selected network
  and stored at import** (`resolvedBitcoinAddress`; before: `nextReceiveAddress`
  under a throwaway wallet id).
- **NEAR broadcast verification asks the RPC `tx` method** (`NearEngine`, three
  attempts across endpoints; before: searched recent history).
- **`DogecoinEngine.swift` split into `+Account`, `+Codec`, `+Network` and
  `+Send`; test files drop `Service`** (`BitcoinBalanceServiceTests.swift` →
  `BitcoinBalanceTests.swift`, `WalletStorePlatformBridgeTests.swift` →
  `WalletStoreTests.swift`).
- Tests: 5 new
  - Wallet store 5: a Bitcoin import not persisting its derived address; Bitcoin
    or Ethereum network names not following the selected mode; testnet4
    endpoints missing; Sepolia or Hoodi contexts and endpoints wrong.
- Total: 50 .swift files changed (4 new), +2519 −1321 lines; data and config
  files: `resources/strings/ImportFlowContent.json`,
  `resources/Localization/Localizable.xcstrings`,
  `resources/strings/ImportFlowContent.en.json`,
  `resources/strings/ImportFlowContent.zh-Hans.json`,
  `resources/strings/ImportFlowContent.zh-Hant.json`; test functions 91 → 96.

## Beta 7: Limit wallet editing to rename and page history

- **Editing a wallet only renames it** (`WalletStore.renameWallet`,
  `ImportDraft.configureForEditing`; "Edit Wallet" → "Edit Name"): addresses,
  watch addresses, derivation paths and secrets are no longer re-entered or
  re-derived on edit.
- **Wallet import uses the default derivation paths; the "Advanced" derivation
  page and path editor are removed** (`WalletSetupViews.swift`,
  `SeedPathSlotEditor`, `ImportDraft.applyDerivationPreset`); the Solana wiki
  entry no longer offers the `m/44'/501'/0'` legacy path.
- **History shows 10 rows per page and loads more only for the wallets on the
  current page** (`HistoryView.prefetchHistoryIfNeeded`,
  `loadMoreOnChainHistory(for:)`; before: 20 rows, all wallets), with a one-row
  pager.
- **The per-chain history page-size steppers in Settings are removed**
  (`bitcoinHistoryFetchLimit` … `moneroHistoryFetchLimit`); UTXO-chain
  refreshes fetch 20 entries per request (`HistoryPaging.endpointBatchSize`).
- **The string catalog is written back in Xcode's formatting** (5 keys added,
  2 removed).
- Tests: 1 new
  - Wallet rename 1: a rename dropping the wallet's holdings.
- Total: 11 .swift files changed, +425 −748 lines; data and config files:
  `resources/` (9); test functions 90 → 91.

## Beta 6: Shorten file names and fix Tron history direction

- **Files renamed to shorter names; behaviour unchanged**: engines drop `Wallet`
  (`BitcoinWalletEngine.swift` → `BitcoinEngine.swift`), services drop `Service`
  (`BitcoinBalanceService.swift` → `BitcoinBalance.swift`), models and store
  files drop the `Wallet` and `WalletStore` prefixes (`WalletCoreModels.swift` →
  `CoreModels.swift`, `WalletStoreSendCoordinator.swift` → `SendStore.swift`,
  `WalletRefreshPlanner.swift` → `RefreshPlan.swift`); formatting and
  notification code moved out of `WalletStore.swift` into
  `app/Models/Store+Formatting.swift` and `Store+Notifications.swift`.
- **Tron history tells sends from receipts by comparing base58 and hex forms of
  the addresses** (`TronBalance.swift`, `tronAddressComparisonKeys`; before:
  lowercased strings, so rows whose raw data carries hex `41…` addresses matched
  neither side).
- **The chain wiki can be filtered by tag** (`ChainWikiViews.swift`; `tags`
  added to every entry in `ChainWikiEntries.json`: UTXO, EVM, L2, Move, PoW,
  PoS, Privacy, Payments and others).
- **Every string-catalog entry has Simplified and Traditional Chinese** (57
  translations added per locale, 1,120 keys); the catalog file is reformatted.
- Tests: 1 new
  - Tron history 1: an outgoing TRX transfer with hex addresses in its raw data
    not classified as a send.
- Total: 82 .swift files changed (2 new), +1035 −846 lines; data and config
  files: `resources/strings/base/ChainWikiEntries.json`,
  `resources/Localization/Localizable.xcstrings`,
  `resources/strings/en/ChainWikiEntries.en.json`,
  `resources/strings/zh-Hans/ChainWikiEntries.zh-Hans.json`,
  `resources/strings/zh-Hant/ChainWikiEntries.zh-Hant.json`; test functions 89 →
  90.

## Beta 5: Route sends through enabled broadcast providers

- **Sends go only through the broadcast providers enabled for the chain, and
  the provider lists grow**
  - `providerIDs` are passed into the sends of Bitcoin, Bitcoin Cash, Bitcoin
    SV, Litecoin, Tron, Solana, Cardano, XRP, Stellar, Monero, Sui, Aptos and
    NEAR; Dogecoin goes through
    `synchronizeDogecoinBroadcastProviderSelection`.
  - Provider lists (`ChainBackends.swift`; before: one per chain): Solana
    Mainnet and Ankr RPC; Koios, Xray and HappyStake Koios; Ripple S1, S2 and
    XRPL Cluster; Stellar and LOBSTR Horizon; three Edge Monero LWS servers;
    five Sui, three Aptos and three NEAR RPCs.
- **Dogecoin's own provider switches and event log are folded into the per-chain
  ones** (`WalletStore`, `DogecoinBalanceService`): the Blockchair/BlockCypher
  broadcast and status toggles, `dogecoinOperationalEvents` and
  `checkProviderHealth` are removed; status reads use Blockchair, then
  BlockCypher.
- **Status retry from History works for all UTXO chains**
  (`retryUTXOTransactionStatus` replaces `retryDogecoinTransactionStatus`;
  offered for Bitcoin, Bitcoin Cash, Bitcoin SV, Litecoin and Dogecoin).
- **Diagnostics gain self-tests and a rescan for Bitcoin, Bitcoin Cash, Bitcoin
  SV and Litecoin** (new `BitcoinSVSelfTestSuite`; `runBitcoinRescan` and
  siblings refresh balances, at least 40 history entries and pending sends,
  logging start and end).
- **The TRX balance fallbacks to TronScan staked resources, TronScan token
  overview and TronGrid wallet RPC are removed** (`TronBalanceService`); the
  token-row fallback stays.
- **Strings built from computed keys are registered in the catalog**
  (`StaticContentCatalog.swift` +232), with 688 lines of catalog changes.
- Total: 26 .swift files changed, +1304 −1002 lines; data and config files:
  `resources/Localization/Localizable.xcstrings`; test functions unchanged at
  89.

## Beta 4: Track pending sends and rebroadcast on every chain

- **Pending-send tracking, owned-address bookkeeping and rebroadcast work on
  every chain** (before: Dogecoin only; `WalletStore.swift`)
  - Pending sends are polled on every chain (`refreshPendingTronTransactions` …
    `refreshPendingPolkadotTransactions`, `TransactionStatusTrackingState`),
    with per-chain finality confirmations, back-off after a failed poll, and
    stale pending sends marked failed.
  - The signed payload and its format are stored on the transaction record
    (`signedTransactionPayload`, `signedTransactionPayloadFormat`), and any
    chain's send can be rebroadcast from it (`rebroadcastSignedTransaction`).
  - Broadcast errors are classified as already broadcast, retryable or terminal
    (`SendBroadcastFailureDisposition`).
  - Receive and change indexes are reserved per wallet and chain
    (`ChainKeypoolState`), owned addresses are recorded
    (`ChainOwnedAddressRecord`), and UTXO chains scan for used addresses
    (`refreshUTXOAddressDiscovery`); both are persisted.
  - Per-chain operational events are recorded, and diagnostics show them with
    the keypool state ("Owned Address Management", "Operational Events").
- **Fee priority (economy, normal, priority) is stored per chain**
  (`ChainFeePriorityOption`, `setFeePriorityOption`); Bitcoin and Litecoin apply
  it to fee estimation, other chains only store it.
- **Broadcast providers can be chosen per chain in Settings**
  (`ChainBackendRegistry.broadcastProviderOptions`, `setBroadcastProvider`; at
  least one stays enabled), with per-provider success counts.
- **RPC endpoints are tried in order of their recorded success rate** (new
  `app/Fetch/ChainEndpointReliability.swift`, UserDefaults
  `chain.endpoint.reliability.<namespace>.v1`) for the EVM chains, Solana, Sui,
  Aptos, TON, NEAR, Polkadot, Tron, XRP, Cardano, Stellar and ICP; Bitcoin
  Esplora endpoints and Litecoin providers get their own success counters.
- **Send previews show fees and limits for more chains** (`SendPreviewDetails`,
  `SendFlowViews.swift`): estimated network fee for Solana, Sui, Aptos, TON and
  Monero, gas parameters, sequence number and nonce, and a "Preview Details"
  block (spendable balance, fee rate, size, inputs, change output, max
  sendable).
- **Sends that break relay policy are refused before broadcast**
  (`validatePolicyRules`): Bitcoin below the 546-sat dust threshold or above
  100,000 vbytes; Litecoin below dust, below 1 sat/vB or oversize; a Solana
  transaction above 1,232 bytes.
- **More UTXO providers**: Bitcoin Cash falls back from Blockchair to ActorForth
  REST, Bitcoin SV from WhatsOnChain to Blockchair, Bitcoin adds Maestro
  Esplora, and Litecoin broadcasts through LitecoinSpace or BlockCypher and
  caches UTXOs (`BitcoinCashBalanceService`, `BitcoinSVBalanceService`,
  `LitecoinWalletEngine`, `ChainBackends.swift`).
- **The Tron TRX balance is read from more TronScan and TronGrid response
  shapes** (`TronBalanceService`): string balances, token rows, staked
  resources, token overview and the TronGrid wallet RPC; TronGrid is preferred
  when TronScan returns zero TRX.
- **Each engine can list its derived addresses** (new
  `app/Derivation/WalletAddressInventoryEngines.swift`,
  `WalletAddressInventory`); the store does not call it yet.
- Tests: 9 new
  - Tron balance 9: a TRX balance missed when TronScan returns it as a string,
    only in token rows, as staked resources, in the token overview or already in
    decimal, or when TronGrid returns it as a string or only through the wallet
    account; TronScan's zero preferred over TronGrid's balance.
- Total: 48 .swift files changed (2 new), +9203 −1737 lines; data and config
  files: `resources/Localization/Localizable.xcstrings`; test functions 80 → 89.

## Beta 3: Switch Bitcoin SV to WhatsOnChain

- **Bitcoin SV reads and broadcasts through WhatsOnChain**
  (`BitcoinSVBalanceService.swift`, `BitcoinSVWalletEngine.swift`,
  `ChainBackends.swift`; before: Blockchair): balance, history, UTXOs,
  transaction lookup and raw-transaction broadcast use
  `api.whatsonchain.com/v1/bsv/main`.
- **An account the network does not know yet reads as a zero balance** instead
  of a refresh error: NEAR `unknown_account`, Polkadot and Stellar HTTP 404, XRP
  missing account, Tron empty account rows; Stellar history for such an account
  is empty.
- **Solana SPL token balances try the next RPC endpoint when one fails or
  returns nothing** (`SolanaBalanceService`); the last error is thrown only when
  all fail.
- **Chain and market-data requests send `Accept: application/json` and
  `User-Agent: Spectra`** (Bitcoin, Polkadot, Stellar, Tron and XRP services;
  `WalletPricingModels.fetchMarketData`).
- **CoinLore prices match by coin id before symbol; CoinPaprika ids corrected
  for BSV, XRP and DOT** (`WalletPricingModels.swift`).
- **New derivation presets: Bitcoin Cash "Legacy" `m/44'/0'/0'/0/0`, Tron
  "Simple BIP44" `m/44'/195'/0'`, XRP "Standard" and "Simple BIP44"
  `m/44'/144'/0'`** (`WalletCoreModels.swift`); the import path editor lists
  each chain's presets.
- **Pull to refresh on a wallet refreshes only that wallet**
  (`WalletStore.refreshWalletBalance`, `WalletDetailView`).
- **Bitcoin SV gets history and endpoint-reachability diagnostics**
  (`runBitcoinSVHistoryDiagnostics`, `StandardDiagnosticsChain.bitcoinSV`).
- **Screens observe only the store properties they display** (new
  `app/Shell/ViewRefreshSignal.swift`): settings, send, receive,
  wallet detail, transaction detail and diagnostics views hold the store
  unobserved and subscribe to chosen publishers or sub-states.
- **Transaction status, import mode and other enum titles are localized**
  (`localizedTitle`), with 167 lines of new catalog entries.
- **Monero donation address filled in** (`DonationsContent.json`, all locales).
- Tests: 4 new, 1 removed
  - Derivation presets 4: Tron and XRP "Simple BIP44" paths missing from the
    preset list or not resolving to the legacy flavor (replaces the Tron
    Ethereum-style-path test).
- Total: 33 .swift files changed (1 new), +1993 −740 lines; data and config
  files: `resources/strings/DonationsContent.json`,
  `resources/Localization/Localizable.xcstrings`,
  `resources/strings/DonationsContent.en.json`,
  `resources/strings/DonationsContent.zh-Hans.json`,
  `resources/strings/DonationsContent.zh-Hant.json`; test functions
  77 → 80.

## Beta 2: Split WalletStore into coordinators and state objects

- **`WalletStore` state and logic split into per-area coordinators and
  observable state objects; behaviour unchanged** (new
  `app/Fetch/WalletChainDiagnosticsState.swift`,
  `app/Store/AppState/WalletSendState.swift`,
  `WalletStoreMaintenanceCoordinator.swift`, `WalletStoreSendCoordinator.swift`;
  `WalletStoreDiagnosticsCoordinator.swift` +755).
- **Engine and balance-service errors use shared message templates**
  (`CommonLocalization`, new `CommonContent.json` in Base, en, zh-Hans and
  zh-Hant): per-chain strings such as "The Aptos address is not valid." come
  from one "The %@ address is not valid." template.
- **A degraded-chain banner stores only the failure detail; the "last good sync"
  suffix is added when shown** (`WalletDiagnosticsState.degradedSyncSuffix`,
  `DiagnosticsContent.json`).
- **Chain sync state and operational logs are written to UserDefaults after a
  short delay** (0.15 s and 0.35 s) instead of on every change.
- **Dashboard, history, send and receive screens build their row text into
  presentation structs** (`HistoryRowPresentation`,
  `DashboardAssetRowPresentation`, `PrimaryPresentation`,
  `ReceiveView.Presentation`); display unchanged.
- Docs: new `resources/strings/LOCALIZATION_GUIDE.md` (string catalog
  versus feature JSON, canonical chain and token names, review checklist) and
  `LocalizationGlossary.json`.
- Total: 57 .swift files changed (4 new), +2582 −1096 lines; data and config
  files: `resources/` (10); test functions unchanged at 77.

## Beta 1: Split large source files by concern

- **Large files split by concern; behaviour unchanged**: `WalletModels.swift`
  into `WalletCoreModels`, `WalletPersistenceModels`, `WalletPricingModels`,
  `WalletRegistryModels` and `WalletIconUIHelpers`; `EthereumWalletEngine.swift`
  into `app/Send/Engines/EVM/` (`+Account`, `+History`, `+Send`);
  `WalletFlowViews.swift` into `app/` (setup, send, receive,
  flow); dashboard and settings components split out; `app/` regrouped
  into `app/{Diagnostics,Store,Localization}/`; the "File Overview"
  headers and per-function boilerplate comments deleted.
- **Chains are keyed by a registry id** (new `WalletChainID` in
  `WalletRegistryModels.swift`, resolving a display name, id or symbol to the
  `ChainRegistryEntry` id): the refresh planner, refresh coordinator,
  pending-transaction maintenance and diagnostics use it, and the planner takes
  `now` explicitly. Stored chain sync state (`chain.sync.state.v1`) is keyed
  by registry id instead of display name.
- **Chain-degraded banners and their log entries are localized**
  (`WalletDiagnosticsState.localizedDegradedMessage`; 232 catalog lines).
- **Versioned JSON snapshot export of wallets, addresses, holdings,
  transactions, address book and live prices** (new
  `app/Views/PlatformSnapshotModels.swift`,
  `WalletStorePlatformBridge.swift`; `exportPlatformSnapshotJSON`, schema 1); no
  screen calls it.
- Tests: 11 new
  - Diagnostics state 4: a degraded banner not persisted, recovery not clearing
    it or not logged, logs not trimmed or not capped at 800, the export missing
    its header or metadata.
  - Refresh planner 5: pending or price refresh run when not due, background
    maintenance without network or before its interval, forced, pending or
    degraded chains left out, fresh history refreshed.
  - Platform bridge 2: `WalletChainID` not resolving names and symbols to the
    registry id; the snapshot envelope's shape changing.
- Total: 82 .swift files changed (21 new, 3 deleted), +12119 −13110 lines; data
  and config files: `resources/Localization/Localizable.xcstrings`; test
  functions 66 → 77.

## Beta 0: Add the wallet app, its tests and resources

- **A self-custodial multi-chain wallet for iOS in SwiftUI with 24 networks**
  (`app/`, `app/Fetch/Services/`, `app/Fetch/ChainBackends.swift`):
  Bitcoin, Bitcoin Cash, Bitcoin SV, Litecoin, Dogecoin, Ethereum, Ethereum
  Classic, Arbitrum, Optimism, BNB Chain, Avalanche, Hyperliquid, Tron, Solana,
  Stellar, XRP Ledger, Monero, Cardano, Sui, Aptos, TON, Internet Computer, NEAR
  and Polkadot, each marked live for seed import, balance refresh, receive and
  send.
  - One engine (derive, sign, broadcast) and one balance service (balance,
    history, provider fallback) per chain; Bitcoin signs with BitcoinDevKit, the
    others with WalletCore, and Monero sends go through a user-configured
    backend.
  - Tokens are tracked on the EVM chains, Tron, Solana, Sui, Aptos, TON and NEAR
    from an 84-entry `BuiltInTokenRegistry.json`, and custom tokens can be
    added.
- **Wallets are created, imported from a seed phrase or private key, or added
  watch-only** (`app/Views/WalletFlowViews.swift`,
  `app/Wallets/WalletImportDraft.swift`): 12–24-word BIP-39 phrases with backup
  verification on create, an optional wallet password, per-chain watch addresses
  (Bitcoin also by xpub), and derivation presets including legacy and
  Electrum-legacy paths (`SeedDerivationChain`).
- **Five tabs: Home, History, Staking, Donate, Settings**
  (`app/ContentView.swift`, `app/`)
  - Home: portfolio total, wallet cards, assets grouped across chains, pinned
    assets and notices; wallet detail with send and receive (QR code, address
    book).
  - History: on-chain history per wallet kept in a local SQLite store
    (`app/Fetch/Support/HistoryDatabaseStore.swift`), paginated, with transaction
    detail and Dogecoin status retry and rebroadcast.
  - Send: fee preview per chain; Bitcoin and Dogecoin fee priority; EVM custom
    fees, manual nonce, and speed-up or cancel of a pending send; RBF and CPFP
    switches; a Live Activity tracks a broadcast send
    (`extensions/SpectraLiveActivityExtension/`).
  - Staking is a "coming soon" page; Donate lists donation addresses.
- **Settings**: prices from CoinGecko, Binance, Coinbase, CoinPaprika or
  CoinLore and fiat rates from four providers in 12 currencies; price alerts,
  large-movement alerts and transaction-status notifications; Face ID app lock
  and biometric confirmation for sends; hidden balances; background-sync profile
  and refresh interval; decimal display; endpoint and API-key settings (Ethereum
  RPC, Etherscan, Monero backend, Esplora); token registry; a buy-crypto help
  page linking external on-ramps; logs; wallet reset.
- **Diagnostics hub** (`app/Diagnostics/DiagnosticsViews.swift`,
  `app/Fetch/ChainSelfTestSuites.swift`): per-chain endpoint reachability,
  history-source confidence, in-app self-tests for Dogecoin and Ethereum,
  operational-log export and a diagnostics bundle.
- **Seed phrases are stored AES-GCM-sealed in the Keychain**
  (`app/App/SecureStores.swift`, `whenPasscodeSetThisDeviceOnly`), with a
  verifier for wallet passwords.
- **A 24-entry chain wiki and UI copy in English, Simplified Chinese and
  Traditional Chinese** (`resources/`: `Localizable.xcstrings` plus
  per-feature JSON content).
- Tests: 66 new
  - Chain balance services 26 (Bitcoin 5, Cardano 5, Solana 4; Dogecoin,
    Litecoin, Monero, Sui, Tron and XRP 2 each): a provider payload misparsed,
    no fallback to the next provider, or the wrong error when all fail.
  - Network client and chain setup 22 (`TestSpectraNetworkClientTests.swift`):
    replay queues not deterministic or not isolated by HTTP method; Ethereum
    Classic, Avalanche, Hyperliquid, Aptos, Stellar or ICP imports not producing
    their native coin or missing a wiki entry; NEAR history misparsed; Tron and
    Bitcoin Cash legacy paths missing or resolving to the wrong flavor.
  - Secure seed store 5: a seed not round-tripping or stored as plaintext; the
    password verifier not saved or not cleared.
  - Diagnostics bundle 1: the bundle schema or environment fields changing.
  - In-app self-tests 12 (Dogecoin and Ethereum, run from Diagnostics): address
    validation, multi-provider reconciliation, receive-address normalization,
    seed derivation, transfer pagination.
- **Spectra is licensed GPL-3.0** (`LICENSE`; `README.md` "License").
- Docs: `README.md` (ethos, what Spectra is and is not, security philosophy);
  `AGENTS.md` (ask before applying a change app-wide);
  `tests/TESTING_WORKFLOW.md` (replay-client unit tests, happy, fallback
  and failure paths per chain service, build and test gates).
- Total: 89 .swift files changed (89 new), +63888 −0 lines; data and config
  files: `app/Assets.xcassets/` (110), `resources/` (30),
  `Spectra.xcodeproj/project.xcworkspace/` (2),
  `Spectra.xcodeproj/xcshareddata/` (2), `Spectra.xcodeproj/` (1),
  `Spectra.xctestplan`, `LICENSE`,
  `extensions/SpectraLiveActivityExtension/` (1); dependencies: added bdk-swift 2.3.1, BigInt 5.7.0, KeychainAccess 4.2.2,
  solana-swift 5.0.0 and wallet-core 4.6.0 (SwiftPM package references); test
  functions 0 → 66.
