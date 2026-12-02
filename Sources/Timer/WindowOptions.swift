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

/// Applies the always-on-top setting to the hosting NSWindow. While `alert` is true the window is
/// also raised above other windows (without taking focus) so a finished timer cannot be missed.
struct WindowLevelSetter: NSViewRepresentable {
    var onTop: Bool
    var alert: Bool

    func makeNSView(context: Context) -> NSView { NSView() }

    func updateNSView(_ view: NSView, context: Context) {
        DispatchQueue.main.async {
            guard let window = view.window else { return }
            window.level = (onTop || alert) ? .floating : .normal
            if alert { window.orderFrontRegardless() }
        }
    }
}
