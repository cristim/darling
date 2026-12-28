// Declarations only, to compile the probe against Apple's framework.
import Foundation
extension URL {
	public var isTelephonyURL: Bool { fatalError() }
	public var isPhoneAppVoicemailURL: Bool { fatalError() }
	public var isFaceTimeAppViewLinkDetailsURL: Bool { fatalError() }
	public var voicemailMessageUUID: UUID? { fatalError() }
}
public final class LaunchByUrlMonitor {
	public init() {}
	public func isReceivedWithLaunchPayload(url: URL) -> Bool { fatalError() }
	public func isReceivedWithLaunchPayload(userActivity: NSUserActivity) -> Bool { fatalError() }
}
