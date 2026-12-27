import CoreSpotlight
import Foundation
@main struct P {
	static func main() async {
		for text in ["*", ""] {
			do {
				var n = 0
				for try await _ in CSSearchQuery(queryString: text, queryContext: nil).results { n += 1 }
				print("len \(text.count) items \(n)")
			} catch { print("len \(text.count) threw code \((error as NSError).code)") }
		}
	}
}
