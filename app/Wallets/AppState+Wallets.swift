import Foundation
import SpectraCore

extension AppState {
    func wallet(for walletId: String) -> WalletState? { walletDerivedCache.walletById[walletId] }
    /// Reveal a wallet's seed phrase after device authentication. The
    /// password goes to core as typed; core applies its password rule and
    /// says why a phrase was not revealed.
    func revealSeedPhrase(for wallet: WalletState, password: String? = nil) async throws -> String {
        try await revealSeedPhrase(walletId: wallet.id, name: wallet.name, password: password)
    }

    /// The same by the wallet's id, for one of a store that does not open:
    /// the secrets are sealed apart from the store.
    func revealSeedPhrase(walletId: String, name: String, password: String?) async throws -> String {
        if let failure = await authenticate(.secretMaterial,
            reason: AppLocalization.format("Authenticate to view seed phrase for %@", name)) {
            throw SecretRevealError.authenticationFailed(failure)
        }
        let supplied = password.flatMap { $0.isEmpty ? nil : $0 }
        let service = try bridge.service()
        // A synchronous call through the Keychain, the Secure Enclave and the
        // password check: off the main actor, so the UI does not stall on it.
        let reveal = try await Task.detached {
            try service.revealSeedPhrase(walletId: walletId, password: supplied)
        }.value
        switch reveal {
        case .phrase(let phrase): return phrase
        case .notStored: throw SecretRevealError.unavailable
        case .passwordRequired: throw SecretRevealError.passwordRequired
        case .incorrectPassword: throw SecretRevealError.invalidPassword
        case .passwordNotRequired: throw SecretRevealError.passwordNotRequired
        }
    }

    /// One of `wallet`'s keys, written as other wallets import it, after
    /// device authentication.
    func exportWalletKey(for wallet: WalletState, kind: WalletKeyKind, password: String?) async throws -> WalletKeyExport {
        if let failure = await authenticate(.secretMaterial,
            reason: AppLocalization.format("Authenticate to export a key of %@", wallet.name)) {
            throw SecretRevealError.authenticationFailed(failure)
        }
        return try await bridge.ready().exportWalletKey(walletId: wallet.id, kind: kind, password: password)
    }

    /// The key a wallet of a store that does not open was imported from,
    /// after device authentication.
    func exportUnreadableWalletKey(walletId: String, name: String, password: String?) async throws -> WalletKeyExport {
        if let failure = await authenticate(.secretMaterial,
            reason: AppLocalization.format("Authenticate to export a key of %@", name)) {
            throw SecretRevealError.authenticationFailed(failure)
        }
        return try await bridge.exportUnreadableWalletKey(walletId: walletId, password: password)
    }
}

extension WalletSigning {
    var isWatchOnly: Bool { self == .watchOnly }
    var isPrivateKey: Bool { if case .privateKey = self { return true } else { return false } }
    var hasSeedPhrase: Bool { if case .seedPhrase = self { return true } else { return false } }
    /// Signing, revealing or scanning needs the wallet's password.
    var requiresPassword: Bool {
        switch self {
        case .watchOnly: return false
        case .seedPhrase(let passwordProtected), .privateKey(let passwordProtected): return passwordProtected
        }
    }
}
