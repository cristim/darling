import SwiftUI
import UIKit
// Which slot of the class each overridable public method uses: the one that differs in a subclass that overrides it.
class Size: UIHostingController<Text> { override func sizeThatFits(in s: CGSize) -> CGSize { CGSize(width: 1, height: 2) } }
class Options: UIHostingController<Text> { override var sizingOptions: UIHostingControllerSizingOptions { get { super.sizingOptions } set { super.sizingOptions = newValue } } }
class Plain: UIHostingController<Text> {}
func words(_ c: AnyClass, _ n: Int) -> [UInt] { let p = unsafeBitCast(c, to: UnsafePointer<UInt>.self); return (0..<n).map { p[$0] } }
MainActor.assumeIsolated {
	_ = Size(rootView: Text("a")); _ = Options(rootView: Text("a")); _ = Plain(rootView: Text("a")); _ = UIHostingController(rootView: Text("a"))
	let base: AnyClass = UIHostingController<Text>.self
	let size = Int(unsafeBitCast(base, to: UnsafePointer<UInt32>.self)[14]), address = Int(unsafeBitCast(base, to: UnsafePointer<UInt32>.self)[15]), n = (size - address) / 8
	print("P class size \(size) address point \(address): \(n) words after it")
	for (name, c) in [("plain", Plain.self as AnyClass), ("sizeThatFits", Size.self), ("sizingOptions", Options.self)] { let a = words(base, n), b = words(c, n); print("P \(name) differs at", (9..<n).filter { a[$0] != b[$0] }.map { "0x" + String($0 * 8, radix: 16) }) }
	for s in [CGSize(width: 1000, height: 1000), CGSize(width: 0, height: 0), CGSize(width: 40, height: 1000), CGSize(width: CGFloat.infinity, height: CGFloat.infinity)] {
		print("P Text", s, UIHostingController(rootView: Text("Hello there, Darling")).sizeThatFits(in: s), "frame", UIHostingController(rootView: Color.red.frame(width: 30, height: 20)).sizeThatFits(in: s), "color", UIHostingController(rootView: Color.red).sizeThatFits(in: s), "empty", UIHostingController(rootView: EmptyView()).sizeThatFits(in: s))
	}
}
print("P end")
