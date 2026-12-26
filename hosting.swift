import SwiftUI
import UIKit

var failures = 0
func check(_ ok: Bool, _ what: String) { if !ok { print("FAIL \(what)"); failures += 1 } }
MainActor.assumeIsolated {
	let c = UIHostingController(rootView: Text("x"))
	check(c.sizingOptions == [] && c.safeAreaRegions == .all, "defaults")
	check(!c._disableSafeArea, "_disableSafeArea default")
	c._disableSafeArea = true
	check(c._disableSafeArea && c.safeAreaRegions == .all, "_disableSafeArea")
	check(UIHostingControllerSizingOptions.preferredContentSize.rawValue == 1, "preferredContentSize")
	check(UIHostingControllerSizingOptions.intrinsicContentSize.rawValue == 2, "intrinsicContentSize")
	c.sizingOptions = [.preferredContentSize, .intrinsicContentSize]
	c.safeAreaRegions = []
	check(c.sizingOptions.rawValue == 3 && c.safeAreaRegions == [], "set")
	c.sizingOptions.remove(.preferredContentSize)
	c.safeAreaRegions.insert(.keyboard)
	check(c.sizingOptions == .intrinsicContentSize && c.safeAreaRegions == .keyboard, "modify")
}
print(failures == 0 ? "PASS" : "\(failures) checks failed")
exit(failures == 0 ? 0 : 1)
