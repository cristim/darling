# Writes mutated copies of the sources and prints "name<TAB>dir<TAB>test" for run.sh.
import os, shutil

S, T, C = "DefaultStore.swift", "SnapshotTable.swift", "ModelConfiguration.swift"
B, P = "swiftdata_batchdelete.swift", "swiftdata_customstore.swift"
SELECT = "try rows(FetchDescriptor<T>(predicate: request.predicate), in: seen)"
mutants = [
    ("delete-without-allowsSave", S, B, [("try requireSaving()\n\t\t// Bounded", "// Bounded")]),
    ("delete-ignores-predicate", S, B, [("predicate: request.predicate", "predicate: nil")]),
    ("delete-predicate-under-lock", S, B, [(SELECT, "try table.withLock { _ in " + SELECT + " }")]),
    ("delete-never-redone", S, B, [("table.generation == seen.generation", "true")]),
    ("generation-never-moves", T, B, [("didSet { generation &+= 1 }", "didSet {}")]),
    ("delete-rules-skipped", S, B, [("try table.applyingDeleteRules(to: selected)", "selected")]),
    ("cascade-one-level", T, B, [("pending.append(target)", "_ = target")]),
    ("deny-ignored", T, B, [("guard !denied, !emptied", "_ = denied\n\t\tguard !emptied")]),
    ("deny-allows-doomed-rows", T, B, [("if let target = self[identifier] {", "if let target = self[identifier], rule != .deny || doomed[identifier] == nil {")]),
    ("required-to-one-emptied", T, B, [("guard !denied, !emptied", "_ = emptied\n\t\tguard !denied")]),
    ("required-counts-doomed-rows", T, B, [("doomed[row.persistentIdentifier] == nil && ", "")]),
    ("required-counts-optional", T, B, [(" && !isOptionalType($0.valueType) }", " }")]),
    ("required-without-inverse", T, B, [("inverses[entity.name]?[$0.name] != nil && ", "$0.isToOneRelationship && ")]),
    ("delete-redo-bound", S, B, [("0..<100", "0..<101")]),
    ("delete-gives-up-silently", S, B, [("throw DataStoreError.unsupportedFeature\n\t}\n\n\tfinal public func cachedSnapshots", "}\n\n\tfinal public func cachedSnapshots")]),
    ("empty-save-counts", T, B, [("if request.inserted.isEmpty && ", "if false && request.inserted.isEmpty && ")]),
    ("validate-no-length", C, P, [("name.count <= 255", "name.count <= 10000")]),
    ("validate-length-short", C, P, [("name.count <= 255", "name.count < 255")]),
    ("validate-characters-first", C, P, [("name.count <= 255", "name.count <= 255 || name.contains(\"/\")")]),
    ("validate-counts-utf16", C, P, [("name.count <= 255", "name.utf16.count <= 255")]),
    ("validate-counts-scalars", C, P, [("name.count <= 255", "name.unicodeScalars.count <= 255")]),
    ("validate-no-characters", C, P, [("guard !name.unicodeScalars", "guard true || !name.unicodeScalars")]),
    ("validate-colon-allowed", C, P, [("\":\", \"<\"", "\"<\"")]),
    ("url-name-from-file", C, P, [("self.init(name ?? \"default\", schema: schema, url: url, isStoredInMemoryOnly: false,\n\t\t\tallowsSave: allowsSave, groupContainer: .none, cloudKitDatabase: cloudKitDatabase)\n", "self.init(name ?? url.deletingPathExtension().lastPathComponent, schema: schema, url: url, isStoredInMemoryOnly: false,\n\t\t\tallowsSave: allowsSave, groupContainer: .none, cloudKitDatabase: cloudKitDatabase)\n")]),
]
for name, source, test, edits in mutants:
    d = "mutants/" + name
    shutil.copytree("SwiftData", d)
    p = os.path.join(d, source)
    s = open(p).read()
    for old, new in edits:
        assert s.count(old) == 1, (name, old)
        s = s.replace(old, new)
    open(p, "w").write(s)
    print(name, d, test, sep="\t")
