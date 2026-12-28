# Writes mutated copies of the sources and prints "name<TAB>dir<TAB>test" for run.sh.
import os, shutil

C, V, S, B, T = "ModelContext.swift", "ModelContextSave.swift", "ModelContextState.swift", "ModelBackingData.swift", "SnapshotTable.swift"
W = "swiftdata_save.swift"
mutants = [
    ("nothing-pending-posts", V, [("guard hasChanges, !state.isSaving else", "guard !state.isSaving else")]),
    ("nested-save-runs", V, [("state.isSaving = true\n", "\n")]),
    ("no-willsave", V, [("post(ModelContext.willSave)\n", "\n")]),
    ("didsave-while-saving", V, [("defer { state.isSaving = false }", "defer { if done.isEmpty { state.isSaving = false } }")]),
    ("empty-didsave", V, [("if !done.isEmpty { post(", "if done.isEmpty || !done.isEmpty { post(")]),
    ("violations-ignored", V, [("guard state.violations.isEmpty else { throw", "guard state.violations.count >= 0 else { throw")]),
    ("related-not-attached", V, [("add(Backing.Model(backingData: backing))\n\t\t\treturn true", "return false")]),
    ("stores-unordered", V, [("$0.store.configuration.name < $1.store.configuration.name", "$0.store.configuration.name > $1.store.configuration.name")]),
    ("check-after-earlier-stores", V, [("let values = try backing.snapshotValues()\n", "let values = (try? backing.snapshotValues()) ?? [:]\n")]),
    ("no-rebase", V, [("attachable(model).baseline.merge(row.values) { $1 }\n\t\t}\n\t}", "_ = (model, row)\n\t\t}\n\t}")]),
    ("foreign-kept", V, [("guard !foreign else", "guard !foreign || foreign else")]),
    ("temporary-route-unknown", V, [("?? container.store(for: identifier.entityName)?.identifier", "?? identifier.storeIdentifier")]),
    ("required-unchecked", V, [("guard values[relationship.name] != .ref(nil) else", "guard values[relationship.name] != .null else")]),
    ("pending-kept", V, [("state.inserted[identifier] = nil\n", "\n")]),
    ("changed-kept", V, [("state.changed[identifier] = nil\n", "\n")]),
    ("deleted-still-registered", V, [("state.registered[identifier] = nil\n\t\t\tattachable(model).host = nil", "attachable(model).host = nil")]),
    ("deleted-still-hosted", V, [("attachable(model).host = nil\n\t\t}\n\t\tfor", "_ = model\n\t\t}\n\t\tfor")]),
    ("identifier-not-remapped", V, [("backing.persistentModelID = row\n", "_ = backing\n")]),
    ("old-identifier-registered", V, [("state.registered[identifier] = nil\n\t\t\t// probe", "// probe")]),
    ("both-keep-the-row", V, [("other !== model { attachable(other).host = nil }", "other !== model { _ = other }")]),
    ("baseline-not-set", B, [("baseline = values\n", "_ = values\n")]),
    ("typed-kept", B, [("where !(keepingRelated && isRelationship(name)) { typed[name] = nil }", "where name.isEmpty { typed[name] = nil }")]),
    ("related-dropped", B, [("!(keepingRelated && isRelationship(name))", "!(keepingRelated && name.isEmpty)")]),
    ("still-changed", B, [("\t\tchanged = []\n\t}\n\n\tprivate func encode", "\t}\n\n\tprivate func encode")]),
    ("deleted-refs-kept", V, [("deleted.contains($0) ? nil : remapped[$0] ?? $0", "remapped[$0] ?? $0")]),
    ("references-not-remapped", V, [("deleted.contains($0) ? nil : remapped[$0] ?? $0", "deleted.contains($0) ? nil : $0")]),
    ("repeats-kept", V, [("$0 }.withoutRepeats", "$0 }")]),
    ("reregister-ignored", V, [("{ attachable(model).baseline.merge(row.values) { $1 } }\n\t\t\t}", "{ _ = (model, row) }\n\t\t\t}")]),
    ("inserted-not-reported", V, [(".insertedIdentifiers: identifiers(part.inserted)", ".insertedIdentifiers: []")]),
    ("temporaries-reported", V, [("remapped[$0.identifier] ?? $0.identifier", "$0.identifier")]),
    ("deletes-not-sent", V, [("deleted: deleted, editingState: editingState)", "deleted: [], editingState: editingState)")]),
    ("first-store-only", V, [("for write in writes { try write() }", "try writes.first?()")]),
    ("failure-swallowed", V, [("for write in writes { try write() }", "for write in writes { try? write() }")]),
    ("no-rollback", C, [("\t\t\trollback()\n\t\t\tthrow error", "\t\t\tthrow error")]),
    ("block-error-swallowed", C, [("\t\t\tthrow error\n\t\t}\n\t\ttry save()", "\t\t\treturn\n\t\t}\n\t\ttry save()")]),
    ("transaction-not-saving", C, [("\t\t\tthrow error\n\t\t}\n\t\ttry save()", "\t\t\tthrow error\n\t\t}")]),
    ("autosave-on", C, [("autosaveEnabled = false\n", "\n")]),
    ("reset-silent", C, [("post(ModelContext.didSave, [.invalidatedAllIdentifiers: forgotten])", "_ = forgotten")]),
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
