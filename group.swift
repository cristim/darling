import Foundation
import UIKit
var failures = 0
func check(_ c: Bool, _ w: String) { if !c { print("FAIL \(w)"); failures += 1 } }
MainActor.assumeIsolated {
    let item = UIBarButtonItem(title: "a", style: .plain, target: nil, action: nil)
    let representative = UIBarButtonItem(title: "b", style: .plain, target: nil, action: nil)
    let group = UIBarButtonItemGroup.fixedGroup(representativeItem: representative, items: [item])
    check(group.barButtonItems.count == 1 && group.barButtonItems.first === item, "group items")
    check(group.representativeItem === representative, "representative item")
    check(UIBarButtonItemGroup.fixedGroup(items: [item]).representativeItem == nil, "default representative item")
}
if failures == 0 { print("PASS") }
