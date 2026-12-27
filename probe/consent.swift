// How TrackingConsent remembers. Prints only whether an event of ours that needs consent was sent.
import AppAnalytics
import Foundation
setvbuf(stdout, nil, _IONBF, 0)
struct Need: EventType {
	static var sessionGroup: SessionGroup { .default }
	static var samplingThreshold: Int? { nil }
	static var timestampGranularity: TimestampGranularity { .hour }
	static var timeDurationGranularity: TimeDurationGranularity { .seconds }
	static var requiresDiagnosticsConsent: Bool { false }
	static var requiresTrackingConsent: Bool { true }
}
final class Off: PrivacyValidationProviderType { var privacyValidation: PrivacyValidation { .disabled } }
func sent(_ consent: TrackingConsent?) -> Bool {
	let app = AppSessionManager(trackingConsent: consent, crashDetector: CrashDetector.shared, summaryEventConfiguration: .disabled, userDataConfiguration: nil, diagnosticsConsentProvider: .custom { .disallowed })
	let manager = app.createSessionManager(with: SessionManagerConfiguration(options: [], flushProcessor: FlushProcessor(flushEvents: [.didEndSession], flushInterval: 60), timestampConfigurationProvider: TimestampJitter.disabled, privacyValidationProvider: Off(), diagnosticsConsentProvider: .custom { .disallowed }, timeDurationGranularity: .seconds))
	manager.start(for: .userEvents, identifier: "s", startDate: Date())
	var ok = false; manager.tracker.submit(Need.self, onlyIfTimed: false) { ok = Mirror(reflecting: $0).children.first?.label == "success" }
	RunLoop.current.run(until: Date(timeIntervalSinceNow: 0.25)); manager.endSync(); return ok
}
let p = "org.darlinghq.probe."
print("no object", sent(nil))
print("g1 default", sent(TrackingConsent(keychainAccessGroup: p + "1")))
print("g1 false", sent(TrackingConsent(keychainAccessGroup: p + "1", initialPermission: false)))
print("g1 true", sent(TrackingConsent(keychainAccessGroup: p + "1", initialPermission: true)))
print("g1 false again", sent(TrackingConsent(keychainAccessGroup: p + "1", initialPermission: false)))
print("g1 default again", sent(TrackingConsent(keychainAccessGroup: p + "1")))
print("g2 false", sent(TrackingConsent(keychainAccessGroup: p + "2", initialPermission: false)))
print("g3 default", sent(TrackingConsent(keychainAccessGroup: p + "3")))
let four = TrackingConsent(keychainAccessGroup: p + "4"); print("g4 before", sent(four)); four.allow(); print("g4 allowed", sent(four)); print("g4 new object", sent(TrackingConsent(keychainAccessGroup: p + "4")))
print("g5 default after all", sent(TrackingConsent(keychainAccessGroup: p + "5")), "shared", sent(TrackingConsent.shared))
