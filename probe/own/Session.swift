// SPDX-License-Identifier: GPL-3.0-or-later

import Foundation

/// The time in which somebody uses an application or a part of it.
public struct Session {
	public enum Kind: Hashable, Sendable, CustomStringConvertible {
		case userEvents
		case essentialEvents
		public var description: String {
			switch self {
			case .userEvents: "userEvents"
			case .essentialEvents: "essentialEvents"
			}
		}
	}

	let kind: Kind
	let identifier: String
	let startDate: Date
	var data: [String: Any] = [:]
}

/// Events that belong together within a session, such as the ones about one article.
public final class Group: NSObject {
	let name: String
	let contentType: ContentType?
	init(name: String, contentType: ContentType?) {
		self.name = name
		self.contentType = contentType
	}
}

/// GUESS: the names of the cases.
public enum SessionChange {
	case willStart
	case didStart
	case willEnd
	case didEnd
}

public struct SessionManagerConfiguration {
	let options: SessionManager.Options
	let flushProcessor: FlushProcessor
	let timestampConfigurationProvider: any TimestampConfigurationProviderType
	/// Weak, as applications pass an object that owns the session manager. GUESS.
	weak var privacyValidationProvider: (any PrivacyValidationProviderType)?
	let diagnosticsConsentProvider: DiagnosticsConsentProvider?
	let timeDurationGranularity: TimeDurationGranularity?

	public init(
		options: SessionManager.Options, flushProcessor: FlushProcessor, timestampConfigurationProvider: any TimestampConfigurationProviderType,
		privacyValidationProvider: any PrivacyValidationProviderType, diagnosticsConsentProvider: DiagnosticsConsentProvider,
		timeDurationGranularity: TimeDurationGranularity
	) {
		self.options = options
		self.flushProcessor = flushProcessor
		self.timestampConfigurationProvider = timestampConfigurationProvider
		self.privacyValidationProvider = privacyValidationProvider
		self.diagnosticsConsentProvider = diagnosticsConsentProvider
		self.timeDurationGranularity = timeDurationGranularity
	}

	public init(
		options: SessionManager.Options, flushProcessor: FlushProcessor, privacyValidationProvider: any PrivacyValidationProviderType,
		timePrivacyConfiguration: TimePrivacyConfiguration
	) {
		self.options = options
		self.flushProcessor = flushProcessor
		timestampConfigurationProvider = TimestampJitter.disabled
		self.privacyValidationProvider = privacyValidationProvider
		diagnosticsConsentProvider = nil
		timeDurationGranularity = nil
	}
}

/// Has at most one session at a time. Everything that belongs to it happens on its queue, one thing after the other.
public final class SessionManager {
	/// GUESS: what the options mean. Here nothing stops the program, whether they are set or not.
	public struct Options: OptionSet, Sendable {
		public let rawValue: Int
		public init(rawValue: Int) { self.rawValue = rawValue }
		public static var gracefulNoSessionEventSubmission: Options { Options(rawValue: 1) }
		public static var gracefulEventCreation: Options { Options(rawValue: 2) }
	}

	public let processorManager = ProcessorManager()
	public private(set) lazy var tracker = Tracker(manager: self, parent: nil, name: "/root", identifier: nil)
	let configuration: SessionManagerConfiguration
	private weak var owner: AppSessionManager?
	private let consent: TrackingConsent?
	private let consentProvider: DiagnosticsConsentProvider
	private let queue = DispatchQueue(label: "org.darlinghq.AppAnalytics.session")
	private static let onQueue = DispatchSpecificKey<ObjectIdentifier>()

	// Only on the queue.
	private(set) var session: Session?
	private(set) var groups: [Group] = []
	private var sessionData: [(key: String, data: any DataEventType)] = []
	private enum Listener {
		case observer(ObjectIdentifier, (SessionChange) -> Void)
		case once(() -> Void)
	}
	private var listeners: [Listener] = []
	private var trackers: [WeakTracker] = []

	private struct WeakTracker { weak var tracker: Tracker? }

	init(configuration: SessionManagerConfiguration, owner: AppSessionManager, consent: TrackingConsent?, consentProvider: DiagnosticsConsentProvider) {
		self.configuration = configuration
		self.owner = owner
		self.consent = consent
		self.consentProvider = configuration.diagnosticsConsentProvider ?? consentProvider
		queue.setSpecific(key: Self.onQueue, value: ObjectIdentifier(self))
		_ = tracker
	}

	private var isOnQueue: Bool { DispatchQueue.getSpecific(key: Self.onQueue) == ObjectIdentifier(self) }

	/// Now if this is the queue already, later otherwise.
	func perform(_ body: @escaping () -> Void) {
		if isOnQueue { body() } else { queue.async(execute: body) }
	}

	func performSync(_ body: () -> Void) {
		if isOnQueue { body() } else { queue.sync(execute: body) }
	}

	// MARK: Sessions

	/// Does nothing if there is a session already.
	public func start(for kind: Session.Kind, identifier: String, startDate: Date) {
		perform { [self] in
			guard session == nil else { return }
			let new = Session(kind: kind, identifier: identifier, startDate: startDate)
			session = new
			notify(.willStart)
			for processor in processorManager.all { processor.didStartSession(new) }
			forEachTracker { $0.sessionDidStart() }
			// QUIRK: what waited for the session and the observers get their turn in the order in which they came.
			// Tier 2 (black-box), macOS 26.7.3, appanalytics_events.
			let all = listeners
			listeners.removeAll { if case .once = $0 { true } else { false } }
			for listener in all {
				switch listener {
				case .observer(_, let block): block(.didStart)
				case .once(let block): block()
				}
			}
		}
	}

	public func end(endDate: Date, completion: (() -> Void)?) {
		perform { [self] in
			finish(endDate)
			completion?()
		}
	}

	public func endSync() { performSync { finish(Date()) } }

	private func finish(_ date: Date) {
		guard session != nil else { return }
		forEachTracker { $0.sessionWillEnd(date) }
		notify(.willEnd)
		guard let old = session else { return }
		for processor in processorManager.all { processor.didEndSession(old, endDate: date) }
		session = nil
		sessionData = []
		groups = []
		notify(.didEnd)
	}

	/// Changes the data of the session.
	public func transaction(_ block: @escaping (AccessSessionManager) -> Void) {
		perform { [self] in block(AccessSessionManager(manager: self)) }
	}

	public func push<Value: DataEventType>(_ data: SessionData<Value>, traits: [DataEventTrait], file: String, line: Int) {
		perform { [self] in
			sessionData.removeAll { $0.key == data.key }
			guard isAllowed(tracking: Value.requiresTrackingConsent, diagnostics: Value.requiresDiagnosticsConsent) else { return }
			sessionData.append((data.key, data.data))
			guard session != nil else { return }
			session!.data[data.key] = try? data.data.toDict(timestampGranularity: .hour)
			for processor in processorManager.all {
				processor.didUpdateSession(session!)
				processor.didUpdateSession(session!, submitEventQueues: false)
			}
		}
	}

	// MARK: For the trackers, on the queue

	func whenSession(_ block: @escaping () -> Void) { if session == nil { listeners.append(.once(block)) } else { block() } }

	private func notify(_ change: SessionChange) { for case .observer(_, let block) in listeners { block(change) } }

	func observe(_ id: ObjectIdentifier, _ block: ((SessionChange) -> Void)?) {
		if let block { listeners.append(.observer(id, block)) } else { listeners.removeAll { if case .observer(id, _) = $0 { true } else { false } } }
	}

	func add(_ tracker: Tracker) {
		trackers.removeAll { $0.tracker == nil }
		trackers.append(WeakTracker(tracker: tracker))
	}

	private func forEachTracker(_ body: (Tracker) -> Void) { for tracker in trackers.compactMap(\.tracker) { body(tracker) } }

	var group: Group? { groups.last }

	func enterGroup(_ name: String, _ contentType: ContentType?) {
		let group = Group(name: name, contentType: contentType)
		groups.append(group)
		for processor in processorManager.all { processor.didEnterGroup(group) }
	}

	func leaveGroup() {
		guard let group = groups.popLast() else { return }
		for processor in processorManager.all { processor.didLeaveGroup(group) }
	}

	// MARK: Consent

	var isDiagnosticSubmissionAllowed: Bool { consentProvider.status == .allowed }
	var appSessionID: String? { owner?.appSessionID }

	func isAllowed(tracking: Bool, diagnostics: Bool) -> Bool {
		(!tracking || consent?.isAllowed == true) && (!diagnostics || isDiagnosticSubmissionAllowed)
	}

	deinit { queue.setSpecific(key: Self.onQueue, value: nil) }
}

/// The session manager within a transaction.
public final class AccessSessionManager {
	private let manager: SessionManager
	init(manager: SessionManager) { self.manager = manager }
	public var isDiagnosticSubmissionAllowed: Bool { manager.isDiagnosticSubmissionAllowed }
	public func push<Value: DataEventType>(_ data: SessionData<Value>, traits: [DataEventTrait], file: String, line: Int) {
		manager.push(data, traits: traits, file: file, line: line)
	}
}

/// The time in which an application runs. Windows can have sessions of their own within it.
public final class AppSessionManager {
	private let trackingConsent: TrackingConsent?
	private let crashDetector: any CrashDetectorType
	private let userDataConfiguration: UserDataConfiguration?
	private let diagnosticsConsentProvider: DiagnosticsConsentProvider
	private let lock = NSRecursiveLock()
	private var identifier: String?
	private var correlates = false
	private struct WeakManager { weak var manager: SessionManager? }
	private var managers: [WeakManager] = []
	public let wasPriorSessionCrashDetected: Bool

	/// Darling makes no summary events.
	public init(
		trackingConsent: TrackingConsent?, crashDetector: any CrashDetectorType, summaryEventConfiguration: SummaryEventConfiguration,
		userDataConfiguration: UserDataConfiguration?, diagnosticsConsentProvider: DiagnosticsConsentProvider
	) {
		self.trackingConsent = trackingConsent
		self.crashDetector = crashDetector
		self.userDataConfiguration = userDataConfiguration
		self.diagnosticsConsentProvider = diagnosticsConsentProvider
		wasPriorSessionCrashDetected = crashDetector.wasCrashDetected
	}

	private func locked<T>(_ body: () -> T) -> T {
		lock.lock()
		defer { lock.unlock() }
		return body()
	}

	/// Nil if the sessions of the windows must not be connected with each other.
	var appSessionID: String? { locked { correlates ? identifier : nil } }

	public func createSessionManager(with configuration: SessionManagerConfiguration) -> SessionManager {
		let manager = SessionManager(configuration: configuration, owner: self, consent: trackingConsent, consentProvider: diagnosticsConsentProvider)
		locked {
			managers.removeAll { $0.manager == nil }
			managers.append(WeakManager(manager: manager))
		}
		return manager
	}

	/// GUESS: without an answer, the sessions of the windows are connected.
	public func startAppSession() { startAppSession(shouldCorrelateSceneSessions: true) }

	public func startAppSession(shouldCorrelateSceneSessions: Bool) {
		locked {
			identifier = UUID().uuidString
			correlates = shouldCorrelateSceneSessions
		}
		userDataConfiguration?.resetIfAsked(isDiagnosticSubmissionAllowed: diagnosticsConsentProvider.status == .allowed)
		crashDetector.sessionDidStart()
	}

	public func appSessionDidTerminate() { appSessionDidTerminate(timeout: 0) }

	/// Ends the sessions that are still there. Everything is done before this returns, so there is nothing to wait for.
	public func appSessionDidTerminate(timeout: Double) {
		for manager in locked({ managers.compactMap(\.manager) }) { manager.endSync() }
		locked { identifier = nil }
		crashDetector.sessionDidEnd()
	}

	public func userID(for kind: Session.Kind) -> UUID? {
		locked { userDataConfiguration?.userID(for: kind, isDiagnosticSubmissionAllowed: diagnosticsConsentProvider.status == .allowed) }
	}
}
