import Foundation

/// A connection the server holds open: it can send more, end the answer, and tell when the client closed it.
final class Connection: @unchecked Sendable {
    let descriptor: Int32
    let closedByClient = DispatchSemaphore(value: 0)
    init(_ descriptor: Int32) { self.descriptor = descriptor }
    func send(_ text: String) { _ = text.withCString { write(descriptor, $0, strlen($0)) } }
    func end() { shutdown(descriptor, SHUT_WR) }
}

final class Server: @unchecked Sendable {
    let port: UInt16
    private let lock = NSLock()
    private var connections: [String: [Connection]] = [:]

    /// /whole/x answers "hello" completely; every other path promises 100 bytes, sends "hello" and waits.
    init() {
        signal(SIGPIPE, SIG_IGN)
        let server = socket(AF_INET, SOCK_STREAM, 0)
        var address = sockaddr_in()
        address.sin_len = UInt8(MemoryLayout<sockaddr_in>.size)
        address.sin_family = sa_family_t(AF_INET)
        address.sin_addr.s_addr = inet_addr("127.0.0.1")
        var length = socklen_t(MemoryLayout<sockaddr_in>.size)
        let ready = withUnsafeMutablePointer(to: &address) {
            $0.withMemoryRebound(to: sockaddr.self, capacity: 1) {
                bind(server, $0, length) == 0 && listen(server, 32) == 0 && getsockname(server, $0, &length) == 0
            }
        }
        guard ready else { print("FAIL: no local server"); exit(1) }
        port = UInt16(bigEndian: address.sin_port)
        Thread.detachNewThread { [unowned self] in
            while true {
                let client = accept(server, nil, nil)
                if client < 0 { return }
                Thread.detachNewThread { self.answer(client) }
            }
        }
    }

    private func answer(_ client: Int32) {
        var request = [UInt8](repeating: 0, count: 4096)
        let count = read(client, &request, request.count)
        guard count > 0 else { return }
        let words = String(decoding: request[0..<count], as: UTF8.self).split(separator: " ")
        guard words.count > 1 else { return }
        let path = String(words[1])
        let connection = Connection(client)
        let whole = path.hasPrefix("/whole/")
        connection.send("HTTP/1.1 200 OK\r\nContent-Type: application/octet-stream\r\nContent-Length: \(whole ? 5 : 100)\r\nConnection: close\r\n\r\nhello")
        lock.lock()
        connections[path, default: []].append(connection)
        lock.unlock()
        if whole { connection.end() }
        while read(client, &request, request.count) > 0 {}
        connection.closedByClient.signal()
    }

    func url(_ path: String) -> URL { URL(string: "http://127.0.0.1:\(port)\(path)")! }

    func requests(_ path: String) -> [Connection] {
        lock.lock()
        defer { lock.unlock() }
        return connections[path] ?? []
    }
}
