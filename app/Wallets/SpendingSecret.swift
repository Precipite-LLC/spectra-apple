import SwiftUI

/// What takes a wallet's funds from its owner once someone else has it.
enum SpendingSecret: CaseIterable {
    /// A recovery phrase.
    case phrase
    /// The passphrase or custom HMAC key a phrase needs beside it.
    case passphrase
    /// A private or spend key.
    case key

    /// Who never asks for it.
    var warningTitle: String {
        switch self {
        case .phrase: AppLocalization.string("secret.scam.phrase.title")
        case .passphrase: AppLocalization.string("secret.scam.passphrase.title")
        case .key: AppLocalization.string("secret.scam.key.title")
        }
    }

    /// Who does, and what never to do with it.
    var warningDetail: String {
        switch self {
        case .phrase: AppLocalization.string("secret.scam.phrase.detail")
        case .passphrase: AppLocalization.string("secret.scam.passphrase.detail")
        case .key: AppLocalization.string("secret.scam.key.detail")
        }
    }
}

/// Said above a `SpendingSecret` wherever one is shown, while it is still
/// covered (`CoveredSecret`): a person being talked into handing theirs over
/// reads it first.
struct ScamWarning: View {
    let secret: SpendingSecret

    var body: some View {
        DangerCard(title: secret.warningTitle, detail: secret.warningDetail)
    }
}

/// A `SpendingSecret`, covered until the user asks to see it, so it is never
/// on screen by surprise; leaving the page covers it again. A control inside,
/// such as Copy, waits for the same.
struct CoveredSecret<Secret: View>: View {
    @ViewBuilder let secret: () -> Secret
    @State private var isUncovered = false

    var body: some View {
        VStack(alignment: .leading, spacing: SpectraLayout.Space.m) { secret() }
            .blur(radius: isUncovered ? 0 : 10)
            .disabled(!isUncovered)
            .accessibilityHidden(!isUncovered)
            .overlay {
                if !isUncovered {
                    Button {
                        spectraHaptic(.light)
                        isUncovered = true
                    } label: {
                        Label(AppLocalization.string(PlatformCopy.reveal), systemImage: "eye.fill")
                            .font(.headline).padding(.horizontal, SpectraLayout.Space.l).padding(.vertical, SpectraLayout.Space.s)
                    }
                    .buttonStyle(.borderedProminent)
                    .accessibilityHint(AppLocalization.string("secret.reveal.hint"))
                }
            }
            .onDisappear { isUncovered = false }
    }
}
