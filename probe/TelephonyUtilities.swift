// Declares only the names that the Notes program imports from TelephonyUtilities.
import Foundation
public struct RecordingMetadata: Decodable {
    public var localHandle: String { fatalError() }
    public var remoteHandle: String { fatalError() }
    public var startTimeStamp: Date { fatalError() }
    public init(from decoder: any Decoder) throws { fatalError() }
}
public struct RecordingMediaComposer {
    public static func composeRecording(from url: URL) async throws { fatalError() }
}
