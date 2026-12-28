// Kinds, superclasses and sizes of the ConversationKit types that FaceTime imports, by name (_typeByName and public
// functions of the Objective-C runtime). Nothing is reported, called or listed.
import Darwin
import Foundation
import ObjectiveC
setvbuf(stdout, nil, _IOLBF, 0)
let p = "/System/iOSSupport/System/Library/PrivateFrameworks/ConversationKit.framework/ConversationKit"
print("load \(dlopen(p, RTLD_NOW) != nil)")
func size<T>(_: T.Type) -> (Int, Int) { (MemoryLayout<T>.size, MemoryLayout<T>.alignment) }
func one(_ path: [(String, String)], _ suffix: String = "") {
	let label = path.map(\.0).joined(separator: ".") + " " + path.last!.1 + suffix
	guard let t = _typeByName("15ConversationKit" + path.map { "\($0.0.count)\($0.0)\($0.1)" }.joined() + suffix) else { print("\(label): none"); return }
	let s = _openExistential(t, do: size)
	guard let c = t as? AnyClass else { print("\(label): size \(s.0) align \(s.1)"); return }
	var chain: [String] = [], k: AnyClass? = class_getSuperclass(c)
	while let x = k { chain.append(NSStringFromClass(x)); k = class_getSuperclass(x) }
	print("\(label): class, instance \(class_getInstanceSize(c)), runtime name \(NSStringFromClass(c)), superclasses \(chain.joined(separator: " > "))")
}
for c in ["ReportSpamManager", "Features", "RecentsListViewController", "ButtonsStackViewController", "RecentsListSuggestionFetcher", "CallControlsFullScreenStatusView", "CallControlsFullScreenStatusViewModel", "VideoStatusProvider"] { one([(c, "C")]) }
for s in ["RecentCallItemMetadata", "ConversationLink", "ParticipantList", "RecentsCallItem", "LinkDetailHeader", "RecentsCallHandle"] { one([(s, "V")]) }
for e in ["RecentsCallItemType", "RecentsCallHandleType", "DetailsViewPopoverConstants"] { one([(e, "O")]) }
for q in ["SpamModelable", "WeaklyHoldable", "PowerSaverObserver", "PowerSaverManaging", "HistoryItemProtocol", "RecentCallProviding", "RecentsControllable", "RecentCallProviderDelegate", "RecentCallDetailControllerFactoryProtocol", "RecentsListViewControllerMacCatalystDelegate", "CallControlsFullScreenStatusViewing", "VideoStatusProviding"] { one([(q, "")], "_p") }
one([("RecentsListViewController", "C"), ("VoicemailDetailBuilding", "")], "_p")
print("CNKFeatures \(objc_getClass("CNKFeatures") != nil)")
if let c = _typeByName("15ConversationKit17ReportSpamManagerC") as? NSObject.Type { let o = c.init(); print("ReportSpamManager init works: \(type(of: o) == c)") }
print("done")
