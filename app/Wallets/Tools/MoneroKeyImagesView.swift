import SpectraCore
import SwiftUI

/// A view-only Monero wallet's key images, which the wallet holding the spend
/// key makes from the outputs this one found: they go out as a file and come
/// back as another. Core checks each key image against the output it names and
/// scans again; the sync below shows that scan.
struct MoneroKeyImagesView: View {
    let store: AppState
    let wallet: WalletState
    @State private var isChoosingFile = false
    @State private var saving: ExchangedFile?
    @State private var savedName: String?
    @State private var imported: MoneroKeyImageImport?
    @State private var error: String?
    @State private var isWorking = false
    @State private var imports = 0

    var body: some View {
        ScrollView(showsIndicators: false) {
            VStack(alignment: .leading, spacing: SpectraLayout.sectionSpacing) {
                VStack(alignment: .leading, spacing: SpectraLayout.Space.l) {
                    Text(AppLocalization.string("This wallet sees what it spent, and can send, once it has the key images of its outputs. Only the wallet that holds the spend key can make them."))
                        .font(.subheadline).foregroundStyle(.secondary)
                    ExchangeStep(
                        number: 1,
                        text: AppLocalization.string("Save this wallet's outputs and open the file on the device that holds the spend key: under Offline Signing in Spectra, or with import_outputs in monero-wallet-cli.")
                    ) {
                        Button(AppLocalization.string("Save Outputs")) { Task { await saveOutputs() } }
                            .spectraCardButton().disabled(isWorking)
                        SavedFileLabel(name: savedName).font(.footnote)
                    }
                    ExchangeStep(
                        number: 2,
                        text: AppLocalization.string("Open the key images it gives back (export_key_images in monero-wallet-cli). The wallet then scans again from its restore height.")
                    ) {
                        Button(AppLocalization.string("Choose Key Image File")) { isChoosingFile = true }
                            .buttonStyle(.borderedProminent).disabled(isWorking)
                    }
                    if isWorking { ProgressView().frame(maxWidth: .infinity) }
                    if let imported {
                        Label(
                            AppLocalization.format(
                                "Key images matched to this wallet's outputs: %1$lld of %2$lld.",
                                Int(imported.matched), Int(imported.inFile)),
                            systemImage: "checkmark.circle.fill"
                        ).font(.subheadline).foregroundStyle(.green)
                    }
                    if let error {
                        Label(error, systemImage: "exclamationmark.triangle.fill").font(.footnote).foregroundStyle(.red)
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
        .choosesExchangedFile(isPresented: $isChoosingFile) { result in
            switch result {
            case .success(let file): Task { await importFile(file) }
            case .failure(let failure): error = failure.localizedDescription
            }
        }
        .savesExchangedFile($saving) { result in
            switch result {
            case .success(let url): savedName = url.lastPathComponent
            case .failure(let failure): error = failure.localizedDescription
            }
        }
    }

    private func saveOutputs() async {
        savedName = nil
        await work {
            saving = ExchangedFile(
                name: "outputs", bytes: try await store.bridge.ready().exportMoneroOutputs(walletId: wallet.id))
        }
    }

    private func importFile(_ file: ExchangedFile) async {
        imported = nil
        await work {
            imported = try await store.bridge.ready().importMoneroKeyImages(walletId: wallet.id, file: file.bytes)
            imports += 1
        }
    }

    private func work(_ body: () async throws -> Void) async {
        isWorking = true
        defer { isWorking = false }
        error = nil
        do { try await body() } catch { self.error = userErrorMessage(error) }
    }
}
