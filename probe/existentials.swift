import Foundation

// 40 bytes is an ordinary protocol, 16 one that only classes can conform to.
func size<T>(_: T.Type) -> (Int, Int) { (MemoryLayout<T>.size, MemoryLayout<T>.stride) }

guard dlopen("/System/Library/Frameworks/PaperKit.framework/PaperKit", RTLD_NOW) != nil else {
	print("PaperKit: \(String(cString: dlerror()))")
	exit(1)
}
for name in ["8PaperKit0aB19LiveStreamMessenger_p", "8PaperKit28ParticipantDetailsDataSource_p", "8PaperKit0aB20StreamableAttachment_p"] {
	if let type = _typeByName(name) {
		print(name, _openExistential(type, do: size), type is AnyObject.Type)
	} else {
		print(name, "not found")
	}
}
