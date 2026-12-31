import Foundation
import SpectraCore
import SwiftUI

/// The settings tab, a `Form` as the pages it opens are, grouped by what the
/// user is looking after rather than by implementation.
struct SettingsView: View {
    @Bindable var store: AppState
    /// Why a protection the user turned off is still on.
    @State private var protectionFailure: String?
    private let biometry = DeviceBiometry.current
    private enum Route: Hashable {
        case addressBook
        case knownTokens
        case priceAlerts
        case largeMovementAlerts
        case endpoints
        case explorers
        case diagnostics
        case operationalLogs
        case buyCryptoHelp
        case about
        case donate
        case tor
        case resetWallet
    }
    var body: some View {
        NavigationStack {
            SpectraForm {
                securitySection
                Section(AppLocalization.string("Display")) {
                    toggle("Hide Balances", "eye.slash", isOn: preferenceBinding(\.hideBalances))
                    toggle("Hide Small Balances", "line.3.horizontal.decrease", isOn: preferenceBinding(\.hideSmallBalances))
                    appearanceRow
                    currencyRow
                }
                Section(AppLocalization.string("Notifications")) {
                    link("Price Alerts", "bell", .priceAlerts)
                    link("Large Movement Alerts", "chart.line.uptrend.xyaxis", .largeMovementAlerts)
                    toggle(
                        "Transaction Status Updates", "checkmark.circle",
                        isOn: store.settingBinding(\.useTransactionStatusNotifications) {
                            .useTransactionStatusNotifications(value: $0)
                        })
                }
                Section(AppLocalization.string("Wallets & Data")) {
                    link("Address Book", "book.closed", .addressBook)
                    link("Known Tokens", "circle.grid.2x2", .knownTokens)
                    link("Endpoints", "network", .endpoints)
                    link("Explorers", "safari", .explorers)
                }
                Section(AppLocalization.string("Help & About")) {
                    link("Where can I buy crypto?", "creditcard", .buyCryptoHelp)
                    reportProblemRow
                    link("About Spectra", "info.circle", .about)
                    link("Donate", "heart", .donate)
                }
                Section(AppLocalization.string("Developer")) {
                    link("Diagnostics", "waveform.path.ecg", .diagnostics)
                    link("Operational Logs", "doc.text", .operationalLogs)
                }
                Section {
                    link("Reset Wallet", "trash", .resetWallet, tint: .red)
                }
            }
            .navigationTitle(AppLocalization.string("Settings"))
            .inlineNavigationTitle()
            .clearNavigationBar()
            .navigationDestination(for: Route.self) { route in
                switch route {
                case .addressBook: AddressBookView(store: store)
                case .knownTokens: TokenRegistrySettingsView(tokens: store.tokenPreferences)
                case .priceAlerts: PriceAlertsView(store: store)
                case .largeMovementAlerts: LargeMovementAlertsSettingsView(store: store)
                case .endpoints: EndpointCatalogSettingsView(store: store)
                case .explorers: ExplorerSettingsView()
                case .diagnostics: DiagnosticsHubView(store: store)
                case .operationalLogs: LogsView(store: store)
                case .buyCryptoHelp: BuyCryptoHelpView()
                case .about: AboutView()
                case .donate: DonationsView()
                case .tor: TorSettingsView(store: store)
                case .resetWallet: ResetWalletWarningView(store: store)
                }
            }
        }
    }

    /// Locking and confirming sends both ask the device owner, so neither
    /// does anything while the device check is off. Turning any of the three
    /// off asks the device owner first.
    private var securitySection: some View {
        let isProtected = store.preferences.useDeviceAuthentication
        return Section {
            Toggle(isOn: protectionBinding(\.useDeviceAuthentication)) {
                SettingsRowLabel(title: AppLocalization.format("Use %@", biometry.name), systemImage: biometry.symbol)
            }
            toggle("Auto Lock", "lock.rotation", isOn: protectionBinding(\.useAutoLock)).disabled(!isProtected)
            Toggle(isOn: protectionBinding(\.authenticateSends)) {
                SettingsRowLabel(
                    title: AppLocalization.format("Confirm Sends with %@", biometry.name), systemImage: "checkmark.shield")
            }.disabled(!isProtected)
            Button {
                store.isAppLocked = true
            } label: {
                SettingsRowLabel(title: AppLocalization.string("Lock Now"), systemImage: "lock")
            }
            .formRowButtonStyle().disabled(!isProtected)
            link("Tor Network", "network.badge.shield.half.filled", .tor) { TorStatusBadge(status: store.tor.status) }
        } header: {
            Text(AppLocalization.string("Security & Privacy"))
        } footer: {
            if let footer = protectionFailure
                ?? (isProtected ? nil : AppLocalization.format("settings.security.off_footer_format", biometry.name)) {
                Text(footer)
            }
        }
    }

    private var appearanceRow: some View {
        Picker(selection: Binding(
            get: { store.preferences.appearanceMode }, set: { store.preferences.appearanceMode = $0 })
        ) {
            ForEach(AppearanceMode.allCases) { mode in Text(AppLocalization.string(mode.label)).tag(mode) }
        } label: {
            SettingsRowLabel(title: AppLocalization.string("Appearance"), systemImage: "circle.lefthalf.filled")
        }
        .tint(.secondary)
    }

    /// The display currency, chosen in place: a page that held one picker
    /// was a tap away from nothing else. A pricing read that fails is a
    /// notice on Home, with its Retry.
    private var currencyRow: some View {
        Picker(selection: store.settingBinding(\.fiatCurrency) { .fiatCurrency(value: $0) }) {
            ForEach(FiatCurrency.allCases) { currency in Text(currency.displayName).tag(currency) }
        } label: {
            SettingsRowLabel(title: AppLocalization.string("Display Currency"), systemImage: "dollarsign.circle")
        }
        .tint(.secondary)
    }

    private static let reportProblemURL = URL(string: "https://spectrawallet.org/bug/")!

    /// Opens the support page itself; the page in between held only its link.
    private var reportProblemRow: some View {
        Link(destination: Self.reportProblemURL) {
            HStack(spacing: SpectraLayout.Space.s) {
                SettingsRowLabel(title: AppLocalization.string("Report a Problem"), systemImage: "exclamationmark.bubble")
                Spacer(minLength: SpectraLayout.Space.s)
                Image(systemName: "arrow.up.right").font(.footnote.weight(.semibold))
                    .foregroundStyle(Color.secondary.opacity(0.6)).accessibilityHidden(true)
            }
        }
    }

    /// A protection's switch: it moves once the device owner allows it.
    private func protectionBinding(_ keyPath: ReferenceWritableKeyPath<AppUserPreferences, Bool>) -> Binding<Bool> {
        Binding(
            get: { store.preferences[keyPath: keyPath] },
            set: { isOn in
                Task { protectionFailure = await store.setDeviceProtection(keyPath, isOn: isOn) }
            }
        )
    }

    private func preferenceBinding(_ keyPath: ReferenceWritableKeyPath<AppUserPreferences, Bool>) -> Binding<Bool> {
        Binding(
            get: { store.preferences[keyPath: keyPath] },
            set: { store.preferences[keyPath: keyPath] = $0 }
        )
    }

    private func link(_ title: String, _ systemImage: String, _ route: Route, tint: Color? = nil) -> some View {
        link(title, systemImage, route, tint: tint) { EmptyView() }
    }

    /// A row that leads to a page, with what it is set to at the end.
    private func link<Trailing: View>(
        _ title: String, _ systemImage: String, _ route: Route, tint: Color? = nil, @ViewBuilder trailing: () -> Trailing
    ) -> some View {
        NavigationLink(value: route) {
            HStack(spacing: SpectraLayout.Space.s) {
                SettingsRowLabel(title: AppLocalization.string(title), systemImage: systemImage, tint: tint)
                Spacer(minLength: SpectraLayout.Space.s)
                trailing()
            }
        }
    }

    private func toggle(_ title: String, _ systemImage: String, isOn: Binding<Bool>) -> some View {
        Toggle(isOn: isOn) { SettingsRowLabel(title: AppLocalization.string(title), systemImage: systemImage) }
    }
}

/// A settings row's symbol and title.
private struct SettingsRowLabel: View {
    let title: String
    let systemImage: String
    var tint: Color?

    var body: some View {
        Label {
            Text(title).foregroundStyle(tint ?? .primary)
        } icon: {
            SpectraRowIcon(systemName: systemImage, tint: tint ?? .secondary)
        }
    }
}
