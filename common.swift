// Public API only. Prints indices, sizes and times, never a string that the system made.
import AppKit
import SwiftUI

func say(_ items: Any...) {
    print(items.map { "\($0)" }.joined(separator: " "))
    fflush(stdout)
}

let en = Locale(identifier: "en_US")
let others = ["de_DE", "ar", "en_US@hours=h23"].map(Locale.init(identifier:))

@MainActor func spin(_ seconds: Double) { RunLoop.main.run(until: Date(timeIntervalSinceNow: seconds)) }

@MainActor var windows: [NSWindow] = []

@MainActor func window(_ view: NSView) {
    view.frame = NSRect(x: 0, y: 0, width: 420, height: 40)
    let window = NSWindow(contentRect: view.frame, styleMask: .borderless, backing: .buffered, defer: false)
    window.contentView = view
    window.orderFrontRegardless()
    windows.append(window)
}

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
    let styles: [(DateFormatter.Style, DateFormatter.Style)] =
        [(.none, .short), (.none, .medium), (.long, .none), (.medium, .none), (.full, .none), (.short, .none)]
    for (d, t) in styles {
        plain.dateStyle = d
        plain.timeStyle = t
        out.append(plain.string(from: date))
    }
    out += relativeStrings(date, locale)
    let parts = DateComponentsFormatter()
    parts.calendar = calendar
    let distance = abs(date.timeIntervalSinceNow)
    let all: NSCalendar.Unit = [.year, .month, .day, .hour, .minute, .second]
    for style in [DateComponentsFormatter.UnitsStyle.positional, .abbreviated, .short, .full, .brief] {
        parts.unitsStyle = style
        let time: NSCalendar.Unit = [.hour, .minute, .second]
        let minutes: NSCalendar.Unit = [.minute, .second]
        let variants: [(NSCalendar.Unit, Int, Bool)] = [(all, 1, false), (all, 2, false), (time, 3, false),
                                                        (minutes, 2, false), (time, 3, true), (minutes, 2, true)]
        for (units, most, pad) in variants {
            parts.allowedUnits = units
            parts.maximumUnitCount = most
            parts.zeroFormattingBehavior = pad ? .pad : .default
            let text = parts.string(from: distance) ?? ""
            out += [text, text.isEmpty ? "" : (date > Date() ? "-" : "+") + text]
        }
    }
    let end = date.addingTimeInterval(3)
    out += intervalStrings(date, end, locale)
    out += formatStrings(date, end, locale)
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

@MainActor func begin() {
    _ = NSApplication.shared
    subject.set(framed(Text(verbatim: "12:34"), en), wait: 0.3)
    reference.set(framed(Text(verbatim: "12:34"), en), wait: 0.3)
    say("control-same", subject.shot() == reference.shot())
    reference.set(framed(Text(verbatim: "12:35"), en), wait: 0.3)
    say("control-differs", subject.shot() != reference.shot())
}

let offsets = [("now", 0.0), ("1m", -59.0), ("1h", -3599.0), ("1d", -86399.0), ("+1m", 61.0), ("+1h", 3601.0), ("+1d", 86401.0)]

// The end from future to past, every offset's timing in en_US, then still pictures in the other locales.
@MainActor func measure(_ styles: [(String, Text.DateStyle)]) {
    begin()
    for (name, style) in styles {
        let date = Date(timeIntervalSinceNow: 2)
        timed("\(name) future-to-past", en, date, 5, Text(date, style: style))
        for (label, offset) in offsets {
            let date = Date(timeIntervalSinceNow: offset)
            timed("\(name) \(label)", en, date, 3, Text(date, style: style))
        }
    }
    for locale in others {
        for (name, style) in styles {
            for (label, offset) in [("now", 0.0), ("1h", -3599.0), ("+1d", 86401.0)] {
                let date = Date(timeIntervalSinceNow: offset)
                still("\(name) \(label)", locale, date, Text(date, style: style))
            }
        }
    }
}
