import SwiftUI

/// Every form page. Its rows' symbols are neutral: the accent is for what a
/// page is there to do, and a column of accented symbols is a column of
/// calls to action. The tint is a row's own trait, so it is set on what the
/// form holds; on the form it reaches no row.
struct SpectraForm<Content: View>: View {
    @ViewBuilder let content: Content

    var body: some View {
        Form {
            Group { content }.listItemTint(.secondary)
        }
    }
}

/// Every list page, tinted as `SpectraForm` is. A Mac draws a list as bare
/// rows on white, so there a list page is a form, whose sections are the cards
/// a settings page has. A section that can be long holds `SpectraListRows`.
struct SpectraList<Content: View>: View {
    @ViewBuilder let content: Content

    var body: some View {
        #if os(macOS)
            SpectraForm { content }
        #else
            List {
                Group { content }.listItemTint(.secondary)
            }
        #endif
    }
}

#if os(macOS)
    /// SwiftUI's `Section`, under the name every page uses, with a footer that
    /// reads the same on every Mac: small and grey, starting where the rows'
    /// text does. A form draws one so from macOS 26 on; before that it sets it
    /// against the right edge in the rows' type.
    struct Section<Header: View, Content: View, Footer: View>: View {
        @ViewBuilder let content: Content
        @ViewBuilder let header: Header
        @ViewBuilder let footer: Footer

        var body: some View {
            if #available(macOS 26, *) {
                SwiftUI.Section { content } header: { header } footer: { footer }
            } else {
                SwiftUI.Section { content } header: { header } footer: {
                    footer
                        .font(.subheadline).foregroundStyle(.secondary).multilineTextAlignment(.leading)
                        .frame(maxWidth: .infinity, alignment: .leading).padding(.leading, SpectraLayout.formRowInset)
                }
            }
        }
    }

    extension Section {
        init(@ViewBuilder content: () -> Content) where Header == EmptyView, Footer == EmptyView {
            self.init(content: content, header: EmptyView.init, footer: EmptyView.init)
        }

        init(_ title: some StringProtocol, @ViewBuilder content: () -> Content)
        where Header == Text, Footer == EmptyView {
            self.init(content: content, header: { Text(title) }, footer: EmptyView.init)
        }

        init(@ViewBuilder content: () -> Content, @ViewBuilder header: () -> Header) where Footer == EmptyView {
            self.init(content: content, header: header, footer: EmptyView.init)
        }

        init(@ViewBuilder content: () -> Content, @ViewBuilder footer: () -> Footer) where Header == EmptyView {
            self.init(content: content, header: EmptyView.init, footer: footer)
        }
    }
#endif
