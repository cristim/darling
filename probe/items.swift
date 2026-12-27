import PencilKit
import UIKit
@MainActor func show(_ name: String, _ value: Any?) { print(name, value.map { "\($0)" } ?? "nil") }

@MainActor func test() async {
	let p = PKToolPicker()
	show("selected item", type(of: p.selectedToolItem)); show("id", p.selectedToolItem.identifier); show("accessory", p.accessoryItem)
	for i in p.toolItems { print("item", type(of: i), i.identifier) }
}
