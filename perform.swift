import AppIntents
func empty() -> some IntentResult { .result() }
let intent = open()
do {
	let result = try await intent.perform()
	let other = empty()
	print("p: returned sameTypeAsEmptyResult=\(type(of: result as Any) == type(of: other as Any))")
} catch {
	report(error)
}
