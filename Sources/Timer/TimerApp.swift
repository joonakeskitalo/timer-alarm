import SwiftUI
import AppKit

@main
struct TimerApp: App {
    var body: some Scene {
        // Each window or tab gets its own ContentView and therefore its own TimerModel.
        WindowGroup("Timer") {
            ContentView()
                .frame(width: 320)
        }
        .windowResizability(.contentSize)
        .commands {
            CommandGroup(after: .newItem) {
                Button("New Tab") {
                    NSApp.sendAction(#selector(NSResponder.newWindowForTab(_:)), to: nil, from: nil)
                }
                .keyboardShortcut("t", modifiers: .command)
            }
        }
    }
}
