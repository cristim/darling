// URLResourceValues.addedToDirectoryDate over NSURLAddedToDirectoryDateKey. CoreFoundation does not
// answer the key yet, so asking for it must not throw; a temporary value shows that the getter reads
// this key. Exits non-zero on failure.

import Foundation

var failures = 0
func check(_ ok: Bool, _ what: String) {
	print("\(ok ? "PASS" : "FAIL"): \(what)")
	if !ok { failures += 1 }
}

let path = NSTemporaryDirectory() + "darling-url-added-date-\(getpid())"
let fd = open(path, O_CREAT | O_EXCL | O_WRONLY, 0o600)
check(fd >= 0, "create file")
if fd >= 0 { close(fd) }

do {
	let values = try URL(fileURLWithPath: path).resourceValues(forKeys: [.addedToDirectoryDateKey])
	check(true, "asking for the key does not throw")
	check(values.addedToDirectoryDate == (values.allValues[.addedToDirectoryDateKey] as? Date),
		"the getter returns the URL's answer, a date or nil")
} catch {
	check(false, "resourceValues threw \(error)")
}

var url = URL(fileURLWithPath: path)
let added = Date(timeIntervalSinceReferenceDate: 1000)
url.setTemporaryResourceValue(added, forKey: .addedToDirectoryDateKey)
let read = try? url.resourceValues(forKeys: [.addedToDirectoryDateKey, .creationDateKey]).addedToDirectoryDate
check(read == added, "the getter reads the added to directory key")

unlink(path)
print(failures == 0 ? "ALL PASSED" : "\(failures) FAILED")
exit(failures == 0 ? 0 : 1)
