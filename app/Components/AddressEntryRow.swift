import SpectraCore
import SwiftUI

/// An address typed, pasted, scanned or picked from the address book: the
/// field every page that asks for a recipient uses — the send composer, a
/// wallet tool's sheet, a contact — so each takes the clipboard, a QR code
/// and a contact alike. The send composer's contacts menu also lists the
/// user's other wallets on `chain`, in a section of their own over the
/// contacts. A scanned code is read by core against `chain`, so a
/// payment URI yields its address and a code for another network is refused
/// rather than pasted in.
///
/// The field takes the whole width, and Paste, Scan and Contacts sit on a
/// line of their own under it, capsules of one height: a button that cannot
/// be used here — no camera, nothing to pick on `chain` — is dimmed rather
/// than gone, so the row keeps its shape. Paste is the system
/// control, which reads the clipboard without iOS asking leave to paste and
/// draws itself filled in the accent whatever style it is given; Scan and
/// Contacts are glass beside it, as a secondary action sits beside a primary
/// one. On a card the field is boxed and the buttons sit under the box; in a
/// `Form` row the row is the box. The buttons are styled, so a list row does
/// not fire them all at once.
struct AddressEntryRow: View {
    let title: String
    @Binding var text: String
    let chain: Chain
    /// Saved recipients on `chain`, where the page offers them: none saved
    /// dims the contacts menu, and `nil` — a contact's own address — leaves
    /// it out.
    var contacts: [AddressBookEntry]? = nil
    /// The user's other wallets on `chain`, each at the address core gave it,
    /// where the page offers them beside the contacts.
    var ownWallets: [OwnWalletRecipient] = []
    /// Reads a scanned code into the address it names. The default reads the
    /// address alone; the send composer reads the whole payment request. One
    /// that throws `CancellationError` read a code for a form since changed,
    /// and the field stays as it is.
    var readScan: (@MainActor (String) async throws -> String)? = nil
    /// Draws the field's own box, for a card; a `Form` row needs none.
    var isOnCard = false
    @State private var isFocused = false
    @State private var isScanning = false
    @State private var scanProblem: String?

    var body: some View {
        VStack(alignment: .leading, spacing: SpectraLayout.Space.s) {
            if isOnCard {
                field
                    .padding(SpectraLayout.Space.m)
                    .frame(minHeight: 44)
                    .spectraInputFieldStyle()
            } else {
                field
            }
            // One line while the buttons fit beside each other, a column at
            // the largest text sizes.
            ViewThatFits(in: .horizontal) {
                HStack(spacing: SpectraLayout.Space.s) { buttons }
                VStack(alignment: .leading, spacing: SpectraLayout.Space.s) { buttons }
            }
            .labelStyle(.titleAndIcon)
            .buttonStyle(.glass)
            .buttonBorderShape(.capsule)
        }
        .pageSheet(isPresented: $isScanning) {
            SendQRScannerSheet { payload in
                Task { await read(payload) }
            }
        }
        .alert(AppLocalization.string("Scan QR Code"), isPresented: .isPresent($scanProblem)) {
            Button(AppLocalization.string("OK"), role: .cancel) {}
        } message: {
            if let scanProblem { Text(verbatim: scanProblem) }
        }
    }

    private func read(_ payload: String) async {
        do {
            if let readScan {
                text = try await readScan(payload)
            } else {
                text = try readScannedAddress(chain: chain, payload: payload)
            }
        } catch is CancellationError {
            // The form has moved on from what the code was read for.
        } catch {
            scanProblem = userErrorMessage(error)
        }
    }

    /// No maximum line count: a long address remains visible at every
    /// Dynamic Type size instead of scrolling inside a small field.
    private var field: some View {
        AddressInput(text: $text, isFocused: $isFocused, prompt: title)
            .onChange(of: text) { _, address in
                // A multi-line field takes Return as a newline; here it
                // means done, and no address holds one.
                guard address.contains(where: \.isNewline) else { return }
                text = address.filter { !$0.isNewline }
                isFocused = false
            }
            // A text view's own width is its text's: empty, none.
            .frame(maxWidth: .infinity, alignment: .leading)
    }

    @ViewBuilder
    private var buttons: some View {
        // The system control reads the clipboard only on the user's tap,
        // so iOS does not ask permission to paste.
        PasteButton(payloadType: String.self) { pasted in
            guard let value = pasted.first else { return }
            text = value.trimmingCharacters(in: .whitespacesAndNewlines)
            isFocused = false
        }
        Button {
            if QRCodeScannerView.isAvailable {
                isFocused = false
                isScanning = true
            } else {
                scanProblem = AppLocalization.string(
                    "QR scanning is unavailable right now. Check camera permission and try again.")
            }
        } label: {
            Label(AppLocalization.string("Scan"), systemImage: "qrcode.viewfinder")
        }
        .disabled(!QRCodeScannerView.isSupported)
        .accessibilityLabel(AppLocalization.string("Scan QR Code"))
        if let contacts {
            Menu {
                if ownWallets.isEmpty {
                    ForEach(contacts) { recipient(name: $0.name, address: $0.address) }
                } else {
                    Section(AppLocalization.string("Your wallets")) {
                        ForEach(ownWallets, id: \.walletId) { recipient(name: $0.name, address: $0.address) }
                    }
                    if !contacts.isEmpty {
                        Section(AppLocalization.string("Contacts")) {
                            ForEach(contacts) { recipient(name: $0.name, address: $0.address) }
                        }
                    }
                }
            } label: {
                Label(AppLocalization.string("Contacts"), systemImage: "person.crop.circle")
            }
            .disabled(contacts.isEmpty && ownWallets.isEmpty)
        }
    }

    private func recipient(name: String, address: String) -> some View {
        Button {
            text = address
            isFocused = false
        } label: {
            // The list is this network's already; the address tells two
            // recipients of one name apart.
            Text(name)
            Text(verbatim: shortAddress(address))
        }
    }
}
