import AppIntents
let intent = open()
print("p: calling")
do {
	try await intent.requestConfirmation(output: .result())
	print("p: returned")
} catch {
	report(error)
}
