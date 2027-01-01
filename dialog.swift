import AppIntents
let intent = open()
print("p: calling")
do {
	try await intent.requestConfirmation(actionName: .continue, dialog: "Open?")
	print("p: returned")
} catch {
	report(error)
}
