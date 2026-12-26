# Open items

App work that remains. Delete an item once it is done. Core's remaining work is
in spectra-core's
[`docs/OPEN-ITEMS.md`](https://github.com/Precipite-LLC/spectra-core/blob/main/docs/OPEN-ITEMS.md),
and Rule 0 and
[Funds and keys](https://github.com/Precipite-LLC/spectra-core/blob/main/AGENTS.md#funds-and-keys)
in spectra-core's `AGENTS.md` apply to all of it.

## Tasks

- [ ] **Walk the Mac app's flows by hand.** `make test-mac` passes on the
  signed app, the Keychain and Secure Enclave tests included, and the app
  launches clean. No one has yet used it in a real window. Walk the flows a
  test does not reach: creating and importing a wallet, unlocking with Touch
  ID, the lock cover over an open sheet and over a minimized window, scanning
  a QR code with the camera, sharing a receive code, and a notification after
  a send.
