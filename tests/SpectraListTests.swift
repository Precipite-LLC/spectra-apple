import SwiftUI
import Testing

@testable import Spectra

#if os(macOS)
    import AppKit
#endif

/// A list page opens at once however long it is. On a Mac it is a form, which
/// moves no row itself and which a mouse cannot swipe, so its pins have ways
/// of their own to move and to go.
@MainActor
@Suite(.isolatedAppState, .serialized)
struct SpectraListTests: IsolatedAppStateSuite {
    private final class Built {
        var rows: Set<Int> = []
    }

    @Test func aLongSectionBuildsOnlyTheRowsInView() async throws {
        let built = Built()
        let window = try RenderWindow()
        defer { window.close() }
        window.show(
            SpectraList {
                Section {
                    SpectraListRows(0..<5_000, id: \.self) { index in
                        let _ = built.rows.insert(index)
                        Text(verbatim: "\(index)")
                    }
                }
            }
            .formStyle(.grouped))
        try await Task.sleep(for: .milliseconds(300))
        window.layout()
        #expect(built.rows.contains(0))
        #expect(built.rows.count < 200)
    }

    #if os(macOS)
        @Test func aPinLandsBesideTheOneItIsDroppedOn() async throws {
            let (state, pins) = try await pinnedState()
            let window = try RenderWindow()
            defer { window.close() }
            window.show(page(of: state))

            // Over the lower half of the third row, then the upper half of the first.
            #expect(try await drop(pins[0], onRow: 2, share: 0.8, in: window) == .move)
            try await expectPins([pins[1], pins[2], pins[0]] + pins[3...], in: state)
            #expect(try await drop(pins[0], onRow: 0, share: 0.2, in: window) == .move)
            try await expectPins(pins, in: state)

            // Text from elsewhere is no pin.
            _ = try await drop("not a pin", onRow: 2, share: 0.8, in: window)
            try await Task.sleep(for: .milliseconds(300))
            #expect(state.cachedDashboardPins.pinned.map(\.tokenId) == pins)
        }

        @Test func aRightClickAnywhereInAPinCanUnpinIt() async throws {
            let (state, pins) = try await pinnedState()
            let window = try RenderWindow()
            defer { window.close() }
            window.show(page(of: state))

            let row = try await rows(in: window)[1]
            let frame = row.convert(row.bounds, to: nil)
            for point in [
                CGPoint(x: frame.minX + 2, y: frame.minY + 2), CGPoint(x: frame.midX, y: frame.midY),
                CGPoint(x: frame.maxX - 2, y: frame.maxY - 2)
            ] {
                #expect(menu(at: point, in: window)?.items.map(\.title) == [AppLocalization.string("Unpin")])
            }
            menu(at: CGPoint(x: frame.midX, y: frame.midY), in: window)?.performActionForItem(at: 0)
            try await expectPins([pins[0]] + pins[2...], in: state)
        }

        private func pinnedState() async throws -> (AppState, [String]) {
            let state = makeState()
            await state.rebuildWalletDerivedStateFromCore()
            let pins = state.cachedDashboardPins.pinned.map(\.tokenId)
            try #require(pins.count > 2)
            return (state, pins)
        }

        private func page(of state: AppState) -> some View {
            NavigationStack { PinnedAssetsView(store: state) }.formStyle(.grouped)
        }

        /// The pins' rows where they now stand, the first on top: the views
        /// that take a drop.
        private func rows(in window: RenderWindow) async throws -> [NSView] {
            try await Task.sleep(for: .milliseconds(300))
            window.layout()
            let rows = window.views.filter { !$0.registeredDraggedTypes.isEmpty }
                .sorted { $0.convert($0.bounds, to: nil).maxY > $1.convert($1.bounds, to: nil).maxY }
            try #require(rows.count > 2)
            return rows
        }

        /// Lets `text` go over a row, `share` of the way down it, and answers
        /// what the row said it would do with it.
        private func drop(_ text: String, onRow index: Int, share: CGFloat, in window: RenderWindow) async throws -> NSDragOperation {
            let row = try await rows(in: window)[index]
            let frame = row.convert(row.bounds, to: nil)
            let drag = DraggedText(
                text, over: try #require(row.window), at: CGPoint(x: frame.midX, y: frame.maxY - frame.height * share))
            _ = row.draggingEntered(drag)
            let operation = row.draggingUpdated(drag)
            #expect(row.prepareForDragOperation(drag) && row.performDragOperation(drag))
            row.concludeDragOperation(drag)
            return operation
        }

        private func menu(at point: CGPoint, in window: RenderWindow) -> NSMenu? {
            let views = window.views
            guard let number = views.first?.window?.windowNumber,
                let click = NSEvent.mouseEvent(
                    with: .rightMouseDown, location: point, modifierFlags: [], timestamp: 0, windowNumber: number, context: nil,
                    eventNumber: 0, clickCount: 1, pressure: 1)
            else { return nil }
            return views.lazy.compactMap { $0.menu(for: click) }.first
        }

        /// A command reaches core and comes back on its own time.
        private func expectPins(_ pins: [String], in state: AppState) async throws {
            for _ in 0..<500 where state.cachedDashboardPins.pinned.map(\.tokenId) != pins {
                try await Task.sleep(for: .milliseconds(10))
            }
            #expect(state.cachedDashboardPins.pinned.map(\.tokenId) == pins)
        }
    #endif
}

#if os(macOS)
    /// Text dragged over a window, which a view hears of as it does of a real
    /// drag, with none on the screen.
    private final class DraggedText: NSObject, NSDraggingInfo {
        private let window: NSWindow
        private let point: NSPoint
        private let board = NSPasteboard.withUniqueName()

        init(_ text: String, over window: NSWindow, at point: NSPoint) {
            self.window = window
            self.point = point
            super.init()
            board.clearContents()
            board.setString(text, forType: .string)
        }

        var draggingDestinationWindow: NSWindow? { window }
        var draggingLocation: NSPoint { point }
        var draggingPasteboard: NSPasteboard { board }
        var draggingSourceOperationMask: NSDragOperation { [.copy, .move, .generic] }
        var draggedImageLocation: NSPoint { point }
        var draggedImage: NSImage? { nil }
        var draggingSource: Any? { nil }
        var draggingSequenceNumber: Int { 1 }
        var draggingFormation: NSDraggingFormation { get { .default } set {} }
        var animatesToDestination: Bool { get { false } set {} }
        var numberOfValidItemsForDrop: Int { get { 1 } set {} }
        var springLoadingHighlight: NSSpringLoadingHighlight { .none }

        func slideDraggedImage(to screenPoint: NSPoint) {}
        func resetSpringLoading() {}
        func enumerateDraggingItems(
            options: NSDraggingItemEnumerationOptions, for view: NSView?, classes: [AnyClass],
            searchOptions: [NSPasteboard.ReadingOptionKey: Any],
            using block: (NSDraggingItem, Int, UnsafeMutablePointer<ObjCBool>) -> Void
        ) {}
    }
#endif
