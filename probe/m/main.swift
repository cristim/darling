import AppKit
import PaperKit

setvbuf(stdout, nil, _IONBF, 0)
let app = NSApplication.shared
app.setActivationPolicy(.accessory)
let fm = FileManager.default, dir = fm.temporaryDirectory.appendingPathComponent("view-\(getpid())")
try! fm.createDirectory(at: dir, withIntermediateDirectories: true)
let png = dir.appendingPathComponent("a.png"), text = dir.appendingPathComponent("a.txt"), locked = dir.appendingPathComponent("locked.txt"), folder = dir.appendingPathComponent("folder"), empty = dir.appendingPathComponent("empty.png"), none = dir.appendingPathComponent("none")
try! Data(base64Encoded: "iVBORw0KGgoAAAANSUhEUgAAABQAAAAKCAIAAAA7N+mxAAAAFUlEQVR42mP4z8BANmIY1TyqmRACADFExzlExWpRAAAAAElFTkSuQmCC")!.write(to: png)
try! Data("hello".utf8).write(to: text)
try! Data("hello".utf8).write(to: locked)
try! fm.setAttributes([.posixPermissions: 0], ofItemAtPath: locked.path)
try! Data().write(to: empty)
try! fm.createDirectory(at: folder, withIntermediateDirectories: true)

func ids(_ c: PaperViewController) -> [ObjectIdentifier] { c.children.map { ObjectIdentifier($0) } }
func wait() { RunLoop.main.run(until: Date().addingTimeInterval(1.5)) }
for (name, urls) in [("folder", [folder]), ("unreadable", [locked]), ("empty", [empty]), ("png, text", [png, text]), ("png, png", [png, png]), ("png, missing", [png, none]), ("missing, png", [none, png])] {
	let c = PaperViewController(nibName: nil, bundle: nil)
	c.view.setFrameSize(NSSize(width: 400, height: 300))
	var seen: [[ObjectIdentifier]] = []
	var kept: [NSViewController] = []
	for url in urls {
		c.display(url, readOnly: true)
		wait()
		kept += c.children // so that no address is used twice
		seen.append(ids(c))
		print(name, "after", url.lastPathComponent, "children", c.children.count, "subviews", c.view.subviews.count, "windows", app.windows.count, "sheet", app.modalWindow != nil)
	}
	if seen.count == 2 { print("  same child:", seen[0] == seen[1], "both kept:", Set(seen[0]).isSubset(of: Set(seen[1]))) }
}
// A child that somebody else added.
let c = PaperViewController(nibName: nil, bundle: nil), other = NSViewController(nibName: nil, bundle: nil)
other.view = NSView(frame: .zero)
c.addChild(other); c.view.addSubview(other.view)
c.display(png, readOnly: true); wait()
print("with a foreign child: children", c.children.count, "it stays", c.children.contains(other))
c.display(text, readOnly: true); wait()
print("second display: children", c.children.count, "it stays", c.children.contains(other))
