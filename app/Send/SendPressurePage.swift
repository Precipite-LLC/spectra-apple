import SpectraCore
import SwiftUI

/// Asked before a send that a scam's victim is most often talked into is
/// built: whether someone told them to send it. `SendFlowState.asksAboutPressure`
/// says when.
struct SendPressurePage: View {
    /// The first payment's share of the holding, when that is what it is
    /// asked for.
    let largeFirstPayment: LargeFirstPayment?
    let stop: () -> Void
    let proceed: () -> Void
    #if os(iOS)
        @Environment(\.isSceneCaptured) private var isScreenCaptured
    #else
        /// A Mac does not tell an app that its screen is captured.
        private let isScreenCaptured = false
    #endif

    private var subtitle: String {
        guard let largeFirstPayment else { return AppLocalization.string("send.pressure.new") }
        return AppLocalization.format(
            "send.pressure.large", localizedPercent(largeFirstPayment.percent), largeFirstPayment.symbol)
    }

    var body: some View {
        ZStack {
            SpectraBackdrop().ignoresSafeArea()
            ScrollView(showsIndicators: false) {
                VStack(alignment: .leading, spacing: SpectraLayout.sectionSpacing) {
                    FlowPageHeading(title: AppLocalization.string("send.pressure.title"), subtitle: subtitle)
                    if isScreenCaptured {
                        Label(AppLocalization.string("send.pressure.captured"), systemImage: "rectangle.inset.filled.and.person.filled")
                            .font(.subheadline.weight(.semibold)).foregroundStyle(.red)
                            .dangerFill()
                    }
                    signs
                }.spectraScreenPadding()
            }
        }
        .navigationTitle(AppLocalization.string("send.pressure.page")).inlineNavigationTitle()
        .clearNavigationBar()
        .hidesTabBar()
        .pageBottomBar {
            VStack(spacing: 0) {
                SpectraBottomActionBar {
                    Button(action: stop) { title("send.pressure.stop") }.floatingButtonStyle()
                }
                SpectraBottomActionBar {
                    Button(action: proceed) { title("send.pressure.continue") }.floatingButtonStyle(prominent: false)
                }
            }
        }
    }

    private var signs: some View {
        VStack(alignment: .leading, spacing: SpectraLayout.Space.l) {
            Text(AppLocalization.string("send.pressure.signs")).font(.headline)
            DangerSign(systemImage: "phone.fill", text: AppLocalization.string("send.pressure.impostor"))
            DangerSign(systemImage: "chart.line.uptrend.xyaxis", text: AppLocalization.string("send.pressure.investment"))
            DangerSign(systemImage: "lock.fill", text: AppLocalization.string("send.pressure.advanceFee"))
            DangerSign(systemImage: "eye.fill", text: AppLocalization.string("send.pressure.watching"))
            Text(AppLocalization.string("send.pressure.final")).font(.subheadline.weight(.semibold))
        }
        .padding(SpectraLayout.Space.l).spectraBubbleFill().spectraCardFill()
    }

    private func title(_ key: String) -> some View {
        Text(AppLocalization.string(key)).font(.headline).multilineTextAlignment(.center)
            .frame(maxWidth: .infinity, minHeight: 46)
    }
}
