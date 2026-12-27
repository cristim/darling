#!/bin/bash
sw_vers; swiftc --version 2>&1 | head -1; mkdir out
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

let custom = ConfirmationActionName.custom(acceptLabel: "Erase", acceptAlternatives: ["Wipe"], denyLabel: "Keep",
                                           denyAlternatives: [], destructive: true)

// On a Mac the system may ask somebody, or refuse in its own way, so what a request does is only checked where the
// binary runs in Darling, which has /Volumes/SystemRoot.
if FileManager.default.fileExists(atPath: "/Volumes/SystemRoot") {
	let sem = DispatchSemaphore(value: 0)
	Task {
		do {
			try await Erase().requestConfirmation(actionName: custom, dialog: "Erase?")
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
cat > appintents_dependency.swift <<'END_OF_SWIFT_TEST'
// Copyright (C) 2026 Darling Developers
//
// AppIntents: registering dependencies. Public API only. No display needed. Reading a registered dependency is in appintents_dependency_internal.swift: the public
// API has no way to do it here that works on macOS.
//
// Build on macOS against Apple's SDK, then run the binary in Darling, so that it binds the framework's ABI:
//   swiftc -target x86_64-apple-macos15.2 -O -o appintents_dependency appintents_dependency.swift
import AppIntents
import Foundation

final class Store: Sendable {
	let name: String
	init(_ name: String) { self.name = name }
}

struct Index: Sendable {}

struct ReadStore: AppIntent {
	static var title: LocalizedStringResource = "Read Store"
	static var description: IntentDescription? = "Reads the store."
	@AppDependency var store: Store
	@AppDependency(key: "other") var other: Store
	func perform() async throws -> some IntentResult & ReturnsValue<String> { .result(value: store.name) }
}

var failures = 0
func check(_ ok: Bool, _ what: String) {
	print("\(ok ? "PASS" : "FAIL"): \(what)")
	if !ok { failures += 1 }
}
setvbuf(stdout, nil, _IONBF, 0)

// Not documented: macOS 26 does not run the functions at registration either, but before perform starts.
var made = 0
func make(_ name: String) -> Store {
	made += 1
	return Store(name)
}
let shared = AppDependencyManager.shared
shared.add(dependency: make("main"))
shared.add(key: "other", dependency: make("other"))
let throwing: @Sendable () throws -> Store = { make("throwing") }
shared.add(key: "throwing", dependency: throwing)
shared.add(dependency: { () async throws -> Index in
	made += 1
	return Index()
})
AppDependencyManager().add(dependency: make("own"))
_ = ReadStore()
check(made == 0, "registering does not make the dependencies")

// Property wrappers cannot be used on top-level variables.
func set() {
	@AppDependency var store: Store
	let value = Store("set")
	store = value
	check(store === value, "a value that was set")
	check($store.wrappedValue === value, "the projected value")
}
set()

print(failures == 0 ? "PASSED" : "FAILED")
exit(failures == 0 ? 0 : 1)

END_OF_SWIFT_TEST
cat > appintents_modes.swift <<'END_OF_SWIFT_TEST'
// Copyright (C) 2026 Darling Developers
//
// AppIntents: foreground modes, the literals of dialogs and descriptions, and a resolver. Public API only. No display
// needed.
//
// Build on macOS against Apple's SDK, then run the binary in Darling, so that it binds the framework's ABI:
//   swiftc -target x86_64-apple-macos15.2 -O -o appintents_modes appintents_modes.swift
import AppIntents
import Foundation

// Compiles only; nothing but the system can make the context that resolving needs.
struct LengthResolver: Resolver {
	func resolve(from input: String, context: IntentParameterContext<Int>) async throws -> Int? { input.count }
}

var failures = 0
func check(_ ok: Bool, _ what: String) {
	print("\(ok ? "PASS" : "FAIL"): \(what)")
	if !ok { failures += 1 }
}

check(IntentModes.ForegroundMode.immediate != IntentModes.ForegroundMode.deferred, "two foreground modes")
if #available(macOS 26.0, *) {
	check(IntentModes.foreground(.immediate) != IntentModes.foreground(.deferred), "the modes made from them")
}

let count = 3
let dialog: IntentDialog = "Found \(count) notes."
let description: IntentDescription = "Counts the notes."
_ = (dialog, description, LengthResolver())
check(true, "literals and a resolver")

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
