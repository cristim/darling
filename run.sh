#!/bin/bash
sw_vers; swiftc --version 2>&1 | head -1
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
for t in *.swift; do n=${t%.swift}; swiftc -swift-version 5 -target "$(uname -m)-apple-macosx26.0" -o "$n" "$t" > "$n.txt" 2>&1 & done; wait
for t in *.swift; do n=${t%.swift}; echo "== $n"
  if [ -x "$n" ]; then "./$n" > "$n.out" 2>&1 & p=$!; ( sleep 60; kill -9 $p 2>/dev/null ) & wait $p; echo "RC $n $?"; head -60 "$n.out" | cut -c1-300
  else echo "DOES NOT COMPILE"; grep -E '^[^ ]+\.swift:[0-9]+:[0-9]+: error:' "$n.txt" | sort -u | head -15 | cut -c1-300; fi; done; echo "== end"; exit 0
