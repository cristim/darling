# Writes mutated copies of the sources and prints "name<TAB>dir<TAB>test" for run.sh.
import os, shutil

C, V, S, B, T = "ModelContext.swift", "ModelContextSave.swift", "ModelContextState.swift", "ModelBackingData.swift", "SnapshotTable.swift"
W = "swiftdata_save.swift"
mutants = [
    ("nested-save-runs", V, [("state.isSaving = true\n", "\n")]),
    ("no-willsave", V, [("post(ModelContext.willSave)\n", "\n")]),
    ("empty-didsave", V, [("if !done.isEmpty { post(", "if done.isEmpty || !done.isEmpty { post(")]),
    ("related-not-attached", V, [("add(Backing.Model(backingData: backing))\n\t\t\treturn true", "return false")]),
    ("stores-unordered", V, [("$0.store.configuration.name < $1.store.configuration.name", "$0.store.configuration.name > $1.store.configuration.name")]),
    ("check-after-earlier-stores", V, [("let values = try row ?? backing.snapshotValues()\n", "let values = (try? row ?? backing.snapshotValues()) ?? [:]\n")]),
    ("foreign-kept", V, [("guard !foreign else", "guard !foreign || foreign else")]),
    ("temporary-route-unknown", V, [("?? container.store(for: identifier.entityName)?.identifier", "?? identifier.storeIdentifier")]),
    ("required-unchecked", V, [("guard values[relationship.name] != .ref(nil) else", "guard values[relationship.name] != .null else")]),
    ("pending-kept", V, [("state.inserted[identifier] = nil\n", "\n")]),
    ("changed-kept", V, [("state.changed[identifier] = nil\n", "\n")]),
    ("deleted-still-registered", V, [("state.deleted[identifier] = nil\n\t\t\tstate.registered[identifier] = nil\n", "state.deleted[identifier] = nil\n")]),
    ("deleted-still-hosted", V, [("backing.host = nil\n\t\t\t// Inserted", "// Inserted")]),
    ("identifier-not-remapped", V, [("attachable(model).persistentModelID = row\n", "\n")]),
    ("inserted-not-reported", V, [(".insertedIdentifiers: identifiers(part.inserted)", ".insertedIdentifiers: []")]),
    ("temporaries-reported", V, [("entries.map { remapped[$0.identifier] ?? $0.identifier }", "entries.map { $0.identifier }")]),
    ("deletes-not-sent", V, [("deleted: deleted, editingState: editingState)", "deleted: [], editingState: editingState)")]),
    ("first-store-only", V, [("for write in writes { try write() }", "try writes.first?()")]),
    ("failure-swallowed", V, [("for write in writes { try write() }", "for write in writes { try? write() }")]),
    ("no-rollback", C, [("\t\t\trollback()\n\t\t\tthrow error", "\t\t\tthrow error")]),
    ("block-error-swallowed", C, [("\t\t\tthrow error\n\t\t}\n\t\ttry save()", "\t\t\treturn\n\t\t}\n\t\ttry save()")]),
    ("transaction-not-saving", C, [("\t\t\tthrow error\n\t\t}\n\t\ttry save()", "\t\t\tthrow error\n\t\t}")]),
    ("autosave-on", C, [("autosaveEnabled = false\n", "\n")]),
    ("nothing-pending-posts", V, [("guard hasChanges else { return }\n", "\n")]),
    ("dropped-skipped", V, [("if !state.dropped.isEmpty { processPendingChanges() }\n", "\n")]),
    ("whole-list-written", V, [("guard current != before else { return mine }", "guard current == before && current != before else { return mine }")]),
    ("removals-lost", V, [("current.filter { !removed.contains($0) }", "current")]),
    ("additions-lost", V, [("+ local.filter { !known.contains($0) })", ")")]),
    ("order-lost", V, [("guard current != before else { return mine }\n", "\n")]),
    ("no-rebase", V, [("ordered[index].rebased = try rebase(", "_ = try rebase(")]),
    ("baseline-rebased-early", V, [("result[identifier] = values\n", "result[identifier] = values\n\t\t\tbacking.baseline.merge(row.values) { $1 }\n")]),
    ("inserts-unordered", V, [("state.sequence[$0.key]! < state.sequence[$1.key]!", "state.sequence[$0.key]! > state.sequence[$1.key]!")]),
    ("touched-ignored", V, [("keepingRelated: cached[row] == nil, pending: backing.touched)", "keepingRelated: cached[row] == nil, pending: [])")]),
    ("touched-not-noted", V, [("{ self.noteChange(model) }", "{ _ = model }")]),
    ("touched-not-reset", V, [("backing.touched = []\n", "\n")]),
    ("missing-remap-accepted", V, [("$0.identifier]?.storeIdentifier != nil })", "$0.identifier]?.storeIdentifier != nil || true })")]),
    ("rows-not-read-back", V, [("rows.merge(cached.compactMapValues { $0 as? DefaultSnapshot }) { $1 }", "_ = cached")]),
    ("reregister-ignored", V, [("result.snapshotsToReregister.compactMapValues { $0 as? DefaultSnapshot }", "[PersistentIdentifier: DefaultSnapshot]()")]),
    ("attached-again", V, [("attached.insert(identifier).inserted", "attached.insert(identifier).inserted || true")]),
    ("bound-swallowed", V, [("throw DataStoreError.unsupportedFeature\n", "return\n")]),
    ("second-object-takes-row", V, [("registered !== model {", "registered !== model && registered === model {")]),
    ("not-shared", V, [("model.persistentBackingData = registered.persistentBackingData\n", "_ = registered\n")]),
    ("registered-not-refreshed", V, [("attachable(registered).baseline.merge(attachable(model).baseline) { $1 }\n", "\n")]),
    ("not-gone", V, [("backing.isGone = true\n", "\n")]),
    ("gone-keeps-references", V, [("part.deleted.contains { $0.identifier == gone } ? nil : gone", "gone")]),
    ("baseline-not-set", B, [("baseline = values\n", "_ = values\n")]),
    ("typed-kept", B, [("where !(keepingRelated && isRelationship(name)) { typed[name] = nil }", "where name.isEmpty { typed[name] = nil }")]),
    ("related-dropped", B, [("!(keepingRelated && isRelationship(name))", "!(keepingRelated && name.isEmpty)")]),
    ("still-changed", B, [("changed = pending\n", "\n")]),
    ("deleted-refs-kept", V, [("deleted.contains($0) ? nil : remapped[$0] ?? $0", "remapped[$0] ?? $0")]),
    ("references-not-remapped", V, [("deleted.contains($0) ? nil : remapped[$0] ?? $0", "deleted.contains($0) ? nil : $0")]),
    ("repeats-kept", V, [("$0 }.withoutRepeats", "$0 }")]),
    ("reset-posts-empty", C, [("if !forgotten.isEmpty { post(", "if forgotten.isEmpty || !forgotten.isEmpty { post(")]),
    ("reset-silent", C, [("post(ModelContext.didSave, [.invalidatedAllIdentifiers: forgotten])", "_ = forgotten")]),
]
mutants = [m for m in mutants if m[0] in ['nothing-pending-posts', 'dropped-skipped', 'whole-list-written', 'removals-lost', 'additions-lost', 'order-lost', 'no-rebase', 'baseline-rebased-early', 'inserts-unordered', 'touched-ignored', 'touched-not-noted', 'touched-not-reset', 'missing-remap-accepted', 'rows-not-read-back', 'reregister-ignored', 'attached-again', 'bound-swallowed', 'second-object-takes-row', 'not-shared', 'registered-not-refreshed', 'not-gone', 'gone-keeps-references', 'reset-posts-empty']]
assert len(mutants) == 23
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
