# iOS UI reference

Spectra uses the current iOS design system: system typography, rich colour and
Liquid Glass. Liquid Glass is how iOS looks, not a version-gated opt-in, so this
document names no iOS version — the deployment target lives in the Xcode project.

This document is the source of truth for Spectra's iOS UI rules. The Mac app is
the same views built for macOS, so every rule here holds there too;
[macOS](#macos) lists what the Mac does differently.

## Product decision

Apple describes Liquid Glass as a distinct functional layer for controls and navigation and advises against using it in the content layer. Spectra intentionally departs from that guidance by placing important body content on glass cards over `SpectraBackdrop`.

That departure is deliberate, not an interpretation of Apple's recommendation. Keep the hierarchy legible, avoid stacking glass on glass, and limit custom glass effects when a standard system control already provides the correct behaviour.

Official references:

- [Adopting Liquid Glass](https://developer.apple.com/documentation/TechnologyOverviews/adopting-liquid-glass)
- [Applying Liquid Glass to custom views](https://developer.apple.com/documentation/SwiftUI/Applying-Liquid-Glass-to-custom-views)
- [Human Interface Guidelines: Materials](https://developer.apple.com/design/human-interface-guidelines/materials)
- [Build a SwiftUI app with the new design](https://developer.apple.com/videos/play/wwdc2025/323/)

## Design baseline

- **Backdrop:** Keep `SpectraBackdrop` behind every top-level tab. Re-add it at main business detail roots such as asset, wallet, staking, and receive destinations. Settings-style utility details may continue to use system `Form` layouts. Its ground is neutral and its clouds are faint — the accent and one cool counterweight — because a saturated or many-hued wash tints every card above it, pulls secondary text toward its hue and competes with the accent. The clouds drift slowly and must stay slow: motion that draws the eye competes with the content on the glass above it. The backdrop holds still under Reduce Motion and in Low Power Mode.
- **Top-level tabs:** Use `ScrollView` plus glass cards with internal dividers. Do not use `List(.insetGrouped)` or `Form` for a main tab.
- **Chrome:** Hide the navigation bar background with `.clearNavigationBar()` when content should scroll beneath it, and put a detail's title in the bar with `.inlineNavigationTitle()`. A toolbar item sits at `.barLeading` or `.barTrailing`, and a search field that must stay on screen at `.alwaysVisible`. A sheet's Cancel sits at `.cancellationAction` and its Done at `.confirmationAction`, which a Mac answers to Esc and Return.
- **Toolbar actions:** Use standard `ToolbarItem` buttons and menus. The system places toolbar items on Liquid Glass automatically, so do not add `.buttonStyle(.glass)` inside a toolbar.
- **Cards:** Use a subtle white glass tint, and only these two steps.
  `SpectraLayout.GlassTint.elevated` (`0.04`) covers hero and header cards.
  `SpectraLayout.GlassTint.content` (`0.03`) covers ordinary content cards.
  Accent-tinted glass — an orange or red notice — carries its own colour and
  is not one of these steps.
- **Glass stops at the card:** nothing inside a card is glass. An input, an
  address block, a chip, a selectable tile or an icon backplate inside a card
  takes the flat `SpectraLayout.insetFill` (`spectraInsetFill`), which recesses
  into the card instead of stacking a second layer of glass on it. Buttons are
  controls, not surfaces, and keep their glass styles.
- **Lists:** A list is rows in one card — `SpectraRowGroup`, with each row's
  label padded by `spectraRowPadding()` — never a card per row. A card of cards
  is glass on glass, and a column of cards spends a card's padding and gap on
  every row. A selectable list marks the choice with a trailing checkmark.
  The group's header is a title or a view of the caller's (Home's page
  switch); its footer sits inside the card, under the rows — a loading row,
  an empty state or an action on the whole list. Fixed rows rather than data,
  such as the settings tab's, are a `SpectraRowSection`: each subview a row,
  and an explanatory footer under the card.
- **Dividers:** a divider in a card — between its rows, its groups or a
  list's entries — is a `Divider()` at `SpectraLayout.dividerOpacity`
  (`0.4`), so a line weighs the same on every page.
- **Empty states:** `SpectraEmptyStateCard` between cards on a glass page;
  `SpectraEmptyStateContent`, the same words without a surface, inside a card
  or a `Form` row; `ContentUnavailableView` for an empty search or a whole
  empty screen. A wallet tool page's list says its states with
  `WalletToolLoadingSection`, `WalletToolErrorSection` and
  `WalletToolEmptySection`.
- **Flows:** a flow's primary action rides the bottom edge in
  `.safeAreaBar(edge: .bottom)` holding a `SpectraBottomActionBar`, which draws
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
  down, and the passphrase's draws every space as `␣`. A seed word is
  typed in a `SecretWordField`, which turns off every keyboard aid that reads
  or learns what is typed.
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
  on every page that asks for one: the field at full width, and under it
  Paste, Scan and Contacts as capsules of one height — Paste the system's
  `PasteButton`, filled in the accent (it takes no other style, and pastes
  without iOS asking leave), Scan and Contacts `.glass`, dimmed rather than
  hidden where there is no camera or nothing to pick. In the send composer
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
  the words around them.
- **Glass variant:** Always `.regular`. Apple's other variant, `.clear`, is for
  components floating over photos or video, and over bright content it needs a
  35% dark dimming layer beneath it to stay legible. Spectra has no media
  background — `SpectraBackdrop` is the app's own gradient — so `.clear` appears
  nowhere, and a surface that looks like it wants one wants a tint step instead.
- **Buttons:** Use `.buttonStyle(.glass)` and `.buttonStyle(.glassProminent)` for stand-alone actions outside toolbars. Prominent buttons take the accent on their own; a plain `.glass` button that should read as primary adds `.tint(.accentColor)`. Tint destructive actions red.
- **Typography:** Use system text styles such as `.largeTitle.weight(.bold)`, `.title`, `.headline`, and `.body`.
- **Text colors:** Use semantic styles such as `.primary`, `.secondary`, `.tertiary`, and `.quaternary`. Do not use `Color.primary.opacity(...)` for text.
- **Theme colour:** one accent, the asset catalog's `AccentColor` (system
  orange), set as the target's global accent. Tab bar, links, prominent
  buttons, list icons and selection read it on their own; switches get it from
  the root toggle style in `SpectraApp`, not `UISwitch.appearance()`, which
  SwiftUI overrides when a toggle re-renders. Views write `.tint` or
  `Color.accentColor`, never a literal orange, so the theme colour can change
  in one place. Toolbar glyphs stay monochrome. Decorative icons are the
  accent, not a per-row colour. The other colours are semantic and do not
  follow the theme: green for success, confirmed and received;
  `.spectraWarning` (orange) for pending, incomplete and warnings; red for
  failures, sends and destructive actions. `make check-ui` rejects a literal
  orange in a view; artwork with a fixed palette of its own ends the line with
  `design-tokens: artwork`.
- **Artwork exception:** Decorative icon artwork may use custom fonts, colour opacity, and glass effects.
- **Logo:** `SpectraMark` draws the app icon's five bars and `SpectraLogo` sets them on the icon's black tile. Their geometry and palette are those of spectra-core's `icons/appicon/`: change the two together.
- **Coin and chain badges:** `CoinBadge` draws a coin or token on a disc, from the `crypto` asset group, and a chain, or a wallet by its chain, on a rounded square, from the `chain` group (`kind: .chain`), so a chain is never drawn like its native coin. A badge whose mark comes from a chain (`nativeChainBadge`, a `ChainEntry`) is a chain badge; one whose mark comes from a token or deployment is a coin badge. The square's corner is the app icon's, 0.225 of the side, continuous. Every badge draws a hairline inside its own disc or tile, `SpectraLayout.badgeEdge` (`.primary` at `0.08`) at `badgeEdgeWidth` (`0.5`pt), so a badge whose disc or tile is white or near-black keeps its edge on a light or a dark page; the artwork itself stays as its issuer draws it.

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
- **Type:** the system's text styles at the Mac's sizes. There is no Dynamic
  Type, so nothing is scaled by hand.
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
- **Not on a Mac:** the send Live Activity. A send is followed by its
  notification alone.

## Spacing

Every padding, stack spacing and spacer minimum is a step on one scale,
`SpectraLayout.Space`:

| Token | Value | Usage |
| --- | --- | --- |
| `xxs` | 2pt | Between the two lines of one text pair |
| `xs` | 4pt | Tight label/value gaps, pill vertical padding |
| `s` | 8pt | Icon-to-label gaps, row vertical padding, pill horizontal padding |
| `m` | 12pt | Between cards, between groups inside a card, row badge gap |
| `l` | 16pt | Card padding, screen horizontal inset |
| `xl` | 24pt | Large artwork insets |

The named values are steps too: `screenHorizontal` 16, `screenTop` 8,
`screenBottom` 16, `sectionSpacing` 12, `cardPadding` 16, `rowVertical` 8.
Every scrolling page — top-level tab, detail or flow — insets its content with
`spectraScreenPadding()`. `spacing: 0` is the absence of spacing and stays
literal; a frame, offset or icon size is a component's geometry, not spacing.

## Corner radii

The radius communicates hierarchy, in three steps:

| Token | Radius | Usage |
| --- | --- | --- |
| `Radius.card` | 20pt | Every card — tab, hero, detail, list and notice banner — and the only glass radius: `spectraCardFill`, `spectraElevatedFill`, `spectraDetailCard` |
| `Radius.inner` | 14pt | Surfaces inside a card: inputs, address blocks, tiles, chips and pills; `spectraInsetFill` |
| `Radius.control` | 10pt | Dense controls and single-character slots inside a card |
| size-relative | — | Icon artwork such as the `SpectraLogo` backing and a chain's `CoinBadge` |

Write the token, never the number. A component's own internal geometry is not a
step on this scale — `SpectraShimmer` rounds a 12–14pt placeholder bar by 6pt,
which it owns — but a surface in the hierarchy always is.

The scale is fixed, not derived. Apple offers `ConcentricRectangle` and
`rect(corners:isUniform:)` so a nested shape can follow its container's
curvature, which is the right tool when a surface must hug a corner it did not
choose — the device's, or a sheet's. Spectra's cards sit on a flat backdrop and
choose their own corner, so they take a step from the table above instead, and a
card reads the same wherever it is nested. A concentric shape is an exception a
view argues for in a comment, never a substitute for a step.

`scripts/check-design-tokens.py` (also `make check-ui`) fails when a view
restates a spacing, a radius, a white glass tint or a divider opacity that
`SpectraLayout` owns,
or draws glass in a shape only a surface inside a card has — `Radius.inner`,
`Radius.control`, a circle or a capsule. `spectraCardFill` and
`spectraElevatedFill` take no radius for the same reason.

Shared values and helpers live in:

- [`SpectraLayout`, `spectraCardFill`, `spectraElevatedFill`, `spectraInsetFill` and `spectraRowPadding`](../app/Components/SpectraLayout.swift)
- [`SpectraRowGroup` and `SpectraRowSection`](../app/Components/SpectraRowGroup.swift)
- [`SpectraEmptyStateCard` and `SpectraEmptyStateContent`](../app/Components/ViewExtensions.swift)
- [`AddressEntryRow`](../app/Components/AddressEntryRow.swift)
- [`SpectraDisclosureStyle`](../app/Components/SpectraDisclosureStyle.swift) and
  [`keyboardAnchor`](../app/Components/KeyboardAnchor.swift)
- [`SpectraValueRow`](../app/Components/SpectraValueRow.swift) and
  [`SendCostRows`](../app/Send/SendCostRows.swift)
- [`BalanceText`](../app/Components/BalanceText.swift), [`CopyButton`](../app/Components/CopyButton.swift),
  [`secretShield`](../app/Components/SecretShield.swift) and
  [`SecretWordField`](../app/Components/SecretWordField.swift)
- [`spectraInputFieldStyle` and `spectraDetailCard`](../app/Components/ViewExtensions.swift)
- [`SourceFilter` and `SourceLabel`](../app/Components/SourceFilter.swift)
- [The bar, sheet and refresh helpers](../app/Components/PlatformChrome.swift)

## Examples in the app

- [DashboardView.swift](../app/Dashboard/DashboardView.swift) and
  [AssetGroupDetailView.swift](../app/Dashboard/AssetGroupDetailView.swift):
  top-level tab, hero cards and asset detail rows.
- [ReceiveView.swift](../app/Receive/ReceiveView.swift): business detail layout.
- [ChainDetailView.swift](../app/Wallets/ChainDetailView.swift) and
  [TokenRegistryDetailView.swift](../app/Settings/TokenRegistryDetailView.swift):
  a hero card with tags over compact detail cards.
- [HistoryView.swift](../app/History/HistoryView.swift) and
  [AddWalletEntryView.swift](../app/Wallets/AddWalletEntryView.swift): lists as
  `SpectraRowGroup` rows.
- [SettingsView.swift](../app/Settings/SettingsView.swift): a top-level tab
  of `SpectraRowSection` cards.
- [SendView.swift](../app/Send/SendView.swift): a flow with its
  action bar in `safeAreaBar`.

Pages use `spectraScreenPadding()` with `sectionSpacing` between cards, and
card content has `cardPadding`. Detail navigation titles are inline.

A label and its value — a detail card's facts, a review, a fee summary — is a
`SpectraValueRow`: an optional accent SF Symbol, a secondary label and a
semibold primary value, side by side while both fit on one line and the value
under the label otherwise, always stacked at accessibility sizes. An
identifier (a hash, an address) is monospaced on one line beside its label,
in groups of four, cut in the middle with its first and last groups primary,
and the row holding it is a `CopyButton` that copies it in full. Rows sit
`Space.m` apart with dividers between them. Group adjacent glass actions with
`GlassEffectContainer(spacing: SpectraLayout.Space.s)`.

## Additional constraints

- A staged transaction's page shows core's `SendProgress.status` and picks
  nodes and lists their answers with the parts in
  [SendStageComponents.swift](../app/Send/SendStageComponents.swift); a send,
  a staking action and a wallet tool lay out only their own review around
  them.
- Rounded display typography is reserved for icon artwork.
- Avoid custom glass on every small element or stacked glass surfaces.
- Do not add `.ultraThinMaterial` or `.thinMaterial` where `.glassEffect` is appropriate.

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
