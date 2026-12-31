import Foundation
import SpectraCore
import SwiftUI

/// The app by name and version, its terms, and what its requests tell the
/// servers it asks.
struct AboutView: View {
    private var version: String? { Bundle.main.infoDictionary?["CFBundleShortVersionString"] as? String }

    var body: some View {
        SpectraForm {
            Section {
                VStack(spacing: SpectraLayout.Space.m) {
                    SpectraLogo(size: 80).accessibilityHidden(true)
                    VStack(spacing: SpectraLayout.Space.xs) {
                        Text(AppLocalization.string("settings.aboutTitle")).font(.title2.weight(.bold))
                        Text(AppLocalization.string("settings.aboutTagline")).font(.subheadline)
                            .foregroundStyle(.secondary).multilineTextAlignment(.center)
                    }
                }
                .frame(maxWidth: .infinity)
                .accessibilityElement(children: .combine)
            }
            .listRowBackground(Color.clear)
            Section {
                if let version { LabeledContent(AppLocalization.string("Version"), value: version) }
                if let url = TermsAcceptanceView.termsURL {
                    Link(destination: url) {
                        HStack(spacing: SpectraLayout.Space.s) {
                            Text(AppLocalization.string("Terms of Use")).foregroundStyle(Color.primary)
                            Spacer(minLength: SpectraLayout.Space.s)
                            Image(systemName: "arrow.up.right").font(.footnote.weight(.semibold))
                                .foregroundStyle(.tertiary).accessibilityHidden(true)
                        }
                    }
                }
            } footer: {
                Text(AppLocalization.string("settings.aboutServers"))
            }
        }
        .navigationTitle(AppLocalization.string("About Spectra")).inlineNavigationTitle()
    }
}
