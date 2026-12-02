import SwiftUI

struct ContentView: View {
    @StateObject private var model = TimerModel()
    @FocusState private var durationFocused: Bool

    private var editable: Bool { model.state == .idle }

    private var windowTitle: String {
        let name = model.note.isEmpty ? "Timer" : model.note
        switch model.state {
        case .running, .paused: return "\(DurationParser.format(model.remaining)) · \(name)"
        case .finished: return "Done · \(name)"
        case .idle: return name
        }
    }

    var body: some View {
        VStack(spacing: 10) {
            HStack(spacing: 8) {
                Text(DurationParser.format(model.remaining))
                    .font(.system(size: 26, weight: .regular, design: .monospaced))
                    .foregroundStyle(model.state == .finished ? .red : .primary)
                    .lineLimit(1)
                    .fixedSize()
                TextField("Note", text: $model.note)
                    .textFieldStyle(.roundedBorder)
                controls
            }

            HStack(spacing: 6) {
                Slider(value: $model.sliderMinutes, in: 1...120, step: 1)
                Text("\(Int(model.sliderMinutes))m")
                    .monospacedDigit()
                    .frame(width: 40, alignment: .trailing)
            }
            .disabled(!editable)
            .opacity(editable ? 1 : 0.45)

            HStack(spacing: 6) {
                TextField("25, 1h30m, 5:00", text: $model.durationText)
                    .textFieldStyle(.roundedBorder)
                    .focused($durationFocused)
                    .overlay(RoundedRectangle(cornerRadius: 5)
                        .stroke(.red, lineWidth: model.durationError ? 1.5 : 0))
                    .onSubmit { model.commitDurationText() }
                    .onChange(of: durationFocused) { focused in
                        if !focused { model.commitDurationText() }
                    }
                    .help("Duration: 25 (minutes), 45s, 1h30m, 5:30 (min:sec), 1:30:00")
                Text("until").foregroundStyle(.secondary)
                DatePicker("", selection: Binding(get: { model.endTime }, set: { model.endTime = $0 }),
                           displayedComponents: .hourAndMinute)
                    .labelsHidden()
                    .controlSize(.regular)
                    .fixedSize()
                    .help("End time")
            }
            .disabled(!editable)
            .opacity(editable ? 1 : 0.45)
        }
        .controlSize(.large)
        .font(.body)
        .padding(.horizontal, 12)
        .padding(.top, 12)
        .padding(.bottom, 12)
        .overlay(alignment: .top) {
            GeometryReader { geo in
                Rectangle()
                    .fill(model.state == .finished ? Color.red : Color.accentColor)
                    .frame(width: geo.size.width * (model.duration > 0 ? 1 - model.remaining / model.duration : 0), height: 2)
            }
            .frame(height: 2)
        }
        .navigationTitle(windowTitle)
        .onDisappear { model.shutdown() }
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
