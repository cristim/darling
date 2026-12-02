#!/usr/bin/env python3
"""Writes tools/ci/frameworks.json: the units of directories (darling_add_unit calls in src/frameworks,
src/private-frameworks and src/CMakeLists.txt that are not the core) and what each links against.

  gen_frameworks.py targets.tsv...   (the dump of a configure: tools/dump_targets.cmake; one file per slice)

A dump line is: target, type, source directory, link libraries, added dependencies, object libraries used."""
import collections
import json
import os
import re
import subprocess
import sys

ROOT = subprocess.check_output(["git", "rev-parse", "--show-toplevel"], text=True).strip()


def added_dirs():
    """unit -> directories, from the darling_add_unit calls of the three files, as paths from the top."""
    out = collections.defaultdict(list)
    for rel, base in (("src/frameworks/CMakeLists.txt", "src/frameworks"), ("src/private-frameworks/CMakeLists.txt", "src/private-frameworks"),
                      ("src/CMakeLists.txt", "src")):
        for m in re.finditer(r"darling_add_unit\(([\w.+-]+) ([^)\s]+)", open(os.path.join(ROOT, rel)).read()):
            if m.group(1) != "core":
                out[m.group(1)].append(os.path.normpath(os.path.join(base, m.group(2))))
    return out


def main(dumps):
    dirs = added_dirs()
    owner = {d: u for u, ds in dirs.items() for d in ds}
    by_len = sorted(owner, key=len, reverse=True)
    def unit_of(srcdir):
        p = srcdir.replace("/home/runner/work/darling/darling/", "")
        for d in by_len:
            if p == d or p.startswith(d + "/"):
                return owner[d]
        return None
    present, edges = set(), collections.defaultdict(set)
    for dump in dumps:
        rows = [l.rstrip("\n").split("\t") for l in open(dump)][1:]
        target_unit = {}
        for r in rows:
            u = unit_of(r[2])
            if u:
                target_unit[r[0]] = u
                present.add(u)
        for r in rows:
            a = target_unit.get(r[0])
            if not a:
                continue
            for field in r[3:6]:
                for tok in re.findall(r"[A-Za-z_][A-Za-z0-9_.+-]*", re.sub(r"\$<(?!TARGET_OBJECTS)[^>]*>|\$\{[^}]*\}", "", field)):
                    b = target_unit.get(tok)
                    if b and b != a:
                        edges[a].add(b)
    units = {u: {"dirs": sorted(ds), "deps": sorted(edges[u] & present)} for u, ds in dirs.items() if u in present}
    # a dependency cycle between units must be one unit: report it
    state, cycles = {}, []
    def visit(u, stack):
        state[u] = 1
        for d in units[u]["deps"]:
            if state.get(d) == 1:
                cycles.append(stack[stack.index(d):] + [d] if d in stack else [u, d])
            elif d not in state:
                visit(d, stack + [d])
        state[u] = 2
    for u in sorted(units):
        if u not in state:
            visit(u, [u])
    if cycles:
        sys.exit("cycles between units, merge them: %s" % cycles[:5])
    # one unit per line: the file stays readable and a change shows as one line
    with open(os.path.join(ROOT, "tools/ci/frameworks.json"), "w") as f:
        f.write("{\n" + ",\n".join("  %s: %s" % (json.dumps(u), json.dumps(units[u])) for u in sorted(units)) + "\n}\n")
    print("%d units, %d edges" % (len(units), sum(len(v["deps"]) for v in units.values())))


if __name__ == "__main__":
    main(sys.argv[1:])
