import SwiftUI

/// One card holding a list, one row per element, with inset dividers between
/// rows — the list the home and history tabs draw.
///
/// A list is rows in a card, never a card per row: a column of cards spends a
/// card's padding and gap on every row. Each row applies
/// `spectraRowPadding()` inside its own button label, so the padding is part
/// of the tap target.
///
/// The title stands over the card, with an optional trailing count. The
/// footer sits under the rows, inside the card: an empty state, a loading
/// row, or an action on the list as a whole. It draws its own divider when it
/// wants one.
struct SpectraRowGroup<Data: RandomAccessCollection, Row: View, Footer: View>: View
where Data.Element: Identifiable {
    var title: String? = nil
    /// Right of the title, such as a count.
    var trailing: String? = nil
    let data: Data
    /// Where a divider starts. The default runs it under the text of a row
    /// that leads with a badge.
    var dividerInset: CGFloat = SpectraLayout.rowDividerInset
    @ViewBuilder var footer: Footer
    @ViewBuilder let row: (Data.Element) -> Row

    var body: some View {
        VStack(alignment: .leading, spacing: SpectraLayout.Space.s) {
            if let title { SpectraSectionHeader(title: title, trailing: trailing) }
            card
        }
    }

    private var card: some View {
        VStack(spacing: 0) {
            if !data.isEmpty {
                // Lazy so a long list, such as Known Tokens, builds only the rows on screen.
                LazyVStack(spacing: 0) {
                    ForEach(Array(data.enumerated()), id: \.element.id) { index, element in
                        row(element)
                        if index < data.count - 1 {
                            Divider().padding(.leading, dividerInset)
                        }
                    }
                }
                .padding(.vertical, SpectraLayout.Space.xs)
            }
            footer
        }
        .frame(maxWidth: .infinity)
        .spectraCardFill()
    }
}

extension SpectraRowGroup where Footer == EmptyView {
    init(
        title: String? = nil, trailing: String? = nil, data: Data,
        dividerInset: CGFloat = SpectraLayout.rowDividerInset,
        @ViewBuilder row: @escaping (Data.Element) -> Row
    ) {
        self.init(
            title: title, trailing: trailing, data: data, dividerInset: dividerInset,
            footer: { EmptyView() }, row: row)
    }
}

/// One card of rows that are not one list — a form's fields, a few facts —
/// with the dividers of `SpectraRowGroup` between them. Each row applies
/// `spectraRowPadding()` itself, as a list's rows do.
struct SpectraCardRows<Content: View>: View {
    var dividerInset: CGFloat = SpectraLayout.rowHorizontal
    @ViewBuilder var content: Content

    var body: some View {
        VStack(spacing: 0) {
            if #available(iOS 18, macOS 15, *) {
                Group(subviews: content) { rows in
                    ForEach(rows) { row in
                        row
                        if row.id != rows.last?.id { divider }
                    }
                }
            } else {
                _VariadicView.Tree(DividedRows(divider: divider)) { content }
            }
        }
        .padding(.vertical, SpectraLayout.Space.xs)
        .frame(maxWidth: .infinity)
        .spectraCardFill()
    }

    private var divider: some View { Divider().padding(.leading, dividerInset) }
}

/// `Group(subviews:)` before iOS 18, which is when it became public.
private struct DividedRows<Line: View>: _VariadicView_MultiViewRoot {
    let divider: Line

    func body(children: _VariadicView.Children) -> some View {
        ForEach(children) { row in
            row
            if row.id != children.last?.id { divider }
        }
    }
}

/// The title over a card, outside it, as a grouped `Form` heads its sections.
struct SpectraSectionHeader: View {
    let title: String
    /// At the far end, such as a count.
    var trailing: String? = nil

    var body: some View {
        HStack(alignment: .firstTextBaseline, spacing: SpectraLayout.Space.s) {
            Text(title)
            Spacer(minLength: SpectraLayout.Space.s)
            if let trailing { Text(trailing).monospacedDigit() }
        }
        .font(.headline).foregroundStyle(.secondary)
        .padding(.horizontal, SpectraLayout.rowHorizontal)
        .padding(.top, SpectraLayout.Space.s)
        .accessibilityElement(children: .combine)
        .accessibilityAddTraits(.isHeader)
    }
}

/// The symbol a row leads with: one colour and one column on every page, so
/// that titles line up and the accent stays on what can be done.
struct SpectraRowIcon: View {
    let systemName: String
    var tint: Color = .secondary

    var body: some View {
        Image(systemName: systemName).font(.body.weight(.medium)).foregroundStyle(tint)
            .frame(width: SpectraLayout.rowIconWidth)
            .accessibilityHidden(true)
    }
}
