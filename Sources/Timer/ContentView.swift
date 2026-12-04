import SwiftUI

struct ContentView: View {
    @StateObject private var model = TimerModel()
    @SceneStorage("compact") private var compact = false
    @SceneStorage("onTop") private var onTop = false
    @FocusState private var durationFocused: Bool

    private var editable: Bool { model.state == .idle }

    private var windowTitle: String {
        let name = model.note.isEmpty ? "Timer" : model.note
        switch model.state {
        case .running:
            let end = model.endDate.formatted(date: .omitted, time: .shortened)
            return "\(end) · \(name)"
        case .paused: return "Paused · \(name)"
        case .finished: return "Done · \(name)"
        case .idle: return name
        }
    }

    private var progress: Double {
        model.duration > 0 ? 1 - model.remaining / model.duration : 0
    }

    /// Shows the remaining time. While idle (full mode) it doubles as the duration input.
    @ViewBuilder private var countdown: some View {
        let font = Font.system(size: compact ? 22 : 26, design: .monospaced)
        if model.state == .idle && !compact {
            TextField("0:00", text: $model.durationText)
                .textFieldStyle(.plain)
                .font(font)
                .multilineTextAlignment(.leading)
                .focused($durationFocused)
                .onSubmit {
                    model.commitDurationText()
                    if !model.durationError { model.start() }
                }
                .onChange(of: durationFocused) { focused in
                    if !focused { model.commitDurationText() }
                }
                .padding(.horizontal, 6)
                .padding(.vertical, 2)
                .frame(width: 118)
                .background(.quaternary, in: RoundedRectangle(cornerRadius: 6))
                .overlay(RoundedRectangle(cornerRadius: 6)
                    .stroke(.red, lineWidth: model.durationError ? 1.5 : 0))
                .help("Duration: 25 (minutes), 45s, 1h30m, 5:30 (min:sec), 1:30:00")
        } else {
            Text(DurationParser.format(model.remaining))
                .font(font)
                .foregroundStyle(model.state == .finished ? .red : .primary)
                .lineLimit(1)
                .modifier(CountdownBox(enabled: !compact))
        }
    }

    /// Gives the plain countdown the same box as the duration field so the window keeps its size.
    private struct CountdownBox: ViewModifier {
        var enabled: Bool
        func body(content: Content) -> some View {
            if enabled {
                content
                    .padding(.horizontal, 6)
                    .padding(.vertical, 2)
                    .frame(width: 118, alignment: .leading)
            } else {
                content.fixedSize()
            }
        }
    }

    /// Compact width grows when the countdown shows hours (e.g. 3:00:11).
    private var compactWidth: CGFloat {
        DurationParser.format(model.remaining).count > 5 ? 240 : 190
    }

    var body: some View {
        Group {
            if compact { compactBody } else { fullBody }
        }
        .padding(compact ? 8 : 12)
        .frame(width: compact ? compactWidth : 380)
        .overlay(alignment: .top) {
            GeometryReader { geo in
                Rectangle()
                    .fill(model.state == .finished ? Color.red : Color.accentColor)
                    .frame(width: geo.size.width * progress, height: 2)
            }
            .frame(height: 2)
        }
        .background { if model.state == .finished { alertPulse } }
        .background(WindowLevelSetter(onTop: onTop, alert: model.state == .finished))
        .focusedSceneValue(\.windowOptions, WindowOptions(compact: $compact, onTop: $onTop))
        .navigationTitle(windowTitle)
        .onDisappear { model.shutdown() }
    }

    // MARK: Alert

    /// Pulsing red background shown while the alarm rings.
    private var alertPulse: some View {
        TimelineView(.animation) { context in
            let t = context.date.timeIntervalSinceReferenceDate
            Color.red.opacity(0.2 + 0.3 * (0.5 + 0.5 * sin(t * 2 * .pi * 1.2)))
        }
    }

    private var alertBanner: some View {
        Label(model.note.isEmpty ? "Time's up" : "Time's up · \(model.note)", systemImage: "bell.fill")
            .font(.system(size: compact ? 12 : 16, weight: .bold))
            .lineLimit(1)
            .foregroundStyle(.red)
            .frame(maxWidth: .infinity)
    }

    // MARK: Layouts

    private var compactBody: some View {
        VStack(spacing: 4) {
            HStack(spacing: 6) {
                countdown
                Spacer(minLength: 2)
                controls
                windowButtons
            }
            if model.state == .finished {
                alertBanner
            } else {
                Text(model.note.isEmpty ? " " : model.note)
                    .font(.caption)
                    .foregroundStyle(.secondary)
                    .lineLimit(1)
                    .frame(maxWidth: .infinity, alignment: .leading)
            }
        }
        .controlSize(.regular)
    }

    private var fullBody: some View {
        VStack(spacing: 10) {
            HStack(spacing: 8) {
                countdown
                TextField("Note", text: $model.note)
                    .textFieldStyle(.roundedBorder)
                controls
                windowButtons
            }

            if model.state == .finished {
                alertBanner.frame(height: 28)
            } else {
            HStack(spacing: 8) {
                Slider(value: $model.sliderMinutes, in: 1...120)
                Text("until").foregroundStyle(.secondary)
                DatePicker("", selection: Binding(get: { model.endTime }, set: { model.endTime = $0 }),
                           displayedComponents: .hourAndMinute)
                    .labelsHidden()
                    .controlSize(.regular)
                    .fixedSize()
                    .help("End time")
            }
            .frame(height: 28)
            .disabled(!editable)
            .opacity(editable ? 1 : 0.45)
            }
        }
        .controlSize(.large)
    }

    // MARK: Buttons

    private var windowButtons: some View {
        HStack(spacing: 2) {
            Button { onTop.toggle() } label: {
                Image(systemName: onTop ? "pin.fill" : "pin")
            }
            .help(onTop ? "Stop keeping window on top (⌘P)" : "Keep window on top (⌘P)")
            Button { compact.toggle() } label: {
                Image(systemName: compact ? "arrow.up.left.and.arrow.down.right"
                                          : "arrow.down.right.and.arrow.up.left")
            }
            .help(compact ? "Expand (⌘K)" : "Compact mode (⌘K)")
        }
        .buttonStyle(.borderless)
        .foregroundStyle(.secondary)
    }

    @ViewBuilder private var controls: some View {
        HStack(spacing: 4) {
            switch model.state {
            case .finished:
                Button("Dismiss") { model.dismiss() }
                    .keyboardShortcut(.defaultAction)
                    .tint(.red)
                    .buttonStyle(.borderedProminent)
            case .running:
                Button { model.reset() } label: { Image(systemName: "arrow.counterclockwise") }
                    .help("Reset")
                Button { model.pause() } label: { Image(systemName: "pause.fill") }
                    .keyboardShortcut(.defaultAction)
                    .help("Pause")
            case .paused:
                Button { model.reset() } label: { Image(systemName: "arrow.counterclockwise") }
                    .help("Reset")
                Button { model.start() } label: { Image(systemName: "play.fill") }
                    .keyboardShortcut(.defaultAction)
                    .help("Resume")
            case .idle:
                Button { model.start() } label: { Image(systemName: "play.fill") }
                    .keyboardShortcut(.defaultAction)
                    .help("Start")
            }
        }
    }
}
