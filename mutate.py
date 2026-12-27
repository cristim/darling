# Writes mutated copies of the sources and prints "name<TAB>dir<TAB>test" for run.sh.
import os, shutil

C, X, S = "ModelContainer.swift", "ModelContext.swift", "DefaultStore.swift"
W = "swiftdata_container.swift"
mutants = [
    ("equal-names-accepted", C, [("guard names.insert(configuration.name).inserted else", "guard names.insert(configuration.name).inserted || true else")]),
    ("one-file-twice-accepted", C, [("guard paths.insert(resolved(own.url)).inserted else", "guard paths.insert(resolved(own.url)).inserted || true else")]),
    ("paths-unresolved", C, [("paths.insert(resolved(own.url))", "paths.insert(own.url.path)")]),
    ("subset-unchecked", C, [("guard schema.entitiesByName[entity.name] != nil else", "guard true else")]),
    ("validate-skipped", C, [("try configuration.validate() }", "_ = configuration }")]),
    ("uncovered-accepted", C, [("covered.contains($0.name)", "covered.contains($0.name) || true")]),
    ("no-check-before-opening", C, [("try DefaultStore.check(own) }", "_ = own }")]),
    ("empty-file-refused", S, [("if info.st_mode & S_IFMT == S_IFREG && info.st_size == 0 { return }", "")]),
    ("shared-identifier-accepted", C, [("guard stores.updateValue(store, forKey: store.identifier) == nil else", "guard stores.updateValue(store, forKey: store.identifier) == nil || true else")]),
    ("first-configuration-routes", C, [("routedSizes[entity.name, default: 0] < size", "routes[entity.name] == nil")]),
    ("last-of-equals-routes", C, [("routedSizes[entity.name, default: 0] < size", "routedSizes[entity.name, default: 0] <= size")]),
    ("read-only-erased-around", C, [("($0 as? DefaultStore)?.configuration.allowsSave == false", "($0 as? DefaultStore)?.configuration.name == \"\"")]),
    ("erase-after-invalidate", C, [("guard !isInvalidated else", "guard !isInvalidated || true else")]),
    ("invalidate-keeps-stores", C, [("$0.stores = [:]\n", "\n")]),
    ("main-context-retains", C, [("context.releaseContainer()", "")]),
    ("main-context-remade", C, [("if let main { return main }", "")]),
    ("context-does-not-retain", X, [("retained = container\n", "\n")]),
    ("autosave-off", X, [("public var autosaveEnabled = true", "public var autosaveEnabled = false")]),
    ("empty-list-kept-empty", C, [("if configurations.isEmpty {", "if configurations.isEmpty && given.count > 0 {")]),
    ("erase-first-store-only", C, [("for store in stores.values { try store.erase() }", "try stores.values.first?.erase()")]),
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
