#!/usr/bin/env python3
"""Describe every submodule of a full checkout for the unit store: where cmake adds it (and under which
component), what it defines (libraries, executables), which components it installs to, whether it asks for
particular slices, and what it links against (other submodules, in-tree directories). TSV on stdout."""
import os, re, subprocess, sys, collections

subs = [l.split()[1] for l in subprocess.check_output(["git", "config", "-f", ".gitmodules", "--get-regexp", "path"], text=True).splitlines()]
subs.sort()
byprefix = sorted(subs, key=len, reverse=True)

def strip(t): return re.sub(r'(?m)(?<!\\)#.*$', '', t)
def read(p):
    try: return open(p, errors="replace").read()
    except OSError: return ""
def cmake_files(root, limit=2500):
    out = []
    for dp, dn, fn in os.walk(root):
        dn[:] = [d for d in dn if d not in (".git", "tests", "test", "docs", "build", "unittests", "benchmarks")]
        for f in fn:
            if f == "CMakeLists.txt" or f.endswith(".cmake"): out.append(os.path.join(dp, f))
        if len(out) > limit: break
    return out

def owner(p):
    for s in byprefix:
        if p == s or p.startswith(s + "/"): return s
    parts = p.split("/")
    return "intree:" + "/".join(parts[:2]) if parts[0] == "src" and len(parts) > 1 else "intree:" + parts[0]

# where it is added, and under which if() conditions, from the files outside the submodules
refs = collections.defaultdict(list)
for f in cmake_files("src") + ["CMakeLists.txt"] + cmake_files("cmake"):
    if owner(f) in subs: continue
    stack = []
    for i, line in enumerate(strip(read(f)).splitlines(), 1):
        s = line.strip()
        if re.match(r'(?i)^if\s*\(', s):
            m = re.match(r'(?i)^if\s*\((.*)\)\s*$', s); stack.append(m.group(1).strip() if m else s)
        elif re.match(r'(?i)^else(if)?\s*\(', s):
            if stack: stack[-1] = "NOT(" + stack[-1] + ")"
        elif re.match(r'(?i)^endif\s*\(', s):
            if stack: stack.pop()
        m = re.match(r'(?i)^add_subdirectory\s*\(\s*"?(?:\$\{CMAKE_(?:CURRENT_)?SOURCE_DIR\}/)?([^\s")]+)', s)
        if m:
            arg = m.group(1)
            base = os.path.dirname(f) if "CMAKE_CURRENT_SOURCE_DIR" in s or not "CMAKE_SOURCE_DIR" in s else "."
            path = os.path.normpath(os.path.join(os.path.dirname(f) if not arg.startswith("src/") else ".", arg))
            o = owner(path)
            if o in subs: refs[o].append((path, f + ":" + str(i), " && ".join(stack) or "-"))

TARGET = re.compile(r'(?i)\b(add_darling_library|add_darling_executable|add_darling_static_library|add_darling_object_library|add_darling_bundle|add_framework|add_separated_framework|add_circular|add_library|add_executable|add_darling_swift_library|add_darling_prefpane|add_custom_target)\s*\(\s*([A-Za-z0-9_.+-]+)')
LIBKIND = {"add_darling_library", "add_framework", "add_separated_framework", "add_circular", "add_darling_static_library", "add_darling_bundle", "add_darling_swift_library", "add_library", "add_darling_prefpane"}
info = {}; tgt_owner = collections.defaultdict(set)
for s in subs:
    files = cmake_files(s) if os.path.isdir(s) else []
    txt = "\n".join(strip(read(f)) for f in files)
    kinds = collections.Counter(); names = set()
    for m in TARGET.finditer(txt):
        if "$" in m.group(2): continue
        names.add(m.group(2)); kinds["lib" if m.group(1).lower() in LIBKIND else "exe" if "exec" in m.group(1).lower() else "other"] += 1
    for n in names: tgt_owner[n].add(s)
    toks = set()
    for m in re.finditer(r'(?is)\b(target_link_libraries|add_dependencies|add_circular|link_libraries)\s*\((.*?)\)', txt):
        for t in re.findall(r'[A-Za-z_][A-Za-z0-9_.+-]*', re.sub(r'\$\{[^}]*\}|\$<[^>]*>', '', m.group(2))): toks.add(t)
    info[s] = dict(present=bool(files), names=names, kinds=kinds, toks=toks,
        comps=sorted(set(re.findall(r'COMPONENT\s+([A-Za-z_]+)', txt))),
        only64="64BIT_ONLY" in txt, only32="32BIT_ONLY" in txt, archs=bool(re.search(r'DARLING_LIB_ARCHS|TARGET_i386|DARLING_ARCHS|BUILD_TARGET_32BIT', txt)),
        swift="add_darling_swift_library" in txt or "swift" in s.lower(), nfiles=len(files))
# in-tree targets
intree = collections.defaultdict(set)
for f in cmake_files("src"):
    if owner(f) in subs: continue
    for m in TARGET.finditer(strip(read(f))):
        if "$" not in m.group(2): intree[m.group(2)].add(owner(f))

print("\t".join("path name present added_at condition kinds comps only64 only32 arch_cond deps_subrepos deps_intree".split()))
for s in subs:
    i = info[s]
    deps = sorted({next(iter(tgt_owner[t])).split("/")[-1] for t in i["toks"] if len(tgt_owner.get(t, ())) == 1 and next(iter(tgt_owner[t])) != s})
    din = sorted({next(iter(intree[t])).replace("intree:", "") for t in i["toks"] if len(intree.get(t, ())) == 1})
    r = refs.get(s, [])
    print("\t".join([s, s.split("/")[-1], str(i["present"]), ";".join(f"{p}@{w}" for p, w, c in r[:2]) or "-",
        ";".join(sorted({c for p, w, c in r})) or "-", ",".join(f"{k}{v}" for k, v in sorted(i["kinds"].items())) or "-",
        ",".join(i["comps"]) or "-", str(i["only64"]), str(i["only32"]), str(i["archs"]), ",".join(deps) or "-", ",".join(din) or "-"]))
