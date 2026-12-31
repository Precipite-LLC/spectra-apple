import SwiftUI

/// Which entries a list shows by where they come from: the catalog that
/// ships with the app, or the user. The known tokens and the endpoints filter
/// by it.
enum SourceFilter: CaseIterable, Identifiable {
    case all
    case builtIn
    case custom

    var id: Self { self }

    var title: String {
        switch self {
        case .all: AppLocalization.string("All")
        case .builtIn: AppLocalization.string("Built-In")
        case .custom: AppLocalization.string("Custom")
        }
    }

    func admits(isBuiltIn: Bool) -> Bool {
        switch self {
        case .all: true
        case .builtIn: isBuiltIn
        case .custom: !isBuiltIn
        }
    }
}

/// Whether an entry — a token, an endpoint — ships with the app or was added
/// by the user.
struct SourceLabel: View {
    let isBuiltIn: Bool

    var body: some View {
        Text((isBuiltIn ? SourceFilter.builtIn : .custom).title)
            .font(.footnote.weight(.semibold)).foregroundStyle(.secondary)
            .padding(.horizontal, SpectraLayout.Space.s).padding(.vertical, SpectraLayout.Space.xxs)
            .background(SpectraLayout.insetFill, in: Capsule())
    }
}
