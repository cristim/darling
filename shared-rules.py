#!/usr/bin/env python3
"""Lists files that two or more targets of a CMake Makefile build make by their own copy of one rule, where no target
order keeps the copies from running at the same time under make -j. Usage: shared-rules.py BUILDDIR"""
import collections, os, re, sys
top = sys.argv[1]
makers = collections.defaultdict(set)
for folder, dirs, files in os.walk(top):
    if "build.make" not in files: continue
    target = os.path.relpath(folder, top)
    names = []
    for line in open(os.path.join(folder, "build.make"), errors="replace"):
        if line.startswith("\t"):
            for n in names: makers[n].add(target)
            names = []
            continue
        m = re.match(r"([^#\s:=][^:=]*):(?!=)", line)
        if m:
            n = os.path.normpath(m[1].strip().replace("\\ ", " "))
            if names and n != names[-1]: names = []
            if not names and not re.search(r"\.dir/(build|clean|depend|requires|preinstall)$|^\.|^cmake_force$", n) and " " not in n: names = [n]
        elif not line.strip(): names = []
deps = collections.defaultdict(set)
for line in open(os.path.join(top, "CMakeFiles/Makefile2"), errors="replace"):
    m = re.match(r"(\S+\.dir)/all: (\S+\.dir)/all\s*$", line)
    if m: deps[os.path.normpath(m[1])].add(os.path.normpath(m[2]))
def closure(t):
    seen, todo = set(), [t]
    while todo:
        for d in deps[todo.pop()]:
            if d not in seen: seen.add(d); todo.append(d)
    return seen
shared = {n: t for n, t in makers.items() if len(t) > 1}
reach = {t: closure(t) for ts in shared.values() for t in ts}
bad = collections.defaultdict(list)
for n, ts in shared.items():
    ts = sorted(ts)
    for i, a in enumerate(ts):
        for b in ts[i + 1:]:
            if b in reach[a] or a in reach[b]: continue
            # harmless when a third target makes the file before both
            if not any(c in reach[a] and c in reach[b] for c in ts): bad[a, b].append(n)
short = lambda t: os.path.basename(t)[:-4]
print(f"{len(makers)} files with a rule, {len(shared)} made by more than one target, {len(bad)} pairs of targets that can make one at the same time, {len({n for v in bad.values() for n in v})} files")
for (a, b), names in sorted(bad.items(), key=lambda x: -len(x[1])):
    print(f"  {short(a)} + {short(b)}: {len(names)} files, for example {sorted(names)[0]}")
