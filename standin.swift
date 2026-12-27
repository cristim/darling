import Foundation

// The protocol in the same module as the conformances, as in libswiftFoundation, so witness tables are emitted.
extension NotificationCenter {
    public protocol OursMainActorMessage: SendableMetatype {
        associatedtype Subject
        static var name: Notification.Name { get }
        @MainActor static func makeMessage(_ notification: Notification) -> Self?
    }
}
