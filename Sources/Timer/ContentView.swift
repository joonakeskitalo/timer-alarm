import SwiftUI

struct ContentView: View {
    @EnvironmentObject var model: TimerModel
    @FocusState private var durationFocused: Bool

    private var editable: Bool { model.state == .idle || model.state == .finished }

    var body: some View {
        VStack(spacing: 16) {
            Text(DurationParser.format(model.remaining))
                .font(.system(size: 64, weight: .light, design: .monospaced))
                .foregroundStyle(model.state == .finished ? .red : .primary)
                .contentTransition(.numericText())

            if model.state == .finished {
                Text(model.note.isEmpty ? "Time is up" : model.note)
                    .font(.headline)
            }

            ProgressView(value: model.duration > 0 ? 1 - model.remaining / model.duration : 0)

            VStack(alignment: .leading, spacing: 12) {
                HStack {
                    Image(systemName: "hare")
                    Slider(value: $model.sliderMinutes, in: 1...120, step: 1)
                    Text("\(Int(model.sliderMinutes)) min")
                        .monospacedDigit()
                        .frame(width: 60, alignment: .trailing)
                }

                HStack {
                    Text("Duration").frame(width: 70, alignment: .leading)
                    TextField("e.g. 25, 1h30m, 5:00", text: $model.durationText)
                        .textFieldStyle(.roundedBorder)
                        .focused($durationFocused)
                        .overlay(RoundedRectangle(cornerRadius: 5)
                            .stroke(.red, lineWidth: model.durationError ? 1.5 : 0))
                        .onSubmit { model.commitDurationText() }
                        .onChange(of: durationFocused) { focused in
                            if !focused { model.commitDurationText() }
                        }
                }

                HStack {
                    Text("Ends at").frame(width: 70, alignment: .leading)
                    DatePicker("", selection: Binding(get: { model.endTime }, set: { model.endTime = $0 }),
                               displayedComponents: .hourAndMinute)
                        .labelsHidden()
                    Spacer()
                }
            }
            .disabled(!editable)
            .opacity(editable ? 1 : 0.5)

            TextField("What is this timer for?", text: $model.note, axis: .vertical)
                .lineLimit(1...3)
                .textFieldStyle(.roundedBorder)

            HStack {
                Button("Reset") { model.reset() }
                    .disabled(model.state == .idle)
                Spacer()
                if model.state == .running {
                    Button("Pause") { model.pause() }
                        .keyboardShortcut(.defaultAction)
                } else {
                    Button(model.state == .paused ? "Resume" : "Start") { model.start() }
                        .keyboardShortcut(.defaultAction)
                }
            }
            .controlSize(.large)
        }
        .padding(20)
    }
}
