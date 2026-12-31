import SwiftUI

/// The row carrying a flow's primary actions, placed with
/// `pageBottomBar`, which draws what is behind the buttons. The row draws
/// nothing there itself: the buttons float over the page, and a background
/// or divider of the row's own would be a slab over it.
struct SpectraBottomActionBar<Content: View>: View {
    @ViewBuilder var content: Content

    var body: some View {
        HStack(spacing: SpectraLayout.Space.m) { content }
            .padding(.horizontal, SpectraLayout.screenHorizontal)
            .padding(.vertical, SpectraLayout.Space.s)
            // As wide as the page's column above it, and centered under it.
            .frame(maxWidth: SpectraLayout.pageMaxWidth)
            .frame(maxWidth: .infinity)
    }
}
