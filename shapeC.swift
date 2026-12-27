public final class CLServiceSession {
    public struct Diagnostic: Sendable {}
    public final class Diagnostics: AsyncSequence {
        public typealias Element = Diagnostic
        public struct Iterator: AsyncIteratorProtocol {
            public mutating func next() async throws -> Diagnostic? { nil }
        }
        public func makeAsyncIterator() -> Iterator { Iterator() }
    }
    public var diagnostics: Diagnostics { Diagnostics() }
}
