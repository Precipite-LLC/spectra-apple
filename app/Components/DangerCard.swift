import SwiftUI

/// The red card that stands before what takes a user's funds: a secret about
/// to be shown or typed, an address made to look like another, an account
/// other people control. A title, a sentence, and under them whatever the page
/// adds.
struct DangerCard<More: View>: View {
    let title: String
    let detail: String
    @ViewBuilder var more: More

    var body: some View {
        VStack(alignment: .leading, spacing: SpectraLayout.Space.m) {
            HStack(alignment: .top, spacing: SpectraLayout.Space.m) {
                Image(systemName: "hand.raised.fill").font(.title2).foregroundStyle(.red).accessibilityHidden(true)
                VStack(alignment: .leading, spacing: SpectraLayout.Space.xs) {
                    Text(title).font(.headline)
                    Text(detail).font(.subheadline)
                }.fixedSize(horizontal: false, vertical: true)
            }
            .accessibilityElement(children: .combine)
            more
        }
        .foregroundStyle(Color.primary)
        .dangerFill()
    }
}

extension View {
    /// The red surface of a danger: `DangerCard`'s, and a single line's.
    func dangerFill() -> some View {
        padding(SpectraLayout.Space.m).frame(maxWidth: .infinity, alignment: .leading)
            .background(Color.red.opacity(0.14), in: .rect(cornerRadius: SpectraLayout.Radius.inner))
    }
}

extension DangerCard where More == EmptyView {
    init(title: String, detail: String) {
        self.init(title: title, detail: detail) { EmptyView() }
    }
}

/// One sign of danger, under a `DangerCard`'s sentence or in a list of them.
struct DangerSign: View {
    let systemImage: String
    let text: String

    var body: some View {
        HStack(alignment: .top, spacing: SpectraLayout.Space.s) {
            Image(systemName: systemImage).font(.subheadline).foregroundStyle(.red).frame(width: 24)
                .accessibilityHidden(true)
            Text(text).font(.subheadline).fixedSize(horizontal: false, vertical: true)
        }
        .accessibilityElement(children: .combine)
    }
}

/// A statement the user makes by ticking it, which something waits for.
struct TickRow: View {
    let text: String
    @Binding var isOn: Bool

    var body: some View {
        Button {
            spectraHaptic(.light)
            isOn.toggle()
        } label: {
            HStack(alignment: .top, spacing: SpectraLayout.Space.m) {
                Image(systemName: isOn ? "checkmark.circle.fill" : "circle").font(.title3)
                    .foregroundStyle(isOn ? Color.accentColor : Color.secondary)
                Text(text).font(.subheadline).foregroundStyle(Color.primary).multilineTextAlignment(.leading)
                    .fixedSize(horizontal: false, vertical: true)
            }
            .frame(maxWidth: .infinity, minHeight: 44, alignment: .leading)
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .accessibilityAddTraits(isOn ? .isSelected : [])
    }
}
