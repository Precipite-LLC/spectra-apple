import SpectraCore
import SwiftUI

/// The destination tag or memo a payment carries to a recipient that shares
/// its account, such as an exchange's deposit address. Offered where core's
/// `paymentMemoKinds(chain:)` names any; core checks the value and refuses a
/// send without one to an account that asks for it.
struct SendPaymentMemoField: View {
    let kinds: [PaymentMemoKind]
    @Binding var kind: PaymentMemoKind?
    @Binding var text: String
    /// The scanned code fixes the memo: it is read here, not edited.
    var isLocked = false

    private var selected: PaymentMemoKind { kind.flatMap { kinds.contains($0) ? $0 : nil } ?? kinds[0] }

    private var title: String {
        AppLocalization.string(kinds == [.destinationTag] ? "Destination Tag" : "Memo")
    }

    var body: some View {
        VStack(alignment: .leading, spacing: SpectraLayout.Space.s) {
            if kinds.count > 1 {
                Picker(AppLocalization.string("Memo"), selection: Binding(get: { selected }, set: { kind = $0 })) {
                    ForEach(kinds, id: \.self) { Text($0.localizedTitle).tag($0) }
                }
                .labelsHidden().pickerStyle(.segmented)
                .disabled(isLocked)
            }
            HStack(spacing: SpectraLayout.Space.m) {
                Text(title).layoutPriority(1)
                TextField(title, text: $text, prompt: Text(AppLocalization.string("Optional")).font(.body))
                    .labelsHidden()
                    .keyboardType(selected == .memoText || selected == .comment ? .default : .numberPad)
                    .textInputAutocapitalization(.never).autocorrectionDisabled().font(.body.monospaced())
                    .multilineTextAlignment(.trailing)
                    .disabled(isLocked)
            }
            .frame(minHeight: 44)
            Text(AppLocalization.string("An exchange or other shared account gives one to tell whose deposit it is. Leave it empty unless the recipient gave you one."))
                .font(.footnote).foregroundStyle(.secondary)
        }
        .onAppear { if kind != selected { kind = selected } }
        .onChange(of: kinds) { if kind != selected { kind = selected } }
    }
}

extension PaymentMemoKind {
    /// What the field is called on review and in the picker.
    var localizedTitle: String {
        switch self {
        case .destinationTag: AppLocalization.string("Destination Tag")
        case .memoText: AppLocalization.string("Text Memo")
        case .memoId: AppLocalization.string("ID Memo")
        case .comment: AppLocalization.string("Comment")
        }
    }
}

/// A reviewed transaction's destination tag or memo, exactly as core built it.
struct PaymentMemoRow: View {
    let memo: PaymentMemo

    var body: some View {
        LabeledContent(memo.kind.localizedTitle) {
            Text(verbatim: memo.value).font(.subheadline.monospaced()).textSelection(.enabled)
        }
    }
}
