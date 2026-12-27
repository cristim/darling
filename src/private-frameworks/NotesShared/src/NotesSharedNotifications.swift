// SPDX-License-Identifier: GPL-3.0-only
// Copyright (C) 2026 Darling Developers

import Foundation

public struct NotificationSource<Element>: AsyncSequence {
    private final class Observation {
        var tokens: [NSObjectProtocol] = []

        deinit {
            tokens.forEach { NotificationCenter.default.removeObserver($0) }
        }
    }

    private let stream: AsyncStream<Element>
    private let observation = Observation()

    public init(observing name: Notification.Name, object: AnyObject?,
                transform: @escaping @Sendable (Notification) -> Element?) {
        self.init(observing: [name], object: object, transform: transform)
    }

    public init<Names: Sequence>(observing names: Names, object: AnyObject?,
                                 transform: @escaping @Sendable (Notification) -> Element?)
        where Names.Element == Notification.Name {
        var continuation: AsyncStream<Element>.Continuation!
        stream = AsyncStream { continuation = $0 }
        let sink = continuation!
        observation.tokens = names.map { name in
            NotificationCenter.default.addObserver(forName: name, object: object, queue: nil) { notification in
                if let element = transform(notification) {
                    sink.yield(element)
                }
            }
        }
    }

    public struct Iterator: AsyncIteratorProtocol {
        private var base: AsyncStream<Element>.Iterator
        private let observation: AnyObject

        fileprivate init(base: AsyncStream<Element>.Iterator, observation: AnyObject) {
            self.base = base
            self.observation = observation
        }

        public mutating func next() async -> Element? {
            await base.next()
        }
    }

    public func makeAsyncIterator() -> Iterator {
        Iterator(base: stream.makeAsyncIterator(), observation: observation)
    }
}
