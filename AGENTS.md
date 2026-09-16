# Working on Spectra

## Git

Do not run any Git state-modifying command (including commit, add/stage, reset
or checkout) unless explicitly requested. Finish edits and stop; the user will
say when to commit.

## Architecture

Read `PLAN.md` in spectra-core, the core's repository, starting with **Rule 0**,
which outranks the rules below: rewrite for simplicity and correctness rather
than reproduce existing behaviour. Record each behaviour change in core's
`docs/BEHAVIOUR-CHANGES.md` with before/after and rationale. For funds, keys
and addresses, refuse early, validate before storing and derive rather than
trust caller input.

Spectra is prelaunch with no existing users. Change storage formats, schemas,
keychain keys and serialized structures directly; do not add migration or
backward-compatibility shims.

- Core owns domain state and decisions; Swift renders and forwards. New domain
  logic belongs in core.
- Swift may hold view state, not authoritative domain state. If losing data on
  restart would be a bug, core owns it.
- Prefer deleting unnecessary Swift files over porting them.

## Verification

The app's suite must pass before calling a change done:

```sh
make verify
```

That is `make test-ios` — `xcodebuild test` on an iPhone simulator. Run
`make verify` before calling it done.

No iOS test is expected to fail,
including `testEthereumTestNetworksExposeExpectedContextsAndEndpoints`.

## Platform constraints

- Check APIs, syntax and generated bindings against **UniFFI 0.31 and Swift 6**
  before changing FFI or Swift code. See core's `docs/FFI-BOUNDARY.md`.
- Never hand-edit `app/generated/`. Change the Rust API or generator patch
  and regenerate the bindings.
- [docs/iosUI.md](docs/iosUI.md) is the authority for iOS 26 Liquid Glass,
  typography, color, layout and corner radii.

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
- Name flow extensions `AppState+<Domain>.swift`, topic extensions/free functions
  `Store+<Topic>.swift`, and other files after their type. Split growing topics
  into siblings rather than moving code into unrelated files.
- Never combine `withCheckedContinuation` and `withObservationTracking` in a
  long-lived observation loop: cancellation does not resume the continuation
  and can retain `self`. Use `didSet` with a debounced, cancellable `Task` and
  `Task.sleep` instead.

## Resources

`resources/` is the app target's synchronized group, and Xcode copies such a
group in **flat**: every file under it lands at the bundle's resource root,
whatever directory it sat in. `resources/strings/CommonContent.en.json` ships
as `CommonContent.en.json`.

Two rules follow, and both have already been broken once:

- **Nothing but a runtime resource belongs here.** Anything under `resources/`
  ships, read or not. Build-time inputs go elsewhere — icon sources in
  `icons/`, the translator glossary in `docs/LocalizationGlossary.json`.
- **The file name is the only disambiguator.** Keep `resources/` flat, and put
  the locale in the name (`CommonContent.zh-Hans.json`). Per-locale
  subdirectories look like they separate files and do not: drop the suffix
  trusting the directory and the files silently overwrite each other in the
  bundle.

## Icons

Edit the SVG sources, then run `scripts/export-swift-icons.sh`. Never edit
`app/Assets.xcassets/` by hand.

Icon sources live outside `resources/` for the reason above, sharpened by one
platform fact: iOS has no runtime SVG decoder — `UIImage(contentsOfFile:)`
returns nil and ImageIO registers no SVG UTI — so a bundled `.svg` is pure dead
weight. Only `Assets.car`, which `actool` builds from the catalog, renders.

| Source | Generated destination | Format |
|---|---|---|
| `icons/appicon/` | `AppIcon.appiconset/` | 1024×1024 PNG |
| Core's `icons/crypto/` | `crypto/` | SVG imageset, no namespace |

`crypto/` maps onto its catalog group by identity, so renaming it is a
`git mv` at each end. `appicon/` keeps the suffix rather than shortening to
`app/`: its destination is not free — `ASSETCATALOG_COMPILER_APPICON_NAME =
AppIcon` fixes `AppIcon.appiconset` — and the name mirroring that destination is
what marks it as the odd one out, a PNG source rather than a member of core's
icon library.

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
