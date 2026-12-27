import Foundation

var failures = 0
setvbuf(stdout, nil, _IONBF, 0)
func check(_ ok: Bool, _ label: String) {
    print("SY", ok ? "ok:" : "FAIL:", label)
    if !ok { failures += 1 }
}
// A hang is a failure, not a timeout of the job.
DispatchQueue.global().asyncAfter(deadline: .now() + 20) { print("SY FAIL: hung"); exit(3) }

let query = _AppExtensionQuery(extensionPointIdentifier: "org.darling.test.none")
var first = query.results.makeAsyncIterator()
check(await first.next()?.isEmpty == true, "the first element is an empty set")

actor Count { var elements = 0; var ended = false
    func element() { elements += 1 }
    func end() { ended = true } }
let count = Count()
let task = Task {
    for await _ in query.results { await count.element() }
    await count.end()
}
try await Task.sleep(nanoseconds: 1_000_000_000)
check(await count.elements == 1, "one element, then the sequence waits")
check(await !count.ended, "the sequence stays open without cancellation")
task.cancel()
await task.value
check(await count.ended, "cancellation ends the sequence")

// The module's memberwise initializer: this test is compiled with the sources.
let identity = _AppExtensionIdentity(bundleIdentifier: "org.darling.test.ext")
check(identity.bundleIdentifier == "org.darling.test.ext", "the identity keeps its bundle identifier")
do {
    _ = try await _AppExtensionProcess(configuration: .init(appExtension: identity, onInterruption: {}))
    check(false, "launching throws")
} catch {
    check((error as? CocoaError)?.code == .featureUnsupported, "launching throws featureUnsupported")
}
print("SY", failures == 0 ? "PASS" : "FAILED \(failures)")
exit(failures == 0 ? 0 : 1)
