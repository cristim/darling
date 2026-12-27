#!/bin/bash
sw_vers; swiftc --version 2>&1 | head -1
cat > appintents_dependency.swift <<'END_OF_SWIFT_TEST'
// Copyright (C) 2026 Darling Developers
//
// AppIntents: registered dependencies, foreground modes, and the literals of dialogs and descriptions. Public API
// only. No display needed.
//
// Build on macOS against Apple's SDK, then run the binary in Darling, so that it binds the framework's ABI:
//   swiftc -target x86_64-apple-macos15.2 -O -o appintents_dependency appintents_dependency.swift
import AppIntents
import Foundation

final class Store: Sendable {
	let name: String
	init(_ name: String) { self.name = name }
}

struct Settings: Sendable { let limit: Int }
struct Index: Sendable { let count: Int }

struct ReadStore: AppIntent {
	static var title: LocalizedStringResource = "Read Store"
	static var description: IntentDescription? = "Reads the store."
	@AppDependency var store: Store
	func perform() async throws -> some IntentResult & ReturnsValue<String> { .result(value: store.name) }
}

// Compiles only; nothing but the system can make the context that resolving needs.
struct LengthResolver: Resolver {
	func resolve(from input: String, context: IntentParameterContext<Int>) async throws -> Int? { input.count }
}

var failures = 0
func check(_ ok: Bool, _ what: String) {
	print("\(ok ? "PASS" : "FAIL"): \(what)")
	if !ok { failures += 1 }
}
setvbuf(stdout, nil, _IONBF, 0)

let shared = AppDependencyManager.shared

// Property wrappers cannot be used on top-level variables.
func registered() {
	let store = Store("main")
	shared.add(dependency: store)
	shared.add(key: "other", dependency: Store("other"))
	let makeSettings: @Sendable () throws -> Settings = { Settings(limit: 7) }
	shared.add(dependency: makeSettings)

	@AppDependency var mainStore: Store
	@AppDependency(key: "other") var otherStore: Store
	@AppDependency var settings: Settings
	check(mainStore === store, "a registered object")
	check(otherStore.name == "other", "a dependency with a key")
	check(settings.limit == 7, "what a function that can throw makes")
	check($mainStore.wrappedValue === store, "the projected value")

	mainStore = Store("set")
	check(mainStore.name == "set" && $mainStore.wrappedValue.name == "set", "a value that was set")
	check(AppDependency<Store>().wrappedValue === store, "setting does not change what is registered")

	let own = AppDependencyManager()
	own.add(dependency: Store("own"))
	check(AppDependency<Store>(manager: own).wrappedValue.name == "own", "a manager of its own")

	check(IntentModes.ForegroundMode.immediate != IntentModes.ForegroundMode.deferred, "two foreground modes")
	if #available(macOS 26.0, *) {
		check(IntentModes.foreground(.immediate) != IntentModes.foreground(.deferred), "the modes made from them")
	}
}
registered()

let count = 3
let dialog: IntentDialog = "Found \(count) notes."
let description: IntentDescription = "Counts the notes."
_ = (dialog, description, LengthResolver())
check(true, "literals and a resolver")

let done = DispatchSemaphore(value: 0)
Task.detached {
	do {
		let read = ReadStore()
		check(try await read.perform().value == "main", "a dependency of an intent")
	} catch {
		check(false, "performing")
	}
	done.signal()
}
done.wait()

// Last: what only the system loads before an intent runs.
func loaded() {
	shared.add(dependency: { () async throws -> Index in Index(count: 5) })
	@AppDependency var index: Index
	check(index.count == 5, "what an asynchronous function makes")
}
loaded()

print(failures == 0 ? "PASSED" : "FAILED")
exit(failures == 0 ? 0 : 1)

END_OF_SWIFT_TEST
for t in *.swift; do n=${t%.swift}; swiftc -swift-version 5 -target "$(uname -m)-apple-macosx26.0" -o "$n" "$t" > "$n.txt" 2>&1 & done; wait
for t in *.swift; do n=${t%.swift}; echo "== $n"
  if [ -x "$n" ]; then "./$n" > "$n.out" 2>&1 & p=$!; ( sleep 60; kill -9 $p 2>/dev/null ) & wait $p; echo "RC $n $?"; grep -E '^(PASS|FAIL|SKIP|PASSED|FAILED)' "$n.out" | head -60 | cut -c1-200; echo "other output lines: $(grep -vcE '^(PASS|FAIL|SKIP)' "$n.out")"
  else echo "DOES NOT COMPILE"; grep -E '^[^ ]+\.swift:[0-9]+:[0-9]+: error:' "$n.txt" | sort -u | head -15 | cut -c1-300; fi; done; echo "== end"; exit 0
