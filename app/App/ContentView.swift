import SwiftUI

#if os(macOS)
    import AppKit
#endif

struct ContentView: View {
    let store: AppState
    @Environment(\.scenePhase) private var scenePhase

    /// What covers the app, if anything. The snapshot cover wins while the
    /// app is not active, whatever the lock settings, so the app switcher
    /// never shows balances or addresses; it lifts on return without asking
    /// anything of the user. The lock guards use and stays until unlocked.
    ///
    /// A Mac has no such snapshot: a window behind another app's is still a
    /// window in use, read while typing elsewhere.
    private var cover: AppCover? {
        #if os(iOS)
            if scenePhase != .active { return .snapshot }
        #endif
        return store.isAppLocked ? .locked : nil
    }

    #if os(iOS)
        private func handleScenePhase(_ phase: ScenePhase) {
            switch phase {
            case .active: handleAppActivity(true)
            case .background: handleAppActivity(false)
            // Not leaving the app: the Face ID sheet, Control Center and the
            // app switcher all pass through here. Locking on it locked the
            // app behind every authentication it asked for.
            case .inactive: break
            @unknown default: break
            }
        }
    #endif

    /// The app came to the user, or went away from them. Launch refreshes
    /// as a return does: the engine's first tick reads balances alone, so
    /// history and pending sends wait for this.
    private func handleAppActivity(_ isActive: Bool) {
        store.setAppIsActive(isActive)
        guard isActive else { return }
        Task { await store.refreshForForegroundIfNeeded() }
    }

    var body: some View {
        Group {
            // The tabs are drawn once core has said what is stored: drawn
            // before, Home showed the welcome for a device with no wallets
            // and then replaced it, or was covered a moment later as
            // unreadable. In place rather than a cover, so not one frame of
            // the tabs reaches the screen.
            switch store.storeStatus {
            case .opening: SpectraLogoScreen()
            // In place of the tabs too: nothing of the app is used before its
            // terms are accepted.
            case .open:
                if store.asksForTerms { TermsAcceptanceView(store: store) } else { MainTabView(store: store) }
            // Not a cover either: the snapshot and the lock go over its pages
            // and sheets as over any other's, and it stands under them as it
            // was. A cover gives way to the snapshot whenever the scene is
            // inactive, as every authentication makes it.
            case .unreadable: UnreadableStoreView(store: store)
            }
        }
        .accessibilityHidden(cover != nil)
        .sceneCover(item: cover) { cover in
            AppCoverView(store: store, cover: cover)
                .preferredColorScheme(store.preferences.appearanceMode.colorScheme)
                .environment(\.locale, AppLocalization.locale)
        }
        .preferredColorScheme(store.preferences.appearanceMode.colorScheme)
        .environment(\.locale, AppLocalization.locale)
        #if os(macOS)
            .modifier(MacAppActivity(onChange: handleAppActivity))
        #else
            .onChange(of: scenePhase, initial: true) { _, phase in handleScenePhase(phase) }
        #endif
    }
}

#if os(macOS)
    /// When a Mac app is with its user and when it is away. Losing focus to
    /// another app is neither: the window stays on screen and in use. Away is
    /// the app hidden, its window in the Dock, the display asleep or the
    /// login session switched out — where iOS would say background, and where
    /// auto-lock locks.
    private struct MacAppActivity: ViewModifier {
        let onChange: (Bool) -> Void
        @State private var away: Set<Reason> = []

        private enum Reason { case hidden, minimized, displayAsleep, sessionInactive }

        func body(content: Content) -> some View {
            content
                .onAppear { onChange(true) }
                .onReceive(NotificationCenter.default.publisher(for: NSApplication.didHideNotification)) { _ in
                    set(.hidden, true)
                }
                .onReceive(NotificationCenter.default.publisher(for: NSApplication.didUnhideNotification)) { _ in
                    set(.hidden, false)
                }
                .onReceive(NotificationCenter.default.publisher(for: NSWindow.didMiniaturizeNotification)) { _ in
                    set(.minimized, true)
                }
                .onReceive(NotificationCenter.default.publisher(for: NSWindow.didDeminiaturizeNotification)) { _ in
                    set(.minimized, false)
                }
                .onReceive(workspace(NSWorkspace.screensDidSleepNotification)) { _ in set(.displayAsleep, true) }
                .onReceive(workspace(NSWorkspace.screensDidWakeNotification)) { _ in set(.displayAsleep, false) }
                .onReceive(workspace(NSWorkspace.sessionDidResignActiveNotification)) { _ in set(.sessionInactive, true) }
                .onReceive(workspace(NSWorkspace.sessionDidBecomeActiveNotification)) { _ in set(.sessionInactive, false) }
        }

        private func workspace(_ name: Notification.Name) -> NotificationCenter.Publisher {
            NSWorkspace.shared.notificationCenter.publisher(for: name)
        }

        private func set(_ reason: Reason, _ isAway: Bool) {
            let wasActive = away.isEmpty
            if isAway { away.insert(reason) } else { away.remove(reason) }
            if away.isEmpty != wasActive { onChange(away.isEmpty) }
        }
    }
#endif

private enum AppCover: Equatable {
    case snapshot, locked
}

private struct AppCoverView: View {
    let store: AppState
    let cover: AppCover

    var body: some View {
        switch cover {
        case .snapshot:
            SpectraLogoScreen()
        case .locked:
            ZStack {
                SpectraBackdrop()
                lockCard
            }
        }
    }

    private var lockCard: some View {
        VStack(spacing: SpectraLayout.Space.m) {
            Image(systemName: "lock.fill").font(.system(size: 40, weight: .semibold)).foregroundStyle(.secondary)
            Text(AppLocalization.string("content.locked.title")).font(.title3.weight(.semibold))
            Text(AppLocalization.string("content.locked.subtitle")).font(.subheadline).foregroundStyle(.secondary)
                .multilineTextAlignment(.center)
            if let appLockError = store.appLockError { Text(appLockError).font(.footnote).foregroundStyle(.red) }
            Button {
                Task { await store.unlockApp() }
            } label: {
                Label(AppLocalization.format("Unlock with %@", DeviceBiometry.current.name), systemImage: DeviceBiometry.current.symbol)
                    .font(.body.weight(.semibold)).frame(maxWidth: 220).padding(.vertical, SpectraLayout.Space.xs)
            }.floatingButtonStyle().controlSize(.large)
        }.padding(SpectraLayout.Space.xl).spectraCardFill().padding(SpectraLayout.Space.xl)
    }
}

/// The backdrop and the logo, and nothing of the wallet: what the app
/// switcher's snapshot shows, and what launch shows until core has read the
/// stored data.
private struct SpectraLogoScreen: View {
    var body: some View {
        ZStack {
            SpectraBackdrop().ignoresSafeArea()
            SpectraLogo()
        }
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(AppLocalization.string("Spectra"))
    }
}
