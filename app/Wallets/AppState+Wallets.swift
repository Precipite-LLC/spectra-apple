import Foundation
import SpectraCore

extension AppState {
    func wallet(for walletId: String) -> WalletState? { walletDerivedCache.walletById[walletId] }
    /// Reveal a wallet's seed phrase, or what the phrase needs beside it,
    /// after device authentication. By the wallet's id, so it serves one of a
    /// store that does not open too: the secrets are sealed apart from the
    /// store. The password goes to core as typed; core applies its password
    /// rule and says why nothing was revealed.
    func reveal(_ secret: RecoverySecret, walletId: String, name: String, password: String?) async throws -> RevealedRecovery {
        let reason = switch secret {
        case .phrase: AppLocalization.format("Authenticate to view seed phrase for %@", name)
        case .passphrase: AppLocalization.format("Authenticate to view the passphrase of %@", name)
        }
        if let failure = await authenticate(.secretMaterial, reason: reason) {
            throw SecretRevealError.authenticationFailed(failure)
        }
        let supplied = password.flatMap { $0.isEmpty ? nil : $0 }
        let service = try bridge.service()
        // A synchronous call through the Keychain, the Secure Enclave and the
        // password check: off the main actor, so the UI does not stall on it.
        return try await Task.detached {
            switch secret {
            case .phrase:
                switch try service.revealSeedPhrase(walletId: walletId, password: supplied) {
                case .phrase(let phrase, let hasPassphrase): return .phrase(phrase, hasPassphrase: hasPassphrase)
                case .refused(let reason): throw SecretRevealError.refused(reason, secret)
                }
            case .passphrase:
                switch try service.revealPassphrase(walletId: walletId, password: supplied) {
                case .passphrase(let passphrase, let hmacKey): return .passphrase(passphrase, hmacKey: hmacKey)
                case .refused(let reason): throw SecretRevealError.refused(reason, secret)
                }
            }
        }.value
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
