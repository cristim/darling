# Writes mutated copies of the sources and prints "name<TAB>dir<TAB>test" for run.sh.
import os, shutil

SNAP, STORE = "swiftdata_snapshot.swift", "swiftdata_defaultstore.swift"
T, D = "SnapshotTable.swift", "DefaultSnapshot.swift"
mutants = [
    ("related-keeps-hosted", D, "?.host == nil {", "?.host == nil || true {", SNAP),
    ("copy-no-remap", D, "remapped[$0] ?? $0", "$0", SNAP),
    ("temporary-id-not-kept", D, "backing.persistentModelID = identifier\n", "_ = identifier\n", SNAP),
    ("decode-skips-values", D, "self.values = values\n\t}\n\n\tpublic func encode", "self.values = [:]\n\t}\n\n\tpublic func encode", SNAP),
    ("no-upsert", T, "let match = matches.first, let old", "let match = Optional<PersistentIdentifier>.none, let old", STORE),
    ("no-reference-rewrite", T, "remappedIdentifiers: remapped) else", "remappedIdentifiers: nil) else", STORE),
    ("no-cleanup", T, "if !deleted.isEmpty {", "if deleted.isEmpty {", STORE),
    ("no-update-duplicate-check", T, "guard index.updateValue(row.persistentIdentifier, forKey: key) == nil else", "guard index.updateValue(row.persistentIdentifier, forKey: key) == nil || true else", STORE),
    ("not-atomic", "DefaultStore.swift", "var next = table\n\t\t\tlet result = try next.save", "let result = try table.save", STORE),
    ("nil-is-unique", T, ".filter { $0 != .null }", "", STORE),
    ("keys-restart-on-erase", T, "rows = [:]\n\t}", "rows = [:]\n\t\tlastKeys = [:]\n\t}", STORE),
    ("subentities-allowed", T, ", entity.subentities.isEmpty else", " else", STORE),
    ("read-only-saves", "DefaultStore.swift", "guard configuration.allowsSave else", "guard configuration.allowsSave || true else", STORE),
    ("stale-keys-kept", T, "for key in try uniqueKeys(of: old) { index[key] = nil }", "_ = old", STORE),
]
for name, source, old, new, test in mutants:
    d = "mutants/" + name
    shutil.copytree("SwiftData", d)
    p = os.path.join(d, source)
    s = open(p).read()
    # not-atomic also drops the write-back of the copy
    assert s.count(old) == 1, (name, old)
    s = s.replace(old, new)
    if name == "not-atomic":
        assert s.count("table = next\n") == 1
        s = s.replace("table = next\n", "")
    open(p, "w").write(s)
    print(name, d, test, sep="\t")
