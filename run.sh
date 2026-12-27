#!/bin/bash
sw_vers; swiftc --version 2>&1 | head -1; mkdir out
cat > appintents_assistant.swift <<'END_OF_SWIFT_TEST'
// Copyright (C) 2026 Darling Developers
//
// AppIntents: the documented protocols for an assistant. An application adopts them with macros; adopting them directly
// shows the inheritance. What is not documented is in appintents_assistant_internal.swift. No display needed.
//
// Build on macOS against Apple's SDK, then run the binary in Darling, so that it binds the framework's ABI:
//   swiftc -target x86_64-apple-macos15.0 -O -o appintents_assistant appintents_assistant.swift
// Passes on macOS 26.7.3: https://github.com/cristim/darling/actions/runs/51994315170
import AppIntents
import Foundation

struct Photo: AssistantSchemaEntity {
	static var typeDisplayRepresentation: TypeDisplayRepresentation = "Photo"
	static var defaultQuery = PhotoQuery()
	static var isAssistantOnly: Bool { true }
	var id: Int
	var displayRepresentation: DisplayRepresentation { "A photo" }
}

struct PhotoQuery: EntityQuery {
	func entities(for identifiers: [Int]) async throws -> [Photo] { identifiers.map { Photo(id: $0) } }
}

enum Filter: String, AssistantSchemaEnum {
	case warm, cold
	static var typeDisplayRepresentation: TypeDisplayRepresentation = "Filter"
	static var caseDisplayRepresentations: [Filter: DisplayRepresentation] = [.warm: "Warm", .cold: "Cold"]
	static var isAssistantOnly: Bool { false }
}

struct ApplyFilter: AssistantSchemaIntent {
	static var title: LocalizedStringResource = "Apply Filter"
	static var isAssistantOnly: Bool { true }
	@Parameter(title: "Photo") var photo: Photo
	@Parameter(title: "Filter") var filter: Filter
	func perform() async throws -> some IntentResult & ReturnsValue<Photo> { .result(value: photo) }
}

var failures = 0
func check(_ ok: Bool, _ what: String) { if !ok { print("FAIL: \(what)"); failures += 1 } }
func title<I: AssistantIntent>(_ type: I.Type) -> String { I.title.key }
func identifier<E: AssistantEntity>(_ entity: E) -> E.ID { entity.id }
func count<E: AssistantEnum>(_ type: E.Type) -> Int { E.allCases.count }
func reserved<I: AssistantSchemaIntent>(_ type: I.Type) -> Bool { I.isAssistantOnly }
func reserved<E: AssistantSchemaEntity>(_ type: E.Type) -> Bool { E.isAssistantOnly }
func reserved<E: AssistantSchemaEnum>(_ type: E.Type) -> Bool { E.isAssistantOnly }

check(title(ApplyFilter.self) == "Apply Filter", "an intent")
check(identifier(Photo(id: 3)) == 3, "an entity")
check(count(Filter.self) == 2, "an enum")
check(reserved(ApplyFilter.self) && reserved(Photo.self) && !reserved(Filter.self), "what is only for an assistant")

let sem = DispatchSemaphore(value: 0)
Task {
	do {
		let intent = ApplyFilter()
		intent.photo = Photo(id: 4)
		intent.filter = .cold
		check(try await intent.perform().value?.id == 4 && intent.filter == .cold, "performing the intent")
	} catch {
		check(false, "threw \(error)")
	}
	sem.signal()
}
if sem.wait(timeout: .now() + 30) == .timedOut { check(false, "timed out") }
print(failures == 0 ? "PASSED" : "FAILED")
exit(failures == 0 ? 0 : 1)

END_OF_SWIFT_TEST
cat > appintents_parameters.swift <<'END_OF_SWIFT_TEST'
// Copyright (C) 2026 Darling Developers
//
// AppIntents: the parameters of an intent, their defaults and errors, a summary, and the properties of an entity.
// No display needed.
//
// Build on macOS against Apple's SDK, then run the binary in Darling, so that it binds the framework's ABI:
//   swiftc -target x86_64-apple-macos15.0 -O -o appintents_parameters appintents_parameters.swift
import AppIntents
import Foundation

enum Rotation: String, AppEnum {
	case left, right
	static var typeDisplayRepresentation: TypeDisplayRepresentation = "Rotation"
	static var caseDisplayRepresentations: [Rotation: DisplayRepresentation] = [.left: "Left", .right: "Right"]
}

struct Page: AppEntity {
	static var typeDisplayRepresentation: TypeDisplayRepresentation = "Page"
	static var defaultQuery = PageQuery()
	var id: Int
	@Property(title: "Name") var name: String
	@Property(title: "Rotation") var rotation: Rotation?
	@Property() var number: Int
	@Property(title: "Made") var made: Date
	@Property(title: "Text") var text: AttributedString
	@Property(title: "Scan") var scan: IntentFile?
	var displayRepresentation: DisplayRepresentation { "A page" }
	init(id: Int, name: String) {
		self.id = id
		self.name = name
	}
}

struct PageQuery: EntityQuery {
	func entities(for identifiers: [Int]) async throws -> [Page] { identifiers.map { Page(id: $0, name: "\($0)") } }
}

struct Rotate: AppIntent {
	static var title: LocalizedStringResource = "Rotate"

	@Parameter(title: "Pages") var pages: [Page]
	@Parameter(title: "Rotation", default: .right) var rotation: Rotation
	@Parameter(title: "Note", description: "Is written on each page.") var note: String?
	@Parameter(title: "Name", default: "none", inputOptions: String.IntentInputOptions(multiline: true)) var name: String
	@Parameter(title: "Copy", default: true, displayName: Bool.IntentDisplayName(true: "Yes", false: "No")) var copy: Bool
	@Parameter(description: "A factor.", default: 1.5, controlStyle: .slider, inclusiveRange: (0.5, 2)) var scale: Double
	@Parameter(title: "File", requestValueDialog: "Which file?") var file: IntentFile?

	static var parameterSummary: some ParameterSummary {
		// Apple's SDK does not accept .left alone here; Darling's module does.
		When(\.$rotation, .equalTo, Rotation.left) {
			Summary("Rotate \(\.$pages) to the \(\.$rotation)")
		} otherwise: {
			Summary("Rotate \(\.$pages)", table: "Intents") {
				\.$note
				\.$copy
			}
		}
	}

	func perform() async throws -> some IntentResult {
		if pages.isEmpty { throw $pages.needsValueError("Which pages?") }
		return .result()
	}
}

struct Annotate: AppIntent {
	static var title: LocalizedStringResource = "Annotate"
	@Parameter(title: "Note") var note: String?

	static var parameterSummary: some ParameterSummary {
		When(\.$note, .notEqualTo, "draft") { Summary("Write \(\.$note)") } otherwise: { Summary() }
	}

	func perform() async throws -> some IntentResult { .result() }
}

struct Tag: AppIntent {
	static var title: LocalizedStringResource = "Tag"
	@Parameter(title: "Tag") var tag: Tagged?
	@Parameter(title: "Count", default: 2, controlStyle: .field, inclusiveRange: (1, 9)) var count: Int
	@Parameter(description: "How often.") var times: Int?

	static var parameterSummary: some ParameterSummary {
		When(\.$times, .hasAnyValue) { Summary("Tag \(\.$count) items \(\.$times) times") } otherwise: { Summary("Tag") }
	}

	func perform() async throws -> some IntentResult { .result() }
}

struct Open: AppIntent {
	static var title: LocalizedStringResource = "Open"
	@Parameter(title: "Link", default: URL(string: "https://example.com/")) var link: URL?
	@Parameter(title: "Text", description: "With its style.") var text: AttributedString?
	@Parameter(title: "Page", query: PageQuery()) var page: Page?

	func perform() async throws -> some IntentResult { .result() }
}

struct Turn: AppIntent {
	static var title: LocalizedStringResource = "Turn"
	@Parameter(title: "Rotation", default: .left) var rotation: Rotation

	static var parameterSummary: some ParameterSummary {
		Switch(\.$rotation) {
			Case(Rotation.left) { Summary("Turn left, to \(\.$rotation)") }
			Case([Rotation.right]) { Summary("Turn right, to \(\.$rotation)") }
			DefaultCase { Summary("Turn") }
		}
	}

	func perform() async throws -> some IntentResult { .result() }
}

struct Flip: AppIntent {
	static var title: LocalizedStringResource = "Flip"
	@Parameter(title: "Flips", default: 1) var flips: Int

	static var parameterSummary: some ParameterSummary {
		Switch(\.$flips) {
			Case(1) { Summary("Flip once") }
			DefaultCase { Summary("Flip \(\.$flips) times") }
		}
	}

	func perform() async throws -> some IntentResult { .result() }
}

// Runs a closure when it goes away.
final class Watcher: @unchecked Sendable {
	let whenGone: () -> Void
	init(_ whenGone: @escaping () -> Void) { self.whenGone = whenGone }
	deinit { whenGone() }
}

struct Tagged: AppEntity {
	static var typeDisplayRepresentation: TypeDisplayRepresentation = "Tagged"
	static var defaultQuery = TaggedQuery()
	var id: Int
	var watcher: Watcher?
	var displayRepresentation: DisplayRepresentation { "A tag" }
}

struct TaggedQuery: EntityQuery {
	func entities(for identifiers: [Int]) async throws -> [Tagged] { identifiers.map { Tagged(id: $0) } }
}

var failures = 0
func check(_ ok: Bool, _ what: String) { if !ok { print("FAIL: \(what)"); failures += 1 } }
func summary<I: AppIntent>(_ type: I.Type) -> I.SummaryContent { I.parameterSummary }
func title<V: AnyIntentValue>(_ value: V) -> String { value.title.key }
func optional<V: AnyIntentValue>(_ value: V) -> Bool { value.isOptional }

let intent = Rotate()
check(intent.rotation == .right && intent.name == "none" && intent.copy && intent.scale == 1.5, "default values")
check(intent.note == nil && intent.file == nil, "an optional is nil until it is set")
check(intent.$rotation.defaultValue == .right && intent.$note.defaultValue == nil, "the default value itself")
check(title(intent.$note) == "Note", "title of a parameter")
check(optional(intent.$note) && !optional(intent.$name), "optional parameters")
check(intent.$name.inputOptions?.multiline == true, "input options")
check(intent.$name.inputOptions?.keyboardType == .asciiCapable, "the default keyboard")
check(intent.$copy.displayName?.true.key == "Yes", "texts for the values of a Bool")
check(intent.$scale.controlStyle == .slider, "control style")

intent.note = "a"
intent.pages = [Page(id: 1, name: "One")]
intent.rotation = .left
intent.name += "!"
check(intent.note == "a" && intent.rotation == .left && intent.name == "none!", "values that were set")
check(intent.pages.map { $0.name } == ["One"], "entities as a value")
intent.note = nil
check(intent.note == nil, "an optional is nil again")

let page = Page(id: 2, name: "Two")
page.number = 3
check(page.name == "Two" && page.number == 3 && page.rotation == nil, "values of properties")
check(title(page.$name) == "Name", "title of a property")
page.rotation = .left
check(page.rotation == .left, "an optional property")

page.made = Date(timeIntervalSince1970: 60)
page.text = AttributedString("styled")
check(page.made.timeIntervalSince1970 == 60 && String(page.text.characters) == "styled" && page.scan == nil,
      "dates, attributed text and files as properties")
check(title(page.$made) == "Made" && title(page.$text) == "Text" && title(page.$scan) == "Scan", "their titles")

let open = Open()
check(open.link?.absoluteString == "https://example.com/" && open.$link.defaultValue == open.link, "a URL by default")
check(open.text == nil && open.page == nil, "no attributed text and no entity yet")
open.text = AttributedString("a")
open.page = Page(id: 4, name: "Four")
check(open.text.map { String($0.characters) } == "a" && open.page?.name == "Four", "values that were set")
check(title(open.$text) == "Text" && title(open.$page) == "Page", "their titles as parameters")

let tag = Tag()
check(tag.count == 2 && tag.$count.controlStyle == .field && tag.times == nil, "whole numbers")
tag.times = 5
check(tag.times == 5, "an optional whole number")

// The content of a summary cannot be read back: this only checks that the summaries can be built.
_ = summary(Turn.self)
_ = summary(Flip.self)
_ = summary(Rotate.self)
_ = summary(Annotate.self)
_ = summary(Tag.self)
check(AppIntentError.restartPerform == intent.$note.needsValueError(), "the error that asks for a value (not documented)")
check(AppIntentError.Unrecoverable.notAllowed != AppIntentError.Unrecoverable.unknown, "errors that differ")

let sem = DispatchSemaphore(value: 0)
Task {
	do {
		var seen: Int?
		tag.tag = Tagged(id: 1, watcher: Watcher { seen = tag.tag?.id })
		tag.tag = Tagged(id: 2)
		check(seen == 2, "the old value goes away when the new one can be read (not documented)")

		_ = try await intent.perform()
		intent.pages = []
		do {
			_ = try await intent.perform()
			check(false, "an intent without pages")
		} catch { check(error as? AppIntentError == .restartPerform, "the error of an intent") }
		// Nobody can be asked: outside an intent that the system runs, and in Darling.
		check((try? await intent.$name.requestValue("Which name?")) == nil, "a request that nobody answers (not documented)")
	} catch {
		check(false, "threw \(error)")
	}
	sem.signal()
}
// On macOS a request may wait for an answer.
if sem.wait(timeout: .now() + 30) == .timedOut { check(false, "timed out, in a request that waits or a lock") }
print(failures == 0 ? "PASSED" : "FAILED")
exit(failures == 0 ? 0 : 1)

END_OF_SWIFT_TEST
cat > appintents_queries.swift <<'END_OF_SWIFT_TEST'
// Copyright (C) 2026 Darling Developers
//
// AppIntents: a query by text and by properties, with its comparators and sorting options. No display needed.
//
// Build on macOS against Apple's SDK, then run the binary in Darling, so that it binds the framework's ABI:
//   swiftc -target x86_64-apple-macos14.0 -O -o appintents_queries appintents_queries.swift
import AppIntents
import Foundation

struct Note: AppEntity {
	static var typeDisplayRepresentation: TypeDisplayRepresentation = "Note"
	static var defaultQuery = NoteQuery()
	var id: Int
	@Property(title: "Title") var title: String
	@Property(title: "Author") var author: String?
	@Property(title: "Words") var words: Int
	@Property(title: "Changed") var changed: Date?
	@Property(title: "Tags") var tags: [String]
	@Property(title: "Body") var body: AttributedString
	@Property(title: "Summary") var summary: AttributedString?
	var displayRepresentation: DisplayRepresentation { DisplayRepresentation(title: "\(title)") }
	init(id: Int, title: String) {
		self.id = id
		self.title = title
	}
}

let notes = [Note(id: 1, title: "Bread"), Note(id: 2, title: "Milk"), Note(id: 3, title: "Bread and milk")]

enum Filter {
	case title(String), titlePart(String), author(String)
	case otherTitle(String), words(Int, Int), changed(Date, Date), tag(String), body(AttributedString)
}

struct NoteQuery: EntityStringQuery, EntityPropertyQuery {
	static var properties = QueryProperties {
		Property(\.$title) {
			EqualToComparator { Filter.title($0) }
			ContainsComparator { Filter.titlePart($0) }
		}
		Property(\.$author) {
			ContainsComparator { Filter.author($0) }
		}
		Property(\.$words) {
			NotEqualToComparator { Filter.words($0, $0) }
			LessThanComparator { Filter.words(0, $0) }
			LessThanOrEqualToComparator { Filter.words(0, $0) }
			GreaterThanComparator { Filter.words($0, 0) }
			GreaterThanOrEqualToComparator { Filter.words($0, 0) }
		}
		Property(\.$changed) {
			IsBetweenComparator { Filter.changed($0, $1) }
			LessThanComparator { Filter.changed(.distantPast, $0) }
		}
		Property(\.$tags) {
			ContainsComparator { Filter.tag($0) }
		}
		Property(\.$body) {
			ContainsComparator { Filter.body($0) }
		}
		Property(\.$summary) {
			ContainsComparator { Filter.body($0) }
		}
		Property(\.$title) {
			NotEqualToComparator { Filter.otherTitle($0) }
		}
	}
	static var sortingOptions = SortingOptions {
		SortableBy(\.$title)
		SortableBy(\.$author)
	}

	func entities(for identifiers: [Int]) async throws -> [Note] { notes.filter { identifiers.contains($0.id) } }
	func entities(matching string: String) async throws -> [Note] { notes.filter { $0.title.contains(string) } }
	func entities(matching comparators: [Filter], mode: ComparatorMode, sortedBy: [Sort<Note>], limit: Int?) async throws -> [Note] {
		let found = notes.filter { note in
			let results = comparators.map { filter -> Bool in
				switch filter {
				case .title(let text): return note.title == text
				case .titlePart(let text): return note.title.contains(text)
				case .author(let text): return note.author?.contains(text) == true
				default: return false
				}
			}
			return mode == .and ? !results.contains(false) : results.contains(true)
		}
		return Array(found.prefix(limit ?? found.count))
	}
}

var failures = 0
func check(_ ok: Bool, _ what: String) { if !ok { print("FAIL: \(what)"); failures += 1 } }
func byText<Q: EntityStringQuery>(_ query: Q, _ text: String) async throws -> Q.Result { try await query.entities(matching: text) }
func byProperties<Q: EntityPropertyQuery>(_ query: Q, _ filters: [Q.ComparatorMappingType], _ mode: EntityQueryComparatorMode,
                                          limit: Int? = nil) async throws -> Q.Result {
	try await query.entities(matching: filters, mode: mode, sortedBy: [], limit: limit)
}
func first<Q: EntityPropertyQuery>(_ query: Q) -> EntityQueryPropertyDeclaration<Q.Entity, Q.ComparatorMappingType> { Q.properties[0] }
func description<Q: EntityPropertyQuery>(_ query: Q) -> IntentDescription? { Q.findIntentDescription }

check(first(NoteQuery()) === NoteQuery.properties[0], "the properties are in order")
check(NoteQuery.properties[0] !== NoteQuery.properties[1], "properties that differ")
_ = NoteQuery.sortingOptions[1]
// Only the system calls a comparator, so this checks no more than that each one can be declared and is listed.
check(NoteQuery.properties[6] !== NoteQuery.properties[2], "properties with other comparators")
check(description(NoteQuery()) == nil, "no description by default")
check(EntityQueryComparatorMode.and != .or, "modes")
check(EntityQuerySort<Note>.Ordering.ascending != .descending, "orders")
// Both types are frozen, so applications contain the numbers, which the documentation does not give. The compiler takes
// them from the module: to check them, the test has to be compiled on a Mac, not only run there. That was done with
// macOS 26.7.3 and Swift 6.3.3, and it passed.
typealias Ordering = EntityQuerySort<Note>.Ordering
check(unsafeBitCast(EntityQueryComparatorMode.and, to: UInt8.self) == 0, "number of .and")
check(unsafeBitCast(EntityQueryComparatorMode.or, to: UInt8.self) == 1, "number of .or")
check(unsafeBitCast(Ordering.ascending, to: UInt8.self) == 0, "number of .ascending")
check(unsafeBitCast(Ordering.descending, to: UInt8.self) == 1, "number of .descending")

let sem = DispatchSemaphore(value: 0)
Task {
	do {
		let query = NoteQuery()
		let milk = try await byText(query, "ilk")
		check(milk.map { $0.id } == [2, 3], "by text")
		let both = try await byProperties(query, [.titlePart("Bread"), .titlePart("milk")], .and)
		check(both.map { $0.id } == [3], "all comparisons")
		let either = try await byProperties(query, [.title("Milk"), .titlePart("Bread")], .or, limit: 2)
		check(either.map { $0.id } == [1, 2], "one comparison, with a limit")
		let byAuthor = try await byProperties(query, [.author("A")], .and)
		check(byAuthor.isEmpty, "by an optional property")
	} catch {
		check(false, "threw \(error)")
	}
	sem.signal()
}
sem.wait()
print(failures == 0 ? "PASSED" : "FAILED")
exit(failures == 0 ? 0 : 1)

END_OF_SWIFT_TEST
cat > appintents_shortcuts.swift <<'END_OF_SWIFT_TEST'
// Copyright (C) 2026 Lubos Dolezel
//
// AppIntents: an App Intent and an App Shortcuts provider, their documented defaults, the macOS 14 form of
// AppShortcut(intent:phrases:shortTitle:systemImageName:), and perform(). No display needed.
//
// Build on macOS against Apple's SDK, then run the binary in Darling, so that it binds the framework's ABI:
//   swiftc -target x86_64-apple-macos14.0 -O -o appintents_shortcuts appintents_shortcuts.swift
// Passes on macOS 26.7.3.
import AppIntents
import Foundation

struct OpenInbox: AppIntent {
	static var title: LocalizedStringResource = "Open Inbox"
	static var openAppWhenRun: Bool = true
	func perform() async throws -> some IntentResult { return .result() }
}

struct Defaults: AppIntent {
	static var title: LocalizedStringResource = "Defaults"
	func perform() async throws -> some IntentResult { return .result() }
}

enum Box: String, AppEnum {
	case inbox, sent
	static var typeDisplayRepresentation: TypeDisplayRepresentation = "Box"
	static var caseDisplayRepresentations: [Box: DisplayRepresentation] = [.inbox: "Inbox", .sent: "Sent"]
}

struct BoxOptions: DynamicOptionsProvider {
	func results() async throws -> [Box] { [.inbox, .sent] }
}

// What a provider of options sees of the intent that it depends on. Nothing edits an intent here.
struct MessageOptions: DynamicOptionsProvider {
	@IntentParameterDependency<OpenBox>(\.$box) var openBox
	func results() async throws -> [String] {
		guard let openBox else { return [] }
		return [openBox.box.rawValue]
	}
}

struct OpenBox: AppIntent {
	static var title: LocalizedStringResource = "Open Box"
	@Parameter(title: "Box") var box: Box
	func perform() async throws -> some IntentResult { return .result() }
}

struct Shortcuts: AppShortcutsProvider {
	static var appShortcuts: [AppShortcut] {
		AppShortcut(intent: OpenInbox(), phrases: ["Open the inbox in \(.applicationName)"],
		            shortTitle: "Inbox", systemImageName: "tray")
		AppShortcut(intent: OpenBox(), phrases: ["Open \(\.$box) in \(.applicationName)"],
		            shortTitle: "Box", systemImageName: "tray.2",
		            parameterPresentation: AppShortcutParameterPresentation(
		                for: \OpenBox.$box, summary: AppShortcutParameterPresentationSummary("Open \(\OpenBox.$box)"),
		                optionsCollections: {
		                    AppShortcutOptionsCollection(BoxOptions(), title: "Boxes", systemImageName: "tray")
		                }))
	}
	static var shortcutTileColor: ShortcutTileColor { .orange }
}

// The collections that a block of two gives.
func both(@AppShortcutOptionsCollectionSpecificationBuilder<Box> _ build: () -> some AppShortcutOptionsCollectionSpecification<Box>)
    -> [any AppShortcutOptionsCollectionProtocol] { Array(build()) }

var failures = 0
func check(_ ok: Bool, _ what: String) { if !ok { print("FAIL: \(what)"); failures += 1 } }

check(OpenInbox.openAppWhenRun, "openAppWhenRun set")
check(!Defaults.openAppWhenRun, "openAppWhenRun default")
check(Defaults.isDiscoverable, "isDiscoverable default")
check(Defaults.description == nil, "description default")
check(Defaults.authenticationPolicy == .alwaysAllowed, "authenticationPolicy default")
check(Shortcuts.appShortcuts.count == 2, "two shortcuts")
let collection = AppShortcutOptionsCollection(BoxOptions(), title: "Boxes", systemImageName: nil)
check(collection.title.key == "Boxes" && collection.systemImageName == nil, "a collection of options")
let pair = both {
	AppShortcutOptionsCollection(BoxOptions(), title: "First")
	AppShortcutOptionsCollection(BoxOptions(), title: "Second", systemImageName: "tray")
}
check(pair.map { $0.title.key } == ["First", "Second"], "two collections in one block")
check(Shortcuts.shortcutTileColor == .orange, "tile color")
Shortcuts.updateAppShortcutParameters()

let sem = DispatchSemaphore(value: 0)
Task {
	do {
		_ = try await OpenInbox().perform()
		let boxes = try await collection.dynamicOptionsProvider.results()
		check(boxes == [.inbox, .sent], "the provider of a collection")
		let messages = try await MessageOptions().results()
		check(messages.isEmpty, "no values of an intent that is not edited (not documented)")
	} catch { check(false, "threw \(error)") }
	sem.signal()
}
sem.wait()
print(failures == 0 ? "PASSED" : "FAILED")
exit(failures == 0 ? 0 : 1)

END_OF_SWIFT_TEST
cat > appintents_confirmation.swift <<'END_OF_SWIFT_TEST'
// Copyright (C) 2026 Darling Developers
//
// AppIntents: requests for confirmation when nobody can be asked. No display needed.
//
// Build on macOS against Apple's SDK, then run the binary in Darling, so that it binds the framework's ABI:
//   swiftc -target x86_64-apple-macos15.0 -O -o appintents_confirmation appintents_confirmation.swift
import AppIntents
import Foundation

struct Erase: AppIntent {
	static var title: LocalizedStringResource = "Erase"
	func perform() async throws -> some IntentResult { .result() }
}

var failures = 0
func check(_ ok: Bool, _ what: String) { if !ok { print("FAIL: \(what)"); failures += 1 } }

let conditions: ConfirmationConditions = [.lowConfidenceSource]
check(conditions.contains(.lowConfidenceSource) && ConfirmationConditions().isEmpty, "the conditions")

// On a Mac the system may ask somebody, or refuse in its own way, so what a request does is only checked where the
// binary runs in Darling, which has /Volumes/SystemRoot.
if FileManager.default.fileExists(atPath: "/Volumes/SystemRoot") {
	let sem = DispatchSemaphore(value: 0)
	Task {
		do {
			try await Erase().requestConfirmation(actionName: .send, dialog: "Erase?")
			check(false, "a request with a dialog was confirmed by nobody")
		} catch {
			check(error as? AppIntentError == AppIntentError.Unrecoverable.unsupportedOnDevice, "the error of a request with a dialog")
		}
		do {
			try await Erase().requestConfirmation(result: .result(dialog: "Erase?"))
			check(false, "a request with a result was confirmed by nobody")
		} catch {
			check(error as? AppIntentError == AppIntentError.Unrecoverable.unsupportedOnDevice, "the error of a request with a result")
		}
		sem.signal()
	}
	if sem.wait(timeout: .now() + 30) == .timedOut { check(false, "timed out") }
}

print(failures == 0 ? "PASSED" : "FAILED")
exit(failures == 0 ? 0 : 1)

END_OF_SWIFT_TEST
cat > appintents_search.swift <<'END_OF_SWIFT_TEST'
// Copyright (C) 2026 Darling Developers
//
// AppIntents: searching in an application. No display needed.
//
// Build on macOS against Apple's SDK, then run the binary in Darling, so that it binds the framework's ABI:
//   swiftc -target x86_64-apple-macos15.0 -O -o appintents_search appintents_search.swift
import AppIntents
import Foundation

// The example of the documentation of ShowInAppSearchResultsIntent, without its dependency.
struct MySearchIntent: ShowInAppSearchResultsIntent {
	static let title: LocalizedStringResource = "Search my entities."
	static let searchScopes: [StringSearchScope] = [.general]
	@Parameter var criteria: StringSearchCriteria
	func perform() async throws -> some IntentResult {
		_ = criteria.term
		return .result()
	}
}

struct Search: ShowInAppSearchResultsIntent {
	static var title: LocalizedStringResource = "Search"
	static var searchScopes: [StringSearchScope] = [.general]
	@Parameter(title: "Criteria") var criteria: StringSearchCriteria
	func perform() async throws -> some IntentResult { .result() }
}

var failures = 0
func check(_ ok: Bool, _ what: String) { if !ok { print("FAIL: \(what)"); failures += 1 } }
func search<I: ShowInAppSearchResultsIntent>(_ intent: inout I, _ criteria: I.Criteria) { intent.criteria = criteria }
func inFront<I: AppIntent>(_ type: I.Type) -> Bool { I.openAppWhenRun }

var intent = Search()
search(&intent, StringSearchCriteria(term: "milk"))
check(intent.criteria.term == "milk", "the term")
check(intent.criteria == StringSearchCriteria(term: "milk"), "equal criteria")
check(intent.criteria != StringSearchCriteria(term: "bread"), "different criteria")
check(Search.searchScopes == [.general], "the scopes")
check(inFront(Search.self), "a search needs the application in front")
var example = MySearchIntent()
search(&example, StringSearchCriteria(term: "eggs"))
check(example.criteria.term == "eggs" && MySearchIntent.searchScopes == [.general], "the documented example")

print(failures == 0 ? "PASSED" : "FAILED")
exit(failures == 0 ? 0 : 1)

END_OF_SWIFT_TEST
cat > appintents_results.swift <<'END_OF_SWIFT_TEST'
// Copyright (C) 2026 Darling Developers
//
// AppIntents: the results of intents, the intents that open and delete, and the system context. No display needed.
//
// Build on macOS against Apple's SDK, then run the binary in Darling, so that it binds the framework's ABI:
//   swiftc -target x86_64-apple-macos15.2 -O -o appintents_results appintents_results.swift
import AppIntents
import Foundation

struct Note: AppEntity {
	static var typeDisplayRepresentation: TypeDisplayRepresentation = "Note"
	static var defaultQuery = NoteQuery()
	var id: Int
	var displayRepresentation: DisplayRepresentation { "A note" }
}

struct NoteQuery: EntityQuery {
	func entities(for identifiers: [Int]) async throws -> [Note] { identifiers.map { Note(id: $0) } }
}

struct OpenNote: OpenIntent {
	static var title: LocalizedStringResource = "Open Note"
	@Parameter(title: "Note") var target: Note
	func perform() async throws -> some IntentResult { .result() }
}

struct DeleteNotes: DeleteIntent {
	static var title: LocalizedStringResource = "Delete Notes"
	@Parameter(title: "Notes") var entities: [Note]
	func perform() async throws -> some IntentResult & ProvidesDialog { .result(dialog: "Deleted.") }
}

struct CountNotes: AppIntent {
	static var title: LocalizedStringResource = "Count Notes"
	func perform() async throws -> some IntentResult & ReturnsValue<Int> { .result(value: 3) }
}

struct CreateNote: AppIntent {
	static var title: LocalizedStringResource = "Create Note"
	func perform() async throws -> some IntentResult & ReturnsValue<Note> & OpensIntent {
		let open = OpenNote()
		open.target = Note(id: 4)
		return .result(value: open.target, opensIntent: open)
	}
}

var failures = 0
func check(_ ok: Bool, _ what: String) { if !ok { print("FAIL: \(what)"); failures += 1 } }
func inFront<I: AppIntent>(_ type: I.Type) -> Bool { I.openAppWhenRun }
func retarget<I: OpenIntent>(_ intent: inout I, _ value: I.Value) { intent.target = value }
func count<I: DeleteIntent>(_ intent: I) -> Int { intent.entities.count }
func valueType<R: IntentResult>(_ result: R) -> Any.Type { R.Value.self }

check(inFront(OpenNote.self) && !inFront(CountNotes.self), "only the intent that opens needs the application in front")
var open = OpenNote()
retarget(&open, Note(id: 2))
check(open.target.id == 2, "the item to open")
let delete = DeleteNotes()
delete.entities = [Note(id: 1), Note(id: 2)]
check(count(delete) == 2, "the entities to delete")

// The results are made with an intent to open, but do not show it. That is not documented; macOS 26.7.3 does the same.
var next: IntentResultContainer<Never, OpenNote, Never, Never> = .result(opensIntent: open)
check(next.opensIntent == nil && next.dialog == nil, "an intent to open")
next.opensIntent = open
check(next.opensIntent?.target.id == 2, "the intent to open is kept when it is set")
let said: IntentResultContainer<Never, OpenNote, Never, IntentDialog> = .result(opensIntent: open, dialog: "Opening.")
check(said.opensIntent == nil && said.dialog != nil, "an intent to open and a dialog")
let both: IntentResultContainer<Int, OpenNote, Never, Never> = .result(value: 5, opensIntent: open)
check(both.value == 5 && both.opensIntent == nil && both.dialog == nil, "a value and an intent to open")
let all: IntentResultContainer<Int, OpenNote, Never, IntentDialog> = .result(value: 6, opensIntent: open, dialog: "Opening.")
check(all.value == 6 && all.opensIntent == nil && all.dialog != nil, "a value, an intent to open and a dialog")

let sem = DispatchSemaphore(value: 0)
Task {
	do {
		let counted = try await CountNotes().perform()
		check(counted.value == 3, "a value")
		let created = try await CreateNote().perform()
		check(created.value?.id == 4, "an entity as the value")
		let deleted = try await delete.perform()
		check(valueType(deleted) == Never.self, "a dialog without a value")
		let opened = try await open.perform()
		check(valueType(opened) == Never.self, "an empty result")
	} catch {
		check(false, "threw \(error)")
	}
	sem.signal()
}
if sem.wait(timeout: .now() + 30) == .timedOut { check(false, "timed out") }
print(failures == 0 ? "PASSED" : "FAILED")
exit(failures == 0 ? 0 : 1)

END_OF_SWIFT_TEST
for t in *.swift; do n=${t%.swift}
  v=$(grep -m1 -oE 'target x86_64-apple-macos[0-9.]+' "$t" | sed 's/.*macos//')
  echo "== $n macos$v"
  if swiftc -target "arm64-apple-macosx$v" -O -o "out/$n" "$t" > "$n.txt" 2>&1; then
    "./out/$n" > "$n.out" 2>&1 & p=$!; ( sleep 60; kill -9 $p ) >/dev/null 2>&1 & w=$!; rc=0; wait $p || rc=$?; kill $w 2>/dev/null
    echo "RC $n $rc"; head -40 "$n.out" | cut -c1-300
  else echo "DOES NOT COMPILE"; grep -E 'error:' "$n.txt" | sort -u | head -15 | cut -c1-300; fi
done
(cd out && shasum -a 256 *)
exit 0
