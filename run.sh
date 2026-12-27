#!/bin/bash
sw_vers; swiftc --version 2>&1 | head -1
cat > p1.swift <<'END_OF_SWIFT_TEST'
import AppIntents
import Foundation
final class Store: Sendable { let name: String; init(_ n: String) { name = n } }
func m(_ s: String) { print("SKIP: \(s)") }
setvbuf(stdout, nil, _IONBF, 0)
func run() {
m("start")
AppDependencyManager.shared.add(dependency: Store("a"))
m("added")
@AppDependency var s: Store
m("made")
m("read \(s.name)")
m("projected same \($s === $s)")
m("same object \(s === s)")
s = Store("set"); m("set \(s.name)")
}
run()

END_OF_SWIFT_TEST
cat > p2.swift <<'END_OF_SWIFT_TEST'
import AppIntents
import Foundation
final class Store: Sendable { let name: String; init(_ n: String) { name = n } }
func m(_ s: String) { print("SKIP: \(s)") }
setvbuf(stdout, nil, _IONBF, 0)
func run() {
let own = AppDependencyManager()
m("manager")
own.add(dependency: Store("a"))
m("added")
let d = AppDependency<Store>(manager: own)
m("made")
m("read \(d.wrappedValue.name)")
}
run()

END_OF_SWIFT_TEST
cat > p3.swift <<'END_OF_SWIFT_TEST'
import AppIntents
import Foundation
final class Store: Sendable { let name: String; init(_ n: String) { name = n } }
func m(_ s: String) { print("SKIP: \(s)") }
setvbuf(stdout, nil, _IONBF, 0)
struct R: AppIntent {
static var title: LocalizedStringResource = "R"
@AppDependency var store: Store
func perform() async throws -> some IntentResult & ReturnsValue<String> { .result(value: store.name) }
}
m("start")
AppDependencyManager.shared.add(dependency: Store("a"))
let done = DispatchSemaphore(value: 0)
Task.detached { let r = R(); m("made"); do { m("performed \(try await r.perform().value ?? "-")") } catch { m("threw") }; done.signal() }
done.wait()

END_OF_SWIFT_TEST
cat > p4.swift <<'END_OF_SWIFT_TEST'
import AppIntents
import Foundation
final class Store: Sendable { let name: String; init(_ n: String) { name = n } }
func m(_ s: String) { print("SKIP: \(s)") }
setvbuf(stdout, nil, _IONBF, 0)
func run() {
m("start")
AppDependencyManager.shared.add(dependency: { () async throws -> Store in m("loading"); return Store("a") })
m("added")
Thread.sleep(forTimeInterval: 1)
m("slept")
@AppDependency var s: Store
m("read \(s.name)")
}
run()

END_OF_SWIFT_TEST
cat > p5.swift <<'END_OF_SWIFT_TEST'
import AppIntents
import Foundation
final class Store: Sendable { let name: String; init(_ n: String) { name = n } }
func m(_ s: String) { print("SKIP: \(s)") }
setvbuf(stdout, nil, _IONBF, 0)
func run() {
m("start")
AppDependencyManager.shared.add(key: "k", dependency: { () -> Store in m("loading"); return Store("x") }())
m("added value")
AppDependencyManager.shared.add(dependency: Store({ m("evaluated"); return "lazy" }()))
m("added lazy")
let k = AppDependency<Store>(key: "k")
m("read \(k.wrappedValue.name)")
let l = AppDependency<Store>()
m("read \(l.wrappedValue.name)")
m("same \(l.wrappedValue === l.wrappedValue) \(AppDependency<Store>().wrappedValue === l.wrappedValue)")
}
run()

END_OF_SWIFT_TEST
for t in *.swift; do n=${t%.swift}; swiftc -swift-version 5 -target "$(uname -m)-apple-macosx26.0" -o "$n" "$t" > "$n.txt" 2>&1 & done; wait
for t in *.swift; do n=${t%.swift}; echo "== $n"
  if [ -x "$n" ]; then "./$n" > "$n.out" 2>&1 & p=$!; ( sleep 60; kill -9 $p 2>/dev/null ) & wait $p; echo "RC $n $?"; grep -E '^(PASS|FAIL|SKIP|PASSED|FAILED)' "$n.out" | head -60 | cut -c1-200; echo "other output lines: $(grep -vcE '^(PASS|FAIL|SKIP)' "$n.out")"
  else echo "DOES NOT COMPILE"; grep -E '^[^ ]+\.swift:[0-9]+:[0-9]+: error:' "$n.txt" | sort -u | head -15 | cut -c1-300; fi; done; echo "== end"; exit 0
