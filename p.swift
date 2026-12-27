import Foundation
public protocol FeatureFlagsKey { var domain: StaticString { get }; var feature: StaticString { get } }
// SPDX-License-Identifier: GPL-3.0-only
// Copyright (C) 2026 Darling Developers
//
// Clean-room TeaSettings.framework. There is no public documentation: the types and signatures come from
// the names that applications import. Behavior that the names do not give is marked GUESS.


public protocol Settable: Equatable {
	func toData() -> Any
	static func convert(from data: Any) -> Self?
	static var dataType: DataType { get }
}

// GUESS: no case of it is imported, so it tells no types apart.
public enum DataType {
	case value
}

public protocol OptionType {}

// GUESS: the base protocol.
public protocol RangeType: Comparable {}

// GUESS: stored values are converted like the typed getters of UserDefaults convert them.
extension Bool: Settable {
	public func toData() -> Any { self }
	public static func convert(from data: Any) -> Bool? {
		(data as? NSNumber)?.boolValue ?? (data as? NSString)?.boolValue
	}
	public static var dataType: DataType { .value }
}

extension Int: Settable, RangeType {
	public func toData() -> Any { self }
	public static func convert(from data: Any) -> Int? {
		(data as? NSNumber)?.integerValue ?? (data as? NSString)?.integerValue
	}
	public static var dataType: DataType { .value }
}

extension Int64: Settable, RangeType {
	public func toData() -> Any { self }
	public static func convert(from data: Any) -> Int64? {
		(data as? NSNumber)?.longLongValue ?? (data as? NSString)?.longLongValue
	}
	public static var dataType: DataType { .value }
}

extension Double: Settable, RangeType {
	public func toData() -> Any { self }
	public static func convert(from data: Any) -> Double? {
		(data as? NSNumber)?.doubleValue ?? (data as? NSString)?.doubleValue
	}
	public static var dataType: DataType { .value }
}

extension String: Settable, OptionType {
	public func toData() -> Any { self }
	public static func convert(from data: Any) -> String? {
		(data as? String) ?? (data as? NSNumber)?.stringValue
	}
	public static var dataType: DataType { .value }
}

extension RawRepresentable where RawValue: Settable {
	public func toData() -> Any { rawValue.toData() }
	public static func convert(from data: Any) -> Self? {
		RawValue.convert(from: data).flatMap { Self(rawValue: $0) }
	}
	public static var dataType: DataType { RawValue.dataType }
}

// GUESS: the raw type and raw values.
public enum FeatureState: String, Settable {
	case `default`
	case enabled
	case disabled
}
// SPDX-License-Identifier: GPL-3.0-only
// Copyright (C) 2026 Darling Developers


public enum Domain {
	case standard
	case domain(String)
}

// GUESS: recorded only; it restricts neither reads nor writes.
public enum Access {
	case `public`
	case `protected`
}

public struct Option<A> {
	let label: String
	let value: A
	let description: String?

	public init(label: String, value: A, description: String?) {
		self.label = label
		self.value = value
		self.description = description
	}
}

// The namespace that clients extend with their settings.
public final class Settings {}

public final class Setting<A: Settable> {
	let key: String
	let defaultValue: A
	let domain: Domain
	let access: Access
	var options: [Option<A>] = []
	var clamp: (A) -> A = { $0 }

	public init(_ key: String, defaultValue: A, domain: Domain, access: Access) {
		self.key = key
		self.defaultValue = defaultValue
		self.domain = domain
		self.access = access
	}

	// UserDefaults refuses a suite named like the application's own domain, which the standard one covers.
	var defaults: UserDefaults {
		switch domain {
		case .standard: return .standard
		case .domain(let name): return UserDefaults(suiteName: name) ?? .standard
		}
	}

	var storedValue: A? {
		defaults.object(forKey: key).flatMap { A.convert(from: $0) }.map(clamp)
	}

	var value: A { storedValue ?? defaultValue }
}

extension Setting where A: OptionType {
	public convenience init(_ key: String, defaultValue: A, domain: Domain, access: Access, options: [Option<A>]) {
		self.init(key, defaultValue: defaultValue, domain: domain, access: access)
		self.options = options
	}
}

extension Setting where A == FeatureState {
	public convenience init(_ key: String, defaultValue: FeatureState, access: Access) {
		self.init(key, defaultValue: defaultValue, domain: .standard, access: access)
	}

	// Clients import this form besides the generic initializer.
	public convenience init(_ key: String, defaultValue: FeatureState, domain: Domain, access: Access) {
		self.init(key, defaultValue: defaultValue, domain: domain, access: access, clamp: { $0 })
	}
}

extension Setting {
	convenience init(_ key: String, defaultValue: A, domain: Domain, access: Access, clamp: @escaping (A) -> A) {
		self.init(key, defaultValue: defaultValue, domain: domain, access: access)
		self.clamp = clamp
	}
}

extension Setting where A: RangeType {
	public convenience init(_ key: String, defaultValue: A, min lower: A, max upper: A, access: Access) {
		self.init(key, defaultValue: defaultValue, domain: .standard, access: access,
			clamp: { Swift.min(Swift.max($0, lower), upper) })
	}
}

@propertyWrapper
public final class SettingProperty<A: Settable> {
	let setting: Setting<A>

	public init(_ setting: Setting<A>) {
		self.setting = setting
	}

	public var wrappedValue: A { setting.value }
}

public final class SettingReader {
	public static let shared = SettingReader()

	public func read<A: Settable>(_ setting: Setting<A>) -> A {
		setting.value
	}

	// GUESS: `fallback` answers for the state that decides nothing.
	public func isEnabled(_ setting: Setting<FeatureState>, with fallback: Bool?) -> Bool {
		switch setting.value {
		case .enabled: return true
		case .disabled: return false
		case .default: return fallback ?? false
		}
	}
}

open class SettingGroup {
	private let key: String?
	private var enabled: Bool

	public required init(key: String?, defaultValue: Bool, access: Access) {
		self.key = key
		enabled = defaultValue
	}

	open var isEnabled: Bool {
		key.flatMap { UserDefaults.standard.object(forKey: $0) }.flatMap { Bool.convert(from: $0) } ?? enabled
	}

	// Without a key the state lasts as long as the object.
	open func setEnabled(_ value: Bool) {
		if let key {
			UserDefaults.standard.set(value, forKey: key)
		} else {
			enabled = value
		}
	}
}

public final class AppGroup {
	public let containerURL: URL

	init(containerURL: URL) {
		self.containerURL = containerURL
	}
}
// SPDX-License-Identifier: GPL-3.0-only
// Copyright (C) 2026 Darling Developers


public protocol Configurable {
	func setting<A: Settable>(_ setting: Setting<A>) -> A
	func setting<A: Settable>(_ setting: Setting<A>, defaultValue: A?) -> A
	func setting<A: Settable>(_ setting: Setting<A>, _ onChange: @escaping (A) -> ()) -> A
	func setting<A: Settable>(_ setting: Setting<A>, defaultValue: A?, _ onChange: @escaping (A) -> ()) -> A
}

extension Configurable {
	public func setting<A: Settable>(_ setting: Setting<A>) -> A {
		setting.value
	}

	// GUESS: the argument replaces the setting's own default, a stored value wins over both.
	public func setting<A: Settable>(_ setting: Setting<A>, defaultValue: A?) -> A {
		setting.storedValue ?? defaultValue ?? setting.defaultValue
	}

	public func setting<A: Settable>(_ setting: Setting<A>, _ onChange: @escaping (A) -> ()) -> A {
		observe(setting, defaultValue: nil, onChange)
	}

	public func setting<A: Settable>(_ setting: Setting<A>, defaultValue: A?, _ onChange: @escaping (A) -> ()) -> A {
		observe(setting, defaultValue: defaultValue, onChange)
	}
}

// GUESS: returns the current value and calls `onChange` after later changes of it in this process.
// No name hands out a token, so an observer lasts as long as the process. The callback runs on a thread
// that posted a change, not necessarily the caller's.
private func observe<A: Settable>(_ setting: Setting<A>, defaultValue: A?, _ onChange: @escaping (A) -> ()) -> A {
	let read = { setting.storedValue ?? defaultValue ?? setting.defaultValue }
	let lock = NSLock()
	let initial = read()
	var last = initial
	var delivering = false
	var pending = false
	_ = NotificationCenter.default.addObserver(forName: UserDefaults.didChangeNotification, object: nil, queue: nil) { _ in
		// One thread at a time reads and delivers, so that an older value never follows a newer one. A change
		// that arrives meanwhile, also one made by the callback, makes that thread read again. No lock is
		// held while reading or calling.
		lock.lock()
		pending = true
		if delivering {
			lock.unlock()
			return
		}
		delivering = true
		while pending {
			pending = false
			lock.unlock()
			let value = read()
			if value != last {
				last = value
				onChange(value)
			}
			lock.lock()
		}
		delivering = false
		lock.unlock()
	}
	return initial
}

public protocol Updatable: Configurable {
	func save<A: Settable>(setting: Setting<A>, value: A)
	func reset<A: Settable>(setting: Setting<A>)
	func apply(preset: Preset)
}

extension Updatable {
	public func save<A: Settable>(setting: Setting<A>, value: A) {
		setting.defaults.set(setting.clamp(value).toData(), forKey: setting.key)
	}

	public func reset<A: Settable>(setting: Setting<A>) {
		setting.defaults.removeObject(forKey: setting.key)
	}

	public func apply(preset: Preset) {
		preset.run(Applicator(target: self))
	}
}

// What the buttons of the entries below write through.
struct DefaultsUpdater: Updatable {}

public protocol PresetApplicatorType {
	func set<A: Settable>(_ setting: Setting<A>, to value: A)
}

public protocol PresetManagerType {}

private struct Applicator: PresetApplicatorType {
	let target: Updatable

	func set<A: Settable>(_ setting: Setting<A>, to value: A) {
		target.save(setting: setting, value: value)
	}
}

public final class Preset {
	private let parents: [Preset]
	private let body: (PresetApplicatorType) -> ()

	public init(extends parents: [Preset], apply body: @escaping (PresetApplicatorType) -> ()) {
		self.parents = parents
		self.body = body
	}

	// GUESS: the extended presets apply first, so that this one overrides them.
	func run(_ applicator: PresetApplicatorType) {
		for parent in parents {
			parent.run(applicator)
		}
		body(applicator)
	}
}

public class SettingAction {
	public enum PostInstruction {
		case killProcess
	}

	let title: String
	let handler: ((Updatable) -> ())?
	var instruction: PostInstruction?

	public init(_ title: String, _ handler: ((Updatable) -> ())?) {
		self.title = title
		self.handler = handler
	}

	public func then(_ instruction: PostInstruction) -> SettingAction {
		let action = SettingAction(title, handler)
		action.instruction = instruction
		return action
	}
}

public final class SettingActions {
	public static var restart: SettingAction {
		SettingAction("Restart", nil).then(.killProcess)
	}
}
// SPDX-License-Identifier: GPL-3.0-only
// Copyright (C) 2026 Darling Developers


public enum SettingCellStyle {
	public enum ButtonStyle {
		case `default`
		case destructive
	}

	case button(ButtonStyle, [SettingAction], () -> ())
	// GUESS: no imported name; entries that are not buttons need a style too.
	case standard
}

public protocol Groupable {
	var label: String { get }
	var cellStyle: SettingCellStyle { get }
	var isEnabled: Bool { get }
	var isVisible: Bool { get }
}

extension Groupable {
	public var isVisible: Bool { true }
}

public enum ChangeBehavior {
	case `default`
}

// What a ResetItem asks of the entries of its layout.
protocol Resettable {
	func resetSettings(_ updater: Updatable)
}

extension Array where Element == Group {
	func resetSettings(_ updater: Updatable) {
		for group in self {
			for item in group.items {
				(item as? Resettable)?.resetSettings(updater)
			}
		}
	}
}

public final class Item<A: Settable>: Groupable, Resettable {
	public enum ResetBehavior {
		case reset
	}

	public enum RangeControlType {
		public enum Precision {
			case integer
			case fraction(digits: Int)
		}

		// The names show that these payloads are labeled, not the labels.
		case slider(precision: Precision)
		case stepper(step: Float)

		// GUESS: the precision of the plain slider.
		public static var slider: RangeControlType { .slider(precision: .integer) }
	}

	let setting: Setting<A>
	public let label: String
	let changeBehavior: ChangeBehavior
	let resetBehavior: ResetBehavior
	let actions: [SettingAction]
	var control: RangeControlType?

	public init(_ setting: Setting<A>, label: String, changeBehavior: ChangeBehavior, resetBehavior: ResetBehavior,
		actions: [SettingAction]) {
		self.setting = setting
		self.label = label
		self.changeBehavior = changeBehavior
		self.resetBehavior = resetBehavior
		self.actions = actions
	}

	public var cellStyle: SettingCellStyle { .standard }
	public var isEnabled: Bool { true }

	func resetSettings(_ updater: Updatable) {
		updater.reset(setting: setting)
	}
}

extension Item where A: RangeType {
	public convenience init(_ setting: Setting<A>, label: String, resetBehavior: ResetBehavior, type: RangeControlType) {
		self.init(setting, label: label, changeBehavior: .default, resetBehavior: resetBehavior, actions: [])
		control = type
	}
}

extension Item where A == String {
	public convenience init(_ setting: Setting<String>, label: String, resetBehavior: ResetBehavior,
		actions: [SettingAction]) {
		self.init(setting, label: label, changeBehavior: .default, resetBehavior: resetBehavior, actions: actions)
	}
}

extension Item where A: RawRepresentable {
	public convenience init(_ setting: Setting<A>, label: String, resetBehavior: ResetBehavior,
		actions: [SettingAction]) {
		self.init(setting, label: label, changeBehavior: .default, resetBehavior: resetBehavior, actions: actions)
	}
}

public final class PresetItem: Groupable {
	private let preset: Preset
	public let label: String
	private let actions: [SettingAction]

	public init(_ preset: Preset, label: String, actions: [SettingAction]) {
		self.preset = preset
		self.label = label
		self.actions = actions
	}

	public var cellStyle: SettingCellStyle {
		let preset = self.preset
		return .button(.default, actions, { DefaultsUpdater().apply(preset: preset) })
	}

	public var isEnabled: Bool { true }
}

public final class ResetItem: Groupable {
	private let layout: [Group]

	public init(layout: [Group]) {
		self.layout = layout
	}

	public var label: String { "Reset Settings" }

	public var cellStyle: SettingCellStyle {
		let layout = self.layout
		return .button(.destructive, [], { layout.resetSettings(DefaultsUpdater()) })
	}

	public var isEnabled: Bool { true }
}

public struct If: Groupable, Resettable {
	private let condition: () -> Bool
	private let content: Groupable

	public init(_ condition: @autoclosure @escaping () -> Bool, _ content: () -> Groupable) {
		self.condition = condition
		self.content = content()
	}

	public var label: String { content.label }
	public var cellStyle: SettingCellStyle { content.cellStyle }
	public var isEnabled: Bool { content.isEnabled }
	public var isVisible: Bool { condition() && content.isVisible }

	func resetSettings(_ updater: Updatable) {
		(content as? Resettable)?.resetSettings(updater)
	}
}

public struct Group {
	let title: String?
	let footer: String?
	let gate: SettingGroup?
	let items: [Groupable]

	public init(title: String?, footer: String?, _ items: [Groupable]) {
		self.title = title
		self.footer = footer
		gate = nil
		self.items = items
	}

	public init(title: String, footer: String?, group: SettingGroup, _ items: [Groupable]) {
		self.title = title
		self.footer = footer
		gate = group
		self.items = items
	}
}

public struct Page: Groupable, Resettable {
	public let label: String
	let groups: [Group]

	public init(title: String, _ groups: [Group]) {
		label = title
		self.groups = groups
	}

	public var cellStyle: SettingCellStyle { .standard }
	public var isEnabled: Bool { true }

	func resetSettings(_ updater: Updatable) {
		groups.resetSettings(updater)
	}
}

public struct SettingsBundle: Groupable, Resettable {
	public let label: String
	let groups: [Group]

	public func callAsFunction(title: String, additionalGroups: [Group]) -> SettingsBundle {
		SettingsBundle(label: title, groups: groups + additionalGroups)
	}

	public var cellStyle: SettingCellStyle { .standard }
	public var isEnabled: Bool { true }

	func resetSettings(_ updater: Updatable) {
		groups.resetSettings(updater)
	}
}

// A flag of the system: it is listed, and cannot be changed from here.
private struct SystemFlagItem: Groupable {
	let label: String

	var cellStyle: SettingCellStyle { .standard }
	var isEnabled: Bool { false }
}

public final class FeatureFlag {
	let item: Groupable
	let enable: (PresetApplicatorType) -> ()

	public init(_ setting: Setting<Bool>, label: String, invertValue: Bool) {
		item = Item(setting, label: label, changeBehavior: .default, resetBehavior: .reset, actions: [])
		enable = { $0.set(setting, to: !invertValue) }
	}

	public init(_ setting: Setting<FeatureState>, label: String) {
		item = Item(setting, label: label, changeBehavior: .default, resetBehavior: .reset, actions: [])
		enable = { $0.set(setting, to: .enabled) }
	}

	public init(_ key: any FeatureFlagsKey, label: String) {
		item = SystemFlagItem(label: label)
		enable = { _ in }
	}
}

public final class FeatureFlags {
	private let flags: [FeatureFlag]

	public init(_ flags: [FeatureFlag]) {
		self.flags = flags
	}

	public var items: [Groupable] { flags.map { $0.item } }

	public func enableAllItem(title: String) -> Groupable {
		let flags = self.flags
		let preset = Preset(extends: []) { applicator in
			for flag in flags {
				flag.enable(applicator)
			}
		}
		return PresetItem(preset, label: title, actions: [])
	}
}
// SPDX-License-Identifier: GPL-3.0-only
// Copyright (C) 2026 Darling Developers
//
// Guest test for TeaSettings.framework. The framework has no public documentation, so this checks what
// Darling decided.

var failures = 0

func expect(_ condition: Bool, _ what: String) {
	if !condition {
		print("FAIL \(what)")
		failures += 1
	}
}

enum Color: String, Settable { case red, green }

struct Client: Updatable {}

struct Flag: FeatureFlagsKey {
	var domain: StaticString { "NoSuchDomain" }
	var feature: StaticString { "NoSuchFeature" }
}

extension Settings {
	static let count = Setting("darling.test.count", defaultValue: 5, min: 0, max: 10, access: .public)
	static let color = Setting("darling.test.color", defaultValue: Color.red, domain: .standard, access: .protected)
	static let flag = Setting("darling.test.flag", defaultValue: false, domain: .standard, access: .public)
	static let state = Setting("darling.test.state", defaultValue: FeatureState.default, access: .public)
	static let other = Setting("darling.test.other", defaultValue: "a",
		domain: .domain("darling.test.suite"), access: .public)
}

let client = Client()
let defaults = UserDefaults.standard
client.reset(setting: Settings.count)
client.reset(setting: Settings.color)
client.reset(setting: Settings.flag)
client.reset(setting: Settings.state)
client.reset(setting: Settings.other)

let seenLock = NSLock()
var seen: [Int] = []
func observed() -> [Int] {
	seenLock.lock()
	defer { seenLock.unlock() }
	return seen
}

// The change notification may arrive after the setter returns.
func waitForSeen(_ count: Int) {
	let deadline = Date(timeIntervalSinceNow: 10)
	while observed().count < count && Date() < deadline {
		_ = RunLoop.current.run(mode: .default, before: Date(timeIntervalSinceNow: 0.01))
	}
}

expect(client.setting(Settings.count, { value in
	seenLock.lock()
	seen.append(value)
	seenLock.unlock()
	// A callback may write the setting that it observes.
	if value == 4 {
		client.save(setting: Settings.count, value: 6)
	}
}) == 5, "default")
expect(client.setting(Settings.count, defaultValue: 7) == 7, "caller's default")
client.save(setting: Settings.count, value: 42)
expect(defaults.integer(forKey: "darling.test.count") == 10, "saved value is clamped")
expect(client.setting(Settings.count, defaultValue: 7) == 10, "stored value wins")
waitForSeen(1)
client.save(setting: Settings.count, value: 10)
client.save(setting: Settings.count, value: 4)
waitForSeen(3)
expect(observed() == [10, 4, 6], "each change once and in order, saw \(observed())")
defaults.set("3", forKey: "darling.test.count")
expect(SettingReader.shared.read(Settings.count) == 3, "string converts like integer(forKey:)")

client.save(setting: Settings.color, value: .green)
expect(defaults.string(forKey: "darling.test.color") == "green", "raw value is stored")
expect(client.setting(Settings.color) == .green, "raw value is read")
defaults.set("blue", forKey: "darling.test.color")
expect(client.setting(Settings.color) == .red, "unknown raw value gives the default")

client.save(setting: Settings.other, value: "b")
expect(UserDefaults(suiteName: "darling.test.suite")?.string(forKey: "darling.test.other") == "b", "suite")
expect(defaults.object(forKey: "darling.test.other") == nil, "suite key stays out of the standard domain")

expect(!SettingReader.shared.isEnabled(Settings.state, with: nil), "undecided state")
expect(SettingReader.shared.isEnabled(Settings.state, with: true), "undecided state takes the fallback")

client.apply(preset: Preset(extends: [Preset(extends: [], apply: { $0.set(Settings.count, to: 1) })],
	apply: { $0.set(Settings.count, to: 2) }))
expect(client.setting(Settings.count) == 2, "a preset overrides what it extends")

func press(_ item: Groupable) {
	if case .button(_, _, let action) = item.cellStyle {
		action()
	} else {
		expect(false, "\(item.label) is not a button")
	}
}

let flags = FeatureFlags([
	FeatureFlag(Settings.flag, label: "flag", invertValue: true),
	FeatureFlag(Settings.state, label: "state"),
	FeatureFlag(Flag(), label: "system"),
])
expect(flags.items.map { $0.label } == ["flag", "state", "system"], "one entry per flag")
defaults.set(true, forKey: "darling.test.flag")
press(flags.enableAllItem(title: "all"))
expect(!client.setting(Settings.flag), "an inverted flag is enabled by false")
expect(client.setting(Settings.state) == .enabled, "enable all")

press(ResetItem(layout: [Group(title: nil, footer: nil, [
	If(true, { Page(title: "p", [Group(title: nil, footer: nil, flags.items)]) }),
])]))
expect(client.setting(Settings.state) == .default, "reset reaches nested entries")

var shown = false
let conditional = If(shown, { flags.items[0] })
shown = true
expect(conditional.isVisible, "the condition is read when asked")

let gate = SettingGroup(key: nil, defaultValue: false, access: .public)
gate.setEnabled(true)
expect(gate.isEnabled, "group without a key")

client.reset(setting: Settings.count)
expect(client.setting(Settings.count) == 5, "reset")
client.reset(setting: Settings.color)
client.reset(setting: Settings.flag)
client.reset(setting: Settings.other)

print(failures == 0 ? "ALL PASS" : "\(failures) FAILURES")
exit(failures == 0 ? 0 : 1)
