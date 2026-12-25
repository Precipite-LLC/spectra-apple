import Foundation
import SpectraCore

/// The app's one `WalletService` and the refresh engine on it.
///
/// Callers use core's API directly: `try await bridge.ready().portfolioSnapshot()`.
/// This type only owns what core cannot know — which database file and cache
/// directory this device uses, and the Keychain-backed secret store — and
/// makes every async call wait for the same database binding.
@MainActor final class WalletServiceBridge {
    static let shared = WalletServiceBridge()
    private let suppliedService: WalletService?
    private let databasePath: String?
    private var stateIsOpen = false
    private var _service: WalletService?
    private var _refreshEngine: RefreshEngine?

    init(databasePath: String? = nil, service: WalletService? = nil) {
        self.databasePath = databasePath
        self.suppliedService = service
    }

    /// The service, bound to its database. Core serializes concurrent opens
    /// and retries failures without caching them.
    func ready() async throws -> WalletService {
        let svc = try service()
        if !stateIsOpen {
            keepShieldedStateOutOfBackups()
            _ = try await svc.openState(databasePath: sqliteDbPath())
            if suppliedService == nil {
                _ = try await svc.configureNetworkRuntime(cacheDir: torCacheDirectory())
            }
            stateIsOpen = true
        }
        return svc
    }

    /// The wallets a store `openState` reported unreadable still names. The
    /// store stays closed and its file as it is.
    func unreadableStore() async throws -> UnreadableStore {
        try await service().unreadableStore(databasePath: sqliteDbPath())
    }

    /// The key one of those wallets was imported from.
    func exportUnreadableWalletKey(walletId: String, password: String?) async throws -> WalletKeyExport {
        try await service().exportUnreadableWalletKey(
            databasePath: sqliteDbPath(), walletId: walletId, password: password)
    }

    /// Delete a store `openState` reported unreadable, with the secrets of the
    /// wallets `unreadableStore` lists, and bind the empty one core opens in
    /// its place. `acceptUnlisted` says the user was told that the list is not
    /// complete; core refuses such a store without it.
    func discardUnreadableStore(acceptUnlisted: Bool) async throws {
        let svc = try service()
        _ = try await svc.discardState(databasePath: sqliteDbPath(), acceptUnlisted: acceptUnlisted)
        if suppliedService == nil {
            _ = try await svc.configureNetworkRuntime(cacheDir: torCacheDirectory())
        }
        stateIsOpen = true
    }

    /// The service without waiting for the database: for synchronous calls
    /// that read the Keychain (seed reveal) or register the store.
    /// Those calls block on the Keychain and on key derivation, so callers run
    /// them off the main actor.
    func service() throws -> WalletService {
        if let existing = _service { return existing }
        let svc = try suppliedService ?? WalletService.newCatalog()
        if suppliedService == nil { svc.setSecretStore(store: SpectraSecretStoreAdapter()) }
        _service = svc
        return svc
    }

    private func sqliteDbPath() -> String {
        if let databasePath { return databasePath }
        let docs = FileManager.default.urls(for: .documentDirectory, in: .userDomainMask).first?.path ?? NSTemporaryDirectory()
        return "\(docs)/spectra_state.db"
    }

    /// The databases in core's shielded directory are not encrypted, and a
    /// rescan finds what is in them again, so no device backup takes them.
    /// Made and marked before core writes there, and marked again at every
    /// launch, as the system can drop the mark. A failure stops no one from
    /// opening their wallets.
    private func keepShieldedStateOutOfBackups() {
        guard let path = shieldedStateDirectory(databasePath: sqliteDbPath()) else { return }
        var directory = URL(fileURLWithPath: path, isDirectory: true)
        var values = URLResourceValues()
        values.isExcludedFromBackup = true
        try? FileManager.default.createDirectory(at: directory, withIntermediateDirectories: true)
        try? directory.setResourceValues(values)
    }

    private func torCacheDirectory() -> String {
        FileManager.default.urls(for: .cachesDirectory, in: .userDomainMask).first?.path ?? NSTemporaryDirectory()
    }
}

// ── Refresh engine ─────────────────────────────────────────────────────
// Core runs the balance sweep and the maintenance tick; the platform reports
// device conditions and receives results through the observer.
extension WalletServiceBridge {
    func refreshEngine() async throws -> RefreshEngine {
        let svc = try await ready()
        if let engine = _refreshEngine { return engine }
        let engine = RefreshEngine(walletService: svc)
        _refreshEngine = engine
        return engine
    }
    func setRefreshObserver(_ observer: RefreshObserver) async throws {
        try await refreshEngine().setObserver(observer: observer)
    }
}
