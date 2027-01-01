import Foundation

// Indices 18-21.
func relativeStrings(_ date: Date, _ locale: Locale) -> [String] {
    let relative = RelativeDateTimeFormatter()
    relative.locale = locale
    var out: [String] = []
    for style in [RelativeDateTimeFormatter.UnitsStyle.full, .short, .abbreviated, .spellOut] {
        relative.unitsStyle = style
        out.append(relative.localizedString(for: date, relativeTo: Date()))
    }
    return out
}
