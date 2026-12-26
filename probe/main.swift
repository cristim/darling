import AppKit
import PaperKit

setvbuf(stdout, nil, _IONBF, 0)
let app = NSApplication.shared
app.setActivationPolicy(.accessory)
let dir = FileManager.default.temporaryDirectory
// 200x100: left half red, right half blue; and the same drawing as a PDF page.
func paint(_ c: CGContext) {
	c.setFillColor(CGColor(red: 1, green: 0, blue: 0, alpha: 1)); c.fill(CGRect(x: 0, y: 0, width: 100, height: 100))
	c.setFillColor(CGColor(red: 0, green: 0, blue: 1, alpha: 1)); c.fill(CGRect(x: 100, y: 0, width: 100, height: 100))
}
let png = dir.appendingPathComponent("a.png"), pdf = dir.appendingPathComponent("a.pdf"), text = dir.appendingPathComponent("a.txt")
let bitmap = CGContext(data: nil, width: 200, height: 100, bitsPerComponent: 8, bytesPerRow: 0, space: CGColorSpace(name: CGColorSpace.sRGB)!, bitmapInfo: CGImageAlphaInfo.premultipliedLast.rawValue)!
paint(bitmap)
try! NSBitmapImageRep(cgImage: bitmap.makeImage()!).representation(using: .png, properties: [:])!.write(to: png)
var box = CGRect(x: 0, y: 0, width: 200, height: 100)
let page = CGContext(pdf as CFURL, mediaBox: &box, nil)!
page.beginPDFPage(nil); paint(page); page.endPDFPage(); page.closePDF()
try! "hello".write(to: text, atomically: true, encoding: .utf8)

func sample(_ view: NSView) -> String {
	guard let rep = view.bitmapImageRepForCachingDisplay(in: view.bounds) else { return "no bitmap" }
	view.cacheDisplay(in: view.bounds, to: rep)
	return [0.1, 0.3, 0.45, 0.55, 0.7, 0.9].map { x in
		let c = rep.colorAt(x: Int(Double(rep.pixelsWide) * x), y: rep.pixelsHigh / 2)?.usingColorSpace(.sRGB)
		return c.map { String(format: "%.1f/%.1f/%.1f/%.1f", $0.redComponent, $0.greenComponent, $0.blueComponent, $0.alphaComponent) } ?? "?"
	}.joined(separator: " ")
}
for (name, url) in [("png", png), ("pdf", pdf), ("text", text), ("missing", dir.appendingPathComponent("none.png"))] {
	for readOnly in [true, false] {
		let controller = PaperViewController(nibName: nil, bundle: nil)
		let window = NSWindow(contentRect: NSRect(x: 0, y: 0, width: 400, height: 300), styleMask: [.titled], backing: .buffered, defer: false)
		window.contentViewController = controller
		window.setContentSize(NSSize(width: 400, height: 300))
		window.orderFront(nil)
		controller.display(url, readOnly: readOnly)
		RunLoop.main.run(until: Date().addingTimeInterval(3))
		print(name, "readOnly", readOnly, "window", window.frame.size, "view", controller.view.frame, "subviews", controller.view.subviews.map { "\($0.frame)" }, "children", controller.children.count, "preferred", controller.preferredContentSize, "title", controller.title ?? "none")
		print("  first responder", window.firstResponder === window ? "window" : "other", "pixels", sample(controller.view))
		window.orderOut(nil)
	}
}
