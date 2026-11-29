import Foundation
import LocalAuthentication

enum DeviceAuthenticationAction {
    /// `send` covers every use of a wallet's signing material that shows
    /// nothing: signing, rebroadcasting and scanning a Monero wallet locally.
    /// `secretMaterial` covers every use of it that is not a signature:
    /// showing a phrase, exporting a key, adding it to another network.
    case unlock, send, deleteWallet, resetData, secretMaterial

    func requiresAuthentication(useDeviceAuthentication: Bool, authenticateSends: Bool) -> Bool {
        switch self {
        case .send: return useDeviceAuthentication && authenticateSends
        case .unlock, .deleteWallet, .resetData: return useDeviceAuthentication
        // Signing material leaving its seal is never unprotected, whatever the preferences say.
        case .secretMaterial: return true
        }
    }
}

extension AppState {
    func unlockApp() async {
        let failure = await authenticate(.unlock, reason: AppLocalization.string("Authenticate to unlock Spectra"))
        appLockError = failure
        if failure == nil { isAppLocked = false }
    }

    /// Turn one of the protections device authentication gives — the check
    /// itself, Auto Lock, Confirm Sends — on or off. Off asks the device owner
    /// first and stays on unless they pass, so whoever holds the unlocked
    /// device cannot switch off what guards signing, deleting and resetting;
    /// on asks nothing. `nil` once the preference is as asked; otherwise why
    /// it is not.
    func setDeviceProtection(_ protection: ReferenceWritableKeyPath<AppUserPreferences, Bool>, isOn: Bool) async -> String? {
        if !isOn, preferences[keyPath: protection],
           let failure = await authenticate(.unlock, reason: AppLocalization.string("Authenticate to turn off a security setting")) {
            return failure
        }
        preferences[keyPath: protection] = isOn
        return nil
    }

    /// `nil` when the action may proceed; otherwise why it may not. The caller
    /// shows the reason in its own flow — an unlock failure is not a send error.
    func authenticate(_ action: DeviceAuthenticationAction, reason: String) async -> String? {
        guard action.requiresAuthentication(useDeviceAuthentication: preferences.useDeviceAuthentication,
            authenticateSends: preferences.authenticateSends) else { return nil }
        let context = LAContext()
        var authError: NSError?
        guard context.canEvaluatePolicy(.deviceOwnerAuthentication, error: &authError) else {
            return AppLocalization.format(
                "Device authentication unavailable: %@",
                authError?.localizedDescription ?? AppLocalization.string("unknown error"))
        }
        do {
            _ = try await context.evaluatePolicy(.deviceOwnerAuthentication, localizedReason: reason)
            return nil
        } catch {
            return userErrorMessage(error)
        }
    }
}
