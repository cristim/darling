import PencilKit
import UIKit
@MainActor func show(_ name: String, _ value: Any?) { print(name, value.map { "\($0)" } ?? "nil") }

@MainActor final class D: NSObject, @MainActor UIScribbleInteractionDelegate { }
@MainActor func test() async {
	show("pencil input expected", UIScribbleInteraction.isPencilInputExpected)
	let i = UIScribbleInteraction(delegate: D()); show("handling", i.isHandlingWriting); show("delegate", i.delegate == nil); show("view", i.view)
	let v = UIView(); v.addInteraction(i); show("view is ours", i.view === v); v.removeInteraction(i); show("view", i.view)
	// The class of PencilKit, by name only.
	if let c = NSClassFromString("PKScribbleInteraction") as? NSObject.Type {
		print("found, superclass", c.superclass() as Any, "is an interaction", c.conforms(to: UIInteraction.self))
		let o = c.init(); print("made"); if let x = o as? UIInteraction { show("view", x.view); v.addInteraction(x); show("view is ours", x.view === v) }
	} else { print("no such class") }
}
