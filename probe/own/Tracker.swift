// SPDX-License-Identifier: GPL-3.0-or-later

import Foundation
import ObjectiveC

/// Tells about sessions until it is let go.
public final class SessionObserver {
	private weak var manager: SessionManager?
	init(manager: SessionManager) { self.manager = manager }

	/// Lives as long as the object.
	public func dispose(on object: AnyObject) {
		objc_setAssociatedObject(object, Unmanaged.passUnretained(self).toOpaque(), self, .OBJC_ASSOCIATION_RETAIN)
	}

	deinit {
		let id = ObjectIdentifier(self)
		if let manager { manager.perform { [weak manager] in manager?.observe(id, nil) } }
	}
}

/// For Objective-C code, which cannot use the generic methods of a tracker.
public final class BridgedTracker: NSObject {
	let tracker: Tracker
	init(tracker: Tracker) { self.tracker = tracker }
}

enum SubmitError: Error {
	case noSession, notTimed, notAllowed, notSampled, denied
	case missingData(String)
}

/// Knows the values of one part of an application. It asks the tracker that it was made from for what it does not know itself.
public final class Tracker {
	let manager: SessionManager
	private let parent: Tracker?
	private let name: String
	private let identifier: String?

	// Only on the queue of the manager.
	private struct Entry {
		let data: any DataEventType
		let traits: [DataEventTrait]
	}
	private struct Pending {
		let types: [any DataEventType.Type]
		let submit: () -> Void
	}
	private var stack: [Entry] = []
	private var startDates: [ObjectIdentifier: Date] = [:]
	private var restarts: [ObjectIdentifier: (Date) -> Void] = [:]
	private var pending: [Pending] = []

	init(manager: SessionManager, parent: Tracker?, name: String, identifier: String?) {
		self.manager = manager
		self.parent = parent
		self.name = name
		self.identifier = identifier
		manager.perform { [weak self, weak manager] in if let self { manager?.add(self) } }
	}

	public private(set) lazy var bridgedTracker = BridgedTracker(tracker: self)

	/// The names of the trackers from the first one to this. GUESS: how it is written.
	private var path: String {
		let own = identifier.map { "\(name)[\($0)]" } ?? name
		guard let parent = parent?.path, !parent.isEmpty else { return own }
		return parent + "/" + own
	}

	public func chain(name: String, identifier: String?) -> Tracker { Tracker(manager: manager, parent: self, name: name, identifier: identifier) }

	// MARK: Blocks

	/// Several steps with nothing in between.
	public func transaction(block: @escaping (AccessTracker) -> Void) { manager.perform { [self] in block(AccessTracker(tracker: self)) } }

	/// Now, or when the next session starts.
	public func whenSession(block: @escaping (AccessTracker) -> Void) {
		manager.perform { [self] in manager.whenSession { block(AccessTracker(tracker: self)) } }
	}

	/// Now, or never.
	public func ifSession(block: @escaping (AccessTracker) -> Void) {
		manager.perform { [self] in if manager.session != nil { block(AccessTracker(tracker: self)) } }
	}

	public func onSessionChange(block: @escaping (AccessTracker, SessionChange) -> Void) -> SessionObserver {
		let observer = SessionObserver(manager: manager), id = ObjectIdentifier(observer)
		manager.perform { [weak self, manager] in
			manager.observe(id) { change in if let self { block(AccessTracker(tracker: self), change) } }
		}
		return observer
	}

	// MARK: Data

	public func push<Value: DataEventType>(data: Value, traits: [DataEventTrait], file: String, line: Int) {
		manager.perform { [self] in
			if traits.contains(.unique) { stack.removeAll { type(of: $0.data) == Value.self } }
			stack.append(Entry(data: data, traits: traits))
			submitPending()
		}
	}

	public func clearStack<Value: DataEventType>(of type: Value.Type, includeParentTrackers: Bool) {
		manager.perform { [self] in
			var tracker: Tracker? = self
			while let current = tracker {
				current.stack.removeAll { Swift.type(of: $0.data) == type }
				tracker = includeParentTrackers ? current.parent : nil
			}
		}
	}

	private func value(of type: Any.Type) -> (any DataEventType)? {
		var tracker: Tracker? = self
		while let current = tracker {
			if let entry = current.stack.last(where: { Swift.type(of: $0.data) == type }) { return entry.data }
			tracker = current.parent
		}
		return nil
	}

	private func dropUsed(_ types: [Any.Type]) {
		var tracker: Tracker? = self
		while let current = tracker {
			current.stack.removeAll { entry in entry.traits.contains(.onlyOnce) && types.contains { $0 == type(of: entry.data) } }
			tracker = current.parent
		}
	}

	// MARK: Groups

	public func enterGroup(groupName: String, contentType: ContentType?) { manager.perform { [self] in manager.enterGroup(groupName, contentType) } }
	func leaveGroup() { manager.perform { [self] in manager.leaveGroup() } }

	// MARK: Time

	/// Begins to measure how long an event takes.
	public func time<Event: EventType>(_ type: Event.Type, submitAndRestartWithSession: Bool) {
		manager.perform { [self] in
			start(type, Date())
			restarts[ObjectIdentifier(type)] = submitAndRestartWithSession
				? { [unowned self] date in submitNow(type, onlyIfTimed: true, date: date, completion: nil) } : nil
		}
	}

	func start<Event: EventType>(_ type: Event.Type, _ date: Date) { startDates[ObjectIdentifier(type)] = date }

	func sessionWillEnd(_ date: Date) {
		pending = []
		for (id, submit) in restarts where startDates[id] != nil { submit(date) }
	}

	func sessionDidStart() {
		for id in restarts.keys where startDates[id] == nil { startDates[id] = Date() }
	}

	// MARK: Events

	public func submit<Event: EventType>(_ type: Event.Type, onlyIfTimed: Bool, completion: ((EventSubmitResult<Event>) -> Void)?) {
		manager.perform { [self] in submitOrWait(type, onlyIfTimed: onlyIfTimed, completion: completion) }
	}

	/// QUIRK: with gracefulNoSessionEventSubmission, an event without a session waits for the next one. Tier 2 (black-box),
	/// macOS 26.7.3, appanalytics_events.
	func submitOrWait<Event: EventType>(_ type: Event.Type, onlyIfTimed: Bool, completion: ((EventSubmitResult<Event>) -> Void)?) {
		let submit = { [self] in submitNow(type, onlyIfTimed: onlyIfTimed, date: Date(), completion: completion) }
		if manager.configuration.options.contains(.gracefulNoSessionEventSubmission) { manager.whenSession(submit) } else { submit() }
	}

	func submitDelayed<Event: EventType>(
		_ type: Event.Type, onlyIfTimed: Bool, awaiting types: [any DataEventType.Type], completion: ((EventSubmitResult<Event>) -> Void)?
	) {
		pending.append(Pending(types: types) { [unowned self] in submitNow(type, onlyIfTimed: onlyIfTimed, date: Date(), completion: completion) })
		submitPending()
	}

	private func submitPending() {
		let ready = pending.filter { $0.types.allSatisfy { value(of: $0) != nil } }
		pending.removeAll { $0.types.allSatisfy { value(of: $0) != nil } }
		for one in ready { one.submit() }
	}

	func submitNow<Event: EventType>(_ type: Event.Type, onlyIfTimed: Bool, date: Date, completion: ((EventSubmitResult<Event>) -> Void)?) {
		do {
			let event = try make(type, onlyIfTimed: onlyIfTimed, date: date)
			for processor in manager.processorManager.all { processor.process(processEvent: event) }
			completion?(.success(event))
		} catch { completion?(.failed(error)) }
	}

	private func make<Event: EventType>(_ type: Event.Type, onlyIfTimed: Bool, date: Date) throws -> ProcessEvent<Event> {
		guard let session = manager.session else { throw SubmitError.noSession }
		let startDate = startDates.removeValue(forKey: ObjectIdentifier(type))
		if onlyIfTimed, startDate == nil { throw SubmitError.notTimed }
		guard manager.isAllowed(tracking: type.requiresTrackingConsent, diagnostics: type.requiresDiagnosticsConsent) else { throw SubmitError.notAllowed }
		// GUESS: the threshold is the percentage of events that count.
		if let threshold = type.samplingThreshold, Int.random(in: 0 ..< 100) >= threshold { throw SubmitError.notSampled }

		let formatter = DataEventFormatter(
			granularity: type.timestampGranularity, jitter: manager.configuration.timestampConfigurationProvider.timestampJitter)
		let name = String(describing: type)
		// Without a value for a required property, the event goes out without the property.
		let lenient = manager.configuration.options.contains(.gracefulEventCreation)
		var values: [String: Any] = [:], used: [Any.Type] = []
		for case (let label?, let property as any AnyEventProperty) in Mirror(reflecting: type.init()).children {
			let value: (any DataEventType)? = switch property.valueType {
			case is EventData.Type:
				EventData(
					eventID: UUID().uuidString, eventTimestamp: date, eventPath: path, sessionID: session.identifier, appSessionID: manager.appSessionID)
			case is TimedData.Type: startDate.map { TimedData(startTimestamp: $0, endTimestamp: date) }
			default: self.value(of: property.valueType)
			}
			guard let value else {
				if property.isRequired, !lenient { throw SubmitError.missingData(label) }
				continue
			}
			// QUIRK: data that needs consent to tracking stays, the event decides about that. Tier 2 (black-box), macOS 26.7.3,
			// appanalytics_events.
			guard manager.isAllowed(tracking: false, diagnostics: Swift.type(of: value).requiresDiagnosticsConsent) else {
				if property.isRequired, !lenient { throw SubmitError.notAllowed }
				continue
			}
			values[label] = try value.toDict(dataEventFormatter: formatter)
			used.append(property.valueType)
		}
		// GUESS: an event with a denied text in it is dropped.
		if let validation = manager.configuration.privacyValidationProvider?.privacyValidation, validation.isEnabled,
			validation.denylistDescriptors.contains(where: { contains(values, $0.value) }) {
			throw SubmitError.denied
		}
		dropUsed(used)
		return ProcessEvent(
			name: name, json: JSON(object: values), timestamp: date, groupName: manager.group?.name, groupContentType: manager.group?.contentType)
	}

	private func contains(_ object: Any, _ text: String) -> Bool {
		guard !text.isEmpty else { return false }
		return switch object {
		case let string as String: string.contains(text)
		case let list as [Any]: list.contains { contains($0, text) }
		case let values as [String: Any]: values.values.contains { contains($0, text) }
		default: false
		}
	}
}

/// A tracker within a block, where nothing else happens in between.
public final class AccessTracker {
	private let tracker: Tracker
	init(tracker: Tracker) { self.tracker = tracker }

	public var isDiagnosticSubmissionAllowed: Bool { tracker.manager.isDiagnosticSubmissionAllowed }

	public func push<Value: DataEventType>(data: Value, traits: [DataEventTrait], file: String, line: Int) {
		tracker.push(data: data, traits: traits, file: file, line: line)
	}

	public func clearStack<Value: DataEventType>(of type: Value.Type, includeParentTrackers: Bool) {
		tracker.clearStack(of: type, includeParentTrackers: includeParentTrackers)
	}

	public func enterGroup(groupName: String) { tracker.enterGroup(groupName: groupName, contentType: nil) }
	public func leaveGroup() { tracker.leaveGroup() }

	public func time<Event: EventType>(_ type: Event.Type, submitAndRestartWithSession: Bool) {
		tracker.time(type, submitAndRestartWithSession: submitAndRestartWithSession)
	}

	public func explicitTime<Event: EventType>(_ type: Event.Type, startTime: Date) { tracker.start(type, startTime) }

	/// GUESS: nobody reads userInfo.
	public func submit<Event: EventType>(_ type: Event.Type, onlyIfTimed: Bool, userInfo: Any?, completion: ((EventSubmitResult<Event>) -> Void)?) {
		tracker.submitOrWait(type, onlyIfTimed: onlyIfTimed, completion: completion)
	}

	public func explicitSubmit<Event: EventType>(_ type: Event.Type, submitTime: Date, completion: ((EventSubmitResult<Event>) -> Void)?) {
		tracker.submitNow(type, onlyIfTimed: false, date: submitTime, completion: completion)
	}

	/// Waits until there is a value of each type.
	public func delayedSubmit<Event: EventType>(
		_ type: Event.Type, onlyIfTimed: Bool, awaiting: [any DataEventType.Type], completion: ((EventSubmitResult<Event>) -> Void)?
	) {
		tracker.submitDelayed(type, onlyIfTimed: onlyIfTimed, awaiting: awaiting, completion: completion)
	}
}
