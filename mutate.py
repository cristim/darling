# Writes mutated copies of the sources and prints "name<TAB>dir<TAB>test" for run.sh.
import os, shutil

S, F, T = "DefaultStore.swift", "StoreFile.swift", "SnapshotTable.swift"
W = "swiftdata_storefile.swift"
mutants = [
    ("rename-skipped", F, [("rename(temporary, path) == 0", "unlink(temporary) == 0")]),
    ("identity-unchecked", F, [("guard try state() == identity else", "guard true else")]),
    ("memory-before-write", S, [("if next.generation != table.generation { try file?.replace(with: next) }\n\t\t\t\ttable = next",
        "let moved = next.generation != table.generation\n\t\t\t\ttable = next\n\t\t\t\tif moved { try file?.replace(with: next) }")]),
    ("bad-identifier-skipped", F, [("throw failure(.fileReadCorruptFile, \"an identifier\")", "continue")]),
    ("references-unchecked", F, [("try require(targets.allSatisfy {", "try require(true || targets.allSatisfy {")]),
    ("never-reloaded", F, [("found != identity else", "found != identity, path.isEmpty else")]),
    ("lock-skipped", F, [("flock(dirfd(handle), LOCK_EX)", "flock(dirfd(handle), LOCK_UN)")]),
    ("read-only-file-replaced", F, [("access(path, W_OK) != 0", "access(path, F_OK) != 0")]),
    ("empty-file-refused", F, [("if let found, found.size > 0 {", "if found != nil {")]),
    ("schema-unchecked", F, [("contents.schema.readShape == schema.readShape", "!contents.schema.entities.isEmpty")]),
    ("schema-compared-whole", F, [("contents.schema.readShape == schema.readShape", "contents.schema == schema")]),
    ("created-without-saving", F, [("guard allowsSave else {", "guard try allowsSave || state() == nil else {")]),
    ("counters-lost", T, [("lastKeys = counters", "lastKeys = lastKeys.merging([:]) { a, _ in a }")]),
    ("version-unchecked", F, [("contents.version == StoreFile.version", "contents.version > 0")]),
    ("other-store-adopted", F, [("identity == nil || contents.storeID == storeIdentifier", "!contents.storeID.isEmpty")]),
    ("temporary-left", F, [("fclose(handle)\n\t\t\t\tunlink(temporary)\n", "fclose(handle)\n")]),
    ("delete-selects-stale", S, [("let seen = try current()", "let seen = table.withLock { $0 }")]),
    ("link-replaced", F, [("url.resolvingSymlinksInPath().path", "url.path")]),
    ("mode-dropped", F, [("identity.mode & 0o7777", "0o644")]),
    ("repeated-entity-traps", F, [("\t\tlet entities = Dictionary(schema.entities.map", "\t\tlet entities = Dictionary(uniqueKeysWithValues: schema.entities.map"),
        ("\t\t}, uniquingKeysWith: { first, _ in first })\n", "\t\t})\n")]),
    ("repeated-property-traps", F, [("Dictionary(entity.properties.map { ($0.name, $0) }, uniquingKeysWith: { first, _ in first })",
        "Dictionary(uniqueKeysWithValues: entity.properties.map { ($0.name, $0) })")]),
    ("empty-read-only-accepted", F, [("return try load(into: &table)\n\t\t}", "if try state()?.size != 0 { try load(into: &table) }\n\t\t\treturn\n\t\t}")]),
    ("dangling-link-replaced", F, [("|| info.st_mode & S_IFMT != S_IFLNK", "|| true")]),
    ("not-a-file-accepted", F, [("guard info.st_mode & S_IFMT == S_IFREG else", "guard true else")]),
    ("read-descriptor-inherited", F, [("fcntl(fileno(handle), F_SETFD, FD_CLOEXEC) != -1", "fcntl(fileno(handle), F_GETFD) != -1")]),
    ("written-descriptor-inherited", F, [(" | O_CLOEXEC", "")]),
    ("temporary-readable", F, [("identity == nil ? 0o666 : 0o600", "0o666")]),
    ("fetch-not-reloaded", S, [("try file?.refresh(&table)\n\t\t\treturn table", "return table")]),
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
