import SpectraCore
import SwiftUI

/// One of an account's signer sets, opened to be edited.
struct EditedSignerSet: Identifiable {
    let id: Int
    let set: MultisigSignerChange
}

/// The signers and thresholds an account is to have, edited from those it
/// has. Core holds the set to the network's rules and builds the transaction;
/// the account's present signers review and sign it like any other, and until
/// enough of them have, nothing changes.
struct MultisigSignersView: View {
    let store: AppState
    let wallet: WalletState
    let rules: MultisigSignerRules
    let current: MultisigSignerChange
    /// Core's build of the change; the sheet closes once it stands.
    let build: @MainActor (MultisigSignerChange) async throws -> Void
    @Environment(\.dismiss) private var dismiss
    @State private var signers: [MultisigSignerWeight]
    @State private var threshold: UInt64
    @State private var highThreshold: UInt64
    @State private var error: String?
    @State private var isWorking = false
    @State private var isConfirmingRemoval = false

    init(
        store: AppState, wallet: WalletState, rules: MultisigSignerRules, current: MultisigSignerChange,
        build: @escaping @MainActor (MultisigSignerChange) async throws -> Void
    ) {
        self.store = store
        self.wallet = wallet
        self.rules = rules
        self.current = current
        self.build = build
        _signers = State(initialValue: current.signers)
        _threshold = State(initialValue: max(current.threshold, 1))
        _highThreshold = State(initialValue: max(current.highThreshold ?? current.threshold, 1))
    }

    private var change: MultisigSignerChange {
        MultisigSignerChange(
            permission: current.permission, signers: signers, threshold: threshold,
            highThreshold: rules.hasHighThreshold ? highThreshold : nil, expiresInSecs: nil)
    }

    var body: some View {
        SpectraForm {
            MultisigSignerSetSections(
                store: store, wallet: wallet, rules: rules, title: current.permission ?? AppLocalization.string("Signers"),
                signers: $signers, threshold: $threshold, highThreshold: $highThreshold)
            Section {
                Button(AppLocalization.string("Review Change")) { Task { await submit(change) } }
                    .disabled(isWorking || signers.isEmpty || change == unchanged)
                if rules.removable && !current.signers.isEmpty {
                    Button(AppLocalization.string("Remove All Signers"), role: .destructive) { isConfirmingRemoval = true }
                        .disabled(isWorking)
                }
            } footer: {
                Text(AppLocalization.string("A wrong address or a threshold the signers cannot meet locks the account for good. The present signers sign the change first; until enough of them have, nothing changes."))
            }
            if let error { WalletToolErrorSection(message: error) }
        }
        .navigationTitle(AppLocalization.string("Change Signers")).inlineNavigationTitle()
        .toolbar {
            ToolbarItem(placement: .cancellationAction) {
                Button(AppLocalization.string("Cancel")) { dismiss() }
            }
        }
        .confirmationDialog(
            AppLocalization.string("Remove All Signers"), isPresented: $isConfirmingRemoval, titleVisibility: .visible
        ) {
            Button(AppLocalization.string("Review Change"), role: .destructive) { Task { await submit(removal) } }
        } message: {
            Text(AppLocalization.string("The account goes back to its own key alone."))
        }
    }

    /// The set as it is, as the page would ask for it.
    private var unchanged: MultisigSignerChange {
        MultisigSignerChange(
            permission: current.permission, signers: current.signers, threshold: max(current.threshold, 1),
            highThreshold: rules.hasHighThreshold ? max(current.highThreshold ?? current.threshold, 1) : nil,
            expiresInSecs: nil)
    }

    private var removal: MultisigSignerChange {
        MultisigSignerChange(
            permission: current.permission, signers: [], threshold: 0, highThreshold: nil, expiresInSecs: nil)
    }

    private func submit(_ change: MultisigSignerChange) async {
        isWorking = true
        defer { isWorking = false }
        do {
            try await build(change)
            dismiss()
        } catch {
            self.error = userErrorMessage(error)
        }
    }
}

/// The signers of a set and its thresholds, being edited: an account's, or a
/// new one's.
struct MultisigSignerSetSections: View {
    let store: AppState
    /// The account, or the wallet deploying one.
    let wallet: WalletState
    let rules: MultisigSignerRules
    let title: String
    @Binding var signers: [MultisigSignerWeight]
    @Binding var threshold: UInt64
    @Binding var highThreshold: UInt64
    @State private var added = ""
    @State private var ownWallets: [OwnWalletRecipient] = []

    private var isWeighted: Bool { rules.maxWeight > 1 }

    var body: some View {
        Section {
            ForEach(Array(signers.enumerated()), id: \.element.signer) { index, signer in
                row(signer, at: index)
            }
        } header: {
            Text(title)
        } footer: {
            Text(AppLocalization.format("Up to %lld signers", Int64(rules.maxSigners)))
        }
        Section(AppLocalization.string("Add a Signer")) {
            AddressEntryRow(
                title: AppLocalization.string("Signer's address"), text: $added, chain: wallet.chainId,
                contacts: store.addressBook.entries.filter { $0.chainId == wallet.chainId }, ownWallets: ownWallets)
                .task {
                    ownWallets = (try? await store.bridge.ready().ownWalletRecipients(
                        walletId: wallet.id, chain: wallet.chainId)) ?? []
                }
            Button(AppLocalization.string("Add")) {
                signers.append(MultisigSignerWeight(signer: added.trimmingCharacters(in: .whitespacesAndNewlines), weight: 1))
                added = ""
            }
            .disabled(!canAdd)
        }
        Section {
            threshold(isWeighted ? "Weight to pay" : "Signatures to pay", $threshold)
            if rules.hasHighThreshold {
                threshold(isWeighted ? "Weight to change signers" : "Signatures to change signers", $highThreshold)
            }
        }
    }

    private var canAdd: Bool {
        let address = added.trimmingCharacters(in: .whitespacesAndNewlines)
        return !address.isEmpty && signers.count < Int(rules.maxSigners) && !signers.contains { $0.signer == address }
    }

    private func row(_ signer: MultisigSignerWeight, at index: Int) -> some View {
        VStack(alignment: .leading, spacing: SpectraLayout.Space.s) {
            HStack(alignment: .firstTextBaseline) {
                Text(readableAddress(signer.signer, chain: wallet.chainId)).font(.footnote.monospaced())
                    .fixedSize(horizontal: false, vertical: true)
                Spacer()
                Button(AppLocalization.string("Remove"), systemImage: "minus.circle.fill", role: .destructive) {
                    signers.removeAll { $0.signer == signer.signer }
                }
                .labelStyle(.iconOnly)
                .buttonStyle(.borderless)
            }
            if let name = store.wallets.first(where: { $0.chainId == wallet.chainId && $0.address == signer.signer })?.name {
                Text(AppLocalization.format("On this device: %@", name)).font(.footnote).foregroundStyle(.secondary)
            }
            if isWeighted {
                weightRow(
                    "Weight",
                    Binding(get: { signer.weight }, set: { signers[index].weight = min(max($0, 1), rules.maxWeight) }))
            }
        }
    }

    /// A weight to type: the field takes what the title leaves of the line.
    private func weightRow(_ title: String, _ value: Binding<UInt64>, of total: UInt64? = nil) -> some View {
        HStack(spacing: SpectraLayout.Space.xs) {
            Text(AppLocalization.string(title)).layoutPriority(1).accessibilityHidden(true)
            TextField(AppLocalization.string(title), value: value, format: .number.grouping(.never), prompt: Text(verbatim: ""))
                .labelsHidden().keyboardType(.numberPad).multilineTextAlignment(.trailing).frame(minWidth: 44)
            if let total {
                Text(AppLocalization.format("of %lld", Int64(clamping: total))).foregroundStyle(.secondary).fixedSize()
            }
        }
    }

    /// A threshold: counted up where every signer is one signature, typed
    /// where signers weigh differently.
    @ViewBuilder private func threshold(_ title: String, _ value: Binding<UInt64>) -> some View {
        let total = signers.reduce(UInt64(0)) { $0.addingReportingOverflow($1.weight).partialValue }
        if isWeighted {
            weightRow(title, value, of: total)
        } else {
            LabeledContent(AppLocalization.string(title)) {
                Stepper(
                    AppLocalization.format("%lld of %lld", Int64(clamping: value.wrappedValue), Int64(clamping: total)),
                    value: value, in: 1...max(total, value.wrappedValue))
            }
        }
    }
}

/// What a session makes of the account's signers, as core decoded it from the
/// transaction: every signer's whole address, whether it stays, comes or goes,
/// the thresholds before and after, and what the account can no longer do.
struct MultisigChangeSections: View {
    let store: AppState
    let session: MultisigSession
    let change: MultisigPolicyChange

    var body: some View {
        ForEach(Array(change.permissions.enumerated()), id: \.offset) { _, permission in
            Section {
                LabeledContent(AppLocalization.string(isWeighted(permission) ? "Weight Needed" : "Signatures Needed")) {
                    Text(verbatim: transition(permission.thresholdBefore, permission.threshold))
                        .foregroundStyle(permission.thresholdBefore == permission.threshold ? .secondary : .primary)
                        .monospacedDigit()
                }
                ForEach(Array(permission.signers.enumerated()), id: \.offset) { _, signer in
                    row(signer, isWeighted: isWeighted(permission))
                }
            } header: {
                Text(verbatim: permission.name)
            }
        }
        if !change.warnings.isEmpty {
            Section {
                ForEach(Array(change.warnings.enumerated()), id: \.offset) { _, warning in
                    Label(warning.localizedText, systemImage: "exclamationmark.triangle").font(.callout)
                        .foregroundStyle(Color.spectraWarning)
                }
            }
        }
    }

    private func isWeighted(_ permission: MultisigPermissionChange) -> Bool {
        permission.signers.contains { $0.weight > 1 || $0.weightBefore > 1 }
    }

    /// A count before and after, once where it stays.
    private func transition(_ before: UInt64?, _ after: UInt64?) -> String {
        let text = { (count: UInt64?) in count.map(String.init) ?? AppLocalization.string("None") }
        return before == after ? text(after) : "\(text(before)) → \(text(after))"
    }

    private func row(_ signer: MultisigSignerWeightChange, isWeighted: Bool) -> some View {
        let (title, symbol, tint): (String, String, Color) =
            if signer.weightBefore == 0 {
                (AppLocalization.string("Added"), "plus.circle.fill", .green)
            } else if signer.weight == 0 {
                (AppLocalization.string("Removed"), "minus.circle.fill", .red)
            } else {
                (AppLocalization.string("Stays"), "circle.fill", .secondary)
            }
        return VStack(alignment: .leading, spacing: SpectraLayout.Space.xxs) {
            HStack {
                Label(title, systemImage: symbol).labelStyle(RowLineLabelStyle()).foregroundStyle(tint)
                if isWeighted {
                    Spacer()
                    Text(AppLocalization.format("Weight: %@", transition(signer.weightBefore, signer.weight)))
                        .foregroundStyle(.secondary).monospacedDigit()
                }
            }
            .font(.footnote)
            Text(readableAddress(signer.signer, chain: session.chain)).font(.footnote.monospaced())
                .fixedSize(horizontal: false, vertical: true).textSelection(.enabled)
            if let name = signer.walletId.flatMap({ id in store.wallets.first { $0.id == id }?.name }) {
                Text(AppLocalization.format("On this device: %@", name)).font(.footnote).foregroundStyle(.secondary)
            }
        }
    }
}
