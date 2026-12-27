#!/bin/bash
sw_vers; swiftc --version 2>&1 | head -1; mkdir out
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
declare -A override=([appintents_modes]=26.0)
for t in *.swift; do n=${t%.swift}
  v=$(grep -m1 -oE 'target x86_64-apple-macos[0-9.]+' "$t" | sed 's/.*macos//')
  v=${override[$n]:-$v}
  echo "== $n macos$v"
  if swiftc -target "arm64-apple-macosx$v" -O -o "out/$n" "$t" > "$n.txt" 2>&1; then
    echo "COMPILED $n"   # never run here: a run could print Apple's text into the log
  else echo "DOES NOT COMPILE"; grep -E 'error:' "$n.txt" | sort -u | head -15 | cut -c1-300; fi
done
(cd out && shasum -a 256 *)
exit 0
