# Spectra

Spectra is a prelaunch, multi-chain self-custodial crypto wallet focused on
custody, payments, recovery and staking. It aims to be approachable for everyday
use while exposing the network settings, diagnostics and logs advanced users need.

## Product direction

- Local-first, privacy-conscious software that keeps users in control of their
  keys and wallet data.
- Consistent send, receive, history and backup flows across chains.
- Broad import and recovery support, including legacy wallet conventions and
  watch-only wallets.
- Configurable endpoints and providers, exportable diagnostics, and clear
  transaction verification states.
- Biometric protection, optional wallet passwords, customizable dashboards and
  staking where chain support makes sense.

Spectra does not aim to become a trading terminal or a swap-first product;
custody and payments take priority over speculative features and purchase
upsells.

## Development

This repository is the native SwiftUI iOS app. The Rust wallet core it runs on
is [spectra-core](https://github.com/Precipite-LLC/spectra-core), a separate
repository. The iOS app predates the core; work is
underway to finish moving domain state and decisions into Rust.

- [AGENTS.md](AGENTS.md): the rules for working in this repository. Read first.
- Core's `docs/PLAN.md`: Rule 0, current stages and remaining work.
- Core's `docs/BEHAVIOUR-CHANGES.md`: what changed on purpose, and why.
- Core's `docs/ARCHITECTURE.md`: design decisions and ownership boundaries.
- Core's `docs/FFI-BOUNDARY.md`: UniFFI 0.31 and Swift 6 integration.
- [iOS UI](docs/IOS-UI.md): layout, typography and Liquid Glass rules.

The app builds core from a spectra-core checkout: set `SPECTRA` to its path. Core
builds with the current stable Rust; `rustup update` keeps it current.

### The iOS app

The Swift bindings are generated from the Rust core and are **not** checked in,
so a fresh clone has to build them before the Xcode project will compile:

```sh
make ios-artifacts SPECTRA=<spectra-core checkout>
```

That compiles core's `ffi` crate for the iOS targets, lipo-merges the simulator
static libraries into `build/apple/`, and regenerates `app/generated/`. Then
open `Spectra.xcodeproj`. Never hand-edit `app/generated/` — change the
Rust API and regenerate.

### Verification

One suite gates a change, and `make verify` runs it:

```sh
make verify
```

| Target | What it runs |
|---|---|
| `make test-ios` | `xcodebuild test` on an iPhone simulator |
| `make check-ui` | the design-token check |

`test-ios` needs Xcode and a simulator.

## License

Spectra is free software under the [GNU General Public License v3.0](LICENSE).
It comes with no warranty. A wallet you cannot inspect is a wallet you are
trusting on someone else's word, so the terms that keep modified versions open
are part of the point rather than an afterthought.
