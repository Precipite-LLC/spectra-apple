# Scripts

This directory contains 8 scripts. Use the Makefile
for routine work:

```sh
make verify       # iOS simulator tests
make check-ui     # UI design tokens
```

## Builds and binding generation

| File | Purpose |
|---|---|
| `build-ios.sh` | Compiles core's Rust libraries, from the checkout `SPECTRA` names, for iPhone devices and simulators, merging simulator architectures. Accepts `--release`. |
| `bindgen-ios.sh` | Generates Swift bindings from the compiled Rust library and applies the project's generator fixes. Do not edit the generated output by hand. |
| `ios-rust-build-env.sh` | Sourced by build scripts to set a consistent minimum iOS version and clear incompatible iOS build caches when that version changes. |

## Code and resource checks

These source scans help identify problems. They read core's source in
the checkout `SPECTRA` names. Review findings for dynamic calls and
other cases a scan cannot resolve. Not all of these checks are part of
`make verify`; run them directly as needed.

| File | Purpose |
|---|---|
| `unreachable-exports.sh` | Finds exported Rust interfaces with no detected Swift or CLI callers. |
| `unused-strings.sh` | Finds unused text and inconsistent translation keys across locales. |
| `swift-shell-literals.sh` | Finds hard-coded chain names and amount precision in Swift, where domain rules should come from core. |
| `check-design-tokens.sh` | Finds corner radii, opacity values and other style literals that bypass shared UI design tokens. |

## Icons

| File | Purpose |
|---|---|
| `export-swift-icons.sh` | Converts and synchronizes `icons/appicon/` and core's icon sources, in the checkout `SPECTRA` names, into the Xcode asset catalog, rendering app icons as PNGs. |

After editing icon sources, run:

```sh
scripts/export-swift-icons.sh
```
