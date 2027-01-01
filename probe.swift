// Public API only. Prints indices, sizes and times, never a string that the system made.
import AppKit
import SwiftUI

_ = NSApplication.shared

func say(_ items: Any...) {
    print(items.map { "\($0)" }.joined(separator: " "))
    fflush(stdout)
}

@MainActor func spin(_ seconds: Double) { RunLoop.main.run(until: Date(timeIntervalSinceNow: seconds)) }

@MainActor func window(_ view: NSView) {
    view.frame = NSRect(x: 0, y: 0, width: 420, height: 40)
    let window = NSWindow(contentRect: view.frame, styleMask: .borderless, backing: .buffered, defer: false)
    window.contentView = view
    window.orderFrontRegardless()
    windows.append(window)
}
@MainActor var windows: [NSWindow] = []

@MainActor func framed(_ text: Text, _ locale: Locale, _ alignment: TextAlignment = .leading) -> AnyView {
    AnyView(text.monospacedDigit().multilineTextAlignment(alignment)
        .frame(width: 420, height: 40, alignment: .leading).environment(\.locale, locale))
}

@MainActor final class Shown {
    let view = NSHostingView(rootView: AnyView(EmptyView()))
    init() { window(view) }
    func set(_ root: AnyView, wait: Double) {
        view.rootView = root
        view.layoutSubtreeIfNeeded()
        spin(wait)
    }
    func shot() -> Data {
        let rep = view.bitmapImageRepForCachingDisplay(in: view.bounds)!
        view.cacheDisplay(in: view.bounds, to: rep)
        return rep.tiffRepresentation!
    }
}

@MainActor let subject = Shown()
@MainActor let reference = Shown()

// The ideal width, and the width taken when 420 points are offered.
@MainActor func widths(_ text: Text, _ locale: Locale) -> [Double] {
    let controller = NSHostingController(rootView: text.monospacedDigit().environment(\.locale, locale))
    let ideal = controller.sizeThatFits(in: NSSize(width: 10000, height: 40)).width
    let offered = controller.sizeThatFits(in: NSSize(width: 420, height: 40)).width
    return [Double((ideal * 10).rounded() / 10), Double((offered * 10).rounded() / 10)]
}

// What public formatters, and a few strings of our own, give for the same date. The index is what is printed.
func candidates(_ date: Date, _ locale: Locale) -> [String] {
    var out = ["", "0:00", "0:01", "0:02", "0:03", "0:10", "0:50", "1:00", "00:00", "0:00:00", "--:--", "0:00:03"]
    var calendar = Calendar.current
    calendar.locale = locale
    let plain = DateFormatter()
    plain.locale = locale
    for (d, t) in [(DateFormatter.Style.none, DateFormatter.Style.short), (.none, .medium), (.long, .none), (.medium, .none), (.full, .none), (.short, .none)] {
        plain.dateStyle = d
        plain.timeStyle = t
        out.append(plain.string(from: date))
    }
    let relative = RelativeDateTimeFormatter()
    relative.locale = locale
    for style in [RelativeDateTimeFormatter.UnitsStyle.full, .short, .abbreviated, .spellOut] {
        relative.unitsStyle = style
        out.append(relative.localizedString(for: date, relativeTo: Date()))
    }
    let parts = DateComponentsFormatter()
    parts.calendar = calendar
    let distance = abs(date.timeIntervalSinceNow)
    let all: NSCalendar.Unit = [.year, .month, .day, .hour, .minute, .second]
    for style in [DateComponentsFormatter.UnitsStyle.positional, .abbreviated, .short, .full, .brief] {
        parts.unitsStyle = style
        let time: NSCalendar.Unit = [.hour, .minute, .second]
        let minutes: NSCalendar.Unit = [.minute, .second]
        let variants: [(NSCalendar.Unit, Int, Bool)] = [(all, 1, false), (all, 2, false), (time, 3, false), (minutes, 2, false), (time, 3, true), (minutes, 2, true)]
        for (units, most, pad) in variants {
            parts.allowedUnits = units
            parts.maximumUnitCount = most
            parts.zeroFormattingBehavior = pad ? .pad : .default
            let text = parts.string(from: distance) ?? ""
            out += [text, text.isEmpty ? "" : (date > Date() ? "-" : "+") + text]
        }
    }
    let end = date.addingTimeInterval(3)
    let interval = DateIntervalFormatter()
    interval.locale = locale
    for (d, t) in [(DateIntervalFormatter.Style.none, DateIntervalFormatter.Style.short), (.short, .short), (.medium, .none), (.long, .none), (.short, .none)] {
        interval.dateStyle = d
        interval.timeStyle = t
        out.append(interval.string(from: date, to: end))
    }
    out.append(date.formatted(Date.FormatStyle(date: .omitted, time: .shortened).locale(locale)))
    out.append(date.formatted(Date.FormatStyle(date: .long, time: .omitted).locale(locale)))
    out.append(date.formatted(Date.FormatStyle(date: .abbreviated, time: .omitted).locale(locale)))
    out.append((date ..< end).formatted(Date.IntervalFormatStyle(date: .omitted, time: .shortened).locale(locale)))
    out.append((date ..< end).formatted(Date.IntervalFormatStyle(date: .abbreviated, time: .omitted).locale(locale)))
    return out
}

// The indices of the candidates whose picture equals the subject's, and how many candidates there were.
@MainActor func matches(_ shown: Data, _ date: Date, _ locale: Locale) -> String {
    let all = candidates(date, locale)
    var equal: [Int] = []
    var tried = 0
    for (index, string) in all.enumerated() where !string.isEmpty {
        tried += 1
        reference.set(framed(Text(verbatim: string), locale), wait: 0.01)
        if reference.shot() == shown { equal.append(index) }
    }
    return "equal \(equal) of \(tried)"
}

@MainActor func still(_ name: String, _ locale: Locale, _ date: Date, _ text: Text) {
    subject.set(framed(text, locale), wait: 0.3)
    let shown = subject.shot()
    say(name, locale.identifier, "width", widths(text, locale), matches(shown, date, locale))
}

// When the picture and the widths change over `seconds`, and what it equals at the start and at the end.
@MainActor func timed(_ name: String, _ locale: Locale, _ date: Date, _ seconds: Double, _ text: Text) {
    subject.set(framed(text, locale), wait: 0.2)
    var last = subject.shot(), changes: [Double] = [], sizes = [widths(text, locale)]
    say(name, locale.identifier, "start", sizes[0], matches(last, date, locale))
    let start = Date()
    var middle = false
    while -start.timeIntervalSinceNow < seconds {
        spin(0.05)
        let now = subject.shot()
        if now != last { changes.append((-start.timeIntervalSinceNow * 10).rounded() / 10); last = now }
        if !middle && -start.timeIntervalSinceNow > seconds / 2 { middle = true; sizes.append(widths(text, locale)) }
    }
    sizes.append(widths(text, locale))
    say(name, locale.identifier, "changes", changes, "widths", sizes, "end", matches(last, date, locale))
}

@MainActor func run() {
    let en = Locale(identifier: "en_US")
    say("legend: 1-11 own strings; 12-17 DateFormatter; 18-21 RelativeDateTimeFormatter; 22-81 DateComponentsFormatter, five styles of twelve; 82-86 DateIntervalFormatter; 87-91 FormatStyle")

    subject.set(framed(Text(verbatim: "12:34"), en), wait: 0.3)
    reference.set(framed(Text(verbatim: "12:34"), en), wait: 0.3)
    say("control-same", subject.shot() == reference.shot())
    reference.set(framed(Text(verbatim: "12:35"), en), wait: 0.3)
    say("control-differs", subject.shot() != reference.shot())

    let styles: [(String, Text.DateStyle)] = [("time", .time), ("date", .date), ("relative", .relative), ("offset", .offset), ("timer", .timer)]
    let offsets = [("now", 0.0), ("1m", -59.0), ("1h", -3599.0), ("1d", -86399.0), ("+1m", 61.0), ("+1h", 3601.0), ("+1d", 86401.0)]

    say("# ends")
    for (name, style) in styles {
        let date = Date(timeIntervalSinceNow: 2)
        timed("\(name) future-to-past", en, date, 5, Text(date, style: style))
    }
    for down in [true, false] {
        for hours in [true, false] {
            let r = Date() ... Date().addingTimeInterval(3)
            timed("interval-to-end down=\(down) hours=\(hours)", en, r.upperBound, 5, Text(timerInterval: r, countsDown: down, showsHours: hours))
        }
    }
    let past = Date().addingTimeInterval(-100) ... Date().addingTimeInterval(-40)
    let later = Date().addingTimeInterval(60) ... Date().addingTimeInterval(120)
    for down in [true, false] {
        still("interval-past down=\(down)", en, past.upperBound, Text(timerInterval: past, countsDown: down))
        still("interval-not-begun down=\(down)", en, later.upperBound, Text(timerInterval: later, countsDown: down))
        let r = Date() ... Date().addingTimeInterval(60)
        for (where_, pause) in [("inside", 10.0), ("before", -10.0), ("after", 70.0)] {
            timed("pause-\(where_) down=\(down)", en, r.upperBound, 2, Text(timerInterval: r, pauseTime: r.lowerBound.addingTimeInterval(pause), countsDown: down))
        }
    }
    let long = Date() ... Date().addingTimeInterval(36000)
    still("interval-ten-hours", en, long.upperBound, Text(timerInterval: long))
    let short = Date() ... Date().addingTimeInterval(9)
    still("interval-nine-seconds", en, short.upperBound, Text(timerInterval: short))

    say("# timing")
    for (name, style) in styles {
        for (label, offset) in offsets {
            let date = Date(timeIntervalSinceNow: offset)
            timed("\(name) \(label)", en, date, 3, Text(date, style: style))
        }
    }
    let shots = [TextAlignment.leading, .center, .trailing].map { alignment -> Data in
        subject.set(framed(Text(Date(timeIntervalSinceNow: -5), style: .timer), en, alignment), wait: 0.2)
        return subject.shot()
    }
    say("timer-alignment leading=center", shots[0] == shots[1], "leading=trailing", shots[0] == shots[2])

    say("# locales")
    for locale in ["de_DE", "ar", "en_US@hours=h23"].map(Locale.init(identifier:)) {
        for (name, style) in styles {
            for (label, offset) in [("now", 0.0), ("1h", -3599.0), ("+1d", 86401.0)] {
                let date = Date(timeIntervalSinceNow: offset)
                still("\(name) \(label)", locale, date, Text(date, style: style))
            }
        }
        let range = Date() ... Date().addingTimeInterval(3)
        still("closed-range", locale, range.lowerBound, Text(range))
        still("date-interval", locale, range.lowerBound, Text(DateInterval(start: range.lowerBound, end: range.upperBound)))
    }
    let range = Date() ... Date().addingTimeInterval(3)
    still("closed-range", en, range.lowerBound, Text(range))
    still("date-interval", en, range.lowerBound, Text(DateInterval(start: range.lowerBound, end: range.upperBound)))
    say("done")
}

MainActor.assumeIsolated { run() }
