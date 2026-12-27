// What AppAnalytics does with events of our own. Prints whether our guesses are right, never a text that is not ours.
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
let manager = app.createSessionManager(with: SessionManagerConfiguration(
	options: [.gracefulNoSessionEventSubmission, .gracefulEventCreation], flushProcessor: flush, timestampConfigurationProvider: TimestampJitter.disabled, privacyValidationProvider: privacy,
	diagnosticsConsentProvider: .custom { .disallowed }, timeDurationGranularity: .seconds))
let collector = Collector()
manager.processorManager.add(eventProcessor: collector)
print("kinds", Session.Kind.userEvents.description == "userEvents", Session.Kind.essentialEvents.description == "essentialEvents", "userID", app.userID(for: .userEvents) != nil)
let tracker = manager.tracker, child = tracker.chain(name: "child", identifier: "id7"), now = Date(timeIntervalSince1970: 1_700_000_123.456)
print("defaults: event tracking", BareEvent.requiresTrackingConsent, "data tracking", Bare.requiresTrackingConsent, "data diagnostics", Bare.requiresDiagnosticsConsent, "eventData", EventData.requiresTrackingConsent, EventData.requiresDiagnosticsConsent, "timedData", TimedData.requiresTrackingConsent, TimedData.requiresDiagnosticsConsent)
var results = 0
func sent<E>(_ t: E.Type) -> (EventSubmitResult<E>) -> Void { { r in results += 1; log.append("result \(Mirror(reflecting: r).children.first?.label == "success" ? "success" : (Mirror(reflecting: r).children.first?.label == "failed" ? "failure" : "other"))") } }

child.submit(PlainEvent.self, onlyIfTimed: false, completion: sent(PlainEvent.self)); say("submit without session")
var called = ""
child.ifSession { _ in called += "if " }; child.whenSession { _ in called += "when " }; child.transaction { _ in called += "transaction " }; wait(); print("blocks without session:", called)
let observer = child.onSessionChange { _, _ in log.append("change") }
app.startAppSession(shouldCorrelateSceneSessions: true); say("app session")
print("blocks after app session:", called)
manager.start(for: .userEvents, identifier: "s1", startDate: Date()); say("start"); print("blocks after start:", called)
child.submit(PlainEvent.self, onlyIfTimed: false, completion: sent(PlainEvent.self)); say("plain"); if let e = events.last { print("  ", shape(e.json, known), "stamp near now", abs(e.stamp.timeIntervalSinceNow) < 5) }
child.submit(ReadEvent.self, onlyIfTimed: false, completion: sent(ReadEvent.self)); say("required data missing")
child.submit(MaybeEvent.self, onlyIfTimed: false, completion: sent(MaybeEvent.self)); say("optional data missing"); if let e = events.last { print("  ", shape(e.json, known)) }
tracker.push(data: Article(title: "parent", when: now), traits: [], file: "", line: 0)
child.submit(ReadEvent.self, onlyIfTimed: false, completion: nil); say("data of the parent")
func inside(_ e: [String: Any], _ k: String) -> [String: Any] { ((e["data"] as? [String: Any]) ?? e)[k] as? [String: Any] ?? [:] }
if let e = events.last {
	print("  ", shape(e.json, known)); let a = inside(e.json, "articleData"), d = inside(e.json, "eventData")
	let w = (a["when"] as? NSNumber)?.doubleValue ?? 0, hour = (now.timeIntervalSince1970 / 3600).rounded(.down) * 3600
	print("  date: ms", w == hour * 1000, "s", w == hour, "exact ms", w == 1_700_000_123_456, "exact s", abs(w - 1_700_000_123.456) < 1, "ref s", abs(w - Date(timeIntervalSince1970: hour).timeIntervalSinceReferenceDate) < 1, "rounded up", w == (hour + 3600) * 1000)
	let p = d["eventPath"] as? String ?? ""; print("  path: child", p == "child", "child[id7]", p == "child[id7]", "length", p.count, "session", d["sessionID"] as? String == "s1", "sessionID length", (d["sessionID"] as? String ?? "").count, "names in it", p.contains("child"), p.contains("id7"))
	let m = (e.json["metadata"] as? [String: Any]) ?? [:]; print("  metadata name", m["name"] as? String == "ReadEvent")
	print("  decodes", (try? JSONDecoder().decode(BatchEvent.self, from: JSONSerialization.data(withJSONObject: e.json))) != nil)
}
let grand = child.chain(name: "grand", identifier: nil); grand.submit(ReadEvent.self, onlyIfTimed: false, completion: nil); say("grandchild"); if let e = events.last { let p = inside(e.json, "eventData")["eventPath"] as? String ?? ""; print("  path: length", p.count, "slash", p == "child/grand", "dot", p == "child.grand", "with id", p.contains("id7"), "separators", Set(p.filter { !$0.isLetter && !$0.isNumber }).count) }
func title() -> String { events.last.map { inside($0.json, "articleData")["title"] as? String ?? "none" } ?? "no event" }
child.push(data: Article(title: "own", when: now), traits: [], file: "", line: 0); child.submit(ReadEvent.self, onlyIfTimed: false, completion: nil); say("own data"); print("  title", title())
child.push(data: Article(title: "once", when: now), traits: [.onlyOnce], file: "", line: 0); child.submit(ReadEvent.self, onlyIfTimed: false, completion: nil); say("only once"); print("  title", title()); child.submit(ReadEvent.self, onlyIfTimed: false, completion: nil); wait(); print("  then", title()); log = []
child.push(data: Article(title: "unique", when: now), traits: [.unique], file: "", line: 0); child.submit(ReadEvent.self, onlyIfTimed: false, completion: nil); say("unique"); print("  title", title())
child.clearStack(of: Article.self, includeParentTrackers: false); child.submit(ReadEvent.self, onlyIfTimed: false, completion: sent(ReadEvent.self)); say("cleared"); print("  title", title())
child.clearStack(of: Article.self, includeParentTrackers: true); child.submit(ReadEvent.self, onlyIfTimed: false, completion: sent(ReadEvent.self)); say("cleared with parents")
child.push(data: Secret(word: "a"), traits: [], file: "", line: 0); child.push(data: Diagnostic(word: "b"), traits: [], file: "", line: 0); child.submit(MaybeEvent.self, onlyIfTimed: false, completion: sent(MaybeEvent.self)); say("without consent"); if let e = events.last { print("  ", shape(e.json, known)) }
child.submit(ConsentEvent.self, onlyIfTimed: false, completion: sent(ConsentEvent.self)); say("event that needs consent")
child.submit(NeverEvent.self, onlyIfTimed: false, completion: sent(NeverEvent.self)); say("threshold 0")
child.submit(MaybeTimeEvent.self, onlyIfTimed: true, completion: sent(MaybeTimeEvent.self)); say("only if timed")
child.submit(TimeEvent.self, onlyIfTimed: false, completion: sent(TimeEvent.self)); say("not timed, required")
child.time(TimeEvent.self, submitAndRestartWithSession: false); wait(1.2); child.submit(TimeEvent.self, onlyIfTimed: true, completion: sent(TimeEvent.self)); say("timed"); if let e = events.last { print("  ", shape(e.json, known)) }
child.submit(TimeEvent.self, onlyIfTimed: true, completion: sent(TimeEvent.self)); say("timed again")
child.push(data: Article(title: "a forbidden word", when: now), traits: [.onlyOnce], file: "", line: 0); child.submit(ReadEvent.self, onlyIfTimed: false, completion: sent(ReadEvent.self)); say("denied text")
child.push(data: Article(title: "forbidden", when: now), traits: [.onlyOnce], file: "", line: 0); child.submit(ReadEvent.self, onlyIfTimed: false, completion: sent(ReadEvent.self)); say("denied text alone"); child.clearStack(of: Article.self, includeParentTrackers: false)
child.enterGroup(groupName: "g", contentType: nil); child.submit(PlainEvent.self, onlyIfTimed: false, completion: nil); child.transaction { $0.leaveGroup() }; say("group")
manager.push(SessionData(key: "k", data: Article(title: "s", when: now)), traits: [], file: "", line: 0); say("session data")
child.transaction { $0.delayedSubmit(ReadEvent.self, onlyIfTimed: false, awaiting: [Article.self], completion: nil) }; say("delayed"); child.clearStack(of: Article.self, includeParentTrackers: true); child.push(data: Article(title: "late", when: now), traits: [], file: "", line: 0); say("delayed, data came")
child.time(TimeEvent.self, submitAndRestartWithSession: true); wait(1.1); manager.start(for: .userEvents, identifier: "s2", startDate: Date()); say("start again"); child.submit(TimeEvent.self, onlyIfTimed: true, completion: sent(TimeEvent.self)); say("timed after restart")
child.submit(ReadEvent.self, onlyIfTimed: false, completion: sent(ReadEvent.self)); say("data after restart")
manager.end(endDate: Date()) { log.append("completion") }; say("end"); manager.endSync(); say("end again")
app.appSessionDidTerminate(timeout: 0.5); say("terminate")
withExtendedLifetime(observer) {}
