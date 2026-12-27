import AppKit
import ImagePlayground
import PencilKit

// Prints numbers, booleans and whether something equals our own guess. Never a text that comes from the system.
setvbuf(stdout, nil, _IONBF, 0)
typealias Style = ImagePlaygroundStyle
@objc(ImageProbeDelegate) final class D: NSObject, ImagePlaygroundViewController.Delegate {
    var made = 0, cancelled = 0
    func imagePlaygroundViewController(_ c: ImagePlaygroundViewController, didCreateImageAt imageURL: URL) { made += 1 }
    func imagePlaygroundViewControllerDidCancel(_ c: ImagePlaygroundViewController) { cancelled += 1 }
}
func ids() {
    let g: [(String, Style, [String])] = [
        ("animation", .animation, ["animation"]), ("illustration", .illustration, ["illustration"]),
        ("sketch", .sketch, ["sketch"]), ("emoji", .emoji, ["emoji", "genmoji"]),
        ("external", .externalProvider, ["externalProvider", "external-provider", "external_provider", "external"])]
    for (n, s, w) in g { print("id", n, "guess", w.firstIndex(of: s.id) ?? -1, "length", s.id.count) }
    print("all count", Style.all.count, "order", Style.all.map { s in g.firstIndex { $0.1 == s } ?? -1 })
    let e = JSONEncoder(); e.outputFormatting = .sortedKeys
    let t = String(decoding: (try? e.encode([Style.sketch])) ?? Data(), as: UTF8.self)
    print("json guess", [#"[{"id":"sketch"}]"#, #"["sketch"]"#].firstIndex(of: t) ?? -1, "length", t.count)
    for (n, j) in [("known object", #"[{"id":"sketch"}]"#), ("known string", #"["sketch"]"#),
        ("unknown object", #"[{"id":"nosuch"}]"#), ("unknown string", #"["nosuch"]"#)] {
        let r = try? JSONDecoder().decode([Style].self, from: Data(j.utf8))
        print("decode", n, r != nil, r?.first == .sketch, r?.first?.id == "nosuch")
    }
}
@MainActor func controller() async {
    print("available", ImagePlaygroundViewController.isAvailable)
    let c = ImagePlaygroundViewController(), d = D()
    print("concepts", c.concepts.count, "source nil", c.sourceImage == nil, "delegate nil", c.delegate == nil)
    print("allowed is all", c.allowedGenerationStyles == Style.all, "count", c.allowedGenerationStyles.count,
        "selected index", Style.all.firstIndex(of: c.selectedGenerationStyle) ?? -1)
    print("policy automatic", c.personalizationPolicy == .automatic)
    print("class guess", NSStringFromClass(ImagePlaygroundViewController.self) == "ImagePlayground.ImagePlaygroundViewController")
    for s in ["sourceImage", "setSourceImage:", "delegate", "setDelegate:", "init"] { print("responds", s, c.responds(to: Selector(s))) }
    c.concepts = [.text("a"), .extracted(from: "b", title: nil), .drawing(PKDrawing())]
    print("concepts set", c.concepts.count)
    c.allowedGenerationStyles = [.sketch]
    print("selected after narrowing: sketch", c.selectedGenerationStyle == .sketch, "index", Style.all.firstIndex(of: c.selectedGenerationStyle) ?? -1)
    c.selectedGenerationStyle = .animation
    print("selected outside allowed: kept", c.selectedGenerationStyle == .animation, "allowed count", c.allowedGenerationStyles.count)
    c.allowedGenerationStyles = []
    print("allowed empty: count", c.allowedGenerationStyles.count)
    c.delegate = d
    print("delegate kept", c.delegate === d)
    let w = NSWindow(contentRect: NSRect(x: 0, y: 0, width: 300, height: 200), styleMask: [.titled], backing: .buffered, defer: false)
    w.contentViewController = NSViewController(); w.contentViewController!.view = NSView(frame: NSRect(x: 0, y: 0, width: 300, height: 200))
    w.orderFront(nil)
    w.contentViewController!.presentAsSheet(c)
    try? await Task.sleep(nanoseconds: 4_000_000_000)
    print("shown size", Int(c.view.frame.width), Int(c.view.frame.height), "preferred", Int(c.preferredContentSize.width), Int(c.preferredContentSize.height),
        "subviews", c.view.subviews.count, "sheet", w.attachedSheet != nil)
    print("made", d.made, "cancelled", d.cancelled)
}
@MainActor func rest() async {
    print("image of missing file nil", ImagePlaygroundConcept.image(URL(fileURLWithPath: "/nonexistent.png")) == nil)
    print("image of text file nil", ImagePlaygroundConcept.image(URL(fileURLWithPath: "/etc/hosts")) == nil)
    print("image of web address nil", ImagePlaygroundConcept.image(URL(string: "https://example.invalid/a.png")!) == nil)
    do { let c = try await ImageCreator(); print("creator made, styles", c.availableStyles.count) }
    catch let e as ImageCreator.Error {
        print("creator error notSupported", e == .notSupported, "unavailable", e == .unavailable, "code", (e as NSError).code)
    } catch { print("creator other error, code", (error as NSError).code) }
}
Task { @MainActor in
    ids(); await rest(); await controller(); print("done"); exit(0)
}
NSApplication.shared.setActivationPolicy(.accessory)
NSApplication.shared.run()
