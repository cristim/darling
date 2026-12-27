#!/bin/bash
sw_vers; swiftc --version 2>&1 | head -1; mkdir out
cat > appintents_entity_identifier.swift <<'END_OF_SWIFT_TEST'
// Copyright (C) 2026 Darling Developers
//
// AppIntents: an app entity, its query and EntityIdentifier, with the defaults the framework gives. No display needed.
//
// Build on macOS against Apple's SDK, then run the binary in Darling, so that it binds the framework's ABI:
//   swiftc -target x86_64-apple-macos14.0 -O -o appintents_entity_identifier appintents_entity_identifier.swift
import AppIntents
import Foundation

struct Note: AppEntity {
	static var typeDisplayRepresentation: TypeDisplayRepresentation = "Note"
	static var defaultQuery = NoteQuery()
	var id: String
	var displayRepresentation: DisplayRepresentation { DisplayRepresentation(title: "A note") }
}

struct NoteQuery: EntityQuery {
	func entities(for identifiers: [String]) async throws -> [Note] {
		identifiers.filter { $0 != "gone" }.map { Note(id: $0) }
	}
}

struct Page: AppEntity {
	static var typeDisplayRepresentation: TypeDisplayRepresentation = "Page"
	static var defaultQuery = PageQuery()
	var id: Int
	var displayRepresentation: DisplayRepresentation { "A page" }
}

struct PageQuery: EntityQuery {
	func entities(for identifiers: [Int]) async throws -> [Page] { identifiers.map { Page(id: $0) } }
	func suggestedEntities() async throws -> [Page] { [Page(id: 1)] }
}

// Unchecked, for a Foundation whose UUID is not declared Sendable.
struct Photo: AppEntity, @unchecked Sendable {
	static var typeDisplayRepresentation: TypeDisplayRepresentation = "Photo"
	static var defaultQuery = PhotoQuery()
	var id: UUID
	var displayRepresentation: DisplayRepresentation { "A photo" }
}

struct PhotoQuery: EntityQuery {
	func entities(for identifiers: [UUID]) async throws -> [Photo] { identifiers.map { Photo(id: $0) } }
}

struct Size: AppEntity {
	static var typeDisplayRepresentation: TypeDisplayRepresentation = "Size"
	static var defaultQuery = SizeQuery()
	var id: Float
	var displayRepresentation: DisplayRepresentation { "A size" }
}

struct SizeQuery: EntityQuery {
	func entities(for identifiers: [Float]) async throws -> [Size] { identifiers.map { Size(id: $0) } }
}

var failures = 0
func check(_ ok: Bool, _ what: String) { if !ok { print("FAIL: \(what)"); failures += 1 } }

let first = EntityIdentifier(for: Note.self, identifier: "a")
check(first.identifier == "a", "string identifier")
check(first.entityType == Note.self, "entity type")
check(first == EntityIdentifier(for: Note.self, identifier: "a"), "equal for the same type and identifier")
check(first != EntityIdentifier(for: Note.self, identifier: "b"), "differs by identifier")
check(EntityIdentifier(for: Page.self, identifier: 7).identifier == "7", "integer identifier")
check(EntityIdentifier(for: Note.self, identifier: "7") != EntityIdentifier(for: Page.self, identifier: 7), "differs by type")
check(Set([first, EntityIdentifier(for: Note.self, identifier: "a")]).count == 1, "hashes alike")
check(first.hashValue == EntityIdentifier(for: Note.self, identifier: "a").hashValue, "equal hash values")
check(Set([first, EntityIdentifier(for: Note.self, identifier: "b"), EntityIdentifier(for: Page.self, identifier: 7)]).count == 3,
	"a set keeps identifiers that differ")
check(EntityIdentifier(for: Note(id: "a")) == first, "identifier of an entity")

func readsBack<ID: EntityIdentifierConvertible & Equatable>(_ id: ID) -> Bool {
	ID.entityIdentifier(for: id.entityIdentifierString) == id
}
let uuid = UUID()
check(readsBack("a string") && readsBack(""), "String reads back")
check(readsBack(0) && readsBack(Int.min) && readsBack(Int.max), "Int reads back")
check(readsBack(uuid), "UUID reads back")
check(readsBack(Float(1.5)) && readsBack(Float(0.1)) && readsBack(-Float.greatestFiniteMagnitude), "Float reads back")
check(Int.entityIdentifier(for: "x") == nil, "no Int in the string")
check(UUID.entityIdentifier(for: "x") == nil, "no UUID in the string")
check(Float.entityIdentifier(for: "x") == nil, "no Float in the string")
check(EntityIdentifier(for: Photo.self, identifier: uuid).identifier == uuid.entityIdentifierString, "UUID identifier")
check(EntityIdentifier(for: Size.self, identifier: 1.5).identifier == Float(1.5).entityIdentifierString, "Float identifier")

// The text itself is not documented.
check(!first.description.isEmpty, "description")
check(first.description == EntityIdentifier(for: Note.self, identifier: "a").description, "same description")

let limit = EntityIdentifier.valueMaximumLength
check(limit == 4096, "maximum length")
let longest = String(repeating: "a", count: limit)
check(EntityIdentifier(for: Note.self, identifier: longest).identifier == longest, "the maximum length is kept")
// The documentation says that a longer one is truncated. macOS 26.7.3 keeps it whole.
let longer = EntityIdentifier(for: Note.self, identifier: longest + "\u{e9}b")
check(longer.identifier == longest + "\u{e9}b", "a longer identifier is kept whole")
check(EntityIdentifier(for: Note(id: longest + "b")).identifier == longest + "b", "a longer entity identifier is kept whole")
check(longer != EntityIdentifier(for: Note.self, identifier: longest + "\u{e9}c"), "differs after the maximum length")

func query<E: AppEntity>(_ type: E.Type) -> E.DefaultQuery { E.defaultQuery }

let sem = DispatchSemaphore(value: 0)
Task {
	do {
		let notes = try await query(Note.self).entities(for: ["a", "gone"])
		check(notes.map { $0.id } == ["a"], "entities(for:)")
		let pages = try await query(Page.self).suggestedEntities()
		check(pages.map { $0.id } == [1], "suggestedEntities()")
	} catch {
		check(false, "a query threw")
	}
	sem.signal()
}
sem.wait()
print(failures == 0 ? "PASSED" : "FAILED")
exit(failures == 0 ? 0 : 1)

END_OF_SWIFT_TEST
cat > appintents_file_entity.swift <<'END_OF_SWIFT_TEST'
// Copyright (C) 2026 Darling Developers
//
// AppIntents: file identifiers, a file entity, IntentFile, an app enum and the value types of the standard types.
// Writes a file to the temporary directory and removes it. No display needed.
//
// Build on macOS against Apple's SDK, then run the binary in Darling, so that it binds the framework's ABI:
//   swiftc -target x86_64-apple-macos15.0 -O -o appintents_file_entity appintents_file_entity.swift
import AppIntents
import Foundation
import UniformTypeIdentifiers

struct Document: FileEntity {
	static var typeDisplayRepresentation: TypeDisplayRepresentation = "Document"
	static var defaultQuery = DocumentQuery()
	static var supportedContentTypes: [UTType] { [.item] }
	var id: FileEntityIdentifier
	var displayRepresentation: DisplayRepresentation { "A document" }
}

struct DocumentQuery: EntityQuery {
	func entities(for identifiers: [FileEntityIdentifier]) async throws -> [Document] { identifiers.map { Document(id: $0) } }
}

struct Picture: FileEntity {
	static var typeDisplayRepresentation: TypeDisplayRepresentation = "Picture"
	static var defaultQuery = PictureQuery()
	static var supportedContentTypes: [UTType] { [.png] }
	var id: FileEntityIdentifier
	var displayRepresentation: DisplayRepresentation { "A picture" }
}

struct PictureQuery: EntityQuery {
	func entities(for identifiers: [FileEntityIdentifier]) async throws -> [Picture] { [] }
}

enum Rotation: String, AppEnum {
	case left, right
	static var typeDisplayRepresentation: TypeDisplayRepresentation = "Rotation"
	static var caseDisplayRepresentations: [Rotation: DisplayRepresentation] = [.left: "Left", .right: "Right"]
}

var failures = 0
func check(_ ok: Bool, _ what: String) { if !ok { print("FAIL: \(what)"); failures += 1 } }
func contentTypes<F: FileEntity>(_ type: F.Type) -> [UTType] { F.supportedContentTypes }
func identifier<E: AppEnum>(_ type: E.Type) -> String { E.persistentIdentifier }
func title<E: AppEnum>(_ value: E) -> LocalizedStringResource { value.localizedStringResource }
func valueType<V: _IntentValue>(_ type: V.Type) -> Any.Type { V.ValueType.self }
func unwrappedType<V: _IntentValue>(_ type: V.Type) -> Any.Type { V.UnwrappedType.self }
func path(_ url: URL?) -> String? { url?.resolvingSymlinksInPath().path }

check(contentTypes(Document.self) == [.item], "every file")
check(contentTypes(Picture.self) == [.png], "content types of its own")
check(!identifier(Rotation.self).isEmpty, "identifier of an enum")
check(title(Rotation.left).key == "Left", "title of a case")
check(valueType(String.self) == String.self && valueType(Rotation.self) == Rotation.self, "value type")
check(valueType([Int].self) == Int.self && unwrappedType([Int].self) == [Int].self, "types of an array")
check(valueType(Double?.self) == Double.self && unwrappedType(Bool?.self) == Bool.self, "types of an optional")

let url = FileManager.default.temporaryDirectory.appendingPathComponent("appintents file \(UUID().uuidString).txt")
let contents = Data("text".utf8)

func run() async throws {
	check((try? FileEntityIdentifier.file(url: url)) == nil, "no identifier for a file that does not exist (not documented)")
	try contents.write(to: url)
	defer { try? FileManager.default.removeItem(at: url) }

	let file = try FileEntityIdentifier.file(url: url)
	check(!file.isDraft && file.draftIdentifier == nil, "a file is no draft")
	let located = try await file.fileURL
	check(path(located) == path(url), "URL of a file")
	let again = try FileEntityIdentifier.file(url: url)
	check(file == again && Set([file, again]).count == 1, "the same file")
	let readBack = FileEntityIdentifier.entityIdentifier(for: file.entityIdentifierString)
	let readBackURL = try await readBack?.fileURL
	check(path(readBackURL) == path(url), "a file reads back from its string")
	check(EntityIdentifier(for: Document(id: file)).identifier == file.entityIdentifierString, "identifier of the entity")
	let decoded = try JSONDecoder().decode([FileEntityIdentifier].self, from: JSONEncoder().encode([file]))
	let decodedURL = try await decoded.first?.fileURL
	check(path(decodedURL) == path(url), "a file reads back from JSON")

	let draft = FileEntityIdentifier.draft(identifier: "new")
	check(draft.isDraft && draft.draftIdentifier == "new" && draft != file, "a draft")
	let draftURL = try await draft.fileURL
	check(draftURL == nil, "a draft has no URL")
	check(FileEntityIdentifier.entityIdentifier(for: draft.entityIdentifierString) == draft, "a draft reads back")

	let accent = FileEntityIdentifier.draft(identifier: "\u{301}a")
	check(FileEntityIdentifier.entityIdentifier(for: accent.entityIdentifierString) == accent, "a combining mark reads back")

	let onDisk = IntentFile(fileURL: url, type: .plainText)
	check(onDisk.fileURL == url && onDisk.data == contents && onDisk.type == .plainText, "a file on disk")
	check(onDisk.filename == url.lastPathComponent, "name of a file on disk")
	let inMemory = IntentFile(data: contents, filename: "a.txt")
	check(inMemory.fileURL == nil && inMemory.data == contents && inMemory.filename == "a.txt", "a file in memory")
	check(!inMemory.removedOnCompletion, "a file is kept")
}

check((try? FileEntityIdentifier.file(url: URL(string: "https://example.com/a")!)) == nil, "no identifier for a web page (not documented)")
let sem = DispatchSemaphore(value: 0)
Task {
	do { try await run() } catch { check(false, "threw \(error)") }
	sem.signal()
}
sem.wait()
print(failures == 0 ? "PASSED" : "FAILED")
exit(failures == 0 ? 0 : 1)

END_OF_SWIFT_TEST
for t in *.swift; do n=${t%.swift}
  v=$(grep -m1 -oE 'target x86_64-apple-macos[0-9.]+' "$t" | sed 's/.*macos//')
  echo "== $n macos$v"
  if swiftc -target "arm64-apple-macosx$v" -O -o "out/$n" "$t" > "$n.txt" 2>&1; then
    echo "COMPILED $n"   # never run here: a run could print Apple's text into the log
  else echo "DOES NOT COMPILE"; grep -E 'error:' "$n.txt" | sort -u | head -15 | cut -c1-300; fi
done
(cd out && shasum -a 256 *)
exit 0
