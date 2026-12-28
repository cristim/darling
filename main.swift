// Sizes of protocol types and of a few types of the frameworks that Phone and FaceTime import, by name (_typeByName).
// 16 bytes for a protocol type: class-bound; 40 bytes: not.
import Darwin
import Foundation
setvbuf(stdout, nil, _IOLBF, 0)
let ios = "/System/iOSSupport"
for (l, p) in [("FaceTimeMac", ios), ("ConversationKit", ios), ("FaceTimeAuthentication", ios), ("FaceTimeMacHelperCore", ""), ("CallsAppUI", ios), ("CallsAppServices", ios), ("FaceTimeMessageStore", ""), ("CallHistory", "")] {
	print("load \(l) \(dlopen("\(p)/System/Library/PrivateFrameworks/\(l).framework/\(l)", RTLD_NOW) != nil)")
}
func size<T>(_: T.Type) -> (Int, Int) { (MemoryLayout<T>.size, MemoryLayout<T>.alignment) }
func one(_ module: String, _ path: [(String, String)], _ suffix: String = "") {
	let name = "\(module.count)\(module)" + path.map { "\($0.0.count)\($0.0)\($0.1)" }.joined() + suffix
	guard let t = _typeByName(name) else { print("\(name): none"); return }
	let s = _openExistential(t, do: size)
	print("\(name): size \(s.0) align \(s.1) class \(t is AnyClass)")
}
for (m, ps) in [("FaceTimeAuthentication", ["DaemonConnectionControlling"]), ("ConversationKit", ["PowerSaverObserver", "PowerSaverManaging", "RecentsControllable", "RecentCallProviding"]), ("FaceTimeMacHelperCore", ["MacHelper"]),
	("FaceTimeMac", ["AppRuntime", "RecentsController", "SceneControllerProtocol", "NotificationServiceManagerProtocol"]), ("CallsAppUI", ["RecentsDetailProvider"]), ("CallsAppServices", ["RecentsControllable"])] {
	for p in ps { one(m, [(p, "")], "_p") }
}
one("FaceTimeMac", [("AppMode", "O")])
one("FaceTimeMac", [("LaunchContext", "C")])
one("FaceTimeMac", [("LaunchContext", "V")])
one("FaceTimeMac", [("Defaults", "C")])
one("FaceTimeMac", [("Defaults", "V")])
one("FaceTimeMac", [("DockMenuBuilder", "C")])
one("FaceTimeMac", [("VideoMenuHandler", "C")])
one("FaceTimeMac", [("MacApplicationController", "C")])
one("FaceTimeMac", [("MacApplicationController", "C"), ("RootViewControllerPresentation", "V")])
one("FaceTimeMac", [("MacDockMenuItemsProvider", "C")])
one("FaceTimeMac", [("MacDockMenuItemsProvider", "V")])
one("FaceTimeMac", [("MacDockMenuItemsProvider", "O")])
one("FaceTimeMac", [("MacHelperBundle", "O")])
one("FaceTimeMac", [("MacHelperBundle", "V")])
one("FaceTimeMac", [("MacHelperBundle", "C")])
one("FaceTimeMacHelperCore", [("AlertConfiguration", "V")])
one("FaceTimeMacHelperCore", [("AlertConfiguration", "C")])
one("FaceTimeSettingsUI", [("SettingsToolBarItem", "O")])
one("FaceTimeMessageStore", [("MessageType", "O")])
// Field offsets that the applications read (one number each).
let h = dlopen("\(ios)/System/Library/PrivateFrameworks/FaceTimeMac.framework/FaceTimeMac", RTLD_NOW)
for s in WVD { if let p = dlsym(h, s) { print("\(s) = \(p.load(as: Int.self))") } else { print("\(s) absent") } }
print("done")
