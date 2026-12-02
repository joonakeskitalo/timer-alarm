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
                    .font(.system(size: 38, weight: .light, design: .monospaced))
                    .foregroundStyle(model.state == .finished ? .red : .primary)
                    .minimumScaleFactor(0.6)
                    .lineLimit(1)
                Spacer(minLength: 4)
                controls
            }

            ProgressView(value: model.duration > 0 ? 1 - model.remaining / model.duration : 0)
                .progressViewStyle(.linear)

            TextField("Note", text: $model.note)
                .textFieldStyle(.roundedBorder)

            VStack(spacing: 8) {
                HStack(spacing: 8) {
                    Slider(value: $model.sliderMinutes, in: 1...120, step: 1)
                    Text("\(Int(model.sliderMinutes))m")
                        .monospacedDigit()
                        .font(.caption)
                        .frame(width: 34, alignment: .trailing)
                }
                HStack(spacing: 8) {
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
                    Text("until").font(.caption).foregroundStyle(.secondary)
                    DatePicker("", selection: Binding(get: { model.endTime }, set: { model.endTime = $0 }),
                               displayedComponents: .hourAndMinute)
                        .labelsHidden()
                        .help("End time")
                }
            }
            .disabled(!editable)
            .opacity(editable ? 1 : 0.45)
        }
        .padding(12)
        .navigationTitle(windowTitle)
        .onDisappear { model.shutdown() }
    }

    @ViewBuilder private var controls: some View {
        HStack(spacing: 6) {
            switch model.state {
            case .finished:
                Button("Dismiss") { model.dismiss() }
                    .keyboardShortcut(.defaultAction)
                    .tint(.red)
                    .buttonStyle(.borderedProminent)
            case .running:
                Button { model.reset() } label: { Image(systemName: "arrow.counterclockwise") }
                    .help("Reset")
                Button("Pause") { model.pause() }
                    .keyboardShortcut(.defaultAction)
            case .paused:
                Button { model.reset() } label: { Image(systemName: "arrow.counterclockwise") }
                    .help("Reset")
                Button("Resume") { model.start() }
                    .keyboardShortcut(.defaultAction)
            case .idle:
                Button("Start") { model.start() }
                    .keyboardShortcut(.defaultAction)
            }
        }
    }
}
