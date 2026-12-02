import SwiftUI

@main
struct TimerApp: App {
    @StateObject private var model = TimerModel()

    var body: some Scene {
        WindowGroup("Timer") {
            ContentView()
                .environmentObject(model)
                .frame(width: 380)
        }
        .windowResizability(.contentSize)
    }
}
