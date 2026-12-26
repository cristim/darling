import SwiftUI
import UIKit
// Which slot of the class a call of each public method uses: each slot of our own subclass is replaced in turn.
class Plain: UIHostingController<Text> {}
var hit = false
let recorder: @convention(c) (Double, Double) -> CGSize = { _, _ in hit = true; return CGSize(width: 1, height: 2) }
MainActor.assumeIsolated {
	let c = Plain(rootView: Text("a"))
	let ints = unsafeBitCast(Plain.self, to: UnsafePointer<UInt32>.self), words = unsafeBitCast(Plain.self, to: UnsafeMutablePointer<UInt>.self)
	let n = Int(ints[14] - ints[15]) / 8, mine = unsafeBitCast(recorder, to: UInt.self)
	func find(_ name: String, _ call: () -> Void) { var at: [String] = []; for i in 10..<n { let old = words[i]; if old < 0x100000000 { continue }; words[i] = mine; hit = false; call(); words[i] = old; if hit { at.append("0x" + String(i * 8, radix: 16)) } }; print("P \(name) uses", at, "of", n) }
	find("sizeThatFits") { _ = c.sizeThatFits(in: CGSize(width: 10, height: 10)) }
	print("P defaults disableSafeArea", c._disableSafeArea)
	find("disableSafeArea getter") { _ = c._disableSafeArea }
	find("disableSafeArea setter") { c._disableSafeArea = true }
	c._disableSafeArea = true; print("P after true:", c._disableSafeArea, "regions", c.safeAreaRegions.rawValue)
	c._disableSafeArea = false; print("P after false:", c._disableSafeArea, "regions", c.safeAreaRegions.rawValue)
	c.safeAreaRegions = []; print("P regions none:", c._disableSafeArea); c.safeAreaRegions = .keyboard; print("P regions keyboard:", c._disableSafeArea)
}
print("P end")
