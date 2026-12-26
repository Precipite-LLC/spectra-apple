import SwiftUI

// The bars around a page, said once for both platforms: iOS has a navigation
// bar and a tab bar, a Mac a window toolbar and a sidebar.

extension View {
    /// The title in the bar rather than large above the content. A Mac's
    /// title is always in its toolbar.
    func inlineNavigationTitle() -> some View {
        #if os(macOS)
            self
        #else
            navigationBarTitleDisplayMode(.inline)
        #endif
    }

    /// No background behind the bar, so content scrolls beneath it.
    func clearNavigationBar() -> some View {
        #if os(macOS)
            toolbarBackground(.hidden, for: .windowToolbar)
        #else
            toolbarBackground(.hidden, for: .navigationBar)
        #endif
    }

    /// A flow takes the tab bar away for as long as it is on screen. A Mac's
    /// tabs are its sidebar, which stays.
    func hidesTabBar() -> some View {
        #if os(macOS)
            self
        #else
            toolbar(.hidden, for: .tabBar)
        #endif
    }
}

extension View {
    /// A page the user can ask to read again: pulled down on iOS. A Mac has
    /// no pull, so the page's toolbar carries a Refresh button, also ⌘R.
    func pageRefreshable(action: @escaping @Sendable () async -> Void) -> some View {
        #if os(macOS)
            modifier(ToolbarRefresh(action: action))
        #else
            refreshable(action: action)
        #endif
    }

    /// A sheet holding a page. A Mac sheet is as large as its content asks
    /// to be, and a scrolling page asks for nothing, so there the content is
    /// given a page's size; iOS sizes its sheets itself.
    func pageSheet<Content: View>(
        isPresented: Binding<Bool>, onDismiss: (() -> Void)? = nil, @ViewBuilder content: @escaping () -> Content
    ) -> some View {
        sheet(isPresented: isPresented, onDismiss: onDismiss) { content().sheetPageFrame() }
    }

    /// A sheet holding a page about `item`; see `pageSheet(isPresented:)`.
    func pageSheet<Item: Identifiable, Content: View>(
        item: Binding<Item?>, onDismiss: (() -> Void)? = nil, @ViewBuilder content: @escaping (Item) -> Content
    ) -> some View {
        sheet(item: item, onDismiss: onDismiss) { content($0).sheetPageFrame() }
    }

    private func sheetPageFrame() -> some View {
        #if os(macOS)
            frame(width: 520).frame(minHeight: 420, idealHeight: 620, maxHeight: 760)
        #else
            self
        #endif
    }

    /// A page about `item` over the whole screen, such as the dapp browser:
    /// a full-screen cover on iOS. A Mac has none, so there it is a sheet
    /// given a browser window's size.
    func fullPageCover<Item: Identifiable, Content: View>(
        item: Binding<Item?>, onDismiss: (() -> Void)? = nil, @ViewBuilder content: @escaping (Item) -> Content
    ) -> some View {
        #if os(macOS)
            sheet(item: item, onDismiss: onDismiss) {
                content($0).frame(minWidth: 720, idealWidth: 1024, minHeight: 560, idealHeight: 760)
            }
        #else
            fullScreenCover(item: item, onDismiss: onDismiss, content: content)
        #endif
    }
}

#if os(macOS)
    private struct ToolbarRefresh: ViewModifier {
        let action: @Sendable () async -> Void
        @State private var isRefreshing = false

        func body(content: Content) -> some View {
            content.toolbar {
                ToolbarItem {
                    Button(AppLocalization.string("Refresh"), systemImage: "arrow.clockwise") {
                        Task {
                            isRefreshing = true
                            await action()
                            isRefreshing = false
                        }
                    }
                    .keyboardShortcut("r", modifiers: .command)
                    .disabled(isRefreshing)
                }
            }
        }
    }
#endif

extension View {
    /// A button that is a whole row of a `Form` or `List`: its label is the
    /// row. A Mac draws a default button as a bezel around the row; iOS draws
    /// none, and takes a tap anywhere in the row.
    func formRowButtonStyle() -> some View {
        #if os(macOS)
            buttonStyle(FormRowButtonStyle())
        #else
            self
        #endif
    }
}

#if os(macOS)
    /// A plain button as wide as its row. Plain alone answers a click only
    /// where its label draws something, not in the space beside the text.
    private struct FormRowButtonStyle: PrimitiveButtonStyle {
        func makeBody(configuration: Configuration) -> some View {
            Button(role: configuration.role) {
                configuration.trigger()
            } label: {
                configuration.label
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .contentShape(Rectangle())
            }
            .buttonStyle(.plain)
        }
    }
#endif

extension SearchFieldPlacement {
    /// A search field that is always on screen: the drawer under the bar on
    /// iOS, where a field would otherwise hide until pulled; a Mac's toolbar
    /// shows its field at all times.
    static var alwaysVisible: SearchFieldPlacement {
        #if os(macOS)
            .toolbar
        #else
            .navigationBarDrawer(displayMode: .always)
        #endif
    }
}

extension ToolbarItemPlacement {
    /// The leading end of the bar: beside Back on iOS, and on a Mac where
    /// the toolbar keeps navigation.
    static var barLeading: ToolbarItemPlacement {
        #if os(macOS)
            .navigation
        #else
            .topBarLeading
        #endif
    }

    /// The trailing end of the bar, where a page's own actions go.
    static var barTrailing: ToolbarItemPlacement {
        #if os(macOS)
            .primaryAction
        #else
            .topBarTrailing
        #endif
    }
}

/// Copy that names how the reader acts on this platform: a tap or a pull on
/// iOS, a click or the keyboard on a Mac. Each is the key of its sentence in
/// the string tables; the caller localizes it.
enum PlatformCopy {
    /// Reading a page's balances again, as `pageRefreshable` offers it.
    static var readBalancesAgain: String {
        #if os(macOS)
            "Click Refresh or press ⌘R to read balances again."
        #else
            "Pull down to read balances again."
        #endif
    }

    /// Uncovering a secret drawn hidden.
    static var reveal: String {
        #if os(macOS)
            "Click to Reveal"
        #else
            "Tap to Reveal"
        #endif
    }

    /// Copying one address of a list.
    static var copyAddress: String {
        #if os(macOS)
            "Click an address to copy it."
        #else
            "Tap an address to copy it."
        #endif
    }
}
