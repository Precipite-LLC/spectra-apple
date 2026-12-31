## Git

Do not git commit or push unless I said so. Before a commit, tidy the
CHANGELOG as [CHANGELOG](#changelog) says.

## Repositories

This repository is the iOS and macOS app. The Rust core and the CLI are the
`spectra-core` repository. Its `AGENTS.md` applies here too: read it before a
change that touches core or what the app shows of it. Rule 0, the architecture
rules and Funds and keys there apply to everything here.

- The app links `core-apple/`, a package spectra-core's `make apple` builds into
  its `target/core-apple/`. Copy that directory here with its modification
  times — drag it in Finder, or `cp -Rp` or `ditto` — and Xcode compiles no
  Rust. A plain `cp -R` works too, but new times make Xcode recompile every
  Swift file.
- Nothing here assumes where a spectra-core checkout is. What reads core's source
  takes it as `SPECTRA`, absolute or relative to this repository's root:
  `make lint SPECTRA=<path>`, and the icon export. Each refuses without it.
- Nothing here records which core commit the package came from. Land a core
  change in spectra-core, pushed, before the app change that needs it.

## Docs

Read the one that covers what you are changing:

| Doc | Covers |
|---|---|
| [ARCHITECTURE.md](docs/ARCHITECTURE.md) | How the app's Swift is put together: one target for iOS and macOS, `AppState` and its domains, sends, and keeping the shell thin |
| [IOS-UI.md](docs/IOS-UI.md) | Cards, Liquid Glass, typography, color, layout and corner radii, and what the Mac app does differently |
| [SWIFT-BINDINGS.md](docs/SWIFT-BINDINGS.md) | The core package the app links, and its Swift bindings |
| [OPEN-ITEMS.md](docs/OPEN-ITEMS.md) | Remaining app work |
| [CHANGELOG.md](docs/CHANGELOG.md) | What each commit changed, and why |
| [scripts/README.md](scripts/README.md) | Source-scan, icon-export and string-sync tools |
| spectra-core's `docs/` | Core's architecture, chain support, FFI boundary and open items |

Keep them true:

- A change that alters what a doc says updates that doc in the same change: a
  script in `scripts/README.md`, a design rule in `IOS-UI.md`.
- A doc states what is true now, and names a file or symbol only while it
  exists. History belongs in `CHANGELOG.md` and git.
- `OPEN-ITEMS.md` holds remaining work only. Delete an item when it is done.

## CHANGELOG

[CHANGELOG.md](docs/CHANGELOG.md) records what each commit changed and why,
newest first. Record a change under `## Uncommitted` as it is made. A section covers only this repository's part of that commit;
spectra-core keeps its own for core.

**Tidy it before a commit.** When I am about to commit, or ask for the
CHANGELOG to be tidied, check `## Uncommitted` against the actual change
(`git diff`). Every sub-item matches one change in the diff: delete one that
does not, which is usually an unchanged part, the whole picture after the
change, or process. Add what the diff has and the entries lack. Numbers match
the code, and no claim goes beyond what was done. Then rename the heading to
the commit's title, such as
`## Beta 0: Add the wallet app, its tests and resources`.

How to write it:

- **Voice.** An objective record. Do not address the reader, and write no
  asides. A decision for me goes in the conversation or in `OPEN-ITEMS.md`.
- **The result, not the process.** Write what the changed part is now, with
  the before or the reason in one parenthesised sentence when it helps. No
  process ("first … then", "found … so", "tried …", debugging), and no whole
  picture after the change: the docs hold that, so point there in a few words.
- **One sub-item per change.** Each change is a bullet whose bold headline
  states the result, with where in parentheses (views, files, types). Under
  it, one sub-item per change, in one or two sentences. A change is one thing
  `git diff` shows: a behaviour, a screen or control, a number or default, a
  file that moved, whether stored data still loads. Many changes, many
  sub-items; a change with only one such thing is the headline alone, with no
  sub-items.
- **No padding.** Leave out unchanged parts, unless a reader would think they
  changed; per-item visual detail, which `IOS-UI.md` and the code hold; lists
  of functions and call sites; mechanical edits such as an added property, a
  rename or a rebuilt `core-apple/`; anything that repeats the headline. A
  refactor that keeps behaviour is one line naming what moved where; how that
  was shown goes under `Measured:`.
- **Names as they were.** A section names files and symbols as they were at
  that commit, even after they move or go.
- **Measurements.** The conclusion only, with its source (a test, a run on a
  named device or simulator).
- **Each section ends with these, in order, when they apply:**
  - `Measured:` one line per run: date, device or simulator, result, key
    numbers only, before → after.
    Give the date only, not a time of day, and name the device generically
    ("iOS simulator", "iPhone", "development machine"): no model, memory, OS or tool point release, screen, path,
    network, location, account name or real balance.
  - `Tests: N new`: one line per area, "area N: what it guards against". Not
    what each test checks. An existing test that was only updated is left out
    unless what it guards changed.
  - `Docs:` which doc, and which sections.
  - `Total:` always, last: N .swift files changed (M new), +X −Y lines; data,
    resource and config files by name or grouped by folder, or none; a
    dependency added or removed, when one was; tests passing in
    `make test-ios` before → after. "No code changed" when the change is docs
    alone.

## Verification

Match verification to the scope and risk of the change, and report which checks
actually ran.

| Change | Run |
|---|---|
| Docs, copy, resources | Only what the edit can affect |
| Swift views, design tokens, icons | `make check-ui`, plus the target covering any logic touched |
| A localized code change | The target that covers it |
| Broad refactors, FFI and cross-platform changes, or a core change the app depends on | All four targets, and core's own for what changed in the core checkout, unless I say otherwise |

The four targets are `make lint`, `check-ui`, `test-ios` and `test-mac`: the
source scans, which read the core checkout `SPECTRA` names; the design-token
and symbol checks;
and `xcodebuild test` on an iPhone simulator and on macOS. No target runs
them all: each is run by name. The Makefile holds the exact commands.
`test-mac` needs the Mac app signed with its keychain access group (Xcode's
automatic signing, with a Mac development profile for the team): its Keychain
tests use the real data protection keychain. When another task is building the
same Xcode project, give yours its own directory with
`make test-ios IOS_TEST_DERIVED_DATA=<dir>`. Core's targets run in its
checkout: `make -C <spectra-core> lint`, and so on.

Use one simulator only, the one I name (by UDID, outside this repository), for `make test-ios`, builds, driving and screenshots:
`make test-ios IOS_TEST_SIM=<udid>`, and
`-destination "id=<udid>"` for builds. Do not
boot other simulators or leave several running (I once found several left open
after a session). If that UDID is missing from
`xcrun simctl list devices available`, ask. Ask before using a second device,
even a throwaway one. The simulator may hold my test wallet, so back up its
store before an experiment that touches it.

No test is expected to fail. Treat a failure as real even when it looks
unrelated to the change, and report it; do not write it off as flaky or
pre-existing without evidence.

## Platform constraints

- Check APIs, syntax and generated bindings against **UniFFI 0.31.2 and Swift 6**
  before changing FFI or Swift code. See [SWIFT-BINDINGS.md](docs/SWIFT-BINDINGS.md)
  and spectra-core's `docs/FFI-BOUNDARY.md`.
- Never hand-edit `core-apple/`. Change the Rust API in the core
  checkout and rebuild and copy the package. A Swift file that uses core says `import SpectraCore`.
- [docs/IOS-UI.md](docs/IOS-UI.md) is the authority for cards, Liquid
  Glass, typography, color, layout and corner radii.
- Push a page rather than present a sheet for what a page opens to change
  options or read more: I do not like popups. A sheet stays for what has to
  float over the page, such as the camera scanner.
- The app targets **iOS 17** and **macOS 14** (the deployment targets in the
  Xcode project) from one target and one set of sources, in the **Swift 6**
  language mode, and its design is that of iOS 26 and macOS 26. What an older
  release lacks has one stand-in, in `PlatformChrome.swift`, a design token or
  the component that needs it: a page has no `#available` of its own
  ([IOS-UI.md](docs/IOS-UI.md#older-systems)). A view names a platform through
  the helpers in `PlatformChrome.swift`; `#if os(macOS)` belongs where the
  platform itself differs (AppKit views, the camera, the pasteboard), not in a
  page's layout. A change to shared Swift is built for both: `make ios` and
  `make mac`. Write the current idiom: `@Observable` rather than
  `ObservableObject`/`@Published`, `NavigationStack` rather than
  `NavigationView`, and async/await rather than completion handlers or GCD
  unless an API requires a queue. If an iOS 26 API is unfamiliar, check
  Apple's current documentation rather than falling back to an older pattern.
- Resolve Swift 6 concurrency diagnostics with correct isolation. Do not add
  `@unchecked Sendable`, `nonisolated(unsafe)` or `@preconcurrency` to silence
  one unless the preceding line explains why it is sound.

## Swift conventions

- `Task` closures in `AppState` and its extensions capture `[weak self]` unless
  the preceding line explains why the task must keep the state alive.
- Pure transformations belong in core or free functions; `AppState` methods
  are thin adapters. Constructing `AppState` pulls in SQLite, Keychain and Rust.
- `app/` holds every app source, grouped by feature: `App/` (the
  `AppState` core, lifecycle and platform services), `Models/` (extensions of
  core records and the catalogs built from them), `Components/` (shared views
  and design tokens), then one folder per feature — `Dashboard/`, `Wallets/`
  (with `Tools/`), `Send/`, `Receive/`, `History/`, `Staking/`, `Settings/`,
  `Diagnostics/` — with a feature's state beside its views. The app
  target's `Assets.xcassets/`, `Info.plist` and `Spectra.macOS.entitlements`
  sit at its top level. The folder is an Xcode synchronized group: adding or
  moving a file under it needs no project edit, and file names stay unique
  across the module. `Info.plist` is excluded from the group's membership,
  since the build reads it through `INFOPLIST_FILE` and merges the target's
  build settings into it: the app's name, version and category are set in
  Xcode's General tab, not in the file. The Live Activity extension, in
  `extensions/`, works the same way, and its version and build are the app's.
  The tests are in `tests/`.
- `app/PrivacyInfo.xcprivacy` gives Apple's reason code for each kind of
  system API it asks one for that the app's binary calls, core and its
  dependencies included. A change that adds such a kind adds its entry.
- Name an extension file `<Type>+<Topic>.swift` (`AppState+SendFlow.swift`,
  `SendFlowState+Preview.swift`), a file of free functions or of extensions
  across several types after its topic, and any other file after its type.
  Split growing topics into siblings rather than moving code into unrelated
  files.
- Do not build an observation loop from `withObservationTracking` and
  `withCheckedContinuation`: cancellation does not resume the continuation and
  can retain `self`. Debounce a reaction with a stored, cancellable `Task`
  around `Task.sleep`, as `SendFlowState.scheduleRecipientResolution` does.
- Tests use Swift Testing (`@Test`, `#expect`, `#require`), not XCTest. Tests
  run in parallel, and `.serialized` orders only a suite's own tests, not that
  suite against the others. A test touching process-wide state (the Keychain,
  the network runtime, windows) must stay correct alongside every other suite;
  tests that contend for it belong in one `.serialized` suite. A test that needs
  an `AppState` uses `@Suite(.isolatedAppState)` and conforms to
  `IsolatedAppStateSuite`.

## Resources

`resources/` is the app target's synchronized group, and Xcode copies such a
group in **flat**: every file under it lands at the bundle's resource root,
whatever directory it sat in. `resources/strings/RuntimeStrings.en.json` ships
as `RuntimeStrings.en.json`. Two rules follow:

- **Nothing but a runtime resource belongs here.** Anything under `resources/`
  ships, read or not. Build-time inputs go elsewhere, such as the icon
  sources in `icons/`.
- **A file name must be unique across the whole tree.** A directory such as
  `strings/` groups files for people and scripts; it does not separate them in
  the bundle. Put the locale in the name (`RuntimeStrings.zh-Hans.json`):
  per-locale subdirectories with one shared name would silently overwrite each
  other.

## Strings

Every word on screen comes from `AppLocalization`. Its tables,
`resources/strings/RuntimeStrings.*.json`, are the ones both apps read, kept
in spectra-core's `strings/` with their rules in spectra-core's `AGENTS.md`: never edit
the copy here. Add or change a sentence there, in all three locales, then
sync:

```sh
SPECTRA=<spectra-core checkout> scripts/export-swift-strings.sh
```

`make lint` then holds the tables to what this app and core show. A key it
reports unused is deleted in spectra-core, unless spectra-android still shows it:
then it moves to that app's own tables.

## Icons

Never edit `app/Assets.xcassets/` or `app/AppIcon.icon` by hand:
`scripts/export-swift-icons.sh` writes their icons from three sources in
spectra-core, all with their rules in
spectra-core's `AGENTS.md`.

- The app icon is an Icon Composer document, spectra-core's
  `icons/appicon/AppIcon.icon`, copied to `app/AppIcon.icon`: Xcode builds every
  size and appearance from its layers, for the iPhone and the Mac. Keep its
  name, which the app target's settings give. Edit it in Icon Composer in the
  spectra-core checkout, not here.
- The crypto icons are core's library in spectra-core's `icons/crypto/`, each coin
  and token on a disc. They export to the matching `crypto` asset group,
  without a namespace.
- The chain icons are core's library in spectra-core's `icons/chain/`, each chain
  on a rounded square. They export to the `chain` asset group, with a
  namespace: `CoinBadge(kind: .chain)` draws `chain/<artwork name>`.

After editing any of them, export:

```sh
SPECTRA=<spectra-core checkout> scripts/export-swift-icons.sh
```
