# Writes mutated copies of the sources and prints "name<TAB>dir<TAB>test" for run.sh.
import os, shutil

SNAP, STORE, UNIQ = "swiftdata_snapshot.swift", "swiftdata_defaultstore.swift", "swiftdata_unique.swift"
T, D, S = "SnapshotTable.swift", "DefaultSnapshot.swift", "DefaultStore.swift"
mutants = [
    ("related-keeps-hosted", D, "?.host == nil {", "?.host == nil || true {", SNAP),
    ("copy-no-remap", D, "remapped[$0] ?? $0", "$0", SNAP),
    ("temporary-id-not-kept", D, "backing.persistentModelID = identifier\n", "_ = identifier\n", SNAP),
    ("decode-skips-values", D, "self.values = values\n\t}\n\n\tpublic func encode", "self.values = [:]\n\t}\n\n\tpublic func encode", SNAP),
    ("no-reference-rewrite", T, "remappedIdentifiers: remapped) else", "remappedIdentifiers: nil) else", STORE),
    ("no-cleanup", T, "if !deleted.isEmpty {", "if deleted.isEmpty {", STORE),
    ("not-atomic", S, "var next = table\n\t\t\tlet result = try next.save", "let result = try table.save", STORE),
    ("keys-restart-on-erase", T, "rows = [:]\n\t}", "rows = [:]\n\t\tlastKeys = [:]\n\t}", STORE),
    ("subentities-allowed", T, ", entity.subentities.isEmpty else", " else", STORE),
    ("read-only-saves", S, "guard configuration.allowsSave else", "guard configuration.allowsSave || true else", STORE),
    ("no-upsert", T, "let match = matches.first, let old", "let match = Optional<PersistentIdentifier>.none, let old", UNIQ),
    ("merge-replaces-to-many", T, "return .refs(kept + added)", "return .refs(added)", UNIQ),
    ("merge-keeps-to-many", T, "return .refs(kept + added)", "return .refs(kept)", UNIQ),
    ("merge-keeps-repeats", T, "{ $0.withoutRepeats }", "{ $0 }", UNIQ),
    ("merge-keeps-old-plain", T, "default: return new", "default: return new == .null ? old : new", UNIQ),
    ("order-first-insert-wins", T, "self[identifier] = old.upserting(snapshot)", "self[identifier] = snapshot.copy(persistentIdentifier: identifier).upserting(old)", UNIQ),
    ("drop-larger-key-wins", T, "$0.integerKey! < $1.integerKey!", "$0.integerKey! > $1.integerKey!", UNIQ),
    ("drop-text-order", T, "$0.integerKey! < $1.integerKey!", "$0 < $1", UNIQ),
    ("drop-ignores-previous-holder", T, "if let old = previous[row.persistentIdentifier] { held = held.filter(Set(try uniqueKeys(of: old)).contains) }", "if previous[row.persistentIdentifier] != nil { held = [] }", UNIQ),
    ("dropped-not-cleaned", T, "deleted.formUnion(dropped)", "_ = dropped", UNIQ),
    ("nil-is-unique", T, ".filter { $0 != .null }", "", UNIQ),
    ("stale-keys-kept", T, "for key in try uniqueKeys(of: old) { index[key] = nil }", "", UNIQ),
]
for name, source, old, new, test in mutants:
    d = "mutants/" + name
    shutil.copytree("SwiftData", d)
    p = os.path.join(d, source)
    s = open(p).read()
    assert s.count(old) == 1, (name, old)
    s = s.replace(old, new)
    if name == "not-atomic":
        assert s.count("table = next\n") == 1
        s = s.replace("table = next\n", "")
    open(p, "w").write(s)
    print(name, d, test, sep="\t")
