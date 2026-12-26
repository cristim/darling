// Facts about PaperKit.PaperViewController, which Preview uses: its superclass, how it is made, and what it shows for a file.
import AppKit
import ObjectiveC

setvbuf(stdout, nil, _IONBF, 0)
print("dlopen", dlopen("/System/Library/Frameworks/PaperKit.framework/PaperKit", RTLD_NOW) != nil)
_ = NSApplication.shared
guard let type = _typeByName("8PaperKit0A14ViewControllerC") ?? NSClassFromString("PaperKit.PaperViewController") else { print("no such type"); exit(1) }
var c: AnyClass? = type as? AnyClass
while let k = c { print("class", NSStringFromClass(k)); c = class_getSuperclass(k) }
guard let controllerClass = type as? NSViewController.Type else { print("not a view controller"); exit(0) }
let controller = controllerClass.init(nibName: nil, bundle: nil)
print("made", controller.title ?? "no title", controller.preferredContentSize)
let view = controller.view
print("view", NSStringFromClass(Swift.type(of: view)), "superclass", view.superclass.map { NSStringFromClass($0) } ?? "none", "frame", view.frame, "subviews", view.subviews.count)
print("first responder", view.acceptsFirstResponder, "flipped", view.isFlipped, "undo manager", controller.undoManager != nil)
