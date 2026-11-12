## Git

Do not git commit or push unless I said so.

## Rule 0

**Change behaviour, or remove functionality, when doing so makes the system
simpler or more correct.** Preserving existing behaviour is not the goal. When
the code as it stands and the code as it should be disagree, write the second
and delete the first.

Rule 0 outranks any reason to keep something as it is: precedent, callers, an
existing test. It does not suspend the other rules in this file.

- **Fix an inconsistency instead of preserving it.** If twenty chains do one
  thing and three do another, pick the right one for all of them. Do not write
  a test that pins the split in place.
- **Delete a feature that is not worth its complexity**, and say so.
- **Collapse two models of one thing**, even when both have callers.
- **Change a stored shape, an id format or a schema outright.** Spectra is
  prelaunch with no existing users: change storage formats, schemas, keychain
  keys and serialized structures directly, without migration or
  backward-compatibility shims.

What it does not license:

- **Guessing about funds, keys or addresses.** Refuse early, validate before
  storing and derive rather than trust caller input.
- **Dropping scope quietly.** Removing a feature is a decision stated in the
  change, not an omission to notice later.
- **Widening a change unasked.** Fix what the task touches. Report an oddity
  elsewhere instead of folding it in.

If you find yourself writing "preserved exactly" or a test that asserts
today's oddity, stop and fix the oddity instead.

## Docs

Read the one that covers what you are changing:

| Doc | Covers |
|---|---|
| [IOS-UI.md](docs/IOS-UI.md) | Liquid Glass, typography, color, layout and corner radii, and what the Mac app does differently |
| [OPEN-ITEMS.md](docs/OPEN-ITEMS.md) | Remaining work |
| [scripts/README.md](scripts/README.md) | Build, source-scan and icon tools |
| Core's `docs/` | Core's architecture, chain support and FFI boundary |

Keep them true:

- A change that alters what a doc says updates that doc in the same change: a
  script in `scripts/README.md`.
- A doc states what is true now. History belongs in git, and a file or symbol
  is named only while it exists.
- `OPEN-ITEMS.md` holds remaining work only. Delete an item when it is done.

## Architecture

- Core owns domain state and decisions; Swift renders and forwards. New domain
  logic belongs in core, and its rules are tested there, without a platform.
- Swift may hold view state, not authoritative domain state. If losing data on
  restart would be a bug, core owns it.
- Prefer deleting unnecessary Swift code over moving it into core.

## Funds and keys

- No test broadcasts to a real chain, and a live endpoint probe stays
  read-only.

## Verification

Match verification to the scope and risk of the change, and report which checks
actually ran.

| Change | Run |
|---|---|
| Docs, copy, resources | Only what the edit can affect |
| Swift views, design tokens, icons | `make check-ui`, plus the target covering any logic touched |
| A localized code change | The target that covers it |
| Broad refactors, funds or keys, FFI and cross-platform changes | `make verify`, unless I say otherwise |

`make verify` is `make lint check-ui test-ios test-mac`: the source scans,
which read the core checkout `SPECTRA` names, the design-token check, and
`xcodebuild test` on an iPhone simulator and on macOS. The Makefile holds the
exact commands. `test-mac` needs the Mac app signed with its keychain access
group (Xcode's automatic signing, with a Mac development profile for the
team): its Keychain tests use the real data protection keychain.
Run a single target by name when iterating. When another task is building the same Xcode
project, give yours its own directory with
`make test-ios IOS_TEST_DERIVED_DATA=<dir>`.

`test-ios` and `test-mac` need Xcode.

No test is expected to fail. Treat a failure as real even when it looks
unrelated to the change, and report it; do not write it off as flaky or
pre-existing without evidence.

## Platform constraints

- Check APIs, syntax and generated bindings against **UniFFI 0.31.2 and Swift 6**
  before changing FFI or Swift code. See core's `docs/FFI-BOUNDARY.md`.
- Never hand-edit `app/generated/`. Change the Rust API and rebuild.
- [docs/IOS-UI.md](docs/IOS-UI.md) is the authority for Liquid Glass,
  typography, color, layout and corner radii.
- The app targets **iOS 26** and **macOS 26** (the deployment targets in the
  Xcode project) from one target and one set of sources, in the **Swift 6**
  language mode. A view names a platform through the helpers in
  `PlatformChrome.swift`; `#if os(macOS)` belongs where the platform itself
  differs (AppKit views, the camera, the pasteboard), not in a page's layout.
  A change to shared Swift is built for both: `make ios` and `make mac`. Write for that floor with the current idiom:
  no `#available` checks or fallbacks for older releases, `@Observable` rather
  than `ObservableObject`/`@Published`, `NavigationStack` rather than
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
  `Diagnostics/`, `Wiki/` — with a feature's state beside its views. The app
  target's `Assets.xcassets/`, `Info.plist` and `Spectra.macOS.entitlements`
  sit at its top level. The folder is an Xcode synchronized group: adding or
  moving a file under it needs no project edit, and file names stay unique
  across the module. `Info.plist` is excluded from the group's membership,
  since the build reads it through `INFOPLIST_FILE`. The Live Activity
  extension is in `extensions/`, the tests in `tests/`.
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
  ships, read or not. Build-time inputs go elsewhere — icon sources in
  `icons/`, the translator glossary in `docs/LocalizationGlossary.json`.
- **A file name must be unique across the whole tree.** A directory such as
  `strings/` groups files for people and scripts; it does not separate them in
  the bundle. Put the locale in the name (`RuntimeStrings.zh-Hans.json`):
  per-locale subdirectories with one shared name would silently overwrite each
  other.

## Icons

Edit SVG sources, never `app/Assets.xcassets/` by hand. Keep
sources out of `resources/`; iOS renders the generated asset catalog.

After adding or editing icons, export. This needs ImageMagick for app icons
(`brew install imagemagick`):

```sh
scripts/export-swift-icons.sh
```

- `crypto/` is core's icon library, in `icons/` of the core checkout, where
  its style rules are. It exports to the matching `crypto` asset
  group, without a namespace. Keep source and asset group names aligned.
- `icons/appicon/` holds the app icon. Its 1024-point sources export as
  1024×1024 PNGs to `AppIcon.appiconset`; keep that destination name.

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
  file that moved, whether stored data still loads. A change with only one
  such thing is the headline alone, with no sub-items.
- **No padding.** Leave out unchanged parts, unless a reader would think they
  changed; per-item visual detail, which `IOS-UI.md` and the code hold; lists
  of functions and call sites; mechanical edits such as an added property, a
  rename or a rebuilt `SpectraCore/`; anything that repeats the headline. A
  refactor that keeps behaviour is one line naming what moved where.
- **Names as they were.** A section names files and symbols as they were at
  that commit, even after they move or go.
- **Each section ends with these, in order, when they apply:**
  - `Measured:` one line per run: date, device or simulator, result, key
    numbers only, before → after.
  - `Tests: N new`: one line per area, "area N: what it guards against". Not
    what each test checks. An existing test that was only updated is left out
    unless what it guards changed.
  - `Docs:` which doc, and which sections.
  - `Total:` always, last: N .swift files changed (M new), +X −Y lines; data,
    resource and config files by name or grouped by folder, or none; tests
    passing in `make test-ios` before → after. "No code changed" when the
    change is docs alone.
