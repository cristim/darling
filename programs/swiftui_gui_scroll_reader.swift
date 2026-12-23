// ScrollViewReader and ScrollViewProxy. Needs a window server. Each case opens its
// own window and compares the scroll views' content offsets with fixed values.
// Rows are 20 points high (50 wide in horizontal views) in a 100 x 100 viewport.
// usage: [<case> | list] : one case, the case names, or (no argument) all cases.
// "probe:" and "stage:" lines are diagnostics and are not part of the expected output.
import AppKit
@_spi(Private) import SwiftUI

setvbuf(stdout, nil, _IONBF, 0)

// Darling's crash report has no frames, so print them here.
@_silgen_name("backtrace")
func frames(_ buffer: UnsafeMutablePointer<UnsafeMutableRawPointer?>, _ size: Int32) -> Int32
@_silgen_name("backtrace_symbols_fd")
func printFrames(_ buffer: UnsafeMutablePointer<UnsafeMutableRawPointer?>, _ size: Int32, _ descriptor: Int32)
let crashFrames = UnsafeMutablePointer<UnsafeMutableRawPointer?>.allocate(capacity: 64)
var crashAction = sigaction()
crashAction.sa_flags = SA_SIGINFO
crashAction.__sigaction_u.__sa_sigaction = { number, info, context in
    signal(number, SIG_DFL)
    printFrames(crashFrames, frames(crashFrames, 64), 1)
    // Darwin's layout: uc_mcontext is 48 bytes into ucontext_t, and pc follows the
    // exception state and the registers before it.
    var pc: UInt = 0
    if let machine = context?.load(fromByteOffset: 48, as: UnsafeRawPointer?.self) {
        #if arch(arm64)
        pc = machine.load(fromByteOffset: 272, as: UInt.self)
        #else
        pc = machine.load(fromByteOffset: 144, as: UInt.self)
        #endif
    }
    print("info: signal \(number), fault address \(String(describing: info?.pointee.si_addr)), pc 0x\(String(pc, radix: 16))")
    raise(number)
}
for number in [SIGSEGV, SIGBUS, SIGABRT] {
    sigaction(number, &crashAction, nil)
}

var caseStart = DispatchTime.now()

/// A "stage:" line with the seconds since the case began.
func logStage(_ text: String) {
    let elapsed = Double(DispatchTime.now().uptimeNanoseconds - caseStart.uptimeNanoseconds) / 1e9
    print("stage: \(text) (t=\((elapsed * 100).rounded() / 100)s)")
}

var failures = 0
func check(_ condition: Bool, _ label: String) {
    print(condition ? "ok:" : "FAIL:", label)
    if !condition { failures += 1 }
}

func after(_ seconds: Double, _ body: @escaping () -> Void) {
    DispatchQueue.main.asyncAfter(deadline: .now() + seconds, execute: body)
}

func viewports(in view: NSView) -> [NSScrollView] {
    let nested = view.subviews.flatMap { viewports(in: $0) }
    return (view as? NSScrollView).map { [$0] + nested } ?? nested
}

var window: NSWindow!
var proxy: ScrollViewProxy?

func scrollViews() -> [NSScrollView] {
    window.contentView.map { viewports(in: $0) } ?? []
}

/// Compares the offset of one scroll view, outermost first.
func expect(_ x: CGFloat, _ y: CGFloat, view: Int = 0, _ label: String) {
    let views = scrollViews()
    guard view < views.count else {
        check(false, "\(label): found \(views.count) scroll views")
        return
    }
    let origin = views[view].contentView.bounds.origin
    let matches = abs(origin.x - x) <= 0.5 && abs(origin.y - y) <= 0.5
    check(matches, label)
    if !matches {
        print("info: offset \(origin), expected (\(x), \(y))")
        for (index, scroll) in views.enumerated() {
            print("info: scroll view \(index) visible \(scroll.contentView.bounds)")
            print("info: scroll view \(index) document \(scroll.contentView.subviews.first?.frame ?? .zero)")
        }
    }
}

/// A stored property, also one that a superclass holds.
func child(_ name: String, of value: Any) -> Any? {
    var mirror: Mirror? = Mirror(reflecting: value)
    while let current = mirror {
        if let found = current.descendant(name) { return found }
        mirror = current.superclassMirror
    }
    return nil
}

/// The identity of an object, or of the object in an optional. "?" is one Mirror does not find.
func identity(_ value: Any?) -> String {
    guard var object = value else { return "?" }
    let mirror = Mirror(reflecting: object)
    if mirror.displayStyle == .optional {
        guard let wrapped = mirror.children.first?.value else { return "nil" }
        object = wrapped
    }
    return "\(ObjectIdentifier(object as AnyObject))"
}

/// Prints what the proxy's registry holds. "?" is a child Mirror does not find.
func probe(_ label: String, _ value: ScrollViewProxy?) {
    guard let value else {
        print("probe: \(label): no proxy")
        return
    }
    guard let field = Mirror(reflecting: value).descendant("registry") else {
        print("probe: \(label): registry ?")
        return
    }
    guard let registry = Mirror(reflecting: field).children.first?.value else {
        print("probe: \(label): registry nil")
        return
    }
    var line = "probe: \(label): registry \(ObjectIdentifier(registry as AnyObject))"
    let mirror = Mirror(reflecting: registry)
    for name in ["containers", "viewports", "requests"] {
        let count = mirror.descendant(name).map { String(Mirror(reflecting: $0).children.count) }
        line += " \(name) \(count ?? "?")"
    }
    print(line)
    print("probe: \(label): reader graph \(identity(child("readerGraph", of: registry)))")
    if let containers = child("containers", of: registry) {
        for (index, item) in Mirror(reflecting: containers).children.prefix(8).enumerated() {
            print("probe: \(label): container \(index) graph \(identity(child("graph", of: item.value)))")
        }
    }
    for (index, scroll) in scrollViews().enumerated() {
        let graph = child("host", of: scroll).flatMap { child("viewGraph", of: $0) }
        print("probe: \(label): scroll view \(index) content graph \(identity(graph))")
    }
}

func grab<Content: View>(_ value: ScrollViewProxy, _ content: Content) -> Content {
    proxy = value
    return content
}

/// How often the case's onAppear or onChange action ran.
var actionRuns = 0

var clickTime = 0.0

/// Clicks a 20 point high button at the top of the window.
func clickButton() {
    clickTime += 2
    guard let content = window.contentView else { return }
    let location = content.convert(NSPoint(x: content.bounds.midX, y: 10), to: nil)
    for (number, type) in [NSEvent.EventType.leftMouseDown, .leftMouseUp].enumerated() {
        let event: NSEvent? = NSEvent.mouseEvent(
            with: type, location: location, modifierFlags: [],
            timestamp: clickTime + Double(number) / 10, windowNumber: window.windowNumber, context: nil,
            eventNumber: number + 1, clickCount: 1, pressure: number == 0 ? 1 : 0
        )
        guard let event else {
            check(false, "mouse event created")
            return
        }
        window.sendEvent(event)
    }
}

struct Row: View {
    var color = Color.red

    var body: some View {
        color.frame(width: 100, height: 20)
    }
}

/// 100 rows. A constant range needs an explicit id for scrollTo.
struct Rows: View {
    var body: some View {
        VStack(spacing: 0) {
            ForEach(0..<100) { index in Row(color: index % 2 == 0 ? .red : .blue).id(index) }
        }
    }
}

/// A button 20 points high above a 100 x 100 scroll view.
struct WithButton<Content: View>: View {
    let action: (ScrollViewProxy) -> Void
    @ViewBuilder let content: Content

    var body: some View {
        ScrollViewReader { value in
            VStack(spacing: 0) {
                Button(action: { action(value) }) { Color.green.frame(width: 80, height: 10) }
                    .frame(width: 100, height: 20)
                grab(value, ScrollView(showsIndicators: false) { content })
                    .frame(width: 100, height: 100)
            }
        }
    }
}

struct ChangeView: View {
    @State private var target = 0

    var body: some View {
        ScrollViewReader { value in
            VStack(spacing: 0) {
                Button(action: {
                    logStage("onChange: action ran")
                    target = 40
                }) { Color.green.frame(width: 80, height: 10) }
                    .frame(width: 100, height: 20)
                ScrollView(showsIndicators: false) { Rows() }
                    .frame(width: 100, height: 100)
                    .onChange(of: target) { newValue in
                        logStage("onChange: onChange entered")
                        actionRuns += 1
                        proxy = value
                        probe("onChange: before", value)
                        value.scrollTo(newValue, anchor: .top)
                        logStage("onChange: scrollTo returned")
                        probe("onChange: after", value)
                    }
            }
        }
    }
}

struct AppendView: View {
    @State private var rows = Array(0..<20)

    var body: some View {
        WithButton(action: { value in
            rows.append(20)
            value.scrollTo(20, anchor: .bottom)
        }) {
            VStack(spacing: 0) {
                ForEach(rows, id: \.self) { _ in Row() }
            }
        }
    }
}

struct RemoveView: View {
    @State private var rows = Array(0..<100)

    var body: some View {
        WithButton(action: { value in
            rows.removeAll { $0 == 50 }
            value.scrollTo(50, anchor: .top)
        }) {
            VStack(spacing: 0) {
                ForEach(rows, id: \.self) { _ in Row() }
            }
        }
    }
}

/// Row removal with no ScrollViewReader, to tell a removal fault from a scrolling one.
struct RemoveControl: View {
    let isScrolled: Bool
    /// How many of the rows are shown, if not the default of the two forms.
    var limit: Int? = nil
    @State private var rows = Array(0..<100)

    var body: some View {
        VStack(spacing: 0) {
            Button(action: {
                logStage("removal: button action")
                rows.removeAll { $0 == 2 }
            }) { Color.green.frame(width: 80, height: 10) }
                .frame(width: 100, height: 20)
            if isScrolled {
                ScrollView(showsIndicators: false) { list(limit.map { Array(rows.prefix($0)) } ?? rows) }
                    .frame(width: 100, height: 100)
            } else if let limit {
                // The rows overflow the window and must not take the button's click.
                list(Array(rows.prefix(limit)))
                    .frame(width: 100, height: 100)
                    .allowsHitTesting(false)
            } else {
                list(Array(rows.prefix(5)))
                    .frame(width: 100, height: 100)
            }
        }
    }

    private func list(_ rows: [Int]) -> some View {
        VStack(spacing: 0) {
            ForEach(rows, id: \.self) { _ in Row() }
        }
    }
}

/// The button creates the first scroll view and scrolls it in the same action.
struct LateView: View {
    @State private var isShown = false

    var body: some View {
        ScrollViewReader { value in
            VStack(spacing: 0) {
                Button(action: {
                    isShown = true
                    value.scrollTo(30, anchor: .top)
                }) { Color.green.frame(width: 80, height: 10) }
                    .frame(width: 100, height: 20)
                VStack {
                    if isShown {
                        ScrollView(showsIndicators: false) { Rows() }
                    }
                }
                .frame(width: 100, height: 100)
            }
        }
    }
}

func scrolling<Content: View>(_ content: Content, _ axes: Axis.Set = .vertical) -> some View {
    ScrollViewReader { value in
        grab(value, ScrollView(axes, showsIndicators: false) { content })
            .frame(width: 100, height: 100)
    }
}

/// Moves the offset without an ID, to tell a dead proxy from a failed ID lookup.
func offsetProbe(_ name: String) -> [() -> Void] {
    [
        {
            probe("\(name): before setContentOffset", proxy)
            proxy?.setContentOffset(CGPoint(x: 0, y: 300))
            probe("\(name): after setContentOffset", proxy)
        },
        {
            probe("\(name): later setContentOffset", proxy)
            expect(0, 300, "\(name): setContentOffset")
        },
    ]
}

struct Case {
    let name: String
    let view: AnyView
    let steps: [() -> Void]

    init<Content: View>(_ name: String, _ view: Content, _ steps: [() -> Void], then more: [() -> Void] = []) {
        self.name = name
        self.view = AnyView(view)
        self.steps = steps + more
    }
}

let anchorSteps: [() -> Void] = [
    { proxy?.scrollTo(80, anchor: .top) },
    { expect(0, 1600, "anchor top"); proxy?.scrollTo(80, anchor: .center) },
    { expect(0, 1560, "anchor center"); proxy?.scrollTo(80, anchor: .bottom) },
    { expect(0, 1520, "anchor bottom"); proxy?.scrollTo(78) },
    { expect(0, 1520, "anchor nil: a visible row does not move"); proxy?.scrollTo(10) },
    { expect(0, 200, "anchor nil: a row above reaches the top"); proxy?.scrollTo(40) },
    { expect(0, 720, "anchor nil: a row below reaches the bottom"); proxy?.scrollTo(100) },
    { expect(0, 720, "unknown id does nothing"); proxy?.scrollTo(99, anchor: .top) },
    { expect(0, 1900, "the offset is clamped to the content") },
]

let cases: [Case] = [
    Case("button", WithButton(action: { value in
        probe("button: before", value)
        value.scrollTo(80, anchor: .top)
        probe("button: after", value)
    }) { Rows() }, [
        { expect(0, 0, "button: starts at the top"); clickButton() },
        { probe("button: later", proxy); expect(0, 1600, "button: scrollTo from the action") },
    ], then: offsetProbe("button")),
    Case("onAppear", ScrollViewReader { value in
        ScrollView(showsIndicators: false) { Rows() }
            .frame(width: 100, height: 100)
            .onAppear {
                actionRuns += 1
                proxy = value
                probe("onAppear: before", value)
                value.scrollTo(50, anchor: .top)
                probe("onAppear: after", value)
            }
    }, [
        {
            probe("onAppear: later", proxy)
            check(actionRuns > 0, "onAppear: the action ran")
            expect(0, 1000, "onAppear: scrollTo")
            probe("onAppear: before second call", proxy)
            proxy?.scrollTo(50, anchor: .top)
            probe("onAppear: after second call", proxy)
        },
        {
            probe("onAppear: later second call", proxy)
            expect(0, 1000, "onAppear: the same proxy works after layout")
        },
    ], then: offsetProbe("onAppear")),
    Case("onChange", ChangeView(), [
        {
            logStage("onChange: click sending")
            clickButton()
            logStage("onChange: click sent")
        },
        {
            probe("onChange: later", proxy)
            check(actionRuns > 0, "onChange: the action ran")
            expect(0, 800, "onChange: scrollTo")
            probe("onChange: before second call", proxy)
            proxy?.scrollTo(40, anchor: .top)
            probe("onChange: after second call", proxy)
        },
        {
            probe("onChange: later second call", proxy)
            expect(0, 800, "onChange: the same proxy works later")
        },
    ], then: offsetProbe("onChange")),
    Case("append", AppendView(), [
        { clickButton() },
        { expect(0, 320, "append: the new row is reached in the same action") },
    ]),
    Case("anchors", scrolling(Rows()), anchorSteps),
    Case("anchorsInStack", ScrollViewReader { value in
        VStack(spacing: 0) {
            grab(value, ScrollView(showsIndicators: false) { Rows() })
                .frame(width: 100, height: 100)
        }
    }, anchorSteps),
    Case("padded", scrolling(
        VStack(spacing: 0) {
            Color.red.frame(width: 100, height: 200)
            Color.blue.frame(width: 100, height: 20).id("target")
            Color.red.frame(width: 100, height: 300)
        }
        .padding(.top, 30)
        .offset(y: 5)
    ), [
        { proxy?.scrollTo("target", anchor: .top) },
        { expect(0, 235, "padded and offset container") },
    ]),
    Case("horizontal", scrolling(
        HStack(spacing: 0) {
            ForEach(0..<20) { index in
                (index % 2 == 0 ? Color.red : Color.blue).frame(width: 50, height: 20).id(index)
            }
        },
        .horizontal
    ), [
        { proxy?.scrollTo(10, anchor: .leading) },
        { expect(500, 0, "horizontal: leading"); proxy?.scrollTo(10, anchor: .trailing) },
        { expect(450, 0, "horizontal: trailing") },
    ]),
    Case("nested", scrolling(
        VStack(spacing: 0) {
            ScrollView(.horizontal, showsIndicators: false) {
                HStack(spacing: 0) {
                    ForEach(0..<20) { index in
                        (index % 2 == 0 ? Color.green : Color.blue)
                            .frame(width: 50, height: 20)
                            .id("inner \(index)")
                    }
                }
            }
            .frame(width: 100, height: 20)
            Rows()
        }
    ), [
        { proxy?.scrollTo("inner 10", anchor: .leading) },
        {
            expect(500, 0, view: 1, "nested: the inner scroll view moves")
            expect(0, 0, "nested: the outer one does not")
            proxy?.scrollTo(30, anchor: .top)
        },
        {
            // The rows start below the 20 point inner view.
            expect(0, 620, "nested: a row of the outer scroll view")
        },
    ]),
    Case("insideScrollView", ScrollView(showsIndicators: false) {
        ScrollViewReader { value in grab(value, Rows()) }
    }.frame(width: 100, height: 100), [
        { proxy?.scrollTo(30, anchor: .top) },
        { expect(0, 600, "a reader inside the scroll view") },
    ]),
    Case("nestedReaders", ScrollViewReader { value in
        grab(value, ScrollViewReader { _ in
            ScrollView(showsIndicators: false) { Rows() }
        })
        .frame(width: 100, height: 100)
    }, [
        { proxy?.scrollTo(80, anchor: .top) },
        { expect(0, 1600, "nested readers: the outer proxy reaches the inner reader's rows") },
    ]),
    // Rows 5 to 9 have no id; only the last row has one.
    Case("rangeIDs", scrolling(
        VStack(spacing: 0) {
            ForEach(5..<10) { index in (index % 2 == 0 ? Color.red : Color.blue).frame(width: 100, height: 50) }
            Row(color: .green).id("end")
        }
    ), [
        { proxy?.scrollTo("end", anchor: .bottom) },
        { expect(0, 170, "range from 5: the row with an id"); proxy?.scrollTo(7, anchor: .top) },
        { expect(0, 170, "range from 5: 7 is not found without id"); proxy?.scrollTo(0, anchor: .top) },
        { expect(0, 170, "range from 5: 0 is not found without id") },
    ]),
    Case("newScrollView", LateView(), [
        { check(scrollViews().isEmpty, "new scroll view: none before the button"); clickButton() },
        { expect(0, 600, "new scroll view: reached by the action which creates it") },
    ]),
    // Removal comes last: a crash here hides nothing else.
    Case("removalStack", RemoveControl(isScrolled: false), [
        { clickButton() },
        { check(true, "removal control: a row of a stack") },
    ]),
    Case("removalScroll", RemoveControl(isScrolled: true), [
        { clickButton() },
        { check(true, "removal control: a row in a scroll view without a reader") },
    ]),
    Case("removalScroll5", RemoveControl(isScrolled: true, limit: 5), [
        { clickButton() },
        { check(true, "removal control: one of 5 rows in a scroll view") },
    ]),
    Case("removalStack100", RemoveControl(isScrolled: false, limit: 100), [
        { clickButton() },
        { check(true, "removal control: one of 100 rows of a stack") },
    ]),
    Case("removed", RemoveView(), [
        { proxy?.scrollTo(10, anchor: .top) },
        { expect(0, 200, "removed: before removing"); clickButton() },
        { expect(0, 200, "removed: a removed id does nothing") },
    ]),
]

let argument = CommandLine.arguments.dropFirst().first
if argument == "list" {
    cases.forEach { print($0.name) }
    exit(0)
}
let selected = cases.filter { argument == nil || $0.name == argument }
if selected.isEmpty {
    print("FAIL: no case \(argument ?? "")")
    exit(2)
}

/// Ends the process if the case is not cancelled in time. A stuck main thread
/// cannot run later cases, so there is nothing to continue with.
func watchdog(_ item: Case) -> DispatchWorkItem {
    let timeout = DispatchWorkItem {
        print("FAIL: \(item.name): watchdog")
        let answered = DispatchSemaphore(value: 0)
        DispatchQueue.main.async { answered.signal() }
        let responds = answered.wait(timeout: .now() + 1) == .success
        print("info: main queue \(responds ? "responds" : "does not respond")")
        _exit(1)
    }
    // Long, to tell a slow case from a stuck one.
    DispatchQueue.global().asyncAfter(deadline: .now() + 60, execute: timeout)
    return timeout
}

func run(case index: Int) {
    guard index < selected.count else {
        print(failures == 0 ? "PASS: swiftui_gui_scroll_reader" : "FAIL: \(failures) check(s)")
        exit(failures == 0 ? 0 : 1)
    }
    proxy = nil
    actionRuns = 0
    let timeout = watchdog(selected[index])
    caseStart = DispatchTime.now()
    logStage("\(selected[index].name): opening the window")
    let old = window
    let frame = NSRect(x: 100, y: 100, width: 100, height: 120)
    window = NSWindow(contentRect: frame, styleMask: [.titled], backing: .buffered, defer: false)
    window.isReleasedWhenClosed = false
    window.contentView = NSHostingView(rootView: selected[index].view)
    window.makeKeyAndOrderFront(nil)
    old?.close()
    run(step: 0, of: index, failures, timeout)
}

func printOffsets(_ label: String) {
    let origins = scrollViews().map { $0.contentView.bounds.origin }
    print("info: \(label): offsets \(origins)")
}

/// After a failed case, scrolls to a rectangle, which needs no ID lookup.
func probeRect(_ name: String, then next: @escaping () -> Void) {
    guard let proxy else {
        print("info: \(name): no proxy for scrollTo(rect:)")
        next()
        return
    }
    printOffsets("\(name): before scrollTo(rect:)")
    proxy.scrollTo(rect: CGRect(x: 400, y: 400, width: 1, height: 1), anchor: .topLeading)
    after(1) {
        printOffsets("\(name): after scrollTo(rect:)")
        next()
    }
}

/// Runs one step a second after the previous one.
func run(step: Int, of index: Int, _ failuresBefore: Int, _ timeout: DispatchWorkItem) {
    after(1) {
        guard step < selected[index].steps.count else {
            let next = {
                timeout.cancel()
                run(case: index + 1)
            }
            if failures > failuresBefore {
                probeRect(selected[index].name, then: next)
            } else {
                next()
            }
            return
        }
        logStage("\(selected[index].name): step \(step)")
        selected[index].steps[step]()
        run(step: step + 1, of: index, failuresBefore, timeout)
    }
}

let app = NSApplication.shared
app.setActivationPolicy(.regular)
app.activate(ignoringOtherApps: true)
after(1) { run(case: 0) }
app.run()
