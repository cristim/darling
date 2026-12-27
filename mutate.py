# Writes mutated copies of the sources and prints "name<TAB>dir<TAB>test" for run.sh.
import os, shutil

F, T, TEST = "DefaultStoreFetch.swift", "SnapshotTable.swift", "swiftdata_fetch.swift"
ORDER = "sorted { $0.persistentIdentifier.integerKey! < $1.persistentIdentifier.integerKey! }"
mutants = [
    ("limit-before-offset", F, [("var window = rows.dropFirst(offset)", "var window = rows[...]"), ("return Array(window)", "return Array(window.dropFirst(offset))")]),
    ("zero-limit-applies", F, [("limit > 0 {", "limit >= 0 {")]),
    ("negative-offset-is-zero", F, [("rows.dropFirst(offset)", "rows.dropFirst(max(offset, 0))"), ("guard offset >= 0 else", "guard offset >= Int.min else")]),
    ("ties-reversed", F, [("return lhs.offset < rhs.offset", "return lhs.offset > rhs.offset")]),
    ("first-descriptor-only", F, [("for sort in descriptor.sortBy {", "for sort in descriptor.sortBy.prefix(1) {")]),
    ("predicate-error-swallowed", F, [("try predicate.evaluate($0.model)", "(try? predicate.evaluate($0.model)) ?? false")]),
    ("unknown-type-empty", F, [("schema.entitiesByName[entity] != nil, ", "")]),
    ("same-name-type-allowed", F, [(", Schema.registerModelType(T.self, as: entity) == nil", "")]),
    ("fetch-under-lock", F, [("let fetched = try rows(request.descriptor, in: table)", "let fetched = try self.table.withLock { _ in try rows(request.descriptor, in: table) }")]),
    ("count-under-lock", F, [("return try rows(request.descriptor, in: table.withLock { $0 }).count", "return try table.withLock { try rows(request.descriptor, in: $0).count }")]),
    ("orphan-unchecked", F, [("try requireWhole(for: descriptor, in: table)\n", "\n")]),
    ("orphan-predicate-unwalked", F, [("if let predicate = descriptor.predicate { collect(predicate.expression) }", "")]),
    ("orphan-composed-sort-ignored", F, [("if descriptor.sortBy.contains(where: {", "if false && descriptor.sortBy.contains(where: {")]),
    ("orphan-fails-every-fetch", F, [("$0.path.map { paths.contains($0) } == true", "$0.path != nil")]),
    ("orphan-every-entity-sorted", F, [("reached.contains($0.entity)", "!reached.isEmpty")]),
    ("orphan-target-sort-ignored", F, [("paths.formUnion(descriptor.sortBy.compactMap { $0.keyPath })", "")]),
    ("orphan-next-entity-ignored", F, [("next += schema", "_ = schema")]),
    ("identifier-sort-composed", F, [(" + [\\T.persistentModelID, \\T.id]", "")]),
    ("unregistered-type-refused", F, [("Schema.registerModelType(T.self, as: entity) == nil", "Schema.modelType(named: entity) == T.self")]),
    ("key-text-order", T, [(ORDER, "sorted { $0.persistentIdentifier < $1.persistentIdentifier }")]),
    ("count-ignores-window", F, [("return try rows(request.descriptor, in: table.withLock { $0 }).count", "var all = request.descriptor\n\t\tall.fetchLimit = nil\n\t\tall.fetchOffset = nil\n\t\treturn try rows(all, in: table.withLock { $0 }).count")]),
    ("nothing-prefetched", F, [("related[$0] = table[$0]", "_ = table[$0]")]),
    ("attribute-prefetch-allowed", F, [("relationshipsByName[name] != nil else", "relationshipsByName[name] != nil || true else")]),
    ("no-key-path-allowed", F, [("$0.keyPath != nil", "$0.keyPath != nil || true")]),
]
# No mutant drops withExtendedLifetime: the -Onone test build keeps the local alive, so it could not fail.
for name, source, edits in mutants:
    d = "mutants/" + name
    shutil.copytree("SwiftData", d)
    p = os.path.join(d, source)
    s = open(p).read()
    for old, new in edits:
        assert s.count(old) == 1, (name, old)
        s = s.replace(old, new)
    open(p, "w").write(s)
    print(name, d, TEST, sep="\t")
