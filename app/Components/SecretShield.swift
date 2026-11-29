import SwiftUI

#if os(macOS)
    import AppKit
#else
    import UIKit
#endif

#if os(iOS)
    /// What a recovery phrase or a private key sits behind on screen.
    ///
    /// While the screen is recorded, mirrored or shared the secret is blurred
    /// and its `.privacySensitive()` text redacted, so it reaches no other
    /// screen. A screenshot cannot be stopped, but it lands in Photos, where
    /// backups and other apps can read it, so taking one is answered with a
    /// warning.
    private struct SecretShield: ViewModifier {
        @Environment(\.isSceneCaptured) private var isCaptured
        @State private var tookScreenshot = false

        func body(content: Content) -> some View {
            content
                .redacted(reason: isCaptured ? .privacy : [])
                .blur(radius: isCaptured ? 14 : 0)
                .overlay {
                    if isCaptured {
                        Label(AppLocalization.string("secret.hiddenWhileCaptured"), systemImage: "eye.slash.fill")
                            .font(.subheadline.weight(.semibold))
                            .multilineTextAlignment(.center)
                            .padding(SpectraLayout.cardPadding)
                    }
                }
                .onReceive(NotificationCenter.default.publisher(for: UIApplication.userDidTakeScreenshotNotification)) { _ in
                    tookScreenshot = true
                }
                .alert(AppLocalization.string("secret.screenshot.title"), isPresented: $tookScreenshot) {
                    Button(AppLocalization.string("OK"), role: .cancel) {}
                } message: {
                    Text(AppLocalization.string("secret.screenshot.message"))
                }
        }
    }
#else
    /// What a recovery phrase or a private key sits behind on screen.
    ///
    /// A Mac does not tell an app that its screen is being captured or that a
    /// screenshot was taken. What it offers instead is a window that asks to
    /// be left out: while a secret is on screen its window is marked
    /// unshareable, which screenshots, recordings and screen sharing that
    /// honour the mark draw without it.
    private struct SecretShield: ViewModifier {
        func body(content: Content) -> some View {
            content.background(UnsharedWindowMarker())
        }
    }

    /// Marks the window it sits in unshareable for as long as it is there.
    private struct UnsharedWindowMarker: NSViewRepresentable {
        func makeNSView(context: Context) -> MarkerView { MarkerView() }
        func updateNSView(_ view: MarkerView, context: Context) {}

        final class MarkerView: NSView {
            /// Each shielded window's markers, and what it allowed before the
            /// first: a window is shareable again only once its last marker
            /// leaves, in whatever order they go (two pages in a transition
            /// each hold one).
            private static var shields: [ObjectIdentifier: (markers: Int, allowed: NSWindow.SharingType)] = [:]
            private weak var shielded: NSWindow?

            override func viewWillMove(toWindow newWindow: NSWindow?) {
                super.viewWillMove(toWindow: newWindow)
                if let shielded { Self.release(shielded) }
                shielded = newWindow
                if let newWindow { Self.hold(newWindow) }
            }

            private static func hold(_ window: NSWindow) {
                let id = ObjectIdentifier(window)
                let shield = shields[id]
                shields[id] = ((shield?.markers ?? 0) + 1, shield?.allowed ?? window.sharingType)
                window.sharingType = .none
            }

            private static func release(_ window: NSWindow) {
                let id = ObjectIdentifier(window)
                guard let shield = shields[id] else { return }
                if shield.markers > 1 {
                    shields[id] = (shield.markers - 1, shield.allowed)
                } else {
                    shields[id] = nil
                    window.sharingType = shield.allowed
                }
            }
        }
    }
#endif

extension View {
    /// Shield a secret on screen; see `SecretShield`. Mark the secret's own
    /// text `.privacySensitive()` so the redaction reaches it.
    func secretShield() -> some View { modifier(SecretShield()) }
}
