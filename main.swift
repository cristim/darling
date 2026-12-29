import Darwin
import Foundation

setvbuf(stdout, nil, _IOLBF, 0)
let paths = [
	"/System/iOSSupport/System/Library/PrivateFrameworks/CallsAppUI.framework/CallsAppUI",
	"/System/Library/PrivateFrameworks/FaceTimeMessageStore.framework/FaceTimeMessageStore",
]
for p in paths {
	print("load", (p as NSString).lastPathComponent, dlopen(p, RTLD_NOW) != nil)
}

func check(_ label: String, _ mangled: String) {
	guard let t = _typeByName(mangled) else { print("\(label): none"); return }
	func info<T>(_: T.Type) -> String {
		"size=\(MemoryLayout<T>.size) stride=\(MemoryLayout<T>.stride) align=\(MemoryLayout<T>.alignment)"
	}
	let s = _openExistential(t, do: info)
	print("\(label): \(s)")
}

check("LegacyMailboxServiceProtocol_p", "10CallsAppUI28LegacyMailboxServiceProtocol_p")
check("RecentsDetailProvider_p", "10CallsAppUI21RecentsDetailProvider_p")
check("MessageType", "20FaceTimeMessageStore11MessageTypeO")
check("MailboxType", "20FaceTimeMessageStore11MailboxTypeO")
check("MessageStoreProvider", "20FaceTimeMessageStore20MessageStoreProviderO")
check("MessageStoreQuery", "20FaceTimeMessageStore17MessageStoreQueryO")
print("done")
