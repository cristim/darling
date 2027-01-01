import AppIntents
let intent = open()
print("p: calling")
do {
	try await intent.requestConfirmation(result: .result())
	print("p: returned")
} catch {
	report(error)
}
