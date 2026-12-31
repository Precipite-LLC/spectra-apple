import SwiftUI

/// A page's background, behind its cards. See `SpectraLayout.page`.
struct SpectraBackdrop: View {
    var body: some View { SpectraLayout.page.ignoresSafeArea() }
}
