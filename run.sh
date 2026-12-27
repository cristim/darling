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
for t in *.swift; do n=${t%.swift}; swiftc -swift-version 5 -target "$(uname -m)-apple-macosx26.0" -o "$n" "$t" > "$n.txt" 2>&1 & done; wait
for t in *.swift; do n=${t%.swift}; echo "== $n"
  if [ -x "$n" ]; then "./$n" > "$n.out" 2>&1 & p=$!; ( sleep 60; kill -9 $p 2>/dev/null ) & wait $p; echo "RC $n $?"; grep -E '^(PASS|FAIL|SKIP|PASSED|FAILED)' "$n.out" | head -60 | cut -c1-200; echo "other output lines: $(grep -vcE '^(PASS|FAIL|SKIP)' "$n.out")"
  else echo "DOES NOT COMPILE"; grep -E '^[^ ]+\.swift:[0-9]+:[0-9]+: error:' "$n.txt" | sort -u | head -15 | cut -c1-300; fi; done; echo "== end"; exit 0
