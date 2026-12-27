// What AppAnalytics does with events of our own. Second part. Prints whether our guesses are right, never a text that is not ours.
import AppAnalytics
import Foundation
setvbuf(stdout, nil, _IONBF, 0)
struct Bare: DataEventType { let word: String }
struct Article: DataEventType { let title: String; let when: Date; static var requiresTrackingConsent: Bool { false }; static var requiresDiagnosticsConsent: Bool { false } }
struct Secret: DataEventType { let word: String; static var requiresDiagnosticsConsent: Bool { false }; static var requiresTrackingConsent: Bool { true } }
struct Diagnostic: DataEventType { let word: String; static var requiresTrackingConsent: Bool { false }; static var requiresDiagnosticsConsent: Bool { true } }
protocol Simple: EventType {}
extension Simple {
	static var sessionGroup: SessionGroup { .default }
	static var samplingThreshold: Int? { nil }
	static var timestampGranularity: TimestampGranularity { .hour }
	static var timeDurationGranularity: TimeDurationGranularity { .seconds }
	static var requiresDiagnosticsConsent: Bool { false }
	static var requiresTrackingConsent: Bool { false }
}
struct NeedDiagnostic: Simple { let diagnosticData = EventProperty<Diagnostic>.required }
struct Low: Simple { static var samplingThreshold: Int? { -1 } }
struct One: Simple { static var samplingThreshold: Int? { 1 } }
struct ExactUnused: Simple { static var timeDurationGranularity: TimeDurationGranularity { .milliseconds }; let timedData = EventProperty<TimedData>.required }
struct Loud: Simple { let articleData = EventProperty<Article>.required; let timedData = EventProperty<TimedData>.optional; let eventData = EventProperty<EventData>.optional }
struct ReadEvent: Simple { let eventData = EventProperty<EventData>.required; let articleData = EventProperty<Article>.required }
struct MaybeEvent: Simple { let eventData = EventProperty<EventData>.required; let articleData = EventProperty<Article>.optional; let secretData = EventProperty<Secret>.optional; let diagnosticData = EventProperty<Diagnostic>.optional }
struct TimeEvent: Simple { let timedData = EventProperty<TimedData>.required }
struct MaybeTimeEvent: Simple { let timedData = EventProperty<TimedData>.optional }
struct ConsentEvent: Simple { static var requiresTrackingConsent: Bool { true } }
struct PlainEvent: Simple {}
struct BareEvent: EventType { static var sessionGroup: SessionGroup { .default }; static var samplingThreshold: Int? { nil }; static var timestampGranularity: TimestampGranularity { .hour }; static var timeDurationGranularity: TimeDurationGranularity { .seconds }; static var requiresDiagnosticsConsent: Bool { false } }
struct NeverEvent: Simple { static var samplingThreshold: Int? { 0 } }

var log: [String] = [], events: [(name: String, json: [String: Any], stamp: Date, group: Bool)] = []
final class Collector: EventProcessorType {
	func didStartSession(_ session: Session) { log.append("start") }
	func didUpdateSession(_ session: Session) { log.append("update") }
	func didUpdateSession(_ session: Session, submitEventQueues: Bool) { log.append("update \(submitEventQueues)") }
	func didEndSession(_ session: Session, endDate: Date) { log.append("end") }
	func didEnterGroup(_ group: Group) { log.append("enter") }
	func didLeaveGroup(_ group: Group) { log.append("leave") }
	func resumeBackgroundProcessing(forIdentifier: String, completion: @escaping () -> Void) -> Bool { false }
	func process<Event: EventType>(processEvent: ProcessEvent<Event>) {
		let json = (try? processEvent.json.toData(options: [])).flatMap { try? JSONSerialization.jsonObject(with: $0) as? [String: Any] } ?? [:]
		log.append(processEvent.name == String(describing: Event.self) ? "event" : "event with another name")
		events.append((processEvent.name, json, processEvent.nonJitteredEventTimestamp, false))
	}
}
final class Privacy: PrivacyValidationProviderType { var privacyValidation: PrivacyValidation { .enabled(denylistDescriptors: [DenylistDescriptor(value: "forbidden")]) } }
func wait(_ s: Double = 0.4) { RunLoop.current.run(until: Date(timeIntervalSinceNow: s)) }
func say(_ what: String) { wait(); print(what, "->", log.joined(separator: ", "), "| events", events.count) ; log = [] }
/// The keys, ours by name and others by length.
func shape(_ v: Any, _ known: Set<String>) -> String {
	switch v {
	case let d as [String: Any]: "{" + d.keys.sorted().map { (known.contains($0) ? $0 : "?\($0.count)") + ":" + shape(d[$0]!, known) }.joined(separator: " ") + "}"
	case let a as [Any]: "[\(a.count)]"
	case is String: "text"
	case let n as NSNumber: CFGetTypeID(n) == CFBooleanGetTypeID() ? "bool" : (n.doubleValue == n.doubleValue.rounded() ? "whole number" : "number")
	default: "null"
	}
}
let known: Set<String> = ["metadata", "data", "privateMetadata", "name", "nonJitteredEventTimestamp", "eventData", "articleData", "secretData", "diagnosticData", "timedData", "eventID", "eventTimestamp", "eventPath", "sessionID", "appSessionID", "title", "when", "word", "startTimestamp", "endTimestamp", "timestamp", "version", "userID", "startTime", "endTime", "timeDuration", "duration"]

let privacy = Privacy()
let flush = FlushProcessor(flushEvents: [.didEndSession], flushInterval: 60)
let app = AppSessionManager(
	trackingConsent: TrackingConsent(keychainAccessGroup: "org.darlinghq.probe"), crashDetector: CrashDetector.shared, summaryEventConfiguration: .disabled,
	userDataConfiguration: nil, diagnosticsConsentProvider: .custom { .disallowed })
let mode = CommandLine.arguments.last!
let manager = app.createSessionManager(with: SessionManagerConfiguration(
	options: mode == "strict" ? [] : [.gracefulNoSessionEventSubmission, .gracefulEventCreation], flushProcessor: flush, timestampConfigurationProvider: TimestampJitter.disabled, privacyValidationProvider: privacy,
	diagnosticsConsentProvider: .custom { .disallowed }, timeDurationGranularity: .seconds))
let collector = Collector()
manager.processorManager.add(eventProcessor: collector)
print("kinds", Session.Kind.userEvents.description == "userEvents", Session.Kind.essentialEvents.description == "essentialEvents", "userID", app.userID(for: .userEvents) != nil)
let tracker = manager.tracker, child = tracker.chain(name: "child", identifier: "id7"), now = Date(timeIntervalSince1970: 1_700_000_123.456)
print("defaults: event tracking", BareEvent.requiresTrackingConsent, "data tracking", Bare.requiresTrackingConsent, "data diagnostics", Bare.requiresDiagnosticsConsent, "eventData", EventData.requiresTrackingConsent, EventData.requiresDiagnosticsConsent, "timedData", TimedData.requiresTrackingConsent, TimedData.requiresDiagnosticsConsent)
var results = 0
func sent<E>(_ t: E.Type) -> (EventSubmitResult<E>) -> Void { { r in results += 1; log.append("result \(Mirror(reflecting: r).children.first?.label == "success" ? "success" : (Mirror(reflecting: r).children.first?.label == "failed" ? "failure" : "other"))") } }


func json() -> [String: Any] { events.last?.json ?? [:] }
func part(_ k: String) -> [String: Any] { inside(json(), k) }
func inside(_ e: [String: Any], _ k: String) -> [String: Any] { e[k] as? [String: Any] ?? (e["data"] as? [String: Any])?[k] as? [String: Any] ?? [:] }
let known2 = known.union(["k", "sessionData", "s"])
if mode == "strict" {
	child.submit(ReadEvent.self, onlyIfTimed: false, completion: sent(ReadEvent.self)); say("strict, no session")
	manager.start(for: .userEvents, identifier: "s1", startDate: Date()); say("strict, start")
	child.submit(ReadEvent.self, onlyIfTimed: false, completion: sent(ReadEvent.self)); say("strict, required data missing"); print("  ", shape(json(), known2)); exit(0)
}
let observer = child.onSessionChange { _, _ in log.append("change") }
app.startAppSession(shouldCorrelateSceneSessions: mode == "correlated")
child.whenSession { _ in log.append("when") }; child.submit(PlainEvent.self, onlyIfTimed: false, completion: nil)
child.time(TimeEvent.self, submitAndRestartWithSession: true)
manager.start(for: .userEvents, identifier: "s1", startDate: Date()); say("start")
child.submit(ReadEvent.self, onlyIfTimed: false, completion: { _ in log.append(Thread.isMainThread ? "main" : "other queue") }); say("required data missing"); print("  ", shape(json(), known2))
let eventData = part("eventData"), path = eventData["eventPath"] as? String ?? ""
print("  appSessionID: given", eventData["appSessionID"] != nil, "is the session", eventData["appSessionID"] as? String == "s1", "length", (eventData["appSessionID"] as? String ?? "").count, "eventID length", (eventData["eventID"] as? String ?? "").count, "is a UUID", UUID(uuidString: eventData["eventID"] as? String ?? "") != nil)
let stamp = (eventData["eventTimestamp"] as? NSNumber)?.doubleValue ?? 0
print("  eventTimestamp: hour", stamp.truncatingRemainder(dividingBy: 3_600_000) == 0, "now", abs(stamp / 1000 - Date().timeIntervalSince1970) < 5, "this hour", abs(stamp / 1000 - Date().timeIntervalSince1970) < 3601, "not later", stamp / 1000 <= Date().timeIntervalSince1970)
let marks: [String] = ["/", ".", ">", "-", "_", "|", ":", ",", " ", "#", "~", "\\", "+", "*", "&", ";", "@"]
for mark in marks where path.hasSuffix(mark + "child") { print("  separator", mark) }
let roots: [String] = ["/root", "/Root", "/main", "/base", "/home", "/user", "/app", "/scene", "/core", "/host", "/", "//", "/self", "/all", "/top", "/none", "/null", "/node", "first", "front", "outer", "owner", "stack", "other", "entry", "store", "agent", "state", "queue", "basic", "stage", "world", "blank", "group", "Group", "super", "level", "begin", "scope", "shell", "root", "Root", "main", "event", "track", "scene", "Scene", "Event", "start", "Track", "base", "s1", "app", "App", "/"]
for root in roots where path.hasPrefix(root) { print("  begins with", root, "alone", path.dropFirst(root.count) == path.suffix(6)) }
let plainRoot = manager.tracker; plainRoot.submit(ReadEvent.self, onlyIfTimed: false, completion: nil); wait(); print("  path of the first tracker: length", (part("eventData")["eventPath"] as? String ?? "").count, "begins the other", path.hasPrefix(part("eventData")["eventPath"] as? String ?? "?")); log = []
child.submit(Low.self, onlyIfTimed: false, completion: sent(Low.self)); say("threshold -1"); child.submit(One.self, onlyIfTimed: false, completion: sent(One.self)); say("threshold 1")
child.push(data: Diagnostic(word: "b"), traits: [], file: "", line: 0); child.submit(NeedDiagnostic.self, onlyIfTimed: false, completion: sent(NeedDiagnostic.self)); say("required diagnostic data"); print("  ", shape(json(), known2))
for text in ["a forbidden word", "forbidden", "Forbidden", "fine"] { child.push(data: Article(title: text, when: now), traits: [.onlyOnce], file: "", line: 0); child.submit(Loud.self, onlyIfTimed: false, completion: nil); wait(); let t = part("articleData")["title"] as? String; print("denylist:", text, "-> kept", t == text, "without the word", t == text.replacingOccurrences(of: "forbidden", with: ""), "length", t?.count ?? -1, shape(json(), known2)) }; log = []
struct T1: Simple { let timedData = EventProperty<TimedData>.required }
// All at once: each has a tracker of its own.
let spans = [0.1, 0.4, 0.6, 1.2, 1.7, 2.3].map { ($0, false) } + [(1.6, true)]
let began = Date(), ones = spans.map { _ in manager.tracker.chain(name: "t", identifier: nil) }
for one in ones { one.time(T1.self, submitAndRestartWithSession: false) }
for (one, (after, again)) in zip(ones, spans) {
	wait(max(0, (again ? 1.0 : after) - Date().timeIntervalSince(began))) ; if again { continue }
	one.submit(T1.self, onlyIfTimed: true, completion: nil); wait(0.05)
	print("span", after, "duration", (part("timedData")["duration"] as? NSNumber)?.doubleValue ?? -1)
}
ones[6].time(T1.self, submitAndRestartWithSession: false); wait(0.3); ones[6].submit(T1.self, onlyIfTimed: true, completion: nil); wait(0.1)
print("timed twice, keeps the first start", ((part("timedData")["duration"] as? NSNumber)?.doubleValue ?? -1) >= 1500); log = []
child.push(data: Article(title: "t", when: now), traits: [], file: "", line: 0); wait(); log = []
manager.push(SessionData(key: "k", data: Article(title: "s", when: now)), traits: [], file: "", line: 0); wait(); child.submit(Loud.self, onlyIfTimed: false, completion: nil); say("session data"); print("  ", shape(json(), known2))
child.enterGroup(groupName: "g", contentType: nil); wait(); let before = events.count
manager.end(endDate: Date()) { log.append("completion") }; say("end in a group with a timed event"); print("  sent at the end", events.count - before, events.last?.name == "TimeEvent", shape(json(), known2))
child.submit(ReadEvent.self, onlyIfTimed: false, completion: sent(ReadEvent.self)); say("between"); manager.start(for: .userEvents, identifier: "s2", startDate: Date()); say("second start"); print("  data kept", shape(json(), known2)); child.submit(TimeEvent.self, onlyIfTimed: true, completion: sent(TimeEvent.self)); say("timed again by itself")
withExtendedLifetime(observer) {}
