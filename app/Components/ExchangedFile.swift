import SwiftUI
import UniformTypeIdentifiers

/// A file passed to a wallet on another device, or taken from one: bytes core
/// makes and reads, which Swift never looks into.
struct ExchangedFile: FileDocument {
    static let readableContentTypes: [UTType] = [.data]
    let name: String
    let bytes: Data

    init(name: String, bytes: Data) {
        self.name = name
        self.bytes = bytes
    }

    /// The file at `url`, which the person chose.
    init(chosen url: URL) throws {
        let scoped = url.startAccessingSecurityScopedResource()
        defer { if scoped { url.stopAccessingSecurityScopedResource() } }
        self.init(name: url.lastPathComponent, bytes: try Data(contentsOf: url))
    }

    init(configuration: ReadConfiguration) throws {
        guard let bytes = configuration.file.regularFileContents else { throw CocoaError(.fileReadCorruptFile) }
        self.init(name: configuration.file.filename ?? "", bytes: bytes)
    }

    func fileWrapper(configuration: WriteConfiguration) throws -> FileWrapper {
        FileWrapper(regularFileWithContents: bytes)
    }
}

extension View {
    /// Asks where to save `file` once there is one; it is let go when the
    /// question is answered. `completion` hears where it went, or why it could
    /// not be saved.
    func savesExchangedFile(
        _ file: Binding<ExchangedFile?>, completion: @escaping (Result<URL, any Error>) -> Void
    ) -> some View {
        fileExporter(
            isPresented: Binding(get: { file.wrappedValue != nil }, set: { if !$0 { file.wrappedValue = nil } }),
            document: file.wrappedValue, contentType: .data, defaultFilename: file.wrappedValue?.name,
            onCompletion: completion)
    }

    /// Asks for a file, and reads the one chosen.
    func choosesExchangedFile(
        isPresented: Binding<Bool>, completion: @escaping (Result<ExchangedFile, any Error>) -> Void
    ) -> some View {
        fileImporter(isPresented: isPresented, allowedContentTypes: [.data]) { result in
            completion(result.flatMap { url in Result { try ExchangedFile(chosen: url) } })
        }
    }
}

/// Where a file was saved, beside the button that saved it; nothing before.
struct SavedFileLabel: View {
    let name: String?

    var body: some View {
        if let name {
            Label(AppLocalization.format("Saved as %@", name), systemImage: "checkmark.circle.fill")
                .foregroundStyle(.green)
        }
    }
}

/// One step of an exchange of files between two devices: its number, what to
/// do, and the button that does this device's part, where it has one.
struct ExchangeStep<Action: View>: View {
    let number: Int
    let text: String
    @ViewBuilder var action: Action

    var body: some View {
        HStack(alignment: .firstTextBaseline, spacing: SpectraLayout.Space.m) {
            Image(systemName: "\(number).circle.fill").font(.headline).foregroundStyle(.tint)
            VStack(alignment: .leading, spacing: SpectraLayout.Space.s) {
                Text(text).font(.subheadline).fixedSize(horizontal: false, vertical: true)
                action
            }
            .frame(maxWidth: .infinity, alignment: .leading)
        }
    }
}

extension ExchangeStep where Action == EmptyView {
    init(number: Int, text: String) {
        self.init(number: number, text: text) { EmptyView() }
    }
}
