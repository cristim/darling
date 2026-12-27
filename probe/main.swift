// Which settings make AppAnalytics accept a plain event of ours. Prints only numbers and yes or no.
import AppAnalytics
import Foundation
setvbuf(stdout, nil, _IONBF, 0)
protocol Simple: EventType {}
extension Simple {
	static var sessionGroup: SessionGroup { .default }
	static var samplingThreshold: Int? { nil }
	static var timestampGranularity: TimestampGranularity { .hour }
	static var timeDurationGranularity: TimeDurationGranularity { .seconds }
	static var requiresDiagnosticsConsent: Bool { false }
	static var requiresTrackingConsent: Bool { false }
}
struct PlainEvent: Simple {}
struct FullEvent: Simple { static var samplingThreshold: Int? { 100 } }
struct EventEvent: Simple { let eventData = EventProperty<EventData>.required }
struct DiagnosticEvent: Simple { static var requiresDiagnosticsConsent: Bool { true } }
var got = 0
final class Collector: EventProcessorType {
	func didStartSession(_ session: Session) {}
	func didUpdateSession(_ session: Session) {}
	func didUpdateSession(_ session: Session, submitEventQueues: Bool) {}
	func didEndSession(_ session: Session, endDate: Date) {}
	func didEnterGroup(_ group: Group) {}
	func didLeaveGroup(_ group: Group) {}
	func resumeBackgroundProcessing(forIdentifier: String, completion: @escaping () -> Void) -> Bool { false }
	func process<Event: EventType>(processEvent: ProcessEvent<Event>) { got += 1 }
}
final class Off: PrivacyValidationProviderType { var privacyValidation: PrivacyValidation { .disabled } }
final class On: PrivacyValidationProviderType { var privacyValidation: PrivacyValidation { .enabled(denylistDescriptors: []) } }
var sizes: Set<Int> = [], labels: [String: Int] = [:]
/// A result by the shape of its value: the label only if it is one of our guesses, the payload only by size and whether it is an Error.
func shape<E>(_ r: EventSubmitResult<E>) -> String {
	let guesses = ["success", "failure", "submitted", "error", "failed", "succeeded", "noSession", "dropped", "sampled", "disallowed", "notSubmitted", "skipped", "ignored", "discarded", "event", "notAllowed", "invalid", "missingData", "disabled"]
	let m = Mirror(reflecting: r), c = m.children.first
	let plain = c == nil ? (guesses.first { "\(r)" == $0 } ?? "no payload, length \("\(r)".count)") : ""
	return "size \(MemoryLayout<EventSubmitResult<E>>.size) " + (c.map { "label \($0.label.map { l in guesses.contains(l) ? l : "?\(l.count)" } ?? "-") payload error \($0.value is any Error) size \(MemoryLayout.size(ofValue: $0.value)) event \($0.value is ProcessEvent<E>)" } ?? plain)
}
func run(_ name: String, tracking: Bool?, diagnostics: DiagnosticsConsentStatus, options: SessionManager.Options, privacy: any PrivacyValidationProviderType, jitter: TimestampJitter, group: Session.Kind = .userEvents) {
	let consent = tracking.map { TrackingConsent(keychainAccessGroup: "org.darlinghq.probe", initialPermission: $0) }
	let app = AppSessionManager(trackingConsent: consent, crashDetector: CrashDetector.shared, summaryEventConfiguration: .disabled, userDataConfiguration: nil, diagnosticsConsentProvider: .custom { diagnostics })
	let manager = app.createSessionManager(with: SessionManagerConfiguration(options: options, flushProcessor: FlushProcessor(flushEvents: [.didEndSession], flushInterval: 60), timestampConfigurationProvider: jitter, privacyValidationProvider: privacy, diagnosticsConsentProvider: .custom { diagnostics }, timeDurationGranularity: .seconds))
	let collector = Collector(); manager.processorManager.add(eventProcessor: collector)
	app.startAppSession(shouldCorrelateSceneSessions: false); manager.start(for: group, identifier: "s", startDate: Date())
	var line = ""
	func one<E: EventType>(_ t: E.Type) { got = 0; var r = "none"; manager.tracker.submit(t, onlyIfTimed: false) { r = shape($0) }; RunLoop.current.run(until: Date(timeIntervalSinceNow: 0.3)); line += "\n   \(E.self): got \(got) \(r)" }
	one(PlainEvent.self); one(FullEvent.self); one(EventEvent.self); one(DiagnosticEvent.self)
	print(name, line); manager.endSync()
}
let graceful: SessionManager.Options = [.gracefulNoSessionEventSubmission, .gracefulEventCreation]
run("no consent object, no diagnostics", tracking: nil, diagnostics: .disallowed, options: graceful, privacy: Off(), jitter: .disabled)
run("diagnostics", tracking: nil, diagnostics: .allowed, options: graceful, privacy: Off(), jitter: .disabled)
run("tracking no, diagnostics", tracking: false, diagnostics: .allowed, options: graceful, privacy: Off(), jitter: .disabled)
run("tracking yes, no diagnostics", tracking: true, diagnostics: .disallowed, options: graceful, privacy: Off(), jitter: .disabled)
run("both", tracking: true, diagnostics: .allowed, options: graceful, privacy: Off(), jitter: .disabled)
run("both, denylist", tracking: true, diagnostics: .allowed, options: graceful, privacy: On(), jitter: .disabled)
run("both, essential", tracking: true, diagnostics: .allowed, options: graceful, privacy: Off(), jitter: .disabled, group: .essentialEvents)
run("both, no options", tracking: true, diagnostics: .allowed, options: [], privacy: Off(), jitter: .disabled)
