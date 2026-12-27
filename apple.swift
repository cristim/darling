import Foundation
import ExtensionFoundation

setvbuf(stdout, nil, _IONBF, 0)
DispatchQueue.global().asyncAfter(deadline: .now() + 20) { print("SY apple: nothing within 20 s"); exit(0) }
do {
    var it = try AppExtensionIdentity.matching(appExtensionPointIDs: "org.darling.test.none").makeAsyncIterator()
    let first = await it.next()
    print("SY apple: first element count", first.map { String($0.count) } ?? "nil")
    let done = Task { () -> Bool in
        var it = try AppExtensionIdentity.matching(appExtensionPointIDs: "org.darling.test.none").makeAsyncIterator()
        var n = 0
        while await it.next() != nil { n += 1 }
        print("SY apple: ended after elements", n)
        return true
    }
    try await Task.sleep(nanoseconds: 3_000_000_000)
    print("SY apple: cancelling")
    done.cancel()
    _ = try await done.value
} catch {
    print("SY apple: threw", type(of: error))
}
exit(0)
