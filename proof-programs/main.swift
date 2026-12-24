// Build: swiftc -target arm64-apple-macos14.0 main.swift -o std-observation
// Exit status: the number of failed cases.
import AppKit
import Observation
import SwiftUI

@Observable
final class Model: @unchecked Sendable {
    var value = 1
}

/// Not observable, so that only the closure under test reads the model.
final class Log: @unchecked Sendable {
    var last: Int?
    var runs = 0
    var updates = 0

    func record(_ value: Int) -> Int {
        runs += 1
        last = value
        return value
    }
}

struct PlainBody: View {
    let model: Model
    let log: Log

    var body: some View {
        let value = log.record(model.value)
        Text("\(value)")
    }
}

struct Updated: NSViewRepresentable {
    let model: Model
    let log: Log

    func makeNSView(context: Context) -> NSView { NSView() }

    func updateNSView(_ view: NSView, context: Context) {
        _ = log.record(model.value)
    }
}

struct ReadWhenMade: NSViewRepresentable {
    let model: Model
    let log: Log
    /// Changing it runs updateNSView without a change of the model.
    let tick: Int

    func makeNSView(context: Context) -> NSView {
        _ = log.record(model.value)
        return NSView()
    }

    func updateNSView(_ view: NSView, context: Context) {
        log.updates += 1
    }
}

struct MadeHost: View {
    let model: Model
    let trigger: Model
    let log: Log

    var body: some View {
        ReadWhenMade(model: model, log: log, tick: trigger.value)
    }
}

struct Siblings: View {
    let first: Model
    let firstLog: Log
    let second: Model
    let secondLog: Log

    var body: some View {
        HStack {
            GeometryReader { _ in
                let value = firstLog.record(first.value)
                Text("\(value)")
            }
            GeometryReader { _ in
                let value = secondLog.record(second.value)
                Text("\(value)")
            }
        }
    }
}

struct SumKey: PreferenceKey {
    static let defaultValue = 0

    static func reduce(value: inout Int, nextValue: () -> Int) {
        value += nextValue()
    }
}

struct LineLimitText: View {
    @Environment(\.lineLimit) private var limit

    var body: some View {
        Text("\(limit ?? 0)")
    }
}

struct RecordingTransition: Transition {
    let model: Model
    let log: Log

    func body(content: Content, phase: TransitionPhase) -> some View {
        let _ = log.record(model.value)
        content
    }
}

/// A child with a transition, in the hierarchy from the start or inserted with an animation once the host is shown.
struct TransitionHost: View {
    let model: Model
    let log: Log
    let inserted: Bool
    @State private var shown = false

    var body: some View {
        VStack {
            Text("host")
            if !inserted || shown {
                Text("child").transition(RecordingTransition(model: model, log: log))
            }
        }
        .onAppear { withAnimation(.linear(duration: 0.1)) { shown = true } }
    }
}

/// What a passing case shows.
enum Basis: String {
    case documented = "documented by Apple"
    case parity = "parity with OpenObservation"
}

@MainActor
enum Results {
    static var failures = 0
}

@MainActor
func report(_ name: String, _ basis: Basis, failure: String? = nil) {
    if let failure {
        Results.failures += 1
        print("FAIL \(name) [\(basis.rawValue)]: \(failure)")
    } else {
        print("PASS \(name) [\(basis.rawValue)]")
    }
}

func text(_ value: Int?) -> String {
    value.map(String.init) ?? "no run"
}

@MainActor
func turn(seconds: TimeInterval, until done: () -> Bool = { false }) {
    let limit = Date(timeIntervalSinceNow: seconds)
    while !done(), Date() < limit {
        RunLoop.main.run(mode: .default, before: Date(timeIntervalSinceNow: 0.02))
    }
}

@MainActor
func show(_ view: some View) -> NSWindow {
    let window = NSWindow(
        contentRect: NSRect(x: 100, y: 100, width: 200, height: 200),
        styleMask: .borderless,
        backing: .buffered,
        defer: false
    )
    window.isReleasedWhenClosed = false
    window.contentView = NSHostingView(rootView: view)
    window.orderFront(nil)
    return window
}

/// Changes the model `changes` times and expects the closure to see each value.
@MainActor
func check<V: View>(
    _ name: String,
    _ basis: Basis = .documented,
    changes: Int = 1,
    singleFirstRun: Bool = false,
    _ content: (Model, Log) -> V
) {
    let model = Model()
    let log = Log()
    let window = show(content(model, log))
    defer { window.close() }

    for value in 1 ... changes + 1 {
        if value > 1 {
            model.value = value
        }
        turn(seconds: 3) { log.last == value }
        turn(seconds: 0.2)
        guard log.last == value else {
            report(name, basis, failure: "expected \(value), got \(text(log.last)) after \(log.runs) runs")
            return
        }
        if singleFirstRun, value == 1, log.runs != 1 {
            report(name, basis, failure: "expected 1 run before the change, got \(log.runs)")
            return
        }
    }
    report(name, basis)
}

@MainActor
func checkSiblings() {
    let name = "siblings"
    let first = Model()
    let firstLog = Log()
    let second = Model()
    let secondLog = Log()
    let window = show(Siblings(first: first, firstLog: firstLog, second: second, secondLog: secondLog))
    defer { window.close() }

    turn(seconds: 3) { firstLog.last == 1 && secondLog.last == 1 }
    turn(seconds: 0.2)
    let before = secondLog.runs
    guard firstLog.last == 1, secondLog.last == 1 else {
        report(name, .parity, failure: "expected 1 and 1, got \(text(firstLog.last)) and \(text(secondLog.last))")
        return
    }
    first.value = 2
    turn(seconds: 3) { firstLog.last == 2 }
    turn(seconds: 0.2)
    if firstLog.last != 2 {
        report(name, .parity, failure: "expected 2, got \(text(firstLog.last))")
    } else if secondLog.runs != before {
        report(name, .parity, failure: "expected \(before) runs of the other closure, got \(secondLog.runs)")
    } else {
        report(name, .parity)
    }
}

@MainActor
func checkMakeNSView(_ name: String, secondUpdate: Bool) {
    let model = Model()
    let trigger = Model()
    let log = Log()
    let window = show(MadeHost(model: model, trigger: trigger, log: log))
    defer { window.close() }

    turn(seconds: 3) { log.updates > 0 }
    turn(seconds: 0.2)
    guard log.last == 1, log.updates > 0 else {
        report(name, .parity, failure: "expected make and update, got \(text(log.last)), \(log.updates) updates")
        return
    }
    if secondUpdate {
        let first = log.updates
        trigger.value = 2
        turn(seconds: 3) { log.updates > first }
        turn(seconds: 0.2)
        guard log.updates > first else {
            report(name, .parity, failure: "the second update did not run")
            return
        }
    }
    let before = log.updates
    model.value = 2
    turn(seconds: 3) { log.updates > before }
    if log.updates > before {
        report(name, .parity)
    } else {
        report(name, .parity, failure: "expected more than \(before) updates, got \(log.updates)")
    }
}

setvbuf(stdout, nil, _IOLBF, 0) // keep the results of a run that hangs
NSApplication.shared.setActivationPolicy(.accessory)

// Top-level code is not isolated to the main actor in Swift 5 mode.
MainActor.assumeIsolated {
    check("body") { PlainBody(model: $0, log: $1) }

    check("ForEach first content", .parity) { model, log in
        ForEach([0], id: \.self) { _ in
            let value = log.record(model.value)
            Text("\(value)")
        }
    }

    check("ForEach later content", changes: 2) { model, log in
        ForEach([0], id: \.self) { _ in
            let value = log.record(model.value)
            Text("\(value)")
        }
    }

    check("GeometryReader", changes: 2) { model, log in
        GeometryReader { _ in
            let value = log.record(model.value)
            Text("\(value)")
        }
    }

    check("updateNSView", changes: 2) { Updated(model: $0, log: $1) }

    checkMakeNSView("makeNSView", secondUpdate: false)

    checkMakeNSView("makeNSView after a second update", secondUpdate: true)

    checkSiblings()

    check("transformPreference", .parity, changes: 2) { model, log in
        Text("preference")
            .preference(key: SumKey.self, value: 0)
            .transformPreference(SumKey.self) { $0 = log.record(model.value) }
            .onPreferenceChange(SumKey.self) { _ in }
    }

    check("transformEnvironment", .parity, changes: 2) { model, log in
        LineLimitText()
            .transformEnvironment(\.lineLimit) { $0 = log.record(model.value) }
    }

    check("Transition of a view shown from the start", changes: 2) {
        TransitionHost(model: $0, log: $1, inserted: false)
    }

    check("Transition of an inserted view", changes: 2) {
        TransitionHost(model: $0, log: $1, inserted: true)
    }

    check("onGeometryChange", .parity, changes: 2) { model, log in
        Text("geometry")
            .onGeometryChange(for: Int.self) { _ in
                log.record(model.value)
            } action: { _ in }
    }

    check("TimelineView", changes: 2) { model, log in
        TimelineView(.explicit([Date()])) { _ in
            let value = log.record(model.value)
            Text("\(value)")
        }
    }
    exit(Int32(Results.failures))
}
