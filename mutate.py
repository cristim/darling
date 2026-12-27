# Writes mutated copies of the sources and prints "name<TAB>dir<TAB>test" for run.sh.
import os, shutil

SNAP, STORE, UNIQ = "swiftdata_snapshot.swift", "swiftdata_defaultstore.swift", "swiftdata_unique.swift"
INV = "swiftdata_inverse.swift"
T, D, S = "SnapshotTable.swift", "DefaultSnapshot.swift", "DefaultStore.swift"
mutants = [
    ("related-keeps-hosted", D, "?.host == nil {", "?.host == nil || true {", SNAP),
    ("copy-no-remap", D, "remapped[$0] ?? $0", "$0", SNAP),
    ("temporary-id-not-kept", D, "backing.persistentModelID = identifier\n", "_ = identifier\n", SNAP),
    ("decode-skips-values", D, "self.values = values\n\t}\n\n\tpublic func encode", "self.values = [:]\n\t}\n\n\tpublic func encode", SNAP),
    ("no-reference-rewrite", T, "let new = remapped[old] ?? old", "let new = old", STORE),
    ("dangling-kept", T, "current[new] == nil ? nil : new", "current[new] == nil ? new : new", STORE),
    ("foreign-ref-dropped", T, "new.storeIdentifier == storeIdentifier && current[new] == nil", "current[new] == nil", STORE),
    ("ghost-update-inserted", T, "guard let old = self[snapshot.persistentIdentifier] else { continue }", "guard let old = self[snapshot.persistentIdentifier] else { self[snapshot.persistentIdentifier] = snapshot; continue }", STORE),
    ("repeated-id-allowed", T, "== snapshots.count else", "<= snapshots.count else", STORE),
    ("not-atomic", S, "var next = table\n\t\t\tlet result = try next.save", "let result = try table.save", STORE),
    ("keys-restart-on-erase", T, "rows = [:]\n\t}", "rows = [:]\n\t\tlastKeys = [:]\n\t}", STORE),
    ("subentities-allowed", T, ", entity.subentities.isEmpty else", " else", STORE),
    ("read-only-saves", S, "guard configuration.allowsSave else", "guard configuration.allowsSave || true else", STORE),
    ("no-upsert", T, "let match = matches.first, let old", "let match = Optional<PersistentIdentifier>.none, let old", UNIQ),
    ("merge-replaces-to-many", T, "merged[name] = .refs(kept + added)", "merged[name] = .refs(added)", UNIQ),
    ("merge-keeps-to-many", T, "merged[name] = .refs(kept + added)", "merged[name] = .refs(kept)", UNIQ),
    ("merge-keeps-repeats", T, ".mappingReferences(rewritten).withoutRepeats }", ".mappingReferences(rewritten) }", UNIQ),
    ("merge-nil-list-clears", T, "case (.refs?, .ref(nil)): break", "case (.refs?, .ref(nil)): merged[name] = new", UNIQ),
    ("merge-to-one-only-if-changed", T, "case (_, .ref), (_, .null), (.ref(nil)?, _):", "case (_, .null), (.ref(nil)?, _):", UNIQ),
    ("merge-nil-only-if-changed", T, "case (_, .ref), (_, .null), (.ref(nil)?, _):", "case (_, .ref), (.ref(nil)?, _):", UNIQ),
    ("merge-ignores-empty-to-one", T, "(_, .null), (.ref(nil)?, _):", "(_, .null):", UNIQ),
    ("merge-takes-unchanged-plain", T, "if before?.values[name] != new { merged[name] = new }", "merged[name] = new", UNIQ),
    ("merge-drops-changed-plain", T, "if before?.values[name] != new { merged[name] = new }", "if before == nil { merged[name] = new }", UNIQ),
    ("merge-no-redirect", T, "var holders = Set(remapped.values)", "var holders = Set(remapped.values)\n\t\tremapped = [:]", UNIQ),
    ("merge-no-cascade", T, "if previous[owner] == nil { previous[owner] = holder }", "", UNIQ),
    ("merged-claims-freed", T, "guard let owner = index[key], survivor(owner) != identifier", "guard let owner = index[key], self[owner] != nil, survivor(owner) != identifier", UNIQ),
    ("order-first-insert-wins", T, "self[identifier] = old.absorbing(snapshot, before: nil, keeping: [])", "self[identifier] = snapshot.copy(persistentIdentifier: identifier).absorbing(old, before: nil, keeping: [])", UNIQ),
    ("drop-larger-key-wins", T, "$0.integerKey! < $1.integerKey!", "$0.integerKey! > $1.integerKey!", UNIQ),
    ("drop-text-order", T, "$0.integerKey! < $1.integerKey!", "$0 < $1", UNIQ),
    ("drop-ignores-previous-holder", T, "if let old = previous[row.persistentIdentifier] { held = held.filter(Set(try uniqueKeys(of: old)).contains) }", "if previous[row.persistentIdentifier] != nil { held = [] }", UNIQ),
    ("empty-constraint-kept", T, "where !names.isEmpty && ", "where ", UNIQ),
    ("nil-is-unique", T, ".filter { $0 != .null }", "", UNIQ),
    ("stale-keys-kept", T, "for key in try uniqueKeys(of: old) { index[key] = nil }", "", UNIQ),
    ("inverse-old-kept", T, "if former != target, change(", "if former == target, change(", INV),
    ("inverse-not-added", T, "return members.contains(row) ? value : .refs(members + [row])", "return value", INV),
    ("inverse-added-twice", T, "return members.contains(row) ? value : .refs(members + [row])", "return .refs(members + [row])", INV),
    ("inverse-nil-list-skipped", T, "else { return .refs([row]) }", "else { return value }", INV),
    ("inverse-partner-kept", T, "!inverse.isToMany, partner != row,", "!inverse.isToMany, partner == row,", INV),
    ("inverse-declared-one-side", T, "if other.isToOneRelationship {", "if !other.isToOneRelationship && other.isToOneRelationship {", INV),
    ("inverse-keypath-ignored", T, "if relationship.inverseKeyPath != nil {", "if relationship.inverseKeyPath == nil {", INV),
    ("inverse-not-reported", T, "holders.formUnion(relink(mergedFrom, remapped: remapped))", "_ = relink(mergedFrom, remapped: remapped)", INV),
    ("inverse-upsert-unrecorded", T, "mergedFrom[match, default: []] += [old, snapshot]", "", INV),
    ("inverse-merge-unrecorded", T, "mergedFrom[owner, default: []].append(holder)", "", INV),
    ("inverse-merged-row-unrecorded", T, "mergedFrom[survivor(owner), default: []].append(row)", "", INV),
    ("constraints-as-declared", T, "constraints[entity.name] = unique.filter { $0.count == 1 }.sorted { $0[0] < $1[0] } + unique.filter { $0.count > 1 }", "constraints[entity.name] = unique", UNIQ),
    ("compound-first", T, "unique.filter { $0.count == 1 }.sorted { $0[0] < $1[0] } + unique.filter { $0.count > 1 }", "unique.filter { $0.count > 1 } + unique.filter { $0.count == 1 }.sorted { $0[0] < $1[0] }", UNIQ),
    ("holder-change-overwritten", T, "case _ where own.contains(name): break", "case _ where own.contains(name) && false: break", UNIQ),
    ("stale-claim-of-other-erased", T, " && index[stale] == owner { index", " { index", UNIQ),
    ("merged-away-members-lost", T, "self[survivor(owner)] = holder.absorbing(", "_ = holder.absorbing(", UNIQ),
    ("inverse-unordered", T, "mergedFrom.sorted(by: { ($0.key.entityName, $0.key.integerKey!) < ($1.key.entityName, $1.key.integerKey!) })", "mergedFrom", INV),
    ("inverse-not-inferred", T, "return back.first?.name", "return nil", INV),
    ("inverse-inferred-ambiguous", T, "back.count == 1,\n", "back.count >= 1,\n", INV),
    ("inverse-inferred-among-many", T, "}).count == 1 else { return nil }", "}).count >= 1 else { return nil }", INV),
    ("inverse-inferred-within-entity", T, "guard entity.name != destination.name, back.count", "guard back.count", INV),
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
