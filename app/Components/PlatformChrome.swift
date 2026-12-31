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

    /// No background behind the bar, so content scrolls beneath it. Before
    /// iOS 26 and macOS 26 nothing blurs that content, so the bar keeps the
    /// background the system gives it once a page scrolls.
    @ViewBuilder
    func clearNavigationBar() -> some View {
        if #available(iOS 26, macOS 26, *) {
            #if os(macOS)
                toolbarBackground(.hidden, for: .windowToolbar)
            #else
                toolbarBackground(.hidden, for: .navigationBar)
            #endif
        } else {
            self
        }
    }

    /// The bar shows no title, for a page whose heading is its content; the
    /// title still names the page in the back menu. A window of macOS 14 has
    /// no way to hide its own.
    @ViewBuilder
    func hidesNavigationTitle() -> some View {
        if #available(iOS 18, macOS 15, *) {
            toolbar(removing: .title)
        } else {
            #if os(macOS)
                self
            #else
                toolbar { ToolbarItem(placement: .principal) { Color.clear.frame(width: 1, height: 1).accessibilityHidden(true) } }
            #endif
        }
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

// From iOS 26 and macOS 26 the system draws what floats over a page as glass.
// Before them, the same bars and buttons are flat, in the page's own colours.
extension View {
    /// A bar over the foot of a page that scrolls under it, for a
    /// `SpectraBottomActionBar` and what is said beside it.
    @ViewBuilder
    func pageBottomBar<Bar: View>(@ViewBuilder content: () -> Bar) -> some View {
        if #available(iOS 26, macOS 26, *) {
            safeAreaBar(edge: .bottom, content: content)
        } else {
            safeAreaInset(edge: .bottom) {
                content().frame(maxWidth: .infinity).background(SpectraLayout.page)
            }
        }
    }

    /// A button that floats over a page: the accent's for what the page is
    /// there for, neutral with `prominent` false.
    @ViewBuilder
    func floatingButtonStyle(prominent: Bool = true) -> some View {
        if #available(iOS 26, macOS 26, *) {
            if prominent { buttonStyle(.glassProminent) } else { buttonStyle(.glass) }
        } else {
            buttonStyle(FlatFloatingButtonStyle(prominent: prominent))
        }
    }

    /// Floating buttons side by side, drawn as one glass.
    @ViewBuilder
    func floatingButtonGroup(spacing: CGFloat) -> some View {
        if #available(iOS 26, macOS 26, *) {
            GlassEffectContainer(spacing: spacing) { self }
        } else {
            self
        }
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

    /// Starts a list whose first section has no header right under what is
    /// above it, such as a search field, where an iPhone's list would keep a
    /// header's room. A Mac's form keeps none.
    func headerlessListTop() -> some View {
        #if os(macOS)
            self
        #else
            contentMargins(.top, SpectraLayout.screenTop, for: .scrollContent)
        #endif
    }

    /// What can be done with a row, swiped from its end. A mouse cannot swipe,
    /// so a Mac has the same in the row's menu, wherever in the row the click
    /// lands.
    func rowSwipeActions<Actions: View>(@ViewBuilder content: () -> Actions) -> some View {
        #if os(macOS)
            padding(.vertical, SpectraLayout.formRowInset).contentShape(Rectangle())
                .swipeActions(content: content).contextMenu(menuItems: content)
                .padding(.vertical, -SpectraLayout.formRowInset)
        #else
            swipeActions(content: content)
        #endif
    }

    /// A menu picker at the end of a row whose text already names it. A Mac
    /// would write the picker's own label beside that text, and before
    /// macOS 26 spread the menu over the rest of the row and draw a tinted
    /// one's choice in white, which a light page does not show.
    func rowMenuPickerStyle() -> some View {
        #if os(macOS)
            labelsHidden().pickerStyle(.menu).fixedSize()
        #else
            labelsHidden().pickerStyle(.menu).tint(.secondary)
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

/// A floating button before there is glass to draw it in: a flat capsule, the
/// accent's or a card's colour. One style draws both, so that two side by side
/// are the same size.
private struct FlatFloatingButtonStyle: ButtonStyle {
    let prominent: Bool
    @Environment(\.isEnabled) private var isEnabled
    @Environment(\.controlSize) private var controlSize

    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .foregroundStyle(isEnabled ? (prominent ? Color.white : .primary) : .secondary)
            .padding(.horizontal, controlSize == .large ? SpectraLayout.Space.l : SpectraLayout.Space.m)
            .padding(.vertical, Self.verticalPadding)
            .frame(minHeight: controlSize == .large ? 50 : nil)
            .background(fill, in: .capsule)
            .contentShape(.capsule)
            .opacity(configuration.isPressed ? 0.6 : 1)
    }

    /// As tall as the glass button of each platform.
    private static var verticalPadding: CGFloat {
        #if os(macOS)
            SpectraLayout.Space.xs
        #else
            SpectraLayout.Space.s
        #endif
    }

    private var fill: AnyShapeStyle {
        guard prominent else { return AnyShapeStyle(SpectraLayout.card) }
        return isEnabled ? AnyShapeStyle(.tint) : AnyShapeStyle(Color.secondary.opacity(0.2))
    }
}

/// The symbols newer than iOS 17 and macOS 14, each with what stands in for
/// it: an image whose name the system does not know draws nothing.
enum SystemSymbol {
    static let wallet = since18("wallet.bifold", before: "wallet.pass")
    static let accessKeys = since18("key.2.on.ring", before: "key")
    static let paymentProof = since18("checkmark.seal.text.page", before: "text.badge.checkmark")
    static let reconnect = since18("arrow.trianglehead.2.clockwise", before: "arrow.triangle.2.circlepath")

    /// The bell of a button that carries a `badge`. Before iOS 26 and macOS 26
    /// a bar does not draw one, so the bell has the dot itself.
    static let badgedBell: String = {
        if #available(iOS 26, macOS 26, *) { return "bell" }
        return "bell.badge"
    }()

    private static func since18(_ name: String, before older: String) -> String {
        if #available(iOS 18, macOS 15, *) { return name }
        return older
    }
}
