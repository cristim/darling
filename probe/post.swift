// "post": an application that posts each case after a labelled control announcement made with AppKit's own API.
// "observe": starts "post" and prints every notification an AXObserver of that application receives.
import AppKit
import Accessibility

setvbuf(stdout, nil, _IOLBF, 0)
typealias A = AccessibilityNotification.Announcement
func priority(_ text: String, _ p: AttributeScopes.AccessibilityAttributes.AnnouncementPriorityAttribute.AnnouncementPriority) -> AttributedString {
    var s = AttributedString(text); s.accessibilitySpeechAnnouncementPriority = p; return s
}
let cases: [(String, () -> Void)] = [
    ("string", { A("text").post() }),
    ("empty string", { A("").post() }),
    ("attributed, no attributes", { A(AttributedString("text")).post() }),
    ("empty attributed", { A(AttributedString("")).post() }),
    ("high", { A(priority("text", .high)).post() }),
    ("default", { A(priority("text", .default)).post() }),
    ("low", { A(priority("text", .low)).post() }),
    ("high on the second run only", { A(AttributedString("one ") + priority("two", .high)).post() }),
    ("low then high", { A(priority("one ", .low) + priority("two", .high)).post() }),
    ("high then low", { A(priority("one ", .high) + priority("two", .low)).post() }),
    ("pitch", { var s = AttributedString("text"); s.accessibilitySpeechAdjustedPitch = 0.5; A(s).post() }),
    ("queued", { var s = AttributedString("text"); s.accessibilitySpeechAnnouncementsQueued = true; A(s).post() }),
    ("NSAttributedString", { A(NSAttributedString(string: "text", attributes: [.init("custom"): 1])).post() }),
    ("from another thread", { Thread.detachNewThread { A("text").post() } }),
    ("page scrolled", { AccessibilityNotification.PageScrolled("page").post() }),
    ("layout changed", { AccessibilityNotification.LayoutChanged(nil).post() }),
    ("screen changed", { AccessibilityNotification.ScreenChanged(nil).post() }),
]

final class Poster: NSObject, NSApplicationDelegate {
    var index = 0
    func applicationDidFinishLaunching(_ n: Notification) {
        print("ready")
        // The main thread stays free: the observer cannot register with an application that does not answer.
        Thread.detachNewThread { _ = readLine(); DispatchQueue.main.async { self.step() } }
    }
    func step() {
        guard index < cases.count else { DispatchQueue.main.asyncAfter(deadline: .now() + 1) { exit(0) }; return }
        let (name, body) = cases[index]; index += 1
        NSAccessibility.post(element: NSApp!, notification: .announcementRequested,
                             userInfo: [.announcement: "CASE \(name)", .priority: NSAccessibilityPriorityLevel.medium.rawValue])
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.3) {
            body()
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.4) { self.step() }
        }
    }
}

func describe(_ value: Any) -> String {
    let object = value as AnyObject
    if let a = object as? NSAttributedString { return "NSAttributedString<\(a)>".replacingOccurrences(of: "\n", with: " ") }
    if let n = object as? NSNumber { return "NSNumber<\(n)>" }
    if let s = object as? NSString { return "NSString<\(s)>" }
    if CFGetTypeID(object) == AXUIElementGetTypeID() { return "AXUIElement" }
    return "\(type(of: value))<\(value)>"
}

if CommandLine.arguments.contains("post") {
    let app = NSApplication.shared
    let delegate = Poster()
    app.delegate = delegate
    app.setActivationPolicy(.regular)
    app.run()
} else {
    print("observer trusted: \(AXIsProcessTrusted())")
    let child = Process(), out = Pipe(), input = Pipe()
    child.executableURL = Bundle.main.executableURL
    child.arguments = ["post"]; child.standardOutput = out; child.standardInput = input
    try! child.run()
    _ = out.fileHandleForReading.availableData // "ready"
    var observer: AXObserver?
    let pid = child.processIdentifier
    let created = AXObserverCreateWithInfoCallback(pid, { _, element, name, info, _ in
        var role: CFTypeRef?
        AXUIElementCopyAttributeValue(element, kAXRoleAttribute as CFString, &role)
        let entries = (info as NSDictionary).map { "\($0.key)=\(describe($0.value))" }.sorted()
        print("\(name) role=\(role.map { "\($0)" } ?? "nil") \(entries)")
    }, &observer)
    print("create: \(created.rawValue)")
    let app = AXUIElementCreateApplication(pid)
    for name in ["AXAnnouncementRequested", "AXLayoutChanged"] {
        print("add \(name): \(AXObserverAddNotification(observer!, app, name as CFString, nil).rawValue)")
    }
    CFRunLoopAddSource(CFRunLoopGetMain(), AXObserverGetRunLoopSource(observer!), .defaultMode)
    input.fileHandleForWriting.write(Data("go\n".utf8))
    child.terminationHandler = { p in print("poster exit \(p.terminationStatus)"); exit(0) }
    CFRunLoopRunInMode(.defaultMode, 40, false)
    print("observer timed out"); child.terminate(); exit(1)
}
