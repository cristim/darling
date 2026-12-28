// Which argument CommunicationsUI.PlatformValue takes in a Mac Catalyst program.
import CommunicationsUI
import Darwin
import UIKit
setvbuf(stdout, nil, _IOLBF, 0)
func say(_ w: String, _ v: String) { print("\(w): \(v)") }
print("idiom \(UIDevice.current.userInterfaceIdiom.rawValue)")
for flag in [nil, false, true] as [Bool?] {
	let f = flag.map { "\($0)" } ?? "nil"
	say("all, \(f)", PlatformValue(default: "default", iOS: "iOS", iPadOS: "iPadOS", macOS: "macOS", watchOS: "watchOS", visionOS: "visionOS", tvOS: "tvOS", iPadUsesiOS: flag))
	say("no macOS, \(f)", PlatformValue(default: "default", iOS: "iOS", iPadOS: "iPadOS", macOS: nil, watchOS: "watchOS", visionOS: "visionOS", tvOS: "tvOS", iPadUsesiOS: flag))
	say("no macOS, iPadOS, \(f)", PlatformValue(default: "default", iOS: "iOS", iPadOS: nil, macOS: nil, watchOS: "watchOS", visionOS: "visionOS", tvOS: "tvOS", iPadUsesiOS: flag))
	say("only macOS, \(f)", PlatformValue(default: "default", iOS: nil, iPadOS: nil, macOS: "macOS", watchOS: nil, visionOS: nil, tvOS: nil, iPadUsesiOS: flag))
}
var asked: [String] = []
func ask(_ n: String) -> String? { asked.append(n); return n }
_ = PlatformValue(default: ask("default")!, iOS: ask("iOS"), iPadOS: ask("iPadOS"), macOS: ask("macOS"), watchOS: ask("watchOS"), visionOS: ask("visionOS"), tvOS: ask("tvOS"), iPadUsesiOS: nil)
print("evaluated: \(asked.joined(separator: " "))")
if case .calls = FilterMenuViewModel.Action.calls { print("calls is calls") }
print("GradientValues size \(MemoryLayout<GlassDimmingView.GradientValues>.size)")
print("done")
