#!/bin/bash
sw_vers; swiftc --version 2>&1 | head -1
cat > p6.swift <<'END_OF_SWIFT_TEST'
import AppIntents
import Foundation
final class Store: Sendable { let name: String; init(_ n: String) { name = n } }
func m(_ s: String) { print("SKIP: \(s)") }
setvbuf(stdout, nil, _IONBF, 0)
struct R: AppIntent {
static var title: LocalizedStringResource = "R"
@AppDependency var store: Store
func perform() async throws -> some IntentResult & ReturnsValue<String> { m("in perform"); return .result(value: store.name) }
}
let done = DispatchSemaphore(value: 0)
func go(_ f: @escaping @Sendable () async throws -> Void) { Task.detached { do { try await f() } catch { m("threw") }; done.signal() }; if done.wait(timeout: .now() + 20) != .success { m("timeout") } }
AppDependencyManager.shared.add(dependency: { m("evaluated"); return Store("a") }())
m("added")
go { let r = try await R()(donate: false); m("value \(r ?? "-")") }

END_OF_SWIFT_TEST
cat > p7.swift <<'END_OF_SWIFT_TEST'
import AppIntents
import Foundation
final class Store: Sendable { let name: String; init(_ n: String) { name = n } }
func m(_ s: String) { print("SKIP: \(s)") }
setvbuf(stdout, nil, _IONBF, 0)
struct R: AppIntent {
static var title: LocalizedStringResource = "R"
@AppDependency var store: Store
func perform() async throws -> some IntentResult & ReturnsValue<String> { m("in perform"); return .result(value: store.name) }
}
let done = DispatchSemaphore(value: 0)
func go(_ f: @escaping @Sendable () async throws -> Void) { Task.detached { do { try await f() } catch { m("threw") }; done.signal() }; if done.wait(timeout: .now() + 20) != .success { m("timeout") } }
AppDependencyManager.shared.add(dependency: { () async throws -> Store in m("loading"); return Store("a") })
m("added")
go { let r = try await R()(donate: false); m("value \(r ?? "-")") }

END_OF_SWIFT_TEST
cat > p8.swift <<'END_OF_SWIFT_TEST'
import AppIntents
import Foundation
final class Store: Sendable { let name: String; init(_ n: String) { name = n } }
func m(_ s: String) { print("SKIP: \(s)") }
setvbuf(stdout, nil, _IONBF, 0)
func run() {
m("start")
@AppDependency(default: Store("d")) var s: Store
m("made")
m("read \(s.name)")
}
run()

END_OF_SWIFT_TEST
cat > p9.swift <<'END_OF_SWIFT_TEST'
import AppIntents
import Foundation
final class Store: Sendable { let name: String; init(_ n: String) { name = n } }
func m(_ s: String) { print("SKIP: \(s)") }
setvbuf(stdout, nil, _IONBF, 0)
func run() {
m("start")
@AppDependency var s: Store
s = Store("set")
m("read \(s.name)")
}
run()

END_OF_SWIFT_TEST
for t in *.swift; do n=${t%.swift}; swiftc -swift-version 5 -target "$(uname -m)-apple-macosx26.0" -o "$n" "$t" > "$n.txt" 2>&1 & done; wait
for t in *.swift; do n=${t%.swift}; echo "== $n"
  if [ -x "$n" ]; then "./$n" > "$n.out" 2>&1 & p=$!; ( sleep 60; kill -9 $p 2>/dev/null ) & wait $p; echo "RC $n $?"; grep -E '^(PASS|FAIL|SKIP|PASSED|FAILED)' "$n.out" | head -60 | cut -c1-200; echo "other output lines: $(grep -vcE '^(PASS|FAIL|SKIP)' "$n.out")"
  else echo "DOES NOT COMPILE"; grep -E '^[^ ]+\.swift:[0-9]+:[0-9]+: error:' "$n.txt" | sort -u | head -15 | cut -c1-300; fi; done; echo "== end"; exit 0
