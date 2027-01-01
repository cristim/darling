import Foundation

// Indices 82-86.
func intervalStrings(_ date: Date, _ end: Date, _ locale: Locale) -> [String] {
    let interval = DateIntervalFormatter()
    interval.locale = locale
    let styles: [(DateIntervalFormatter.Style, DateIntervalFormatter.Style)] =
        [(.none, .short), (.short, .short), (.medium, .none), (.long, .none), (.short, .none)]
    var out: [String] = []
    for (d, t) in styles {
        interval.dateStyle = d
        interval.timeStyle = t
        out.append(interval.string(from: date, to: end))
    }
    return out
}
