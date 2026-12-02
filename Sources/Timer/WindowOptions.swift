import SwiftUI
import AppKit

/// Per-window options, exposed to menu commands through the focused scene.
struct WindowOptions {
    var compact: Binding<Bool>
    var onTop: Binding<Bool>
}

struct WindowOptionsKey: FocusedValueKey {
    typealias Value = WindowOptions
}

extension FocusedValues {
    var windowOptions: WindowOptions? {
        get { self[WindowOptionsKey.self] }
        set { self[WindowOptionsKey.self] = newValue }
    }
}

/// Applies the always-on-top setting to the hosting NSWindow.
struct WindowLevelSetter: NSViewRepresentable {
    var onTop: Bool

    func makeNSView(context: Context) -> NSView { NSView() }

    func updateNSView(_ view: NSView, context: Context) {
        DispatchQueue.main.async {
            view.window?.level = onTop ? .floating : .normal
        }
    }
}
