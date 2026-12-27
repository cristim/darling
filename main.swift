import Foundation
import MusicKit
// Prints numbers, booleans and whether something equals our own guess. Never a text that comes from the system.
setvbuf(stdout, nil, _IONBF, 0)
typealias A = MusicAuthorization
let all: [(String, A.Status)] = [("notDetermined", .notDetermined), ("denied", .denied), ("restricted", .restricted), ("authorized", .authorized)]
func name(_ s: A.Status) -> String { all.first { $0.1 == s }?.0 ?? "other" }
func show(_ a: Any) {
  print("status is RawRepresentable String", a is any RawRepresentable<String>, "CaseIterable", a is any CaseIterable, "Codable", a is any Codable, "Hashable", a is any Hashable, "Sendable size", MemoryLayout<A.Status>.size, "custom text", a is CustomStringConvertible)
}
show(A.Status.denied)
for (n, s) in all { if let r = s as? any RawRepresentable<String> { print(n, "raw equals name", r.rawValue == n) }; print(n, "text equals name", "\(s)" == n) }
print("size of MusicAuthorization", MemoryLayout<A>.size, "has text in Info.plist", Bundle.main.object(forInfoDictionaryKey: "NSAppleMusicUsageDescription") != nil)
print("current", name(A.currentStatus))
if CommandLine.arguments.last == "ask" {
  let t = Date(); let s = await A.request(); print("request", name(s), "quick", Date().timeIntervalSince(t) < 2, "current after", name(A.currentStatus))
}
print("done")
