import SwiftUI

@main
struct SpectraApp: App {
    @State private var store = AppState()

    var body: some Scene {
        #if os(macOS)
            // One window, not a group: the app has one `AppState`, and its
            // tabs and flows are that state's. Closing the window quits.
            Window(AppLocalization.string("Spectra"), id: "main") {
                ContentView(store: store).toggleStyle(RowSwitchToggleStyle())
                    // The settings pages are grouped rows, as on iOS, rather
                    // than a Mac form's columns; and a field draws no bezel
                    // of its own inside the card or row that holds it.
                    .formStyle(.grouped)
                    .textFieldStyle(.plain)
                    .frame(minWidth: 560, minHeight: 620)
            }
            .defaultSize(width: 1040, height: 780)
            .commands {
                // The settings are a tab of the window; ⌘, goes to it.
                CommandGroup(replacing: .appSettings) {
                    Button(AppLocalization.string("Settings…")) { store.selectedMainTab = .settings }
                        .keyboardShortcut(",", modifiers: .command)
                }
            }
        #else
            WindowGroup {
                ContentView(store: store).toggleStyle(RowSwitchToggleStyle())
            }
        #endif
    }
}

/// A switch at the end of its row. iOS draws every labelled switch so; a
/// Mac's sits beside its label wherever the label ends, so there the style
/// lays the row out itself. On is the system's green on both: the accent is
/// for what can be done, and a page of switches would be a column of it.
private struct RowSwitchToggleStyle: ToggleStyle {
    func makeBody(configuration: Configuration) -> some View {
        #if os(macOS)
            HStack(spacing: SpectraLayout.Space.s) {
                configuration.label
                Spacer(minLength: SpectraLayout.Space.s)
                Toggle(configuration).labelsHidden().toggleStyle(.switch).tint(.green)
            }
        #else
            Toggle(configuration).toggleStyle(.switch).tint(.green)
        #endif
    }
}
