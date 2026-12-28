import Foundation

setvbuf(stdout, nil, _IONBF, 0)
DispatchQueue.global().asyncAfter(deadline: .now() + 240) { print("SY FAIL: watchdog"); exit(1) }
let server = Server()
let session = URLSession(configuration: .ephemeral)

final class Box: @unchecked Sendable {
    private let lock = NSLock()
    private var values: [String] = []
    func add(_ v: String) { lock.lock(); values.append(v); lock.unlock() }
    var text: String { lock.lock(); defer { lock.unlock() }; return values.joined(separator: " ") }
    var count: Int { lock.lock(); defer { lock.unlock() }; return values.count }
}
func describe(_ error: Error) -> String {
    if error is CancellationError { return "CancellationError" }
    let e = error as NSError
    return "\(type(of: error)):\(e.domain):\(e.code)"
}
func pause(_ s: Double) async { await Task.detached { try? await Task.sleep(nanoseconds: UInt64(s * 1e9)) }.value }
func wait(_ limit: Double, _ done: () -> Bool) async -> Bool {
    let end = Date().addingTimeInterval(limit)
    while !done() { if Date() > end { return false }; await pause(0.02) }
    return true
}
func closed(_ path: String, _ limit: Double = 5) -> Bool { server.requests(path).first?.closedByClient.wait(timeout: .now() + limit) == .success }
func state(_ t: URLSessionTask) -> String { "state=\(t.state.rawValue) error=\(t.error.map(describe) ?? "none")" }

// a. cancel a task that waits for the next byte
for (name, when) in [("waiting", 0), ("cancelledBeforeNext", 1), ("cancelledWithBuffered", 2)] {
    let path = "/\(name)"
    let (bytes, _) = try await session.bytes(from: server.url(path))
    let out = Box(), ready = Box(), done = Box()
    let reader = Task {
        var it = bytes.makeAsyncIterator()
        do {
            for _ in 0..<(when == 2 ? 1 : 5) { _ = try await it.next() }
            ready.add("r")
            if when != 0 { while !Task.isCancelled { await Task.yield() } }
            for _ in 0..<(when == 2 ? 4 : 0) { let b = try await it.next(); out.add(b == nil ? "nil" : "byte") }
            let b = try await it.next(); out.add(b == nil ? "nil" : "byte")
        } catch { out.add("threw=" + describe(error)) }
        done.add("d")
    }
    _ = await wait(10) { ready.count > 0 }
    await pause(1)
    reader.cancel()
    let ended = await wait(10) { done.count > 0 }
    await pause(0.5)
    print("SY a \(name): ended=\(ended) \(out.text) \(state(bytes.task)) serverSawClose=\(closed(path, 3))")
}

// a2. the next call after a cancellation error
do {
    let (bytes, _) = try await session.bytes(from: server.url("/again"))
    let out = Box(), done = Box()
    let reader = Task {
        var it = bytes.makeAsyncIterator()
        for _ in 0..<3 {
            do { while let _ = try await it.next() {} ; out.add("nil") } catch { out.add("threw=" + describe(error)) }
        }
        done.add("d")
    }
    await pause(1); reader.cancel()
    let ended = await wait(10) { done.count > 0 }
    print("SY a again: ended=\(ended) \(out.text) \(state(bytes.task))")
}

// b. leaving early
do {
    var pair: (URLSession.AsyncBytes, URLResponse)? = try await session.bytes(from: server.url("/break"))
    let task = pair!.0.task
    func leave(_ b: URLSession.AsyncBytes) async throws { for try await _ in b { break } }
    try await leave(pair!.0)
    await pause(2)
    print("SY b break, bytes alive: \(state(task)) serverSawClose=\(closed("/break", 1))")
    pair = nil
    await pause(2)
    print("SY b break, all released: \(state(task)) serverSawClose=\(closed("/break", 5))")
}
do {
    var pair: (URLSession.AsyncBytes, URLResponse)? = try await session.bytes(from: server.url("/unused"))
    let task = pair!.0.task
    pair = nil
    await pause(2)
    print("SY b never iterated, released: \(state(task)) serverSawClose=\(closed("/unused", 3))")
}
do {
    var pair: (URLSession.AsyncBytes, URLResponse)? = try await session.bytes(from: server.url("/iteratorOnly"))
    let task = pair!.0.task
    var it: URLSession.AsyncBytes.Iterator? = pair!.0.makeAsyncIterator()
    _ = try await it!.next()
    pair = nil
    await pause(2)
    print("SY b bytes released, iterator alive: \(state(task)) serverSawClose=\(closed("/iteratorOnly", 1))")
    _ = try await it!.next()
    it = nil
    await pause(2)
    print("SY b then iterator released: \(state(task)) serverSawClose=\(closed("/iteratorOnly", 3))")
}

// b2. URL.resourceBytes
do {
    let url = server.url("/resource")
    func leave() async throws { for try await _ in url.resourceBytes { break } }
    try await leave()
    print("SY b resourceBytes break: serverSawClose=\(closed("/resource", 8))")
}
do {
    let url = server.url("/resourceWait")
    let out = Box(), done = Box()
    let reader = Task {
        do { var n = 0; for try await _ in url.resourceBytes { n += 1 }; out.add("nil after \(n)") } catch { out.add("threw=" + describe(error)) }
        done.add("d")
    }
    await pause(3); reader.cancel()
    let ended = await wait(10) { done.count > 0 }
    print("SY a resourceBytes waiting: requests=\(server.requests("/resourceWait").count) ended=\(ended) \(out.text) serverSawClose=\(closed("/resourceWait", 5))")
}

// c. two iterators
func step(_ it: inout URLSession.AsyncBytes.Iterator) async -> String {
    do { if let b = try await it.next() { return String(UnicodeScalar(b)) }; return "nil" } catch { return describe(error) }
}
do {
    let (bytes, _) = try await session.bytes(from: server.url("/whole/seq"))
    await pause(1)
    let out = Box(), done = Box()
    Task {
        var one = bytes.makeAsyncIterator(), two = bytes.makeAsyncIterator()
        for i in [1, 2, 1, 2, 1, 1, 1, 1, 2, 2, 2, 2, 2, 2, 1, 2] {
            let r = i == 1 ? await step(&one) : await step(&two)
            out.add("\(i):\(r)")
        }
        done.add("d")
    }
    let ended = await wait(15) { done.count > 0 }
    print("SY c interleaved whole: ended=\(ended) \(out.text)")
}
do {
    let (bytes, _) = try await session.bytes(from: server.url("/two"))
    let out = Box(), done = Box()
    for i in [1, 2] {
        Task {
            var it = bytes.makeAsyncIterator()
            var got = ""
            while true { let r = await step(&it); if r.count > 1 { got += "|" + r; break }; got += r; out.add("\(i):\(r)") }
            out.add("\(i)end:\(got)"); done.add("d")
        }
        await pause(1)
    }
    server.requests("/two").first?.send("world")
    await pause(1)
    server.requests("/two").first?.send("again")
    await pause(1)
    print("SY c concurrent waiting: \(out.text)")
    server.requests("/two").first?.end()
    let ended = await wait(15) { done.count == 2 }
    print("SY c concurrent end: ended=\(ended) \(out.text) \(state(bytes.task))")
}
do {
    let (bytes, _) = try await session.bytes(from: server.url("/twoCancel"))
    let out = Box(), done = Box()
    var readers: [Task<Void, Never>] = []
    for i in [1, 2] {
        readers.append(Task {
            var it = bytes.makeAsyncIterator()
            while true { let r = await step(&it); if r.count > 1 { out.add("\(i):\(r)"); break } }
            done.add("d")
        })
        await pause(1)
    }
    readers[0].cancel()
    await pause(2)
    print("SY c cancel one of two: ended=\(done.count) \(out.text) \(state(bytes.task))")
    server.requests("/twoCancel").first?.end()
    let ended = await wait(15) { done.count == 2 }
    print("SY c cancel one, end: ended=\(ended) \(out.text) \(state(bytes.task))")
}
print("SY done")
exit(0)
