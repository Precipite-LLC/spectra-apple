# Scripts

This directory contains the app's source-check, icon-export and string-sync
tools. Use the Makefile for routine work:

```sh
make lint SPECTRA=<spectra-core>  # The source scans, which read core
make check-ui                # UI design tokens and symbols
```

Core's own tools are in spectra-core's
[`scripts/`](https://github.com/Precipite-LLC/spectra-core/blob/main/scripts/README.md),
among them `build-apple-package.sh`, which builds the package the app links.

## Code and resource checks

These source scans help identify problems. They read source, core's in the
checkout `SPECTRA` names, and compile nothing; without it they refuse to run.
Review findings for dynamic calls and other cases a scan cannot resolve. Each
scan is a Python script run as `python3 -B scripts/<scan>.py` from any
directory; it prints its findings and a count, and exits non-zero when it found
anything. `make lint` runs every scan below except the two `make check-ui`
runs: `check-design-tokens.py` and `symbol-availability.py`.

| File | Purpose |
|---|---|
| `unreachable-exports.py` | Finds exported Rust interfaces no production Swift calls. |
| `unused-strings.py` | Finds unused text, core sentences the tables do not translate, inconsistent translation keys across locales, and a locale the manifest declares with no table or a table it does not declare. |
| `swift-shell-literals.py` | Finds hard-coded chain names and amount precision in Swift, where domain rules should come from core. |
| `check-design-tokens.py` | Finds corner radii, spacing, literal orange, glass drawn by hand and divider opacities that bypass the shared UI design tokens. |
| `symbol-availability.py` | Finds SF Symbols newer than the oldest iOS and macOS the app runs on, which draw nothing there, and names that are no symbol's, which draw nothing anywhere, by the list macOS ships. It takes the minimums from the Xcode project, and reads `SystemSymbol`'s pairs of a newer symbol and its stand-in. A name whose first word starts no symbol's is refused only where an image is given it. |
| `source_scan.py` | What the scans share: production-source selection for Rust and Swift (test fixtures do not count as runtime callers or copy producers), files listed inside the core checkout, call text with comments and declarations removed, and the report and exit status. |
| `test-source-scan.py` | Tests the shared helpers (production/test source selection, Rust module paths, call text and reporting) and the symbol scan. |

The export scan matches names rather than resolving receiver types or building
a call graph. An unrelated method with the same name can hide an unused method;
review these candidates manually even when the scan passes.

## Icons

| File | Purpose |
|---|---|
| `export-swift-icons.sh` | Synchronizes core's `icons/appicon/AppIcon.icon`, `icons/crypto/` and `icons/chain/`, in the checkout `SPECTRA` names (it refuses without one, or one lacking any of them), into the app: the app icon as `app/AppIcon.icon`, copied whole, and the two libraries into the Xcode asset catalog, the chain icons into a `chain` group with a namespace. With `--check` it writes nothing and fails, naming each icon, when any of the three is not an exact copy of core's; `make lint` runs that. |

## Strings

| File | Purpose |
|---|---|
| `export-swift-strings.sh` | Syncs the string tables from spectra-core's `strings/`, in the checkout `SPECTRA` names, into `resources/strings/`: copies a new or changed table, removes one whose source is gone, and refuses a checkout with no tables. |
