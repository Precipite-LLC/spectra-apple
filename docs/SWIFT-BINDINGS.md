# Swift bindings

How the app builds the Rust core and the Swift bindings to it, with **UniFFI
0.31.2 and Swift 6**. What core exports, and the rules an export follows, are
core's: spectra-core's `docs/FFI-BOUNDARY.md`.

## Building core

The Xcode “Build Rust Core” phase runs `scripts/build-apple.sh` for the
platform being built. It compiles core as a static library, in
DerivedData rather than a `target/` directory, from inside the checkout
`SPECTRA` names. `scripts/apple-rust-build-env.sh` sets the minimum iOS or macOS version
the library is stamped with, the app's own.

The checkout is the version of core the app builds, whatever it holds: an edit
there reaches the next build, and nothing here records a core version.

## Regenerating bindings

```sh
make ios
```

Change the Rust API in the core checkout, then build: in Xcode, or with `make ios` or
`make mac`.
Never edit `app/generated/` by hand. The Xcode “Build Rust Core” phase runs
`scripts/build-apple.sh`, which builds the library for the platform being built
and generates the bindings from that same library, replacing a file only when its text changed. It is the
only writer of the generated sources and
post-processes nothing, so a Swift 6 problem in them is a UniFFI version or
API-shape problem, not something to patch downstream. 0.31.2 is the floor
because it is the release that emits `nonisolated(unsafe)` on the
callback-interface `vtablePtr` statics itself.

## Callers

An export's callers are this app and core's CLI. `scripts/unreachable-exports.py`
reads both, the CLI in the core checkout, and fails on an export neither
calls. A call inside a `WalletServiceBridge` method counts only while that
method is itself called. `SecretStore` and `RefreshObserver` are foreign
callback protocols: their Swift implementations need no Swift caller.

## Common errors

| Symptom | Check |
|---|---|
| `Cannot find type 'Foo' in scope` | Regenerate bindings and confirm the declaration is exported |
| `does not conform to protocol 'Codable'` | UniFFI does not generate `Codable`; add the appropriate Swift conformance |
| A key path into a subscript will not compile | Avoid `dict[key, default:]` in key paths; provide a suitable subscript |
| `set SPECTRA to a spectra-core checkout` | Set `SPECTRA` to the path of a spectra-core checkout |
