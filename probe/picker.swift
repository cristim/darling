import PencilKit
import UIKit
@MainActor func show(_ name: String, _ value: Any?) { print(name, value.map { "\($0)" } ?? "nil") }

@MainActor final class Watcher: NSObject, @MainActor PKToolPickerObserver {
	func toolPickerSelectedToolDidChange(_ p: PKToolPicker) { print("  observer: tool", type(of: p.selectedTool)) }
	func toolPickerIsRulerActiveDidChange(_ p: PKToolPicker) { print("  observer: ruler", p.isRulerActive) }
	func toolPickerVisibilityDidChange(_ p: PKToolPicker) { print("  observer: visible", p.isVisible) }
	func toolPickerFramesObscuredDidChange(_ p: PKToolPicker) { print("  observer: frames") }
}
final class Field: UIView { override var canBecomeFirstResponder: Bool { true } }
@MainActor func test() async {
	let p = PKToolPicker(), w = Watcher()
	if let t = p.selectedTool as? PKInkingTool { print("tool ink", t.inkType, t.width, t.color) } else { print("tool", type(of: p.selectedTool)) }
	show("ruler", p.isRulerActive); show("visible", p.isVisible); show("autosave", p.stateAutosaveName); show("policy", p.showsDrawingPolicyControls)
	show("style", p.overrideUserInterfaceStyle.rawValue); show("color style", p.colorUserInterfaceStyle.rawValue)
	p.addObserver(w); print("set tool"); p.selectedTool = PKInkingTool(.marker, color: .blue, width: 20)
	if let t = p.selectedTool as? PKInkingTool { print("tool ink", t.inkType, t.width, t.color) }
	print("same tool again"); p.selectedTool = p.selectedTool; print("eraser"); p.selectedTool = PKEraserTool(.vector); print("lasso"); p.selectedTool = PKLassoTool()
	print("ruler"); p.isRulerActive = true; p.isRulerActive = true; print("autosave"); p.stateAutosaveName = "x"; show("autosave", p.stateAutosaveName)
	let v = Field(frame: CGRect(x: 0, y: 0, width: 100, height: 100)); print("obscured", p.frameObscured(in: v))
	print("visible for a view that is not first responder"); p.setVisible(true, forFirstResponder: v); show("visible", p.isVisible)
	if let scene = UIApplication.shared.connectedScenes.first as? UIWindowScene { print("scene"); let win = UIWindow(windowScene: scene); win.addSubview(v); win.makeKeyAndVisible() } else { let win = UIWindow(frame: CGRect(x: 0, y: 0, width: 400, height: 300)); win.addSubview(v); win.makeKeyAndVisible() }
	print("first responder", v.becomeFirstResponder()); show("visible", p.isVisible)
	print("hide"); p.setVisible(false, forFirstResponder: v); show("visible", p.isVisible)
	p.removeObserver(w); print("no observer"); p.isRulerActive = false; try? await Task.sleep(nanoseconds: 1_000_000_000)
}
