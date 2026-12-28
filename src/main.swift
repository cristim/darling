// Behaviour of FaceTimeMac's URL functions, by name. Prints yes/no and numbers only.
import Darwin
import FaceTimeMac
import Foundation
setvbuf(stdout, nil, _IOLBF, 0)
let id = "9F1C2C9E-6E7A-4B0B-8B1E-0123456789AB"
for s in ["tel:5550100", "tel://5550100", "TEL:5550100", "telephony:5550100", "tel-phoneapp:5550100", "phoneapp://x", "facetime:nobody@example.com", "facetime-audio:5550100",
	"facetime-group:x", "facetime-open-link:x", "vmshow:", "vmshow://", "vmshow://?id=\(id)", "vmshow://\(id)", "vmshow:\(id)", "vmshow://x/\(id)", "vmshow://message?uuid=\(id)", "vmshow://?uuid=\(id)", "vmshow://?message=\(id)",
	"https://facetime.apple.com/join", "https://example.com/", "mailto:nobody@example.com"] {
	let u = URL(string: s)!
	print("\(s): telephony \(u.isTelephonyURL), voicemail \(u.isPhoneAppVoicemailURL), link details \(u.isFaceTimeAppViewLinkDetailsURL), message \(u.voicemailMessageUUID.map { $0.uuidString == id } as Any)")
}
let m = LaunchByUrlMonitor(), u = URL(string: "tel:5550100")!, a = NSUserActivity(activityType: "com.apple.facetime.handoff")
print("monitor: url \(m.isReceivedWithLaunchPayload(url: u)) \(m.isReceivedWithLaunchPayload(url: u)), activity \(m.isReceivedWithLaunchPayload(userActivity: a)) \(m.isReceivedWithLaunchPayload(userActivity: a))")
let n = LaunchByUrlMonitor()
print("new monitor, activity first: \(n.isReceivedWithLaunchPayload(userActivity: a)), then url \(n.isReceivedWithLaunchPayload(url: u))")
let h = dlopen("/System/iOSSupport/System/Library/PrivateFrameworks/FaceTimeMac.framework/FaceTimeMac", RTLD_NOW)
// Swift string constants behind an addressor: equal to our one guess or not, and the length.
func text(_ sym: String, _ guess: String) {
	guard let p = dlsym(h, sym) else { print("\(sym) absent"); return }
	let s = unsafeBitCast(p, to: (@convention(c) () -> UnsafeRawPointer).self)().load(as: String.self)
	print("\(sym): equal \(s == guess), length \(s.count)")
}
text("$s11FaceTimeMac0C21DockMenuItemsProviderC04dockE8ItemTypeSSvau", "dockMenuItemType")
text("$s11FaceTimeMac0C21DockMenuItemsProviderC17callIdentifierKeySSvau", "callIdentifier")
if let p = dlsym(h, "$sSo18NSNotificationNamea11FaceTimeMacE20recentsBecameVisibleABvau") {
	let s = unsafeBitCast(p, to: (@convention(c) () -> UnsafeRawPointer).self)().load(as: NSString.self)
	print("recentsBecameVisible: equal \(s == "recentsBecameVisible"), length \(s.length)")
}
print("done")
