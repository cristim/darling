import CoreSpotlight
import Foundation
func read(_ n: Int, _ query: CSSearchQuery) async {
	do {
		var c = 0
		for try await _ in query.results { c += 1 }
		print("read \(n) items \(c)")
	} catch {
		let e = error as NSError
		print("read \(n) threw code \(e.code) csdomain \(e.domain == CSSearchQueryErrorDomain)")
	}
}
@main struct P {
	static func main() async {
		setbuf(stdout, nil)
		let q = CSSearchQuery(queryString: "*", queryContext: nil)
		await read(1, q)
		await read(2, q)
		let r = CSSearchQuery(queryString: "*", queryContext: nil)
		r.completionHandler = { _ in print("own handler called") }
		r.start()
		await read(3, r)
		try? await Task.sleep(nanoseconds: 3_000_000_000)
		print("end")
	}
}
