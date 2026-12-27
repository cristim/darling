import UIKit
import AppIntents
struct J: UISceneAppIntent { static let title: LocalizedStringResource = "t"; func perform() async throws -> some IntentResult { .result() } }
@main struct Main { @MainActor static func main() {
	setvbuf(stdout, nil, _IONBF, 0)
	typealias R = DisplayRepresentation.Image
	let conf = UIImage.SymbolConfiguration(pointSize: 30), other = UIImage.SymbolConfiguration(pointSize: 31)
	func say(_ n: String, _ x: R?) { print(n, x == nil ? "nil" : "made") }
	say("star", R(systemName: "star", tintColor: .red, symbolConfiguration: conf)); say("no such symbol", R(systemName: "no.such.symbol.x", tintColor: .red, symbolConfiguration: conf)); say("empty", R(systemName: "", tintColor: .red, symbolConfiguration: conf)); say("nothing else", R(systemName: "star", tintColor: nil, symbolConfiguration: nil))
	let a = R(systemName: "star", tintColor: .red, symbolConfiguration: conf)
	print("same", a == R(systemName: "star", tintColor: .red, symbolConfiguration: conf), "tint", a == R(systemName: "star", tintColor: .blue, symbolConfiguration: conf), "conf", a == R(systemName: "star", tintColor: .red, symbolConfiguration: other), "name", a == R(systemName: "moon", tintColor: .red, symbolConfiguration: conf), "no conf", a == R(systemName: "star", tintColor: .red), "no tint", a == R(systemName: "star", tintColor: nil, symbolConfiguration: conf))
	let plain = R(systemName: "star", tintColor: nil, symbolConfiguration: nil); print("plain is the AppIntents one", plain == R(systemName: "star"))
	let enc = JSONEncoder()
	for (n, x) in [("red", a), ("plain", plain), ("no conf", R(systemName: "star", tintColor: .red))] { do { let d = try enc.encode(x); let b = try JSONDecoder().decode(R?.self, from: d); print("coded", n, "equal after", b == x) } catch { print("coded", n, "throws") } }
	print("openAppWhenRun", J.openAppWhenRun, "discoverable", J.isDiscoverable); print("end"); exit(0)
} }
