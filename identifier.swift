import AppIntents
_ = open()
let note = Note(id: "n1")
print("p: equal=\(note.fullyQualifiedIdentifier == EntityIdentifier(for: note))")
