# Writes mutated copies of the sources and prints "name<TAB>dir<TAB>test" for run.sh.
import os, shutil

R, S, B = "ModelContextRules.swift", "ModelContextState.swift", "ModelBackingData.swift"
W = "swiftdata_rules.swift"
mutants = [
    ("no-inverse", S, [("maintainInverse(of: model, key, previous: previous)", "_ = previous")]),
    ("no-linking-at-insert", S, [("for model in attached { linkRelationships(of: model) }", "_ = attached")]),
    ("partner-kept", R, [("edit(partner, relationship.name, [other], holds: false)", "_ = partner")]),
    ("removed-kept", R, [("{ edit(other, inverse.name, [model], holds: false) }\n\t\t}", "{ _ = other }\n\t\t}")]),
    ("stored-values-unknown", B, [("case .refs(let identifiers)?: return identifiers\n", "case .refs?: return []\n")]),
    ("inverse-not-changed", B, [("apply(value, forKey: name, to: model)\n\t\tchanged.insert(name)\n", "apply(value, forKey: name, to: model)\n")]),
    ("inverse-not-noted", R, [("\t\tnoteChange(model)\n", "")]),
    ("no-cascade", R, [("\t\t\t\t\tremove(other)\n", "")]),
    ("no-nullify", R, [("guard let inverse, !isRequired(inverse) else { continue }", "guard inverse == nil, let inverse else { continue }")]),
    ("no-action-cascades", R, [("case .cascade:", "case .cascade, .noAction:"), ("case .deny, .noAction:", "case .deny:")]),
    ("one-round", R, [("applyDeleteRules(of: model)\n\t\t\t\t}\n", "applyDeleteRules(of: model)\n\t\t\t\t}\n\t\t\t\tbreak\n")]),
    ("dropped-not-taken-out", R, [("state.dropped.values.map { ObjectIdentifier($0) }", "state.dropped.values.prefix(0).map { ObjectIdentifier($0) }")]),
    ("dropped-not-recorded", S, [("state.dropped[identifier] = model\n", "\n")]),
    ("reinserted-still-dropped", S, [("state.dropped[identifier] = nil\n", "\n")]),
    ("required-side-cleared", R, [("guard let inverse, !isRequired(inverse) else", "guard let inverse else")]),
    ("deny-silent", R, [('if denies { broken.insert("\\(entity).\\(relationship.name) denies the delete") }', "")]),
    ("deny-counts-deleted", R, [(" && state.deleted[$0.persistentModelID] == nil", "")]),
    ("required-target-unchecked", R, [("inverse.map(isRequired) ?? false", "false")]),
    ("no-least", R, [("count < least", "count < 0")]),
    ("no-most", R, [("count > most", "count > Int.max - 1")]),
    ("zero-is-a-limit", R, [("most > 0, ", "")]),
    ("unchanged-counted", R, [("guard isInserted || backing.changed.contains(relationship.name) else { continue }", "_ = isInserted")]),
    ("let-go-unchecked", R, [(" || !listed(model, by: other, inverse.name)", "")]),
    ("dropped-target-unchecked", R, [("var gone = attachable(other).host !== self", "var gone = false")]),
    ("violations-kept", S, [("state.violations = []\n", "\n")]),
    ("stale-cascade", R, [("if let inverse, !holds(other, inverse.name, model) { continue }", "_ = inverse")]),
    ("foreign-cascade", R, [(" where attachable(other).host === self {", " {")]),
    ("whole-backing-applied", B, [("let applied = applying.contains(name)", "let applied = !applying.isEmpty")]),
    ("owner-written-per-child", R, [("edit(model, relationship.name, others, holds: false)", "for other in others { edit(model, relationship.name, [other], holds: false) }")]),
    ("no-recheck", R, [("guard state.deleted[identifier] != nil || state.dropped[identifier] != nil else { continue }\n", "\n")]),
    ("handled-again", R, [(".filter { !handled.contains($0.key) }", "")]),
    ("unheld-edited", R, [("guard backing.host === self else { return }\n", "\n")]),
    ("partners-by-address", R, [("[PersistentIdentifier: [String: Set<ObjectIdentifier>]]", "[ObjectIdentifier: [String: Set<ObjectIdentifier>]]"), ("let key = other.persistentModelID", "let key = ObjectIdentifier(other)")]),
    ("elsewhere-rules", R, [("\t\t\t\t\tguard state.deleted[identifier] != nil || attachable(model).host == nil else { continue }\n", "")]),
    ("dropped-counts", R, [("attachable($0).host === self && ", "")]),
]
mutants = [m for m in mutants if m[0] in ("no-recheck", "handled-again", "elsewhere-rules")]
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
