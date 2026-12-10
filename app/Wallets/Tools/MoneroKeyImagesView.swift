import SpectraCore
import SwiftUI
import UniformTypeIdentifiers

/// A view-only Monero wallet's key images, imported from the file the
/// wallet holding the spend key exports. Core checks each against the
/// output it names and scans again; the sync below shows that scan.
struct MoneroKeyImagesView: View {
    let store: AppState
    let wallet: WalletState
    @State private var isChoosingFile = false
    @State private var imported: MoneroKeyImageImport?
    @State private var error: String?
    @State private var isWorking = false
    @State private var imports = 0

    var body: some View {
        ScrollView(showsIndicators: false) {
            VStack(alignment: .leading, spacing: SpectraLayout.Space.m) {
                VStack(alignment: .leading, spacing: SpectraLayout.Space.m) {
                    Text(AppLocalization.string("A view-only wallet does not see what it spends. Export the key images from the wallet that holds the spend key (export_key_images in monero-wallet-cli) and choose the file here; the wallet then scans again from its restore height."))
                        .font(.subheadline).foregroundStyle(.secondary)
                    Button {
                        isChoosingFile = true
                    } label: {
                        HStack {
                            Text(AppLocalization.string("Choose Key Image File"))
                            if isWorking { ProgressView() }
                        }
                    }
                    .buttonStyle(.glassProminent).disabled(isWorking)
                    if let imported {
                        Label(
                            AppLocalization.format(
                                "Key images matched to this wallet's outputs: %1$lld of %2$lld.",
                                Int(imported.matched), Int(imported.inFile)),
                            systemImage: "checkmark.circle.fill"
                        ).font(.subheadline).foregroundStyle(.green)
                    }
                    if let error {
                        Label(error, systemImage: "exclamationmark.triangle.fill").font(.caption).foregroundStyle(.red)
                    }
                }
                .padding(SpectraLayout.cardPadding)
                .frame(maxWidth: .infinity, alignment: .leading)
                .spectraCardFill()
                // Drawn again after an import, which starts the scan over.
                MoneroSyncView(store: store, walletId: wallet.id)
                    .id(imports)
            }.spectraScreenPadding()
        }
        .background(SpectraBackdrop().ignoresSafeArea())
        .navigationTitle(WalletAction.importKeyImages.title).inlineNavigationTitle()
        .clearNavigationBar()
        .fileImporter(isPresented: $isChoosingFile, allowedContentTypes: [.data]) { result in
            switch result {
            case .success(let url): Task { await importFile(url) }
            case .failure(let failure): error = failure.localizedDescription
            }
        }
    }

    private func importFile(_ url: URL) async {
        isWorking = true
        defer { isWorking = false }
        error = nil
        imported = nil
        let scoped = url.startAccessingSecurityScopedResource()
        defer { if scoped { url.stopAccessingSecurityScopedResource() } }
        do {
            let file = try Data(contentsOf: url)
            imported = try await store.bridge.ready().importMoneroKeyImages(walletId: wallet.id, file: file)
            imports += 1
        } catch {
            self.error = userErrorMessage(error)
        }
    }
}
