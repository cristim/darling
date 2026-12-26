import SwiftUI
import UIKit
func p(_ s: String) { print("P " + s) }
@main struct Probe {
	@MainActor static func main() {
		let c = UIHostingController(rootView: Text("x"))
		p("new: sizing \(c.sizingOptions.rawValue) regions \(c.safeAreaRegions == .all) raw \(c.safeAreaRegions.rawValue)")
		p("constants: preferredContentSize \(UIHostingControllerSizingOptions.preferredContentSize.rawValue) intrinsicContentSize \(UIHostingControllerSizingOptions.intrinsicContentSize.rawValue) type \(type(of: c.sizingOptions.rawValue))")
		p("regions: all \(SafeAreaRegions.all.rawValue) container \(SafeAreaRegions.container.rawValue) keyboard \(SafeAreaRegions.keyboard.rawValue)")
		c.sizingOptions = [.preferredContentSize, .intrinsicContentSize]; c.safeAreaRegions = []
		p("set: sizing \(c.sizingOptions.rawValue) regions \(c.safeAreaRegions.rawValue)")
		c.sizingOptions.remove(.preferredContentSize); c.safeAreaRegions.insert(.keyboard)
		p("modify: sizing \(c.sizingOptions.rawValue) regions \(c.safeAreaRegions.rawValue)")
		let s = c.sizeThatFits(in: CGSize(width: 1000, height: 1000)); p("sizeThatFits \(s)")
		p("end")
	}
}
