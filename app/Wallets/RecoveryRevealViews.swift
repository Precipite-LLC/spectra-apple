import SpectraCore
import SwiftUI

/// What restores a phrase wallet, each shown on a request of its own.
enum RecoverySecret: Sendable {
    /// The recovery phrase.
    case phrase
    /// The passphrase or custom HMAC key the phrase needs beside it.
    case passphrase
}

/// A `RecoverySecret` as core revealed it.
enum RevealedRecovery: Sendable {
    case phrase(String, hasPassphrase: Bool)
    case passphrase(String?, hmacKey: String?)

    /// Said wherever a phrase that needs more beside it is shown or offered.
    static var passphraseNote: String {
        AppLocalization.string("This wallet also has a passphrase or a custom HMAC key, shown separately. The recovery phrase alone restores a different wallet, so write down both.")
    }
}

/// The row that shows a wallet's phrase, passphrase or key, under the wallet
/// password where it has one.
struct SecretRevealButton: View {
    let title: String
    /// This row's own request is under way.
    let isRevealing: Bool
    let needsPassword: Bool
    let action: () -> Void

    var body: some View {
        Button {
            spectraHaptic(.medium)
            action()
        } label: {
            Label {
                Text(isRevealing ? AppLocalization.format("Checking %@…", DeviceBiometry.current.name) : title)
                    .foregroundStyle(Color.primary)
            } icon: {
                Image(systemName: needsPassword ? "lock.shield" : DeviceBiometry.current.symbol)
            }
        }
    }
}

/// A revealed phrase or passphrase, wherever one is: behind the secret
/// shield, gone when the sheet is.
struct RecoveryRevealSheet<Notes: View>: View {
    let revealed: RevealedRecovery
    let done: () -> Void
    /// What else restoring the wallet takes, beside what is shown.
    @ViewBuilder let notes: () -> Notes

    private var title: String {
        switch revealed {
        case .phrase: AppLocalization.string("Seed Phrase")
        case .passphrase: AppLocalization.string("Passphrase")
        }
    }

    var body: some View {
        NavigationStack {
            ScrollView(showsIndicators: false) {
                VStack(alignment: .leading, spacing: SpectraLayout.Space.m) {
                    switch revealed {
                    case .phrase(let phrase, let hasPassphrase):
                        ScamWarning(secret: .phrase)
                        introduction(AppLocalization.string("Write this down and keep it offline. Anyone with this phrase can control your funds."))
                        // Numbered as it was shown when created, so it is copied
                        // down in order. No Copy: Add to Another Network takes a
                        // phrase to another network without the clipboard.
                        CoveredSecret {
                            SeedPhraseWordGrid(words: phrase.split(whereSeparator: \.isWhitespace).map(String.init))
                        }
                        if hasPassphrase { RecoveryWarning(message: RevealedRecovery.passphraseNote) }
                    case .passphrase(let passphrase, let hmacKey):
                        ScamWarning(secret: .passphrase)
                        introduction(AppLocalization.string("Restoring this wallet takes its seed phrase and everything here, exactly as shown. Write it down apart from the phrase."))
                        CoveredSecret {
                            if let passphrase { value(passphrase, label: AppLocalization.string("Passphrase")) }
                            if let hmacKey { value(hmacKey, label: AppLocalization.string("HMAC Master Key")) }
                            if [passphrase, hmacKey].contains(where: { $0?.contains(" ") == true }) {
                                Text(AppLocalization.string("␣ stands for a space.")).font(.footnote).foregroundStyle(.secondary)
                            }
                        }
                    }
                    notes()
                }.secretShield().padding(SpectraLayout.Space.l).spectraBubbleFill().spectraCardFill()
                    .padding(SpectraLayout.Space.l)
            }.navigationTitle(title).inlineNavigationTitle().toolbar {
                ToolbarItem(placement: .confirmationAction) {
                    Button(AppLocalization.string("Done"), action: done)
                }
            }
        }
    }

    private func introduction(_ text: String) -> some View {
        Text(text).font(.subheadline).foregroundStyle(.secondary)
    }

    /// Each space drawn as a mark: one at an end, or two together, would
    /// not be seen, and derives another wallet when it is left out.
    private func value(_ value: String, label: String) -> some View {
        VStack(alignment: .leading, spacing: SpectraLayout.Space.xs) {
            Text(label).font(.subheadline).foregroundStyle(.secondary)
            Text(verbatim: breakableAnywhere(value.replacingOccurrences(of: " ", with: "␣")))
                .font(.body.monospaced()).privacySensitive()
                .padding(SpectraLayout.Space.m).frame(maxWidth: .infinity, alignment: .leading)
                .spectraInputFieldStyle(cornerRadius: SpectraLayout.Radius.inner)
        }
    }
}

/// What a phrase does not restore by itself.
struct RecoveryWarning: View {
    let message: String

    var body: some View {
        Label(message, systemImage: "exclamationmark.triangle").font(.callout).foregroundStyle(Color.spectraWarning)
    }
}
