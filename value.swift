import AppIntents
let intent = open()
do {
	let result = try await intent.perform()
	if case .none = result.value { print("p: valueNil=true") } else { print("p: valueNil=false") }
} catch {
	report(error)
}
