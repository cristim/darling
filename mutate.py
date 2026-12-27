# Writes mutated copies of the sources and prints "name<TAB>dir<TAB>test" for run.sh.
import os, shutil

C, X, S = "ModelContainer.swift", "ModelContext.swift", "DefaultStore.swift"
W = "swiftdata_container.swift"
mutants = [
    ("erase-not-checked", C, [("try store.requireErasable() }", "_ = store }")]),
    ("erasable-without-saving", S, [("try requireSaving()\n\t\ttry table.withLock", "try table.withLock")]),
    ("erasable-file-unchecked", "StoreFile.swift", [("try requireReplaceable()\n\t\t// The new file", "// The new file")]),
    ("erasable-folder-unchecked", "StoreFile.swift", [("access(directory, W_OK) != 0", "access(directory, F_OK) != 0")]),
    ("erase-first-store-only", C, [("for store in ordered { try store.erase() }", "try ordered.first?.erase()")]),
    ("non-file-url-passes", S, [("guard configuration.url.isFileURL else", "guard true else")]),
    ("link-to-empty-refused", S, [("if stat(configuration.url.path, &info) == 0 && ", "if ")]),
    ("empty-file-refused", S, [("info.st_size == 0 { return }", "info.st_size < 0 { return }")]),
    ("lstat-error-as-missing", S, [("if errno == ENOENT { return }", "if errno != 0 { return }")]),
    ("table-error-ignored", S, [("var table = try SnapshotTable(schema)\n\t\tguard !configuration", "var table = try (try? SnapshotTable(schema)) ?? SnapshotTable(Schema())\n\t\tguard !configuration")]),
    ("configurations-not-set", C, [("set { state.withLock { $0.configurations = newValue } }", "set {}")]),
    ("stores-not-set", C, [("set { state.withLock { $0.stores = newValue } }", "set {}")]),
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
