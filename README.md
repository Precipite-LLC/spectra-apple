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
repository. Core owns domain state and decisions;
the app renders its results and forwards user intent.

- [AGENTS.md](AGENTS.md): the rules for working in this repository, Rule 0
  first. Read first.
- [Open items](docs/OPEN-ITEMS.md): remaining work and known limitations.
- Core's `docs/ARCHITECTURE.md`: design decisions and ownership boundaries.
- Core's `docs/CHAIN-SUPPORT.md`: what each network supports and refuses.
- Core's `docs/FFI-BOUNDARY.md`: UniFFI 0.31.2 and Swift 6 integration.
- [iOS UI](docs/IOS-UI.md): layout, typography and Liquid Glass rules.
- [Scripts](scripts/README.md): the tools behind the Makefile.

The app builds core from a spectra-core checkout: set `SPECTRA` to its path. Core
builds with the current stable Rust; `rustup update` keeps it current.

### The iOS app

Open `Spectra.xcodeproj` and build. The Xcode “Build Rust Core” phase
runs `scripts/build-ios.sh`, which compiles the Rust core for the device or the
arm64 simulator and generates `app/generated/` from it, so the app needs
no separate step. Simulators are arm64 only. The Swift bindings are **not** checked
in; never hand-edit `app/generated/` — change the Rust API and rebuild.

### Verification

Three targets gate a change, and `make verify` runs all of them:

```sh
make verify
```

| Target | What it runs |
|---|---|
| `make lint` | unused-code source scans, which read the core checkout |
| `make check-ui` | the design-token check |
| `make test-ios` | `xcodebuild test` on an iPhone simulator |

`test-ios` needs Xcode and a simulator.

## License

Spectra is free software under the [GNU General Public License v3.0](LICENSE).
It comes with no warranty. A wallet you cannot inspect is a wallet you are
trusting on someone else's word, so the terms that keep modified versions open
are part of the point rather than an afterthought.
