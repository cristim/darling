import Foundation

// Indices 87-91.
func formatStrings(_ date: Date, _ end: Date, _ locale: Locale) -> [String] {
    [
        date.formatted(Date.FormatStyle(date: .omitted, time: .shortened).locale(locale)),
        date.formatted(Date.FormatStyle(date: .long, time: .omitted).locale(locale)),
        date.formatted(Date.FormatStyle(date: .abbreviated, time: .omitted).locale(locale)),
        (date ..< end).formatted(Date.IntervalFormatStyle(date: .omitted, time: .shortened).locale(locale)),
        (date ..< end).formatted(Date.IntervalFormatStyle(date: .abbreviated, time: .omitted).locale(locale)),
    ]
}
