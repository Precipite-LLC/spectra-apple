import Foundation
import SpectraCore

/// Ordered wallet-setup pages. Navigation and the step indicator derive
/// from this list.
struct SetupFlow {
    let pages: [WalletSetupPage]

    /// Linear index of `page` within this flow, or `nil` for a page this
    /// flow does not visit.
    func index(of page: WalletSetupPage) -> Int? {
        pages.firstIndex(of: page)
    }

    /// Page to advance to from `current`, or `nil` if already at the end
    /// (indicating the primary action should submit instead of route).
    func next(after current: WalletSetupPage) -> WalletSetupPage? {
        guard let i = index(of: current), i + 1 < pages.count else { return nil }
        return pages[i + 1]
    }

}

/// A page of the wallet-setup flow; `SetupFlow` lists them in order for
/// each import method.
enum WalletSetupPage: Hashable {
    case watchAddresses
    case seedPhrase
    case backupVerification
    /// The name, and the optional password a wallet with a secret may take.
    case walletName
}

extension SetupFlow {
    /// The pages for adding a wallet by `method`. The network was chosen
    /// before the form opened, so no flow asks for it.
    static func forMethod(_ method: WalletSetupMethod) -> SetupFlow {
        // A new phrase is checked straight after it is written down, while
        // the paper is still in hand; the name and password come last.
        switch method {
        case .createPhrase: SetupFlow(pages: [.seedPhrase, .backupVerification, .walletName])
        case .importPhrase, .importPrivateKey: SetupFlow(pages: [.seedPhrase, .walletName])
        case .watchAddresses, .watchAccountXpub, .watchViewKey, .watchMultisig:
            SetupFlow(pages: [.watchAddresses, .walletName])
        }
    }

    /// Edit existing wallet — single-page (just the name field).
    static let editWallet = SetupFlow(pages: [.walletName])
}

extension WalletSetupPage {
    /// What the page calls itself, its heading alone: what it asks for is
    /// the form under it. Exhaustive so every new page must supply one.
    ///
    /// The page alone does not decide what it is called — "seed phrase" reads
    /// as *record* one when creating a wallet and *enter* one when importing —
    /// so the title takes the mode alongside the page.
    func title(mode: WalletDraftMode) -> String {
        switch self {
        case .walletName:
            AppLocalization.string(mode == .edit ? "import_flow.editWalletTitle" : "import_flow.name_your_wallet")
        case .backupVerification:
            AppLocalization.string("import_flow.backupVerificationTitle")
        case .watchAddresses:
            switch mode {
            case .setup(.watchAccountXpub): AppLocalization.string("Watch Account")
            case .setup(.watchMultisig): AppLocalization.string("Watch Multisig")
            case .setup(.watchViewKey): AppLocalization.string("Watch with View Key")
            default: AppLocalization.string("import_flow.watchAddressesTitle")
            }
        case .seedPhrase:
            switch mode {
            case .setup(.importPrivateKey): AppLocalization.string("import_flow.enterPrivateKeyTitle")
            case .setup(.createPhrase): AppLocalization.string("import_flow.recordSeedPhraseTitle")
            default: AppLocalization.string("import_flow.enterSeedPhraseTitle")
            }
        }
    }
}

extension WalletDraftMode {
    /// A wallet added with a phrase or a key may seal it under a password;
    /// a watched one has nothing to seal, and a rename changes no secret.
    var takesWalletPassword: Bool {
        switch self {
        case .setup(.createPhrase), .setup(.importPhrase), .setup(.importPrivateKey): true
        case .setup, .edit: false
        }
    }
}
