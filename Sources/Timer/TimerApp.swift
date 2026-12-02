import SwiftUI
import AppKit

@main
struct TimerApp: App {
    @FocusedValue(\.windowOptions) private var options

    var body: some Scene {
        // Each window or tab gets its own ContentView and therefore its own TimerModel.
        WindowGroup("Timer") {
            ContentView()
        }
        .windowResizability(.contentSize)
        .commands {
            CommandGroup(after: .newItem) {
                Button("New Tab") {
                    NSApp.sendAction(#selector(NSResponder.newWindowForTab(_:)), to: nil, from: nil)
                }
                .keyboardShortcut("t", modifiers: .command)
            }
            CommandGroup(replacing: .printItem) {}  // frees ⌘P; the app has nothing to print
            CommandGroup(after: .toolbar) {
                Toggle("Compact Mode", isOn: options?.compact ?? .constant(false))
                    .keyboardShortcut("k", modifiers: .command)
                    .disabled(options == nil)
                Button("Toggle Pin & Compact") {
                    guard let options else { return }
                    let enable = !(options.compact.wrappedValue && options.onTop.wrappedValue)
                    options.compact.wrappedValue = enable
                    options.onTop.wrappedValue = enable
                }
                .keyboardShortcut(KeyEquivalent(Character(UnicodeScalar(NSF1FunctionKey)!)), modifiers: [])
                .disabled(options == nil)
                Toggle("Always on Top", isOn: options?.onTop ?? .constant(false))
                    .keyboardShortcut("p", modifiers: .command)
                    .disabled(options == nil)
            }
        }
    }
}
