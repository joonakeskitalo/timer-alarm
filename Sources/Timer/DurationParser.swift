import Foundation

enum DurationParser {
    /// Parses "90" (minutes), "45s", "25m", "1h 30m", "1h30", "1:30:00" (h:m:s), "5:30" (m:s).
    static func parse(_ input: String) -> TimeInterval? {
        let s = input.trimmingCharacters(in: .whitespaces).lowercased()
        guard !s.isEmpty else { return nil }

        if s.contains(":") {
            let parts = s.split(separator: ":", omittingEmptySubsequences: false).map { Double($0) }
            guard parts.allSatisfy({ $0 != nil && $0! >= 0 }) else { return nil }
            let v = parts.compactMap { $0 }
            switch v.count {
            case 2: return v[0] * 60 + v[1]
            case 3: return v[0] * 3600 + v[1] * 60 + v[2]
            default: return nil
            }
        }

        if let n = Double(s), n >= 0 { return n * 60 }

        // Unit form: sequence of number+unit; a trailing bare number counts as minutes.
        var total = 0.0
        var number = ""
        var matched = false
        for ch in s {
            if ch.isNumber || ch == "." {
                number.append(ch)
            } else if ch == " " {
                continue
            } else if let n = Double(number) {
                switch ch {
                case "h": total += n * 3600
                case "m": total += n * 60
                case "s": total += n
                default: return nil
                }
                number = ""
                matched = true
            } else {
                return nil
            }
        }
        if !number.isEmpty {
            guard let n = Double(number) else { return nil }
            total += n * 60
            matched = true
        }
        return matched ? total : nil
    }

    static func format(_ interval: TimeInterval) -> String {
        let t = max(0, Int(interval.rounded()))
        let h = t / 3600, m = (t % 3600) / 60, s = t % 60
        return h > 0
            ? String(format: "%d:%02d:%02d", h, m, s)
            : String(format: "%02d:%02d", m, s)
    }
}
