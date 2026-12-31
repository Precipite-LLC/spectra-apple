# iOS UI reference

Spectra uses the current iOS design system: system typography, solid cards on a
grouped background, and Liquid Glass for the bars and the buttons in them. The
rules here describe that look, which iOS 26 and macOS 26 draw;
[Older systems](#older-systems) says what stands in for it before them.

This document is the source of truth for Spectra's iOS UI rules. The Mac app is
the same views built for macOS, so every rule here holds there too;
[macOS](#macos) lists what the Mac does differently.

## Product decision

Apple describes Liquid Glass as a distinct functional layer for controls and navigation and advises against using it in the content layer. Spectra follows that: a page's content is solid cards on the grouped background a `Form` has, so a page of cards and a page of settings are one design, and glass is left to what floats over them.

Four rules decide the rest:

- **One figure or one question leads a page.** A balance page opens on the figure, larger than anything under it, and what can be done with it stands right below. A flow's page opens on what it asks.
- **The accent marks what can be done.** A main button, a link, a selected tab, the check on a choice. An icon that heads a row, a badge, a label and a switch are not calls to action and are grey, or the switch's green: a page where all of them are orange has nothing that stands out.
- **Say a thing once.** A card does not repeat the page's title, a row does not explain what its label says, and a sentence stays only where it tells the user something they could not see and would act on. What guards the user's funds stays, in full.
- **No box in a box.** A field is a row of its card, not a filled box inside one, and a card is never inside a card.

Official references:

- [Adopting Liquid Glass](https://developer.apple.com/documentation/TechnologyOverviews/adopting-liquid-glass)
- [Applying Liquid Glass to custom views](https://developer.apple.com/documentation/SwiftUI/Applying-Liquid-Glass-to-custom-views)
- [Human Interface Guidelines: Materials](https://developer.apple.com/design/human-interface-guidelines/materials)
- [Build a SwiftUI app with the new design](https://developer.apple.com/videos/play/wwdc2025/323/)

## Design baseline

- **Page and cards:** a page is `SpectraLayout.page` and a card
  `SpectraLayout.card` — the system's grouped background and the fill of its
  sections, in light and in dark. A tab or a detail is a `ScrollView` of cards
  at `spectraScreenPadding()`; the settings tab, a settings page and a wallet
  tool are a `SpectraForm`, and a list page a `SpectraList`, which are the
  system's with neutral row symbols. In a list, rows whose number the network or
  a log decides are `SpectraListRows`, and rows the user puts in order are
  `SpectraMovableRows`.
- **Chrome:** Hide the navigation bar background with `.clearNavigationBar()` when content should scroll beneath it, and put a detail's title in the bar with `.inlineNavigationTitle()`. A toolbar item sits at `.barLeading` or `.barTrailing`, and a search field that must stay on screen at `.alwaysVisible`. A sheet's Cancel sits at `.cancellationAction` and its Done at `.confirmationAction`, which a Mac answers to Esc and Return.
- **Toolbar actions:** Use standard `ToolbarItem` buttons and menus. The system places toolbar items on Liquid Glass automatically, so do not add `.buttonStyle(.glass)` inside a toolbar.
- **Cards:** `spectraCardFill()`, one fill and one radius for every card. A
  notice is `spectraNoticeFill(_:)`, tinted red for a failure or
  `.spectraWarning` for a warning. An address block, a chip, a selectable tile
  or an icon backplate inside a card takes the flat `SpectraLayout.insetFill`
  (`spectraInsetFill`).
- **Balances at the head:** Home, a wallet and an asset open with a
  `SpectraBalanceHeader`: the figure in 44-point bold on the page itself, not in
  a card, with what it leaves out under it. Under that stand
  `SpectraQuickAction`s — Send, Receive — equal white capsules whose glyphs are
  the accent. An action the page cannot do now is dimmed, not gone.
- **Titles:** a card's title stands over it, outside the card, as a
  `SpectraSectionHeader`, `.headline` and secondary, as a grouped `Form` heads
  its sections. A card whose content says what it is has none.
- **Lists:** A list is rows in one card — `SpectraRowGroup`, with each row's
  label padded by `spectraRowPadding()` — never a card per row: a column of
  cards spends a card's padding and gap on every row. A selectable list marks
  the choice with a trailing checkmark. The group's title stands over the card,
  with a count at its far end where there is one; its footer sits inside the
  card, under the rows — a loading row, an empty state or an action on the
  whole list. Fixed rows rather than data — a form's fields, a few facts — are
  a `SpectraCardRows`: each subview a row, at least 52 points tall.
- **Row symbols:** a symbol that heads a row is a `SpectraRowIcon`, grey, in a
  column of one width so that titles line up. Red only for what deletes.
- **Dividers:** a plain `Divider()`, starting under the row's text.
- **Empty states:** `SpectraEmptyStateCard` between cards on a page;
  `SpectraEmptyStateContent`, the same words without a surface, inside a card
  or a `Form` row, with a message only for what the title does not say; `ContentUnavailableView` for an empty search or a whole
  empty screen. A wallet tool page's list says its states with
  `WalletToolLoadingSection`, `WalletToolErrorSection` and
  `WalletToolEmptySection`.
- **Flows:** a flow's primary action rides the bottom edge in a
  `pageBottomBar` holding a `SpectraBottomActionBar`, which draws
  no background or divider of its own; the content scrolls under it and the
  bar rises with the keyboard. A flow hides the tab bar with
  `.hidesTabBar()`, and Back in a multi-step flow is a step back, never the
  whole flow.
- **Pages and sheets:** what a page opens to read more, to pick from a list,
  to fill in or to change options is a pushed page, never a sheet: a payment
  proof, the validators, adding an endpoint, adding a wallet to another
  network. A form's options behind its defaults — a
  seed phrase's Advanced Options — are a page pushed from a toolbar button,
  and the form names under its field what was changed there. A sheet stays
  for what floats over the page — the camera scanner, a revealed secret, a
  tool's transaction — and is a `.pageSheet`. A page that pushes another and
  forgets its form when it goes forgets it only when it is left, not when it
  is covered. A page that reads again on the user's request is
  `.pageRefreshable`.
- **Secrets:** a recovery phrase or a private key on screen sits behind
  `.secretShield()` and marks its text `.privacySensitive()`: blurred while
  the screen is captured, with a warning after a screenshot. A phrase, and the
  passphrase or HMAC key some need beside it, have a row and a
  `RecoveryRevealSheet` each: the phrase's says when there is more to write
  down, and the passphrase's draws every space as `␣`. What spends a wallet's
  funds — a phrase, a passphrase, a private or spend key — stands under a
  `ScamWarning`, that no one from Spectra will ever ask for it, and in a
  `CoveredSecret`, blurred until the user asks to see it. A new phrase at setup
  is covered too, but setup, creating or importing, warns of no scammer. A key
  that only watches has neither. A seed word is typed in a
  `SecretWordField`, which turns off every keyboard aid that reads or learns
  what is typed.
- **Scams:** what can cost the user their funds is said in a `DangerCard`, red
  and flat, with what it asks for under its sentences: `ScamWarning` over a
  secret shown. A recipient
  that only looks like an address the user knows is a `LookalikeWarning`: both
  addresses in groups of four, the groups that differ bold, red and green, and
  a button that pays the known one. On the review page Build Transaction waits
  for its `TickRow`. `SendPressurePage` is pushed before the build of a large
  first payment, or of any first payment while the screen is captured, and
  asks whether someone told the user to send; its prominent button is the one
  that does not. A Mac cannot tell that its screen is captured, so there only
  the amount asks. Receive draws the code and the address of an account that
  other keys control blurred, with Copy and Share off, until the user says it
  is their own multisig. When to say each is core's answer; the views hold
  only what the user said to it, until the page goes.
- **Welcome and terms of use:** `TermsAcceptanceView` takes the tabs' place,
  not a cover over them, until core has the acceptance: the logo, a welcome,
  one statement to tick, whose link opens the terms on the website, and
  Continue, which waits for the tick. The text of the terms is on the website
  alone; About links to it too. A user who has a wallet and does not accept
  can still open the pages that show each wallet's phrase or key.
- **Wallet passwords:** a wallet's password is a `SecureField` on the page
  that holds the action it unlocks — signing, revealing the phrase, exporting
  a key — before that action, and never in an alert or in a sheet that asks
  for it alone. It is asked for only where core says the wallet signs with
  one, takes no capitalization, correction or other keyboard aid, and is
  forgotten when the page goes. The action waits for it, and a confirmation
  that follows only asks whether to go on.
- **Dapps:** a wallet's Dapps page is a `Form`: an address field
  with Open, which refuses anything but an https page under the field, and
  the sites core has connected, each opened again or disconnected. A site
  opens in `DappBrowserView` over the whole page (`fullPageCover`): the web
  view, the page's host as the title, Done at `.cancellationAction`, and
  Back, Forward and Reload as icons at `.barTrailing`. What a site asks the
  wallet to approve — connecting, or signing a transaction, data, a PSBT, a
  listing or a message — is a `.pageSheet` over the browser showing core's review, one
  request at a time in the order the site asked, with Decline at
  `.cancellationAction` and
  Connect or Sign at `.confirmationAction`. A request that another of the
  user's wallets signs, as Babylon's dApp makes, names that wallet first and
  asks for its password. What a governance transaction votes for or proposes
  comes before what it pays. The connection's question heads
  its sheet, since the bar has no room for it beside both buttons on a
  phone. Dismissing a sheet declines, and so does closing the browser for
  what still waits. While Tor is on, a site does not open: the page says
  why under the address field, and Tor turning on closes an open browser.
- **Multisig signers:** a change of an account's signers is edited as the
  whole set it is to have, in `MultisigSignerSetSections`, which a new Safe's
  owners use too: each address whole, a weight typed where the network weighs
  signers, a threshold counted up where it does not. Its session shows each
  signer as Stays, Removed or Added, by symbol and word as well as colour, and
  each threshold before and after, over core's warnings. Sign, Submit and
  Execute wait for a switch that says the addresses were checked.
- **Balances:** every amount and value a person can hide goes through
  `BalanceText`, which masks it and tells VoiceOver it is hidden — inside a
  sentence too, in a system list's row as
  `LabeledContent(_:balance:isHidden:)`, and in a detail card's row as
  `SpectraValueRow(…, isHidden:)`. Prices are not balances and are
  never masked, nor are a network's own figures (a reserve, a deposit), an
  amount being typed, or one a review asks a person to sign.
- **Addresses:** a recipient field is an `AddressEntryRow` — typed, pasted,
  scanned (read by core against the network) or picked from the contacts —
  on every page that asks for one: the field at full width with no box of its
  own, and under it Paste, Scan and Contacts as flat capsules of one height —
  Paste the system's `PasteButton`, which pastes without iOS asking leave, in
  the accent while the field is empty and grey once it holds an address, Scan
  and Contacts grey, dimmed rather than hidden where there is no camera or
  nothing to pick. In the send composer
  the Contacts menu lists the user's other wallets on the network, from core,
  in a "Your wallets" section over the contacts, and a scanned code fills the
  amount and memo it asks for too: a memo it fixes is read, not edited, until
  the recipient changes. A tool sheet that sends closes with
  `sendSheetDismissal`: Cancel until a node has accepted, then Done. Every
  address on screen is `readableAddress`: core's display form (an EVM
  address in its EIP-55 case) in groups of four.
- **Disclosures:** every `DisclosureGroup` takes `.disclosureGroupStyle(.spectra)`:
  the label with a turning chevron, and what it reveals at full width. The
  system style insets the content and lays a square plate behind a card.
- **Keyboard:** a page whose action bar rides on the keyboard marks the card
  holding its field `.keyboardAnchor()` and its scroll content
  `.scrollsToKeyboardAnchor(proxy)`, so the bar never covers what sits under
  the field being typed in.
- **Hashes and payloads:** shown with `breakableAnywhere`, so a wrap never adds
  a hyphen that is not in the value, and copied whole from a `CopyButton`.
  Every copy control is a `CopyButton`, which says it copied, to VoiceOver
  too.
- **Source:** whether a token or an endpoint ships with the app or was added
  by the user is a `SourceLabel`, and a list that filters by it takes a
  `SourceFilter`.
- **Dates and numbers:** format them in `AppLocalization.locale` —
  `Date.appFormatted(time:)`, or `.locale(AppLocalization.locale)` on a
  format style — never the system locale, which need not be the language of
  the words around them. A row leaves out what its header says: a history row
  under a month gives the day and the time, not the year.
- **Glass:** the system's, on the bars and on the buttons in them. A view draws
  none of its own: no `.glassEffect`, and no `.ultraThinMaterial` or
  `.thinMaterial` standing in for it.
- **Buttons:** the one action a flow's page is there for is a
  `floatingButtonStyle()`, prominent glass, in its bottom bar; a scrolling
  page's is `spectraPrimaryButton()`, a filled capsule as wide as the card it
  acts on. Every other button inside a page is `spectraCardButton()`, a flat
  grey capsule, red for what deletes. Filled besides are Tap to Reveal, over a
  covered secret, and the button that takes the known address in place of a
  lookalike. A button says its action in words; a symbol joins them only where
  it says more than they do.
- **Typography:** Use system text styles: `.headline` for a row's name and a
  card's title, `.body` for rows, `.subheadline` for a second line that matters,
  `.footnote` for notes and times. `.caption` is for a monospaced identifier
  under other text or a mark, never for a sentence. An identifier in a row of
  its own is monospaced; a server's address or a name is not.
- **Text colors:** Use semantic styles such as `.primary`, `.secondary`, `.tertiary`, and `.quaternary`. Do not use `Color.primary.opacity(...)` for text.
- **Theme colour:** one accent, the asset catalog's `AccentColor` — a deep
  orange, `#E8590C`, and `#EE6A16` in dark — set as the target's global accent.
  Tab bar, links, prominent buttons and selection read it on their own. Views
  write `.tint` or `Color.accentColor`, never a literal orange, so the theme
  colour can change in one place. Toolbar glyphs stay monochrome. A switch is
  the system's green when on, from the root toggle style in `SpectraApp`. The
  other colours are semantic and do not follow the theme: green for success,
  confirmed and received; `.spectraWarning`, an amber that is not the accent,
  for pending, incomplete and warnings; red for failures, sends and destructive
  actions. `make check-ui` rejects a literal orange in a view; artwork with a
  fixed palette of its own ends the line with `design-tokens: artwork`.
- **Artwork exception:** Decorative icon artwork may use custom fonts and colour opacity.
- **Logo:** `SpectraMark` draws the app icon's five bars and `SpectraLogo` draws the whole icon, its dark grey tile and the shading, edges and glow of its glass, in the shades Icon Composer renders `app/AppIcon.icon` with. The bars' geometry and palette are those of spectra-core's `icons/appicon/`: change them, and the shades, with the icon.
- **Coin and chain badges:** `CoinBadge` draws a coin or token on a disc, from the `crypto` asset group, and a chain, or a wallet by its chain, on a rounded square, from the `chain` group (`kind: .chain`), so a chain is never drawn like its native coin. A badge whose mark comes from a chain (`nativeChainBadge`, a `ChainEntry`) is a chain badge; one whose mark comes from a token or deployment is a coin badge. The square's corner is the app icon's, 0.225 of the side, continuous. Every badge draws a hairline inside its own disc or tile, `SpectraLayout.badgeEdge` (`.primary` at `0.08`) at `badgeEdgeWidth` (`0.5`pt), so a badge whose disc or tile is white or near-black keeps its edge on a light or a dark page; the artwork itself stays as its issuer draws it.

## Send Live Activity

[`SendLiveActivityWidget.swift`](../extensions/SpectraLiveActivityExtension/SendLiveActivityWidget.swift)
draws a send that is waiting on its chain, and then how it ended, on the lock
screen, in the Dynamic Island and in a Mac's menu bar.

- **State:** a glyph and its colour say it: an orange arrow while the send
  waits, a green check once it is confirmed, a red cross where it failed. A
  check stands nowhere else. No state is a `ProgressView`, which a Live Activity
  does not animate and draws as an empty ring.
- **Height:** the system cuts the lock-screen card and the expanded island at
  160 points. Both hold the status and the amount side by side, the wallet and
  its network on one line, what core says of the send in at most two, and the
  destination and the hash on one. Text grows with the reader's setting up to
  `xLarge` on the lock screen, and stays at `large` or below in the island,
  which gives part of its height to the camera.
- **What gives way:** a long wallet name is shortened before the network's name
  or the amount is.
- **On a Mac:** the menu bar shows the compact glyph and amount, and a click
  opens the lock-screen card, drawn at about four fifths of its size. A Mac's
  text styles are smaller than an iPhone's too, so `SendTransactionCardSize`
  gives the card larger text and a larger glyph there.

## macOS

One target builds both apps from the same views. A view names the platform
only through the helpers in
[`PlatformChrome.swift`](../app/Components/PlatformChrome.swift), which
say once what each means on either:

| Helper | iOS | macOS |
| --- | --- | --- |
| `inlineNavigationTitle()` | An inline bar title | Nothing: a window's title is always in its toolbar |
| `clearNavigationBar()` | No navigation bar background | No window toolbar background |
| `hidesTabBar()` | The tab bar hidden during a flow | Nothing: the tabs are the sidebar, which stays |
| `.barLeading`, `.barTrailing` | The top bar's two ends | The toolbar's navigation side and its primary actions |
| `.alwaysVisible` | The search drawer under the bar | The toolbar's search field |
| `pageSheet` | A system-sized sheet | A sheet given a page's size, since a Mac sheet is as large as its content asks |
| `fullPageCover` | A full-screen cover | A sheet given a browser window's size, since a Mac has no full-screen cover |
| `pageRefreshable` | Pull to refresh | A Refresh button in the toolbar, also ⌘R |
| `formRowButtonStyle()` | Nothing | A plain button that answers a click anywhere across its `Form` or `List` row, where the default would draw a bezel around it. An action in a form keeps the default push button |
| `rowMenuPickerStyle()` | A menu at the end of a row, its choice in grey | A pop-up button at its own width, without the label a Mac writes beside one |
| `SpectraList` | A `List`, whose sections are cards | A `Form`, since a `List` there is bare rows on white |
| `SpectraListRows` | The section's rows, built as they come into view | The same as one row of the form, since a `Form` builds all of its own before it shows any |
| `SpectraMovableRows` | Rows the list moves | Rows picked up and dropped beside another, on the side a line marks, since a `Form` moves none |
| `rowSwipeActions` | A swipe from the row's end | The same, and the row's right-click menu, since a mouse cannot swipe |
| `headerlessListTop()` | No room for a header above a section that has none | Nothing: a form keeps none |
| `Section` | The system's | The app's own, for what an [older system](#older-systems) does to a footer |
| `PlatformCopy` | Copy that says tap or pull down | Copy that says click, or names the Refresh button and ⌘R |

What else differs is the platform's, not the design's:

- **Window:** one window, not a group — the app has one `AppState`. The tabs
  are its sidebar (`.sidebarAdaptable`), and ⌘, opens the settings tab.
- **Width:** `spectraScreenPadding()` and `SpectraBottomActionBar` stop at
  `SpectraLayout.pageMaxWidth` and centre, so a wide window keeps its cards a
  readable column.
- **Forms and fields:** the root sets `.formStyle(.grouped)` and
  `.textFieldStyle(.plain)`, so a settings page is grouped rows and a field
  draws no bezel inside the card that holds it. A switch row ends in its
  switch, laid out by the root toggle style.
- **Labels:** a Mac writes a picker's own label, and a form field's, beside the
  control, where iOS draws none or shows it as the placeholder. A control that
  its row or its section already names is `.labelsHidden()`, which a screen
  reader still reads. A field's example is its `prompt`, never its title.
- **Type:** the system's text styles at the Mac's sizes. There is no Dynamic
  Type, so nothing is scaled by hand but the
  [send Live Activity](#send-live-activity)'s card.
- **Input traits:** `keyboardType` and `textInputAutocapitalization` describe
  a software keyboard. [`MacInputTraits.swift`](../app/Components/MacInputTraits.swift)
  declares them doing nothing, so a field says what it holds once.
- **Haptics:** `spectraHaptic` and `spectraNotificationHaptic` do nothing.
- **Away, not background:** losing focus to another app is not leaving — the
  window is still read. The app is away, and auto-lock locks, when it is
  hidden, its window is in the Dock, the display sleeps or the login session
  is switched out. There is no app-switcher snapshot to cover.
- **Secrets:** a Mac does not report screen capture or screenshots. A window
  showing a secret is marked unshareable instead, which captures that honour
  the mark draw without it. A copied secret is kept off Universal Clipboard
  and cleared after a minute unless something else was copied since.
- **Platform views:** `SecretWordField` and `AddressInput` are AppKit text
  views with every typing aid off; `QRCodeScannerView` reads the Mac's camera
  through AVFoundation; sharing opens the system sharing menu.
- **Live Activity:** a send's sits in the menu bar, from the system
  `SendLiveActivityStore` is marked with. On an earlier Mac a send is followed by its notification alone.

## Older systems

The app runs from iOS 17 and macOS 14, whose bars and forms the system draws in
its older style. The same views and rules hold there. What a release lacks has
one stand-in, behind a helper or a token, so that no page asks which system it
is on:

| Helper | From iOS 26 and macOS 26 | Before them |
| --- | --- | --- |
| `floatingButtonStyle(prominent:)` | Glass | A flat capsule in the accent, or in a card's colour when not prominent |
| `pageBottomBar` | A bar the page scrolls under | The same bar on the page's own colour |
| `clearNavigationBar()` | No bar background | The system's, once the page scrolls under it |
| `SpectraLayout.Radius` | 26, 14 and 10 points; 12, 8 and 6 on a Mac | 10, 8 and 6 points; 6, 5 and 4 on a Mac, since a `Form` rounds its sections less there |
| `Section`, the app's own on a Mac | A `Form`'s footer as the system draws it: small and grey, starting with the rows' text | The same, where the system would set it against the right edge in the rows' type |
| `SystemSymbol.badgedBell` | The bell the bar puts a count on | A bell with a dot, since the bar draws no count |

Before macOS 26 a `Menu` takes all the width it is offered, so one that shares a
row with a label is `.fixedSize()`, as `rowMenuPickerStyle()` makes a picker.

Three stand-ins are for the first two releases alone, iOS 17 and macOS 14:

- **Symbols:** `SystemSymbol` names each symbol newer than them with an older
  one, since a name the system does not know draws nothing.
- **`hidesNavigationTitle()`:** the bar's title is replaced by nothing on iOS. A
  Mac window keeps its title.
- **A Mac's sidebar:** a `NavigationSplitView`, whose page starts over each time
  it is chosen, stands in for `.sidebarAdaptable`.

## Spacing

Every padding, stack spacing and spacer minimum is a step on one scale,
`SpectraLayout.Space`:

| Token | Value | Usage |
| --- | --- | --- |
| `xxs` | 2pt | Between the two lines of one text pair |
| `xs` | 4pt | Tight label/value gaps, pill vertical padding |
| `s` | 8pt | Icon-to-label gaps, row vertical padding, pill horizontal padding |
| `m` | 12pt | Between groups inside a card, row badge gap, between buttons side by side |
| `l` | 16pt | Card padding, between cards |
| `xl` | 24pt | Large artwork insets |

The named values are steps too: `screenTop` 8, `screenBottom` 16,
`sectionSpacing` 16, `cardPadding` 16, `rowHorizontal` 16, `rowVertical` 8. Two
are the system's: `screenHorizontal` 20 and `rowMinHeight` 52 are a grouped
`Form`'s inset and row height, so a card and a form's section share their edges
from one page to the next. Badges come in three sizes, `Badge.inline` 24 beside
text, `Badge.row` 40 at the head of a row and `Badge.hero` 56 at the head of a
page.
Every scrolling page — top-level tab, detail or flow — insets its content with
`spectraScreenPadding()`. `spacing: 0` is the absence of spacing and stays
literal; a frame, offset or icon size is a component's geometry, not spacing.

## Corner radii

The radius communicates hierarchy, in three steps:

| Token | iPhone | Mac | Usage |
| --- | --- | --- | --- |
| `Radius.card` | 26pt | 12pt | Every card and notice, as the platform's own `Form` rounds its sections: `spectraCardFill`, `spectraNoticeFill`, `spectraDetailCard` |
| `Radius.inner` | 14pt | 8pt | Surfaces inside a card: address blocks, tiles and chips; `spectraInsetFill` |
| `Radius.control` | 10pt | 6pt | Dense controls and single-character slots inside a card |
| size-relative | — | — | Icon artwork such as the `SpectraLogo` backing and a chain's `CoinBadge` |

Write the token, never the number. A component's own internal geometry is not a
step on this scale — `SpectraShimmer` rounds a 12–14pt placeholder bar by 6pt,
which it owns — but a surface in the hierarchy always is.

The scale is fixed, not derived. Apple offers `ConcentricRectangle` and
`rect(corners:isUniform:)` so a nested shape can follow its container's
curvature, which is the right tool when a surface must hug a corner it did not
choose — the device's, or a sheet's. Spectra's cards sit on a flat page and
choose their own corner, so they take a step from the table above instead, and a
card reads the same wherever it is nested. A concentric shape is an exception a
view argues for in a comment, never a substitute for a step.

`scripts/check-design-tokens.py` (also `make check-ui`) fails when a view
restates a spacing or a radius that `SpectraLayout` owns, writes a literal
orange, draws glass of its own or gives a divider an opacity. `spectraCardFill`
takes no radius for the same reason. The same target runs
`scripts/symbol-availability.py`, which fails when a view draws an SF Symbol
that the [oldest systems](#older-systems) lack or that does not exist.

Shared values and helpers live in:

- [`SpectraLayout`, `spectraCardFill`, `spectraNoticeFill`, `spectraInsetFill`,
  `spectraCardButton`, `spectraPrimaryButton` and `spectraRowPadding`](../app/Components/SpectraLayout.swift)
- [`SpectraRowGroup`, `SpectraCardRows`, `SpectraSectionHeader` and `SpectraRowIcon`](../app/Components/SpectraRowGroup.swift)
- [`SpectraBalanceHeader` and `SpectraQuickAction`](../app/Components/SpectraBalanceHeader.swift)
- [`SpectraForm`, `SpectraList` and a Mac's `Section`](../app/Components/SpectraForm.swift)
- [`SpectraListRows` and `SpectraMovableRows`](../app/Components/SpectraListRows.swift)
- [`SpectraEmptyStateCard` and `SpectraEmptyStateContent`](../app/Components/ViewExtensions.swift)
- [`AddressEntryRow`](../app/Components/AddressEntryRow.swift)
- [`SpectraDisclosureStyle`](../app/Components/SpectraDisclosureStyle.swift) and
  [`keyboardAnchor`](../app/Components/KeyboardAnchor.swift)
- [`SpectraValueRow`](../app/Components/SpectraValueRow.swift) and
  [`SendCostRows`](../app/Send/SendCostRows.swift)
- [`BalanceText`](../app/Components/BalanceText.swift), [`CopyButton`](../app/Components/CopyButton.swift),
  [`secretShield`](../app/Components/SecretShield.swift) and
  [`SecretWordField`](../app/Components/SecretWordField.swift)
- [`DangerCard`, `DangerSign` and `TickRow`](../app/Components/DangerCard.swift)
- [`spectraInputFieldStyle` and `spectraDetailCard`](../app/Components/ViewExtensions.swift)
- [`SourceFilter` and `SourceLabel`](../app/Components/SourceFilter.swift)
- [The bar, sheet and refresh helpers](../app/Components/PlatformChrome.swift)

## Examples in the app

- [DashboardView.swift](../app/Dashboard/DashboardView.swift) and
  [AssetGroupDetailView.swift](../app/Dashboard/AssetGroupDetailView.swift):
  a balance page: the figure, its actions and cards of rows.
- [ReceiveView.swift](../app/Receive/ReceiveView.swift): business detail layout.
- [ChainDetailView.swift](../app/Wallets/ChainDetailView.swift) and
  [TokenRegistryDetailView.swift](../app/Settings/TokenRegistryDetailView.swift):
  a hero card with tags over compact detail cards.
- [HistoryView.swift](../app/History/HistoryView.swift) and
  [AddWalletEntryView.swift](../app/Wallets/AddWalletEntryView.swift): lists as
  `SpectraRowGroup` rows.
- [SettingsView.swift](../app/Settings/SettingsView.swift): a top-level tab
  that is a `SpectraForm`.
- [SendView.swift](../app/Send/SendView.swift): a flow with its
  action bar in `pageBottomBar`.

Pages use `spectraScreenPadding()` with `sectionSpacing` between cards, and
card content has `cardPadding`. Detail navigation titles are inline.

A label and its value — a detail card's facts, a review, a fee summary — is a
`SpectraValueRow`, drawn as a `Form` draws its own: an optional grey symbol, a
primary label and a secondary value, side by side while both fit on one line and
the value under the label otherwise, always stacked at accessibility sizes. An
identifier (a hash, an address) is monospaced on one line beside its label,
in groups of four, cut in the middle, and the row holding it is a `CopyButton`
that copies it in full.

## Additional constraints

- A staged transaction's page shows core's `SendProgress.status` and picks
  nodes and lists their answers with the parts in
  [SendStageComponents.swift](../app/Send/SendStageComponents.swift); a send,
  a staking action and a wallet tool lay out only their own review around
  them.
- Rounded display typography is reserved for icon artwork.

## Numeric presentation boundary

Compact asset amounts share core's six-significant-digit policy, capped at
both the asset's supported precision and eight fractional places. This is a
cross-platform display policy, not transaction rounding or a signing constraint.
Detailed amounts may show the supported precision. Native formatters own locale,
separators and trailing zeros; core continues to validate exact typed amounts.

Core supplies portfolio/wallet valuation and completeness. A missing quote or
currency rate is unavailable, displayed as “—”. A total that leaves an unpriced
holding out shows its figure alone, since that holding's own row already shows
“—”, and a total no balance read has reached yet shows as loading. Never
replace an unavailable value with zero.
