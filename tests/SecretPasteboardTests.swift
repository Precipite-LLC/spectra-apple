import Testing

@testable import Spectra

#if os(macOS)
    import AppKit
#else
    import UIKit
#endif

@MainActor
struct SecretPasteboardTests {
    /// A copied phrase is on the pasteboard as plain text, so the setup
    /// page's paste button reads it back whole; on a Mac, in one item marked
    /// concealed and transient.
    @Test func aCopiedSecretReadsBackAsText() throws {
        #if os(macOS)
            let pasteboard = NSPasteboard(name: NSPasteboard.Name("spectra.tests.\(UUID())"))
            defer { pasteboard.releaseGlobally() }
            copySecretToPasteboard("legal winner thank year", pasteboard: pasteboard)
            #expect(pasteboard.string(forType: .string) == "legal winner thank year")
            // The same item says clipboard managers neither show nor keep it.
            let types = try #require(pasteboard.pasteboardItems?.first?.types)
            #expect(pasteboard.pasteboardItems?.count == 1)
            #expect(secretPasteboardMarkers.allSatisfy(types.contains))
        #else
            let pasteboard = try #require(UIPasteboard(name: UIPasteboard.Name("spectra.tests.\(UUID())"), create: true))
            defer { UIPasteboard.remove(withName: pasteboard.name) }
            copySecretToPasteboard("legal winner thank year", pasteboard: pasteboard)
            #expect(pasteboard.string == "legal winner thank year")
        #endif
    }
}
