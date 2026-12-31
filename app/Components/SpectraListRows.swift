import SwiftUI
import UniformTypeIdentifiers

/// The rows of a `SpectraList` section whose number the network or a log
/// decides. An iPhone's list builds a row when it comes into view. A Mac's
/// form builds all of them before it shows any, which takes seconds for
/// thousands, so there they are one row of the form that builds them as they
/// come into view, with the lines the form draws between rows of its own.
struct SpectraListRows<Data: RandomAccessCollection, ID: Hashable, Row: View>: View {
    private let data: Data
    private let id: KeyPath<Data.Element, ID>
    private let row: (Data.Element) -> Row

    init(_ data: Data, id: KeyPath<Data.Element, ID>, @ViewBuilder row: @escaping (Data.Element) -> Row) {
        self.data = data
        self.id = id
        self.row = row
    }

    var body: some View {
        #if os(macOS)
            // No row at all for no data: an empty one would be an empty card.
            if let first = data.first {
                LazyVStack(alignment: .leading, spacing: 0) {
                    ForEach(data, id: id) { element in
                        VStack(alignment: .leading, spacing: 0) {
                            if element[keyPath: id] != first[keyPath: id] {
                                Divider().padding(.vertical, SpectraLayout.formRowInset)
                            }
                            row(element)
                        }
                    }
                }
            }
        #else
            ForEach(data, id: id, content: row)
        #endif
    }
}

extension SpectraListRows where Data.Element: Identifiable, ID == Data.Element.ID {
    init(_ data: Data, @ViewBuilder row: @escaping (Data.Element) -> Row) {
        self.init(data, id: \.id, row: row)
    }
}

/// The rows of a `SpectraList` section that the user drags into another order,
/// which `move` hears of as `onMove`'s action does. An iPhone's list moves
/// them itself. A Mac's form moves none, so there a row is picked up as its id
/// and lands beside the row it is dropped on, on the side a line marks.
struct SpectraMovableRows<Element: Identifiable, Row: View>: View where Element.ID == String {
    private let rows: [Element]
    private let move: (IndexSet, Int) -> Void
    private let row: (Element) -> Row

    init(_ rows: [Element], move: @escaping (IndexSet, Int) -> Void, @ViewBuilder row: @escaping (Element) -> Row) {
        self.rows = rows
        self.move = move
        self.row = row
    }

    var body: some View {
        #if os(macOS)
            ForEach(rows) { element in
                row(element).modifier(MovableRow(id: element.id) { dragged, side in
                    guard let from = rows.firstIndex(where: { $0.id == dragged }),
                        let beside = rows.firstIndex(where: { $0.id == element.id })
                    else { return }
                    move([from], side == .top ? beside : beside + 1)
                })
            }
        #else
            ForEach(rows, content: row).onMove(perform: move)
        #endif
    }
}

#if os(macOS)
    /// A row that can be picked up, and that another can be dropped above or
    /// below. It reaches up to the lines around it, so that no drop falls
    /// between two rows.
    private struct MovableRow: ViewModifier {
        let id: String
        let land: @MainActor (_ dragged: String, _ side: VerticalEdge) -> Void
        @State private var height: CGFloat = 0
        /// The side a drag over the row would land on.
        @State private var landing: VerticalEdge?

        func body(content: Content) -> some View {
            content
                .padding(.vertical, SpectraLayout.formRowInset)
                .contentShape(Rectangle())
                .onGeometryChange(for: CGFloat.self) { $0.size.height } action: { height = $0 }
                .overlay(alignment: landing == .top ? .top : .bottom) {
                    if landing != nil { Capsule().fill(.tint).frame(height: 2) }
                }
                .draggable(id)
                .onDrop(of: [.utf8PlainText], delegate: RowDrop(height: height, landing: $landing, land: land))
                .padding(.vertical, -SpectraLayout.formRowInset)
        }
    }

    private struct RowDrop: DropDelegate {
        let height: CGFloat
        @Binding var landing: VerticalEdge?
        let land: @MainActor (String, VerticalEdge) -> Void

        private func side(_ info: DropInfo) -> VerticalEdge { info.location.y < height / 2 ? .top : .bottom }

        func dropUpdated(info: DropInfo) -> DropProposal? {
            landing = side(info)
            return DropProposal(operation: .move)
        }

        func dropExited(info: DropInfo) { landing = nil }

        func performDrop(info: DropInfo) -> Bool {
            landing = nil
            guard let dropped = info.itemProviders(for: [.utf8PlainText]).first else { return false }
            let side = side(info)
            _ = dropped.loadTransferable(type: String.self) { [land] text in
                guard let id = try? text.get() else { return }
                Task { @MainActor in land(id, side) }
            }
            return true
        }
    }
#endif
