import SwiftUI
import AppKit
import UserNotifications

@MainActor
final class TimerModel: ObservableObject {
    enum State { case idle, running, paused, finished }

    static let maxDuration: TimeInterval = 24 * 3600

    @Published var note = ""
    @Published private(set) var state: State = .idle
    /// Configured duration (seconds). Source of truth while idle.
    @Published private(set) var duration: TimeInterval = 5 * 60
    @Published private(set) var remaining: TimeInterval = 5 * 60
    @Published private(set) var endDate: Date = Date().addingTimeInterval(5 * 60)
    @Published var durationText = "5:00"
    @Published var durationError = false

    private var ticker: Timer?
    private var alarmTimer: Timer?
    private let notificationID = "timer.finished." + UUID().uuidString

    init() {
        UNUserNotificationCenter.current().requestAuthorization(options: [.alert, .sound]) { _, _ in }
    }

    // MARK: Input

    /// Slider works in minutes (1...120).
    var sliderMinutes: Double {
        get { min(120, max(1, duration / 60)) }
        set { setDuration(newValue.rounded() * 60) }
    }

    var endTime: Date {
        get { endDate }
        set { setEndTime(newValue) }
    }

    func setDuration(_ seconds: TimeInterval) {
        guard state == .idle || state == .finished else { return }
        state = .idle
        duration = min(max(1, seconds), Self.maxDuration)
        remaining = duration
        endDate = Date().addingTimeInterval(duration)
        durationText = DurationParser.format(duration)
        durationError = false
    }

    func commitDurationText() {
        if let d = DurationParser.parse(durationText), d >= 1 {
            setDuration(d)
        } else {
            durationError = true
        }
    }

    /// Picks the next occurrence of the chosen clock time.
    func setEndTime(_ picked: Date) {
        guard state == .idle || state == .finished else { return }
        let cal = Calendar.current
        let comps = cal.dateComponents([.hour, .minute], from: picked)
        let now = Date()
        guard let target = cal.nextDate(after: now, matching: DateComponents(hour: comps.hour, minute: comps.minute, second: 0),
                                        matchingPolicy: .nextTime) else { return }
        setDuration(target.timeIntervalSince(now))
        endDate = target
    }

    // MARK: Control

    func start() {
        if state == .finished { dismiss() }
        if state == .idle {
            remaining = duration
        }
        endDate = Date().addingTimeInterval(remaining)
        state = .running
        scheduleNotification()
        ticker?.invalidate()
        ticker = Timer.scheduledTimer(withTimeInterval: 0.2, repeats: true) { [weak self] _ in
            Task { @MainActor in self?.tick() }
        }
    }

    func pause() {
        guard state == .running else { return }
        tick()
        guard state == .running else { return }
        ticker?.invalidate()
        cancelNotification()
        state = .paused
    }

    func reset() {
        stopAlarm()
        ticker?.invalidate()
        cancelNotification()
        state = .idle
        setDuration(duration)
    }

    private func tick() {
        remaining = max(0, endDate.timeIntervalSinceNow)
        if remaining <= 0 { finish() }
    }

    private func finish() {
        ticker?.invalidate()
        state = .finished
        startAlarm()
        NSApp.requestUserAttention(.criticalRequest)
    }

    /// Stops the alarm and returns to the idle state with the same duration.
    func dismiss() {
        stopAlarm()
        reset()
    }

    /// Call when the window goes away so a ringing alarm or pending notification does not outlive it.
    func shutdown() {
        ticker?.invalidate()
        stopAlarm()
        cancelNotification()
    }

    // MARK: Alarm

    private func startAlarm() {
        stopAlarm()
        playAlarmSound()
        alarmTimer = Timer.scheduledTimer(withTimeInterval: 1.5, repeats: true) { [weak self] _ in
            Task { @MainActor in self?.playAlarmSound() }
        }
    }

    private func playAlarmSound() {
        // Fresh instance each time so overlapping plays are not cut off.
        (NSSound(named: "Hero") ?? NSSound(named: "Glass"))?.play()
    }

    private func stopAlarm() {
        alarmTimer?.invalidate()
        alarmTimer = nil
    }

    // MARK: Notifications

    private func scheduleNotification() {
        let content = UNMutableNotificationContent()
        content.title = "Timer finished"
        content.interruptionLevel = .timeSensitive
        content.body = note.isEmpty ? "Time is up." : note
        content.sound = .default
        let trigger = UNTimeIntervalNotificationTrigger(timeInterval: max(1, remaining), repeats: false)
        UNUserNotificationCenter.current().add(UNNotificationRequest(identifier: notificationID, content: content, trigger: trigger))
    }

    private func cancelNotification() {
        UNUserNotificationCenter.current().removePendingNotificationRequests(withIdentifiers: [notificationID])
    }
}
