// Times a selectable list with the row count given as the only argument.
// Needs a window server. Exits 0 whenever it measured, whatever the numbers.
import AppKit
import SwiftUI

setvbuf(stdout, nil, _IONBF, 0)
// Read by AppKit at the first wheel event: a step then scrolls at once, not over timer ticks.
setenv("DARLING_APPKIT_SMOOTH_SCROLL", "0", 1)

func broken(_ reason: String) -> Never {
    print("FAIL:", reason)
    exit(1)
}

guard CommandLine.arguments.count == 2, let rowCount = Int(CommandLine.arguments[1]), rowCount >= 100 else {
    broken("usage: swiftui_gui_large_lists <rows, at least 100>")
}

DispatchQueue.global().asyncAfter(deadline: .now() + 120) {
    broken("watchdog")
}

// Prints the main thread's frames every five seconds, so that a hang shows where it is.
// The addresses are resolved on the host; images give each one's file and offset.
@_silgen_name("backtrace")
func frames(_ buffer: UnsafeMutablePointer<UnsafeMutableRawPointer?>, _ size: Int32) -> Int32
@_silgen_name("backtrace_symbols_fd")
func printFrames(_ buffer: UnsafeMutablePointer<UnsafeMutableRawPointer?>, _ size: Int32, _ descriptor: Int32)
let sampleFrames = UnsafeMutablePointer<UnsafeMutableRawPointer?>.allocate(capacity: 128)
let mainThread = pthread_self()
signal(SIGUSR1) { _ in
    printFrames(sampleFrames, frames(sampleFrames, 128), 1)
}
let sampler = Thread {
    for number in 1...4 {
        sleep(5)
        print("sample \(number):")
        pthread_kill(mainThread, SIGUSR1)
    }
}
sampler?.start()

let rowHeight: CGFloat = 20
var picked: Int?

struct LargeList: View {
    let count: Int
    @State private var selection: Int?

    var body: some View {
        List(selection: Binding<Int?>(get: { selection }, set: { selection = $0; picked = $0 })) {
            ForEach(0..<count, id: \.self) { index in
                Text(verbatim: "Row \(index)").frame(height: 20)
            }
        }
        .frame(width: 300, height: 400)
    }
}

func now() -> Double {
    Double(DispatchTime.now().uptimeNanoseconds) / 1e9
}

/// Runs the run loop, layout and drawing until they stay idle, and returns
/// the milliseconds from `start` to the last pass that did work.
func settle(_ window: NSWindow, since start: Double) -> Double {
    var lastBusy = now()
    // The last pass that clearly did work, for a machine where even an idle pass is slower than the limits below.
    var lastHeavy = lastBusy
    var idle = 0
    while idle < 10 {
        let passStart = now()
        window.contentView?.layoutSubtreeIfNeeded()
        window.displayIfNeeded()
        let drawn = now()
        RunLoop.current.run(until: Date(timeIntervalSinceNow: 0.002))
        let end = now()
        if drawn - passStart > 0.001 || end - drawn > 0.006 {
            lastBusy = end
            idle = 0
        } else {
            idle += 1
        }
        if drawn - passStart > 0.005 || end - drawn > 0.02 { lastHeavy = end }
        if end - lastHeavy > 3 {
            print(String(format: "info: never idle: last pass drew for %.2f ms, run loop took %.2f ms",
                         (drawn - passStart) * 1000, (end - drawn) * 1000))
            return (lastHeavy - start) * 1000
        }
    }
    return (lastBusy - start) * 1000
}

func viewport(in view: NSView) -> NSScrollView? {
    if let found = view as? NSScrollView { return found }
    return view.subviews.lazy.compactMap { viewport(in: $0) }.first
}

var clickTime = 0.0

func click(row: Int, in list: NSScrollView, window: NSWindow) {
    guard let document = list.contentView.subviews.first else { broken("no document view") }
    let point = NSPoint(x: document.bounds.midX, y: (CGFloat(row) + 0.5) * rowHeight)
    let location = document.convert(point, to: nil)
    clickTime += 2
    for (number, type) in [NSEvent.EventType.leftMouseDown, .leftMouseUp].enumerated() {
        let event: NSEvent? = NSEvent.mouseEvent(
            with: type, location: location, modifierFlags: [],
            timestamp: clickTime + Double(number) / 10, windowNumber: window.windowNumber, context: nil,
            eventNumber: number + 1, clickCount: 1, pressure: number == 0 ? 1 : 0
        )
        guard let event else { broken("no mouse event") }
        window.sendEvent(event)
    }
}

/// Three lines down. Looked up at run time: the CoreGraphics call and the
/// NSEvent initializer have no Swift spelling that is certain here.
func wheelEvent() -> NSEvent {
    typealias Create = @convention(c) (OpaquePointer?, UInt32, UInt32, Int32, Int32, Int32) -> OpaquePointer?
    typealias Wrap = @convention(c) (AnyClass, Selector, OpaquePointer) -> Unmanaged<NSEvent>?
    let selector = NSSelectorFromString("eventWithCGEvent:")
    guard let symbol = dlsym(UnsafeMutableRawPointer(bitPattern: -2), "CGEventCreateScrollWheelEvent2"),
          let method = class_getClassMethod(NSEvent.self, selector) else {
        broken("no way to make a wheel event")
    }
    let create = unsafeBitCast(symbol, to: Create.self)
    let wrap = unsafeBitCast(method_getImplementation(method), to: Wrap.self)
    let lineUnit: UInt32 = 1
    guard let cgEvent = create(nil, lineUnit, 1, -3, 0, 0),
          let event = wrap(NSEvent.self, selector, cgEvent)?.takeUnretainedValue() else {
        broken("no wheel event")
    }
    return event
}

/// Runs `step` once to warm up, then returns the median of five more runs.
func median(_ step: (Int) -> Double) -> Double {
    _ = step(0)
    return (1...5).map(step).sorted()[2]
}

func residentMegabytes() -> Double {
    var info = mach_task_basic_info()
    var count = mach_msg_type_number_t(MemoryLayout<mach_task_basic_info>.size / MemoryLayout<natural_t>.size)
    let result = withUnsafeMutablePointer(to: &info) { pointer in
        pointer.withMemoryRebound(to: integer_t.self, capacity: Int(count)) {
            task_info(mach_task_self_, task_flavor_t(MACH_TASK_BASIC_INFO), $0, &count)
        }
    }
    guard result == KERN_SUCCESS, info.resident_size > 0 else { broken("task_info returned \(result)") }
    return Double(info.resident_size) / 1_048_576
}

func report(_ name: String, _ milliseconds: Double, limit: Double) {
    let verdict = milliseconds > limit ? "over limit" : "within limit"
    print(String(format: "%@: %.0f ms (%@, %.0f ms)", name, milliseconds, verdict, limit))
}

let app = NSApplication.shared
app.setActivationPolicy(.regular)
app.finishLaunching()
let frame = NSRect(x: 100, y: 100, width: 300, height: 400)
let window = NSWindow(contentRect: frame, styleMask: [.titled], backing: .buffered, defer: false)
window.title = "List of \(rowCount) rows"

let launch = now()
window.contentView = NSHostingView(rootView: LargeList(count: rowCount))
print("step: content view set")
window.makeKeyAndOrderFront(nil)
print("step: window ordered front")
app.activate(ignoringOtherApps: true)
let firstLayout = settle(window, since: launch)
print("step: first layout settled")

guard let content = window.contentView, let list = viewport(in: content),
      let document = list.contentView.subviews.first else {
    broken("no list viewport")
}
guard document.frame.height >= CGFloat(rowCount) * rowHeight else {
    broken("document is \(document.frame.height) pt high: rows are missing")
}
print("rows: \(rowCount)")
report("first layout", firstLayout, limit: 2000)

let wheel = median { _ in
    let origin = list.contentView.bounds.origin.y
    let event = wheelEvent()
    let start = now()
    list.scrollWheel(with: event)
    let time = settle(window, since: start)
    guard list.contentView.bounds.origin.y != origin else { broken("the wheel step did not scroll") }
    return time
}
report("wheel step", wheel, limit: 100)

let firstVisible = Int((list.contentView.bounds.minY / rowHeight).rounded(.up))
let selectionChange = median { run in
    let row = firstVisible + 2 + run % 2
    let start = now()
    click(row: row, in: list, window: window)
    let time = settle(window, since: start)
    guard picked == row else { broken("click on row \(row) selected \(String(describing: picked))") }
    return time
}
report("selection change", selectionChange, limit: 100)

print(String(format: "resident memory: %.0f MB", residentMegabytes()))
print("DONE: swiftui_gui_large_lists \(rowCount)")
exit(0)
