import SpectraCore
import SwiftUI

/// An address made to look like one the user knows, held against it: both in
/// groups of four, the groups that differ marked. Core says which address
/// looks like which (`RecipientCheck.lookalike`, `HighRiskSendWarning.lookalike`).
struct LookalikeWarning: View {
    let destination: String
    let known: KnownAddress
    let chain: Chain
    /// Sends to the known address instead, where the recipient can still
    /// change.
    var use: (() -> Void)?

    var body: some View {
        let destination = displayAddress(chain: chain, address: destination)
        let known = displayAddress(chain: chain, address: known.address)
        DangerCard(title: self.known.lookalikeTitle, detail: AppLocalization.string("send.lookalike.detail")) {
            row(AppLocalization.string("send.lookalike.destination"), destination, comparedTo: known, mark: .red)
            row(self.known.holderText, known, comparedTo: destination, mark: .green)
            if let use {
                Button {
                    spectraHaptic(.light)
                    use()
                } label: {
                    Text(self.known.useTitle).font(.headline).multilineTextAlignment(.center)
                        .frame(maxWidth: .infinity).padding(.vertical, SpectraLayout.Space.s)
                }
                .buttonStyle(.borderedProminent)
            }
        }
    }

    private func row(_ name: String, _ address: String, comparedTo other: String, mark: Color) -> some View {
        VStack(alignment: .leading, spacing: SpectraLayout.Space.xs) {
            Text(name).font(.footnote.weight(.semibold)).foregroundStyle(.secondary)
            Text(comparedAddress(address, to: other, mark: mark)).font(.subheadline.monospaced())
                .fixedSize(horizontal: false, vertical: true)
        }
        .padding(SpectraLayout.Space.m).frame(maxWidth: .infinity, alignment: .leading)
        .spectraInsetFill()
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(Text(verbatim: "\(name), \(address)"))
    }
}

/// `address` in groups of four, each group that differs from `other`'s in the
/// same place bold and in `mark`.
func comparedAddress(_ address: String, to other: String, mark: Color) -> AttributedString {
    let groups = addressGroups(address)
    let differing = differingGroups(of: address, from: other)
    var text = AttributedString()
    for (index, group) in groups.enumerated() {
        if index > 0 { text += AttributedString(" ") }
        var part = AttributedString(group)
        let differs = differing.contains(index)
        part.swiftUI.foregroundColor = differs ? mark : .secondary
        if differs { part.swiftUI.font = .subheadline.monospaced().weight(.bold) }
        text += part
    }
    return text
}

/// Which of `address`'s groups are not `other`'s in the same place. A hex
/// address's letter case is its checksum, not its value.
func differingGroups(of address: String, from other: String) -> Set<Int> {
    let isHex = address.hasPrefix("0x")
    let folded = { (group: String) in isHex ? group.lowercased() : group }
    let others = addressGroups(other).map(folded)
    return Set(addressGroups(address).map(folded).enumerated().compactMap { index, group in
        others.indices.contains(index) && others[index] == group ? nil : index
    })
}
