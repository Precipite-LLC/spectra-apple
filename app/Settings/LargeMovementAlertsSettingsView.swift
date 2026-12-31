import Foundation
import SpectraCore
import SwiftUI
struct LargeMovementAlertsSettingsView: View {
    @Bindable var store: AppState
    @FocusState private var amountFieldFocused: Bool
    private var settings: AppSettings { store.appSettings }
    var body: some View {
        SpectraForm {
            Section {
                Toggle(isOn: store.settingBinding(\.useLargeMovementNotifications) { .useLargeMovementNotifications(value: $0) }) {
                    Text(AppLocalization.string("Large Movement Alerts"))
                }
            }
            Section {
                Stepper(
                    value: store.settingBinding(\.largeMovementAlertPercentThreshold) {
                        .largeMovementAlertPercentThreshold(value: $0)
                    }, in: CoreReferenceTables.bounds.largeMovementPercentMin...CoreReferenceTables.bounds.largeMovementPercentMax,
                    step: 1
                ) {
                    LabeledContent(
                        AppLocalization.string("Minimum movement"),
                        value: (settings.largeMovementAlertPercentThreshold / 100).formatted(
                            .percent.precision(.fractionLength(0)).locale(AppLocalization.locale)))
                }.disabled(!settings.useLargeMovementNotifications)
                HStack(spacing: SpectraLayout.Space.m) {
                    Text(AppLocalization.string("Minimum movement (USD)")).layoutPriority(1)
                    TextField(
                        AppLocalization.string("Minimum movement (USD)"),
                        value: store.settingBinding(\.largeMovementAlertUsdThreshold) {
                            .largeMovementAlertUsdThreshold(value: $0)
                        },
                        format: .number.grouping(.never).locale(AppLocalization.locale)
                    )
                    .labelsHidden()
                    .keyboardType(.decimalPad)
                    .multilineTextAlignment(.trailing)
                    .focused($amountFieldFocused)
                }.disabled(!settings.useLargeMovementNotifications)
            }
        }.navigationTitle(AppLocalization.string("Large Movement Alerts"))
        .toolbar {
            ToolbarItemGroup(placement: .keyboard) {
                Spacer()
                Button(AppLocalization.string("Done")) { amountFieldFocused = false }
            }
        }
    }
}
