import SpectraCore
import SwiftUI

/// The device that holds a Monero wallet's spend key, answering its view-only
/// copy on another: it signs the transaction that copy built, and makes the
/// key images of the outputs it found. Core reads each file with the wallet's
/// own keys and no network; what it says of a transaction is all there is to
/// check it by.
struct MoneroOfflineSigningView: View {
    let store: AppState
    let wallet: WalletState
    @State private var signing: MoneroOfflineSigningState
    @State private var isChoosingFile = false

    init(store: AppState, wallet: WalletState, signing: MoneroOfflineSigningState = MoneroOfflineSigningState()) {
        self.store = store
        self.wallet = wallet
        _signing = State(initialValue: signing)
    }

    private var needsPassword: Bool { wallet.signing.requiresPassword }

    var body: some View {
        SpectraForm {
            Picker(AppLocalization.string("Offline Signing"), selection: $signing.job) {
                Text(AppLocalization.string("Transaction")).tag(MoneroOfflineSigningState.Job.transaction)
                Text(AppLocalization.string("Key Images")).tag(MoneroOfflineSigningState.Job.keyImages)
            }
            .labelsHidden().pickerStyle(.segmented).listRowBackground(Color.clear).disabled(signing.isWorking)
            fileSection
            if let review = signing.review {
                MoneroOfflineReviewSections(chain: wallet.chainId, review: review)
                if signing.awaitsKeys {
                    Section {
                        Label(
                            AppLocalization.string("Compare every address and amount with what you meant to pay. This is the only place to check them: the other device cannot see whom a signed file pays."),
                            systemImage: "exclamationmark.triangle"
                        ).font(.callout)
                    }
                }
            }
            if signing.awaitsKeys { signingSection }
            if let signed = signing.signed {
                MoneroOfflineSignedSections(signed: signed, savedName: signing.savedName, save: signing.saveSigned)
            }
            if let error = signing.error { WalletToolErrorSection(message: error) }
        }
        .navigationTitle(WalletAction.signOffline.title).inlineNavigationTitle()
        .onDisappear { signing.password = "" }
        .choosesExchangedFile(isPresented: $isChoosingFile) { result in
            switch result {
            case .success(let file):
                Task {
                    await signing.open(file) {
                        try await store.bridge.ready().reviewMoneroUnsigned(walletId: wallet.id, file: $0)
                    }
                }
            case .failure(let failure): signing.error = failure.localizedDescription
            }
        }
        .savesExchangedFile($signing.saving) { result in
            switch result {
            case .success(let url): signing.savedName = url.lastPathComponent
            case .failure(let failure): signing.error = failure.localizedDescription
            }
        }
    }

    private var fileSection: some View {
        Section {
            if let file = signing.file {
                Label { Text(verbatim: file.name) } icon: { Image(systemName: "doc") }
            }
            Button {
                isChoosingFile = true
            } label: {
                HStack {
                    Text(AppLocalization.string(
                        signing.file != nil ? "Choose Another File"
                            : signing.job == .transaction ? "Choose Unsigned Transaction" : "Choose Outputs File"))
                    if signing.isWorking { Spacer(); ProgressView() }
                }
            }.disabled(signing.isWorking)
        } footer: {
            if signing.file == nil {
                Text(AppLocalization.string(
                    signing.job == .transaction
                        ? "The unsigned transaction this wallet's view-only copy saved on another device, in Spectra or with monero-wallet-cli. Reading and signing it needs no network."
                        : "The outputs this wallet's view-only copy saved on another device, in Spectra or with export_outputs in monero-wallet-cli. Their key images tell that copy what is spent."))
            }
        }
    }

    private var signingSection: some View {
        Section {
            if needsPassword {
                SecureField(AppLocalization.string("Wallet Password"), text: $signing.password)
                    .textInputAutocapitalization(.never).autocorrectionDisabled().privacySensitive()
            }
            Button(AppLocalization.string(signing.job == .transaction ? "Sign Transaction" : "Make Key Images")) {
                Task { await answer() }
            }.disabled(signing.isWorking || (needsPassword && signing.password.isEmpty))
            SavedFileLabel(name: signing.savedName)
        }
    }

    private func answer() async {
        let password = needsPassword ? signing.password : nil
        await signing.answer(
            authenticate: {
                await store.authenticate(
                    .send, reason: AppLocalization.format("Authenticate to sign from %@", wallet.name))
            },
            sign: {
                try await store.bridge.ready().signMoneroUnsigned(
                    walletId: wallet.id, file: $0, reviewDigest: $1, password: password)
            },
            keyImages: {
                try await store.bridge.ready().exportMoneroKeyImages(
                    walletId: wallet.id, outputs: $0, password: password)
            })
    }
}

/// What an unsigned file asks this wallet to sign, whole: every address in
/// full, since only this device can tell whom a signature pays.
struct MoneroOfflineReviewSections: View {
    let chain: Chain
    let review: MoneroOfflineReview

    var body: some View {
        ForEach(Array(review.transactions.enumerated()), id: \.offset) { index, transaction in
            Section {
                ForEach(Array(transaction.payments.enumerated()), id: \.offset) { _, payment in
                    VStack(alignment: .leading, spacing: SpectraLayout.Space.xs) {
                        Text(verbatim: amount(payment.amount)).font(.headline)
                        Text(readableAddress(payment.address, chain: chain)).font(.footnote.monospaced())
                            .fixedSize(horizontal: false, vertical: true)
                            .accessibilityLabel(Text(verbatim: payment.address))
                    }
                }
                LabeledContent(AppLocalization.string("Network Fee"), value: amount(transaction.fee))
                LabeledContent(AppLocalization.string("Returned as Change"), value: amount(transaction.change))
                if transaction.account != 0 {
                    LabeledContent(AppLocalization.string("Account"), value: "\(transaction.account)")
                }
            } header: {
                Text(review.transactions.count == 1
                    ? AppLocalization.string("Pays")
                    : AppLocalization.format(
                        "Transaction %lld of %lld", Int64(index + 1), Int64(review.transactions.count)))
            }
        }
    }

    private func amount(_ amount: String) -> String {
        AmountPresentation.exactAmount(amount, symbol: chain.coinSymbol)
    }
}

/// The signed file, and the keys that prove what it pays, which nothing keeps.
struct MoneroOfflineSignedSections: View {
    let signed: MoneroOfflineSigned
    let savedName: String?
    let save: () -> Void

    var body: some View {
        Section {
            Label(AppLocalization.string("Signed"), systemImage: "checkmark.seal.fill").foregroundStyle(.green)
            Button(AppLocalization.string("Save Signed Transaction"), action: save)
            SavedFileLabel(name: savedName)
        } footer: {
            Text(AppLocalization.string("Open the file on the device that built the transaction, which submits it."))
        }
        ForEach(Array(signed.transactions.enumerated()), id: \.offset) { _, transaction in
            Section {
                TransactionHashRow(hash: transaction.txid)
                VStack(alignment: .leading, spacing: SpectraLayout.Space.s) {
                    Text(AppLocalization.string("Transaction Key"))
                        .font(.footnote.weight(.semibold)).foregroundStyle(.secondary)
                    CopyButton(value: transaction.txKey, padded: false) {
                        Text(verbatim: breakableAnywhere(transaction.txKey)).font(.footnote.monospaced())
                            .foregroundStyle(Color.primary)
                    }
                }
            } footer: {
                Text(AppLocalization.string("The transaction key proves whom this transaction paid. Spectra does not keep it: copy it now if you may need the proof."))
            }
        }
    }
}
