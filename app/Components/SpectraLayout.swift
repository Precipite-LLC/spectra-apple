import SwiftUI

/// Shared layout and surface tokens. [docs/IOS-UI.md](../../docs/IOS-UI.md)
/// is the authority for every value here; this file is where the document is
/// spelled in Swift, so a screen never restates a number the document owns.
enum SpectraLayout {
    /// The spacing scale. Every padding, stack spacing and spacer minimum in a
    /// view is one of these steps; the named layout values below are steps too.
    enum Space {
        /// Between two lines of one text pair (title over subtitle).
        static let xxs: CGFloat = 2
        static let xs: CGFloat = 4
        static let s: CGFloat = 8
        static let m: CGFloat = 12
        static let l: CGFloat = 16
        static let xl: CGFloat = 24
    }

    /// A grouped `Form`'s own inset, so a card and a form's section share
    /// their edges from one page to the next.
    static let screenHorizontal: CGFloat = 20
    static let screenTop: CGFloat = Space.s
    static let screenBottom: CGFloat = Space.l
    static let sectionSpacing: CGFloat = Space.l
    static let cardPadding: CGFloat = Space.l
    static let rowHorizontal: CGFloat = Space.l
    static let rowVertical: CGFloat = Space.s
    /// A `Form` row's height, which every row of a card shares.
    static let rowMinHeight: CGFloat = 52
    /// The column a row's symbol is centered in, so titles line up whatever
    /// the symbols' own widths.
    static let rowIconWidth: CGFloat = 28
    /// Where a row divider starts: the row inset, a badge and the gap after
    /// it, so the line runs under the text rather than the badge.
    static let rowDividerInset: CGFloat = rowHorizontal + Badge.row + Space.m
    /// The same for a row that leads with a symbol.
    static let iconDividerInset: CGFloat = rowHorizontal + rowIconWidth + Space.m

    /// Coin and chain badges, in three sizes.
    enum Badge {
        /// Beside a line of text.
        static let inline: CGFloat = 24
        /// At the head of a row.
        static let row: CGFloat = 40
        /// At the head of a page.
        static let hero: CGFloat = 56
    }
    /// The widest a page's column of cards grows. A phone never reaches it; a
    /// Mac window dragged wide keeps its cards a readable width, centered.
    static let pageMaxWidth: CGFloat = 720

    /// Corner radii. Three steps, named for the surface: a surface nested
    /// inside another takes the next step down. A card's is that of the
    /// platform's own `Form` section, which iOS 26 and macOS 26 made rounder.
    enum Radius {
        /// Cards of every kind: tab and hero cards, detail cards, row cards
        /// and inline notice banners.
        static let card = step(phone: 26, before26: 10, mac: 12, before26: 6)
        /// Surfaces inside a card: inputs, address blocks, chips and pills.
        static let inner = step(phone: 14, before26: 8, mac: 8, before26: 5)
        /// Dense controls, icon backplates and single-character slots.
        static let control = step(phone: 10, before26: 6, mac: 6, before26: 4)

        private static func step(
            phone: CGFloat, before26 olderPhone: CGFloat, mac: CGFloat, before26 olderMac: CGFloat
        ) -> CGFloat {
            #if os(macOS)
                if #available(macOS 26, *) { mac } else { olderMac }
            #else
                if #available(iOS 26, *) { phone } else { olderPhone }
            #endif
        }
    }

    /// What a page and its cards are drawn on: the two colours a grouped
    /// `Form` uses, so a page of cards and a page of settings are one design.
    /// Glass is for what floats over them — bars, and the buttons in bars.
    #if os(macOS)
        static let page = Color(nsColor: .windowBackgroundColor)
        static let card: Color = .primary.opacity(0.05)
        /// The room such a `Form` keeps between a row's edge and its content.
        static let formRowInset: CGFloat = 10
    #else
        static let page = Color(uiColor: .systemGroupedBackground)
        static let card = Color(uiColor: .secondarySystemGroupedBackground)
    #endif

    /// The flat fill of a surface inside a card — an input, an address
    /// block, a chip, a tile, an icon backplate.
    static let insetFill: Color = .primary.opacity(0.06)

    /// The hairline drawn inside every coin and chain badge, along its disc
    /// or tile. Black on a light page and white on a dark one, it keeps the
    /// edge of a white or near-black badge on either.
    static let badgeEdge: Color = .primary.opacity(0.08)
    static let badgeEdgeWidth: CGFloat = 0.5
}

/// Semantic colours that must not follow the theme. The theme colour is the
/// asset catalog's AccentColor, written `.tint` or `Color.accentColor`; a
/// warning has to read as a warning whatever that colour is, so it is fixed
/// here. Declared on `ShapeStyle` so `.spectraWarning` works both where a
/// `Color` and where any shape style is expected.
extension ShapeStyle where Self == Color {
    /// Pending, in-progress and incomplete states, and warnings: amber, dark
    /// enough to read on a light card and never the theme's orange.
    static var spectraWarning: Color { Color(.warning) }
}

/// `text` with a zero-width space after every character, for display only.
/// Text hyphenates an unbroken run to wrap it, and a hyphen inside a hash,
/// payload or address reads as part of it (a TON address can hold a real
/// one); with a break allowed everywhere, lines wrap at the edge without one.
/// Copying must go through the original string.
func breakableAnywhere(_ text: String) -> String {
    text.map(String.init).joined(separator: "\u{200B}")
}

extension View {
    /// The screen inset every scrolling page uses, top-level tab or detail.
    func spectraScreenPadding() -> some View {
        padding(.horizontal, SpectraLayout.screenHorizontal)
            .padding(.top, SpectraLayout.screenTop)
            .padding(.bottom, SpectraLayout.screenBottom)
            .frame(maxWidth: SpectraLayout.pageMaxWidth)
            .frame(maxWidth: .infinity)
    }

    func spectraNumericTextLayout(minimumScaleFactor: CGFloat = 0.62) -> some View {
        lineLimit(1).minimumScaleFactor(minimumScaleFactor).allowsTightening(true)
    }

    /// A card on the page. It always has the card radius: a smaller one
    /// would mean a surface inside a card, which takes `spectraInsetFill`.
    func spectraCardFill() -> some View {
        background(SpectraLayout.card, in: .rect(cornerRadius: SpectraLayout.Radius.card))
    }

    /// A notice on the page, tinted with what it says: red for a failure,
    /// `.spectraWarning` for a warning.
    func spectraNoticeFill(_ tint: Color) -> some View {
        background(tint.opacity(0.12), in: .rect(cornerRadius: SpectraLayout.Radius.card))
    }

    /// A button inside a card: a flat capsule, neutral unless `tint` says
    /// what it does. Glass casts a shadow and an edge that belong over
    /// content, on a bar.
    func spectraCardButton(tint: Color = .primary) -> some View {
        buttonStyle(SpectraCardButtonStyle(tint: tint))
    }

    /// The one action a scrolling page is there for, under the card it acts
    /// on and as wide. A flow's is in its `SpectraBottomActionBar`.
    func spectraPrimaryButton() -> some View {
        font(.headline).buttonStyle(SpectraPrimaryButtonStyle()).buttonBorderShape(.capsule).controlSize(.large)
    }

    /// A surface inside a card. See `SpectraLayout.insetFill`.
    func spectraInsetFill(cornerRadius: CGFloat = SpectraLayout.Radius.inner) -> some View {
        background(SpectraLayout.insetFill, in: RoundedRectangle(cornerRadius: cornerRadius, style: .continuous))
    }

    /// A selectable surface inside a card: the inset fill, or an opaque
    /// accent fill when selected. The selected label is white text, so the
    /// fill behind it has to stay opaque to keep the label legible.
    @ViewBuilder
    func spectraSelectableFill(isSelected: Bool, cornerRadius: CGFloat) -> some View {
        if isSelected {
            background(RoundedRectangle(cornerRadius: cornerRadius, style: .continuous).fill(Color.accentColor))
        } else {
            spectraInsetFill(cornerRadius: cornerRadius)
        }
    }

    /// The inset and minimum height of a row in a `SpectraRowGroup`. Applied
    /// inside a row's button label, so the whole row is the tap target.
    func spectraRowPadding() -> some View {
        padding(.horizontal, SpectraLayout.rowHorizontal)
            .padding(.vertical, SpectraLayout.rowVertical)
            .frame(maxWidth: .infinity, minHeight: SpectraLayout.rowMinHeight, alignment: .leading)
            .contentShape(Rectangle())
    }
}

/// The system's prominent button, as wide as what holds it.
private struct SpectraPrimaryButtonStyle: PrimitiveButtonStyle {
    func makeBody(configuration: Configuration) -> some View {
        Button(role: configuration.role) {
            configuration.trigger()
        } label: {
            configuration.label.frame(maxWidth: .infinity)
        }
        .buttonStyle(.borderedProminent)
    }
}

/// The capsule `spectraCardButton` draws, in the inset fill every other
/// surface inside a card has.
private struct SpectraCardButtonStyle: ButtonStyle {
    let tint: Color
    @Environment(\.isEnabled) private var isEnabled

    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .foregroundStyle(tint)
            .padding(.horizontal, SpectraLayout.Space.m).padding(.vertical, SpectraLayout.Space.s)
            .background(tint.opacity(0.08), in: .capsule)
            .contentShape(.capsule)
            .opacity(isEnabled ? (configuration.isPressed ? 0.6 : 1) : 0.4)
    }
}
