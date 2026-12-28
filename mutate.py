# Writes mutated copies of the sources and prints "name<TAB>dir<TAB>test" for run.sh.
import os, shutil

C, S, B = "ModelContext.swift", "ModelContextState.swift", "ModelBackingData.swift"
O = "ModelContainer.swift"
W = "swiftdata_context.swift"
mutants = [
    ("ended-twice", S, [("\t\tstate.invalidateEditingState = nil\n", "")]),
    ("revert-needs-target", B, [("if canRead(name) { reapply", "if true { reapply")]),
    ("all-values-new", B, [("!held.contains(ObjectIdentifier($0))", "!held.contains(ObjectIdentifier($0)) || true")]),
    ("first-store-asked", S, [("container.datastoresByIdentifier[storeIdentifier]", "container.datastoresByIdentifier.values.first")]),
    ("one-store-announced", S, [("container.datastoresByIdentifier.values {", "container.datastoresByIdentifier.values.prefix(1) {")]),
    ("container-release-silent", O, [("main?.endEditingState()", "_ = main")]),
    ("foreign-undeleted", S, [("guard backing.host === self, state.deleted", "guard state.deleted")]),
    ("assignment-undeletes", S, [("{ addGraph(related) }", "{ add(related) }")]),
    ("no-identity", S, [("if let model = state.model(identifier) { return model }\n\t\tguard #available", "guard #available")]),
    ("models-kept", S, [("weak var model: (any PersistentModel)?", "var model: (any PersistentModel)?")]),
    ("no-graph", S, [("pending += try backing.relatedModels()", "_ = try backing.relatedModels()")]),
    ("assigned-not-inserted", S, [("{ addGraph(related) }", "{ _ = related }")]),
    ("inserted-also-changed", S, [("if state.inserted[identifier] == nil && ", "if ")]),
    ("deleted-also-changed", S, [("== nil && state.deleted[identifier] == nil {", "== nil {")]),
    ("delete-keeps-changed", S, [("state.changed[identifier] = nil\n\t\t\tstate.deleted", "state.deleted")]),
    ("dropped-stays-held", S, [("state.registered[identifier] = nil\n\t\t\tbacking.host = nil", "state.registered[identifier] = nil")]),
    ("no-undelete", S, [("guard backing.host === self, state.deleted", "guard backing.host === nil, state.deleted")]),
    ("undelete-forgets-edits", S, [("state.changed[identifier] = model }\n\t}", "_ = model }\n\t}")]),
    ("deletes-not-reverted", S, [("Array(state.changed.values) + Array(state.deleted.values)", "Array(state.changed.values)")]),
    ("inserts-stay-held", S, [("attachable(model).host = nil\n\t\t}\n\t\tlet edited", "_ = model\n\t\t}\n\t\tlet edited")]),
    ("revert-keeps-typed", B, [("// A kept related model could keep this one alive through its own relationship back.\n\t\t\ttyped[name] = nil", "")]),
    ("revert-silent", B, [("if canRead(name) { reapply(forKey: name, to: model) }", "_ = model")]),
    ("reset-stays-held", S, [("if let model = entry.model { attachable(model).host = nil }", "_ = entry")]),
    ("deleted-not-a-change", C, [(" && state.deleted.isEmpty)", ")")]),
    ("editing-id-not-set", C, [("state.editingID = newValue.id\n", "")]),
    ("state-not-announced", S, [("store.initializeState(for: announced)", "")]),
    ("state-not-invalidated", S, [("state.invalidateEditingState?()\n", "\n")]),
    ("stores-held", S, [("{ [weak store] in store?.invalidateState", "{ [store] in store.invalidateState")]),
    ("foreign-inserted", S, [('precondition(host === self, "SwiftData: a \\(backing.entityName) of another context cannot be inserted")', "_ = host")]),
    ("saved-inserted", S, [("precondition(identifier.storeIdentifier == nil && ", "precondition(")]),
    ("schema-unchecked", S, [("precondition(container.schema.entitiesByName[backing.entityName] != nil,", "precondition(true,")]),
    ("missing-read", B, [("precondition(!isMissing,", "precondition(true,")]),
]
for name, source, edits in mutants:
    d = "mutants/" + name
    shutil.copytree("SwiftData", d)
    p = os.path.join(d, source)
    s = open(p).read()
    for old, new in edits:
        assert s.count(old) == 1, (name, old)
        s = s.replace(old, new)
    open(p, "w").write(s)
    print(name, d, W, sep="\t")
