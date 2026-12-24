#!/usr/bin/env python3
# SPDX-License-Identifier: GPL-3.0-only
# Copyright (C) 2026 Darling Developers
"""Placeholder frameworks from SDK .tbd files (names, versions and install names only; no binary is read).

  ingest   read a .tbd, write tools/stubgen/<name>.jsonl
  gen      write the sources of a framework from its json
  check    regenerate from every json and diff against the committed sources (a CMake test; needs no SDK)
  presence write the guest test that dlsyms every symbol of a framework

Sources are written by emit.py.

A placeholder function returns 0, except where a zero could read as a passed check: a function aborts when its own name
has the word verify, unlock, authenticate, validate, seal or trust (classify.aborts). New libraries get this by
default, committed ones only with ingest --abort-by-name, or with --abort NAME for one function; the json lists the
functions as b lines. The rule reads names only, so it is wrong both ways:
  - it also matches names that check nothing secret: neural network validation (ANECompiler), mutexes
    (caulk::shared_semaphore_mutex::unlock), getters (AMFDRDataCopyTrustObject);
  - it misses other forms and words, such as amfi_interface_cdhash_in_trustcache, isTrusted or evaluate.
A type or module with such a name does not count. Read the b lines of a new library before committing it. If a program stops in such a function, find the caller first;
do not just return 0 again.

With "swift_types": true in the header of a json (ingest sets it for a new library), a Swift metadata accessor of a
class, struct or enum returns minimal metadata instead. With "swift_throws": true (also set by ingest), a
synchronous throwing Swift function throws an NSError instead of returning 0; `get throws` accessors do not mangle
it and still return 0. With "swift_descriptors": true (also set by ingest), a Swift protocol descriptor and the type
descriptor of a class, struct or enum are minimal descriptors instead of zero data; a type is taken not to be generic.
To switch a committed library, add the key and run gen.
"""
import argparse
import collections
import fnmatch
import glob
import json
import math
import os
import re
import shutil
import subprocess
import sys

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import classify  # noqa: E402
import swiftkind  # noqa: E402
import tbd  # noqa: E402
from emit import CLASS_PREFIX, CMAKE_NOTE, generate, presence_source, target_name  # noqa: E402
from tbd import Fail  # noqa: E402

HERE = os.path.dirname(os.path.abspath(__file__))
REPO = os.path.dirname(os.path.dirname(HERE))
# Keys of a .tbd v4 document and of an exports/reexports entry. Anything else fails loudly: it may need emitting.
TOP_KEYS = {"tbd-version", "targets", "uuids", "flags", "install-name", "current-version", "compatibility-version",
            "swift-abi-version", "parent-umbrella", "allowable-clients", "reexported-libraries", "exports",
            "reexports", "undefineds"}
ENTRY_KEYS = {"targets", "symbols", "weak-symbols", "objc-classes", "objc-ivars", "objc-eh-types",
              "thread-local-symbols"}
# add_framework's PARENT is a versioned parent (always A), PARENT_DIR covers a parent's unversioned Frameworks/
FRAMEWORK_RE = re.compile(r"^/System/Library/(Private)?Frameworks/(?:(\w+)\.framework/(?:Versions/A/)?Frameworks/)?"
                          r"(\w+)\.framework/Versions/(\w+)/\3$")
DYLIB_RE = re.compile(r"^(?:/usr/lib/(?:(?:updaters|swift|usd)/)?"
                      r"|/System/Library/Frameworks/\w+\.framework/Versions/A/Frameworks/\w+\.framework/Versions/A/Libraries/"
                      r"|/System/Library/PrivateFrameworks/\w+\.framework/(?:Versions/A/Libraries/)?)"
                      r"(lib[\w.+-]+)\.dylib$")
# NSProxy is excluded: Darling's NSProxy methodSignatureForSelector: raises, which the class macro's [super ...] hits.
SUPERCLASSES = ("NSObject",)
# The 64-bit slices Darling builds (DARLING_SUPPORTED_ARCHS in cmake/architecture.cmake has no arm64e).
SLICES = {"x86_64", "arm64"}
PROBE_KINDS = ("data-ro", "data-rw", "exec-mapped", "class", "missing", "no-region", "thread-local")
JUDGED_STATES = ("complete", "names")
# --values kind letter (also the json line tag) -> classify kind
VALUE_KINDS = {"n": "vnum", "v": "vstr", "s": "string"}


def probe_table(path):
    """(rows as dicts, header comments) of a G-17 TSV; the column names come from its `# columns:` line."""
    if not os.path.exists(path):
        raise Fail("%s: the option needs this file" % path)
    cols, rows, header = None, [], []
    for line in open(path).read().splitlines():
        if line.startswith("# columns:"):
            cols = line[len("# columns:"):].strip().split("\t")
        elif line.startswith("#"):
            header.append(line)
        elif line.strip():
            rows.append(line.split("\t"))
    if cols is None:
        raise Fail("%s: no '# columns:' line" % path)
    return [dict(zip(cols, r + [""] * (len(cols) - len(r)))) for r in rows], header


def read_kinds(path, name):
    """The guest-probe TSV (plan N7, probe G-17) and its <path minus .tsv>.libs.tsv: both must exist. Returns
    (state of the library, header comments, rows of the library). In state `names` every name except the classes has a
    row. A probe that stopped early still saw what it saw, but a name it reports as missing may be there."""
    libs, _ = probe_table(os.path.splitext(path)[0] + ".libs.tsv")
    rows, header = probe_table(path)
    state = {r["library"].removesuffix(".dylib"): r["state"] for r in libs}.get(name, "absent")
    rows = [r for r in rows if r["library"].removesuffix(".dylib") == name]
    for r in rows:
        if r["kind"] not in PROBE_KINDS:
            raise Fail("%s: unknown kind %r for %s" % (path, r["kind"], r["tbd_name"]))
    if state not in JUDGED_STATES:
        rows = [r for r in rows if r["kind"] not in ("missing", "no-region")]
    return state, header, rows


def read_values(path):
    """{name: (kind letter, value, source)} of the --values TSV."""
    out = {}
    rows = probe_table(path)[0]
    if not rows:
        raise Fail("%s: no rows" % path)
    for r in rows:
        missing = [c for c in ("name", "kind", "value", "source") if c not in r]
        if missing:
            raise Fail("%s: missing column %s" % (path, missing[0]))
        name, kind = r["name"], r["kind"]
        if name in out:
            raise Fail("%s: duplicate row for %s" % (path, name))
        if kind not in VALUE_KINDS:
            raise Fail("%s: %s: kind %r is not n, v or s" % (path, name, kind))
        try:
            value = json.loads(r["value"], parse_int=float)
            if isinstance(value, str):
                value.encode()  # a lone surrogate parses, but gen could not write it
        except ValueError:
            value = None
        if not (isinstance(value, float) and math.isfinite(value) if kind == "n" else isinstance(value, str)):
            raise Fail("%s: %s: %r is not a JSON %s" % (path, name, r["value"], "number" if kind == "n" else "string"))
        if not re.fullmatch(r"[\w.-]+", r["source"]):
            raise Fail("%s: %s: source %r is not a probe id" % (path, name, r["source"]))
        out[name] = (kind, value, r["source"])
    return out


def demangled(names, tool="swift-demangle", *options):
    """The line that a demangler prints for each name; None without the tool on PATH."""
    exe = shutil.which(tool)
    if exe is None:
        return None
    out = subprocess.run([exe, *options], input="\n".join(names) + "\n", capture_output=True, text=True, check=True).stdout
    lines = out.splitlines()
    if len(lines) != len(names):
        raise Fail("%s printed %d lines for %d names" % (tool, len(lines), len(names)))
    return lines


def swift_argspecs(names, prior):
    """[[name, argspec]] of the Swift functions. Argspecs come from swift-demangle's typed signatures; without it on
    PATH the committed json must already have one for every name (so ingest still works where the toolchain is not)."""
    if not names:
        return []
    lines = demangled(names)
    if lines is None:
        have = dict(prior)
        missing = [n for n in names if n not in have]
        if missing:
            raise Fail("swift-demangle is not on PATH and the committed json has no argspec for %d Swift names (%s)"
                       % (len(missing), missing[0]))
        return [[n, have[n]] for n in names]
    return [[n, swiftkind.argspec(d)] for n, d in zip(names, lines)]


def entry_slice(path, entry, targets):
    """None for an exports entry on every slice, else the one slice that has it. Only macos targets count; arm64e is
    not built, so it must go with arm64."""
    if not any(t.endswith("-macos") for t in targets):
        raise Fail("%s: the document has no macos target (%s)" % (path, targets))
    archs = {t[:-len("-macos")] for t in entry["targets"] if t.endswith("-macos")}
    have = archs & SLICES
    arm64e_differs = "arm64e-macos" in targets and ("arm64" in archs) != ("arm64e" in archs)
    if not have or arm64e_differs or set(entry["targets"]) - set(targets):
        raise Fail("%s: an entry limited to targets %s is not handled yet" % (path, entry["targets"]))
    return None if have == SLICES else have.pop()


def indirect_reexports(libs, committed):
    """[install name, out_dir] of what the re-exported libraries re-export in turn. ld64 gets the direct ones by path
    and opens these by install name, so the outer library has to say where they are."""
    direct = [lib[0] for lib in libs]
    todo = list(direct)
    for install in todo:
        if install not in committed:
            raise Fail("no committed json installs %s" % install)
        todo += [lib[0] for lib in committed[install].get("reexport_libs", []) if lib[0] not in todo]
    return [[install, committed[install]["out_dir"]] for install in sorted(todo[len(direct):])]


def reexport_libs(tbd_path, docs, json_dir):
    """[install name, CMake target, out_dir] of each library that the first document re-exports. The other documents
    of the file describe re-exported libraries (direct or not), which have their own json: nothing of them is emitted."""
    by_install = {d.get("install-name"): d for d in docs}
    if len(by_install) != len(docs) or None in by_install:
        raise Fail("%s: a document has no install-name of its own" % tbd_path)
    reached = [docs[0]["install-name"]]
    for install in reached:
        for entry in by_install[install].get("reexported-libraries", []):
            if set(entry) != {"targets", "libraries"}:
                raise Fail("%s: unhandled reexported-libraries keys %s" % (tbd_path, sorted(entry)))
            for lib in entry["libraries"]:
                if lib not in by_install:
                    raise Fail("%s: re-exported library %s has no document" % (tbd_path, lib))
                if lib not in reached:
                    reached.append(lib)
    if set(by_install) - set(reached):
        raise Fail("%s: nothing re-exports the document of %s" % (tbd_path, min(set(by_install) - set(reached))))
    committed = {j["install_name"]: j for j in map(load_json, json_paths(json_dir))} if json_dir else {}
    out = []
    for entry in docs[0].get("reexported-libraries", []):
        if entry_slice(tbd_path, entry, docs[0]["targets"]):
            raise Fail("%s: a library re-exported on one architecture is not handled yet" % tbd_path)
        for lib in entry["libraries"]:
            if lib not in committed:
                raise Fail("%s: no committed json installs %s; ingest it first" % (tbd_path, lib))
            out.append([lib, target_name(committed[lib]), committed[lib]["out_dir"]])
    return out, indirect_reexports(out, committed)


def ingest(tbd_path, kinds_path=None, json_dir=None, values_path=None):
    docs = tbd.parse(open(tbd_path).read())
    if not docs or not all(isinstance(d, dict) for d in docs):
        raise Fail("%s: an empty document, or none" % tbd_path)
    own = os.path.basename(tbd_path).removesuffix(".tbd")
    if os.path.basename(str(docs[0].get("install-name"))).removesuffix(".dylib") != own:
        raise Fail("%s: the first document installs %s, not %s" % (tbd_path, docs[0].get("install-name"), own))
    for d in docs:
        if d.get("tbd-version") != "4":
            raise Fail("%s: tbd-version %s, only 4 is read" % (tbd_path, d.get("tbd-version")))
    doc = docs[0]
    unknown = set(doc) - TOP_KEYS
    if unknown:
        raise Fail("%s: unhandled top-level keys %s" % (tbd_path, sorted(unknown)))
    reexports, indirect = reexport_libs(tbd_path, docs, json_dir)

    install = doc["install-name"]
    m, d = FRAMEWORK_RE.match(install), DYLIB_RE.match(install)
    if m:
        if m.group(2) and not m.group(1):
            raise Fail("%s: public frameworks nested in another framework are not handled yet" % install)
        name = m.group(3)
        info = {"kind": "framework", "parent": m.group(2), "framework_version": m.group(4)}
        tree, unit = ("src/private-frameworks", "pfw") if m.group(1) else ("src/frameworks", "fw")
        reg = {"file": tree + "/CMakeLists.txt", "line": "darling_add_unit(%s-%s %s)" % (unit, name, name)}
        out_dir = tree + "/" + name
    elif d:
        name = d.group(1)
        info = {"kind": "dylib", "parent": None, "framework_version": None}
        reg = {"file": "src/CMakeLists.txt", "line": "darling_add_unit(%s %s)" % (name, name)}
        out_dir = "src/" + name
    else:
        raise Fail("install-name %s is neither a framework nor a dylib in a known directory" % install)

    probe, by_name, judged = {}, {}, False
    if kinds_path:
        state, header, rows = read_kinds(kinds_path, name)
        probe = {"state": state, "header": header}
        judged = state in JUDGED_STATES or bool(rows)
        by_name = {r["tbd_name"]: r for r in rows}
    arch = {}  # full .tbd name of a symbol or class -> the only slice that has it
    kinds = {"func": [], "ptr": [], "string": [], "vnum": [], "vstr": [], "blob": [], "tls": []}
    weak, reexported, doubtful, classes, ivars, ld_dropped = [], [], [], [], {}, 0
    eh_types = []
    weak_cxx = set()
    part_slices = set()  # (class, the slice of the entry that lists one of its ivars or its EH type)
    listed = {"missing": [], "no-region": [], "not-judged": []}
    skipped = 0
    for section in ("exports", "reexports"):
        for entry in doc.get(section, []):
            if set(entry) - ENTRY_KEYS:
                raise Fail("%s: unhandled %s keys %s" % (tbd_path, section, sorted(set(entry) - ENTRY_KEYS)))
            # a macOS process cannot use the names that only Mac Catalyst has; a document without macOS still fails
            if ({t.rpartition("-")[2] for t in entry["targets"]} == {"maccatalyst"}
                    and any(t.endswith("-macos") for t in doc["targets"])):
                skipped += sum(len(names) for key, names in entry.items() if key != "targets")
                continue
            only = entry_slice(tbd_path, entry, doc["targets"])
            # a client reads these through a TLV descriptor, so the name alone decides: no name rule or value applies
            for sym in entry.get("thread-local-symbols", []):
                kinds["tls"].append(sym)
                if only:
                    arch[sym] = only
                if by_name.get(sym, {}).get("kind") in ("missing", "no-region"):
                    listed[by_name[sym]["kind"]].append(sym)
            for sym in entry.get("symbols", []) + entry.get("weak-symbols", []):
                if sym.startswith("$ld$"):
                    ld_dropped += 1
                    continue
                # weak C++ is instantiations and inline RTTI: every user carries its own, and a placeholder's weak
                # definition can replace the real one in other images through dyld's coalescing
                if sym.startswith("__Z") and sym in entry.get("weak-symbols", []):
                    weak_cxx.add(sym)
                    continue
                lone = re.fullmatch(r"_OBJC_(?:META)?CLASS_\$_(\w+)", sym)
                if lone:  # the class is emitted whole, so its other symbol is exported too
                    classes.append(lone[1])
                    if only:
                        arch[CLASS_PREFIX + lone[1]] = only
                    continue
                if sym.startswith("_OBJC_") or sym.startswith(".objc"):
                    raise Fail("%s: special symbol %s is not handled yet" % (tbd_path, sym))
                kind, dbt = classify.classify(sym, name)
                if section == "reexports" and kind == "func":
                    kind = "ptr"
                row = by_name.get(sym)
                if row and row["kind"] == "thread-local":
                    raise Fail("%s: %s is thread-local in --kinds but not in the .tbd" % (tbd_path, sym))
                if row and row["kind"] in ("missing", "no-region"):
                    listed[row["kind"]].append(sym)
                elif row:
                    kind, dbt = classify.apply_probe_kind(sym, kind, dbt, row["kind"])
                    # a C++ object is larger than the pointer that other probed data gets
                    if row["kind"].startswith("data-") and sym.startswith("__Z"):
                        kind = "blob"
                elif judged:
                    listed["not-judged"].append(sym)
                kinds[kind].append(sym)
                if only:
                    arch[sym] = only
                if sym in entry.get("weak-symbols", []):
                    weak.append(sym)
                if section == "reexports":
                    reexported.append(sym)
                if dbt:
                    doubtful.append(sym)
            classes += entry.get("objc-classes", [])
            if only:
                arch.update({CLASS_PREFIX + c: only for c in entry.get("objc-classes", [])})
            for iv in entry.get("objc-ivars", []):
                c, _, v = iv.partition(".")
                ivars.setdefault(c, []).append(v)
                part_slices.add((c, only))
            eh_types += entry.get("objc-eh-types", [])
            part_slices.update((c, only) for c in entry.get("objc-eh-types", []))
    if skipped:
        print("stubgen: %s: %d names of Mac Catalyst entries skipped" % (name, skipped), file=sys.stderr)
    # a guard names the variable it guards, which the client writes to when it initializes it
    for var in ["__Z" + s[len("__ZGV"):] for s in kinds["blob"] if s.startswith("__ZGV")]:
        if var in kinds["func"]:
            kinds["func"].remove(var)
            kinds["blob"].append(var)
            doubtful = [s for s in doubtful if s != var]
    seen = collections.Counter([s for names in kinds.values() for s in names] + [CLASS_PREFIX + c for c in classes])
    both = sorted(s for s in kinds["tls"] if seen[s] > 1)
    if both:
        raise Fail("%s: %s is thread-local and listed twice" % (tbd_path, both[0]))
    twice = sorted(s for s in arch if seen[s] > 1)
    if twice:
        raise Fail("%s: %s is listed twice and limited to one architecture" % (tbd_path, twice[0]))
    own = set(classes)
    if len(own) != len(classes):
        raise Fail("%s: classes listed twice: %s" % (tbd_path, sorted(c for c in own if classes.count(c) > 1)))
    if (set(ivars) | set(eh_types)) - own:
        raise Fail("%s: ivars or EH types of classes not listed: %s" % (tbd_path, sorted((set(ivars) | set(eh_types)) - own)))
    # an ivar or EH type is emitted with its class, under the class's guard
    mismatched = sorted({c for c, only in part_slices if arch.get(CLASS_PREFIX + c) != only})
    if mismatched:
        raise Fail("%s: ivars limited differently from their class (or EH types) are not handled yet: %s"
                   % (tbd_path, mismatched))
    class_rows, fallback = [], []
    for c in sorted(classes):
        sup = "NSObject"
        row = by_name.get(CLASS_PREFIX + c)
        if judged and row is None:
            listed["not-judged"].append(CLASS_PREFIX + c)
        elif row:
            want = row["superclass"]
            if row["kind"] in ("missing", "no-region"):
                listed[row["kind"]].append(CLASS_PREFIX + c)
            elif want == "-":
                sup = None
            elif want in own or want in SUPERCLASSES:
                sup = want
            else:
                fallback.append([c, want])
        class_rows.append({"name": c, "superclass": sup, "ivars": sorted(ivars.get(c, []))})
    if probe:
        probe.update({k.replace("-", "_"): sorted(v) for k, v in listed.items()})
        probe["superclass_fallback"] = fallback
        probe["other_image"] = sorted([r["tbd_name"], r["other_image"]] for r in by_name.values() if r["other_image"])
        probe["secondary"] = sorted(r["tbd_name"] for r in by_name.values() if r["document"] == "secondary")
    path = os.path.join(json_dir or "", name + ".jsonl")
    prior = load_json(path) if json_dir and os.path.exists(path) else None
    # stored values survive a re-ingest, like argspecs; --values adds to them and replaces per name
    values = {s: (tag, *prior["values"][s]) for tag, key, _ in LINES if prior and tag in VALUE_KINDS
              for s in prior[key] if s in prior["values"]}
    if values_path:
        values.update(read_values(values_path))
    for sym, (tag, _, _) in values.items():
        probed = by_name.get(sym, {}).get("kind")
        if probed in ("exec-mapped", "missing", "no-region"):
            raise Fail("%s: %s has a value, but --kinds says %s" % (name, sym, probed))
        if sym not in kinds[VALUE_KINDS[tag]]:
            found = [k for k, names in kinds.items() if sym in names]
            raise Fail("%s: value of kind %s for %s, which is %s" % (name, tag, sym, found[0] if found else "an unknown name"))
    # a probed value settles what the name rules doubted
    doubtful = [s for s in doubtful if s not in values]
    swift = [s for s in sorted(kinds["func"]) if s.startswith(("_$s", "_$S"))]
    return {
        "stubgen": 1, "name": name, "install_name": install, "out_dir": out_dir, "register": reg, **info,
        "current_version": doc.get("current-version"), "compat_version": doc.get("compatibility-version"),
        "ld_directives_dropped": ld_dropped,
        # a committed json without one of these keys keeps plain stubs there until the key is added to it
        **{key: True for key in ("swift_types", "swift_throws", "swift_descriptors") if prior is None or prior.get(key)},
        **({"reexport_libs": reexports} if reexports else {}),
        **({"reexport_indirect": indirect} if indirect else {}),
        **({"weak_cxx_dropped": len(weak_cxx)} if weak_cxx else {}), "weak_cxx": sorted(weak_cxx),
        "functions": sorted(kinds["func"]), "pointers": sorted(kinds["ptr"]), "strings": sorted(kinds["string"]),
        "version_numbers": sorted(kinds["vnum"]), "version_strings": sorted(kinds["vstr"]),
        "zero_blobs": sorted(kinds["blob"]), "thread_locals": sorted(kinds["tls"]),
        "swift_argspecs": swift_argspecs(swift, prior["swift_argspecs"] if prior else []),
        "weak": sorted(weak), "reexported": sorted(reexported), "doubtful": sorted(doubtful),
        "probe": probe, "classes": class_rows, "eh_types": sorted(eh_types), "aborting": [], "arch_only": sorted([s, a] for s, a in arch.items()),
        "values": {s: [v, src] for s, (_, v, src) in values.items()},
    }


TARGET_RE = re.compile(r"\b(?:add_darling_static_library|add_darling_library|add_darling_object_library|add_darling_bundle|"
                       r"add_darling_swift_library|add_darling_executable|add_framework|add_circular|add_library|"
                       r"darling_ppc_framework)\s*\(\s*(\w+)")


# json line tag -> (list key in the framework dict, form); the file is the header line, then these in this order
LINES = (("f", "functions", "name"), ("p", "pointers", "name"), ("s", "strings", "name"),
         ("n", "version_numbers", "name"), ("v", "version_strings", "name"), ("z", "zero_blobs", "name"),
         ("t", "thread_locals", "name"),
         ("w", "weak", "name"),
         ("r", "reexported", "name"), ("d", "doubtful", "name"), ("a", "swift_argspecs", "pair"), ("c", "classes", "class"),
         ("e", "eh_types", "name"), ("b", "aborting", "name"),
         ("o", "arch_only", "pair"), ("x", "weak_cxx", "name"))


def dump_json(j):
    """JSON Lines: a header with every key that is not a list or `values`, then one line per symbol or class, so a
    prefix of the file is valid and a large library can be committed in chunks. A symbol with a probed value carries
    it and its source on its own line."""
    def one(v):
        return json.dumps(v, separators=(", ", ": "))

    lists = {key for _, key, _ in LINES} | {"values"}
    values = j.get("values", {})
    out = [one({k: v for k, v in j.items() if k not in lists})]
    for tag, key, form in LINES:
        for x in j.get(key, []):
            out.append(one([tag, x["name"], x["superclass"], x["ivars"]] if form == "class"
                           else [tag, *x] if form == "pair"
                           else [tag, x, *(values.get(x, []) if tag in VALUE_KINDS else [])]))
    return "\n".join(out) + "\n"


def load_json(path):
    """The inverse of dump_json. Anything else than a header and well-formed lines fails."""
    lines = open(path).read().splitlines()
    if not lines:
        raise Fail("%s: empty" % path)

    def parse(n, line):
        try:
            return json.loads(line)
        except ValueError:
            raise Fail("%s:%d: not JSON" % (path, n))

    j = parse(1, lines[0])
    if not isinstance(j, dict) or "name" not in j:
        raise Fail("%s:1: not a stubgen header" % path)
    for key, fields in (("reexport_libs", 3), ("reexport_indirect", 2)):
        rows = j.get(key, [])
        if not (isinstance(rows, list) and all(isinstance(r, list) and len(r) == fields
                                               and all(isinstance(s, str) for s in r) for r in rows)):
            raise Fail("%s:1: %s is not a list of %d strings each" % (path, key, fields))
    by_tag = {tag: (key, form) for tag, key, form in LINES}
    j.update({key: [] for _, key, _ in LINES}, values={})
    for n, line in enumerate(lines[1:], 2):
        row = parse(n, line)
        if not isinstance(row, list) or not row or row[0] not in by_tag:
            raise Fail("%s:%d: not a stubgen line" % (path, n))
        key, form = by_tag[row[0]]
        if row[0] in VALUE_KINDS and len(row) == 4:
            j["values"][row[1]] = row[2:]
        elif len(row) != {"class": 4, "pair": 3}.get(form, 2):
            raise Fail("%s:%d: a %r line has %d fields" % (path, n, row[0], len(row)))
        j[key].append({"name": row[1], "superclass": row[2], "ivars": row[3]} if form == "class"
                      else row[1:] if form == "pair" else row[1])
    dropped = j["weak_cxx"]
    if not all(s.startswith("__Z") for s in dropped):
        raise Fail("%s: an x line names something other than a C++ name" % path)
    if len(set(dropped)) != len(dropped):
        raise Fail("%s: a name has two x lines" % path)
    if j.get("weak_cxx_dropped", 0) != len(dropped):
        raise Fail("%s: weak_cxx_dropped differs from the number of x lines" % path)
    # weak on one architecture and strong on the other is both dropped and emitted
    both = set(dropped) - {name for name, _ in j["arch_only"]}
    both &= {s for _, key, form in LINES if form == "name" and key != "weak_cxx" for s in j[key]}
    if both:
        raise Fail("%s: %s is dropped and also emitted" % (path, min(both)))
    if set(j["aborting"]) - set(j["functions"]) or len(set(j["aborting"])) != len(j["aborting"]):
        raise Fail("%s: a b line names something other than a function, or repeats" % path)
    named = {s for _, key, form in LINES if form == "name" and key != "weak_cxx" for s in j[key]}
    named.update(CLASS_PREFIX + c["name"] for c in j["classes"])
    for name, only in j["arch_only"]:
        if name not in named or only not in SLICES:
            raise Fail("%s: the arch line %s %s names no symbol of the file or no known slice" % (path, name, only))
    return j


def json_paths(json_dir):
    return sorted(glob.glob(os.path.join(json_dir, "*.jsonl")))


def unpopulated(root):
    """Submodule directories of src/ that are empty or missing: their CMake targets are invisible to the scan."""
    path = os.path.join(root, ".gitmodules")
    if not os.path.exists(path):
        return []
    dirs = re.findall(r"^\s*path\s*=\s*(src/\S+)\s*$", open(path).read(), re.M)
    return [d for d in dirs if not os.path.isdir(os.path.join(root, d)) or not os.listdir(os.path.join(root, d))]


def foreign_collisions(j, root, json_dir):
    """Targets and install names of src/ CMake files that stubgen does not generate (every out_dir of a committed
    json is generated, this framework's included only once its json is committed): a second target of the same
    name fails the CMake configure, and a second install path shadows the first at run time."""
    generated = {load_json(p)["out_dir"] for p in json_paths(json_dir)}
    out = []
    # add_framework(PARENT X) makes X.framework/Frameworks a symlink, which cannot coexist with a real directory there
    outer = re.search(r"/(\w+)\.framework/Frameworks/", j["install_name"])
    # darling-swift installs its prebuilt dylibs by a glob, so no CMake file names them
    prebuilt = "src/external/swift/" + os.path.basename(j["install_name"])
    if j["install_name"].startswith("/usr/lib/swift/") and os.path.exists(os.path.join(root, prebuilt)):
        out.append("%s: install name %s already used by %s" % (j["name"], j["install_name"], prebuilt))
    for dirpath, _, names in os.walk(os.path.join(root, "src")):
        if os.path.relpath(dirpath, root) in generated:
            continue
        for cmake in sorted(n for n in names if n == "CMakeLists.txt" or n.endswith(".cmake")):
            rel = os.path.relpath(os.path.join(dirpath, cmake), root)
            text = re.sub(r"#.*", "", open(os.path.join(dirpath, cmake)).read())
            # add_darling_swift_library(X) makes the target swiftX and, unless a framework, swift/libswiftX.dylib
            swift = re.findall(r"\badd_darling_swift_library\(\s*(\w+)([^)]*)", text)
            if target_name(j) in TARGET_RE.findall(text) + ["swift" + module for module, _ in swift]:
                out.append("%s: target %s already defined in %s" % (j["name"], target_name(j), rel))
            # another target name does not help here: both would install the same framework
            elif j["kind"] == "framework" and re.search(
                    r"\b(?:(?:add|darling_ppc)_framework\(\s*%s\b"
                    r"|add_darling_swift_library\(\s*%s\s[^)]*\b(?:PRIVATE_)?FRAMEWORK\b)"
                    % (j["name"], j["name"]), text):
                out.append("%s: framework %s already built in %s" % (j["name"], j["name"], rel))
            # a ${n} in a name that a function of darling-swift takes is a loop variable
            made = ["swift/lib%s" % re.sub(r"\$\{\w+\}", "?*", n)
                    for n in re.findall(r"\badd_swift_darwin_(?:foundation|reexport)\(\s*([\w${}]+)", text)]
            made += ["swift/libswift" + module for module, args in swift if not re.search(r"FRAMEWORK\b", args)]
            if '"%s"' % j["install_name"] in text or any(
                    fnmatch.fnmatchcase(j["install_name"], "/usr/lib/%s.dylib" % n) for n in made):
                out.append("%s: install name %s already used in %s" % (j["name"], j["install_name"], rel))
            if outer and re.search(r'\bPARENT\s+"?%s\b' % outer[1], text):
                out.append("%s: %s makes %s.framework/Frameworks a symlink" % (j["name"], rel, outer[1]))
    return out


def pick_target(j, root, json_dir):
    """A library whose default target name a hand-written CMakeLists.txt defines gets another one: a dylib its full
    name, a framework <name>Framework. A committed json keeps what it has."""
    path = os.path.join(json_dir, j["name"] + ".jsonl")
    if os.path.exists(path):
        kept = load_json(path).get("target")
        if kept:
            j["target"] = kept
    elif any("target %s already" % target_name(j) in p for p in foreign_collisions(j, root, json_dir)):
        j["target"] = j["name"] if j["kind"] == "dylib" else j["name"] + "Framework"


def set_abort(j, asked, json_dir):
    """The functions of a library whose zero results would pass for successes abort. A committed json keeps that."""
    path = os.path.join(json_dir, j["name"] + ".jsonl")
    if not asked and not (os.path.exists(path) and load_json(path).get("on_call")):
        return
    if j["classes"]:
        raise Fail("%s: --abort-on-call covers functions only, and the library has classes" % j["name"])
    j["on_call"] = "abort"


def pick_aborting(j, by_name, json_dir, extra=()):
    """The functions that classify.aborts() names abort in a new library. A committed json keeps its own list, unless
    --abort-by-name asks for the rule. The functions in extra abort too. Every difference between the two is printed."""
    path = os.path.join(json_dir, j["name"] + ".jsonl")
    committed = os.path.exists(path)
    kept = set(load_json(path)["aborting"]) if committed else set()
    text = {}
    for prefixes, tool in ((("_$s", "_$S"), ("swift-demangle",)), (("__Z",), ("c++filt", "-_", "-p"))):
        names = [f for f in j["functions"] if f.startswith(prefixes)]
        lines = demangled(names, *tool) if names else []
        raw = [n for n, line in zip(names, lines or []) if n == line]
        if lines is None or raw:
            why = "%s %s, and the names of %d functions decide whether they abort" % (
                tool[0], "cannot read " + raw[0] if raw else "is not on PATH", len(names))
            if by_name or not committed:
                raise Fail(why)
            print("stubgen: %s: %s; the committed list stays" % (j["name"], why), file=sys.stderr)
            lines = names
        text.update(zip(names, lines))
    ruled = {f for f in j["functions"] if classify.aborts(f, text.get(f))}
    j["aborting"] = [f for f in j["functions"] if f in (ruled if by_name or not committed else kept) or f in extra]
    unknown = sorted(set(extra) - set(j["aborting"]))
    if unknown:
        raise Fail("%s: --abort %s: no such function" % (j["name"], unknown[0]))
    for what, names in (("return 0 although their names say they check something (see --abort-by-name)", ruled - set(j["aborting"])),
                        ("no longer abort", kept - set(j["aborting"]))):
        if names:
            print("stubgen: %s: %d functions %s: %s" % (j["name"], len(names), what, " ".join(sorted(names)[:5])), file=sys.stderr)


def guard(j, root, json_dir, allow_unpopulated):
    """Fails before anything is written when the framework would land on a tree stubgen does not own."""
    problems = foreign_collisions(j, root, json_dir)
    committed = {load_json(p)["out_dir"] for p in json_paths(json_dir)}
    if os.path.exists(os.path.join(root, j["out_dir"])) and j["out_dir"] not in committed:
        problems.append("%s: %s exists and no committed json owns it" % (j["name"], j["out_dir"]))
    empty = unpopulated(root)
    if empty and not allow_unpopulated:
        problems.append("unpopulated submodules, whose targets cannot be scanned (--allow-unpopulated to go on): %s"
                        % " ".join(empty))
    if problems:
        raise Fail("; ".join(problems))


def registered(root, reg):
    return reg["line"] in [l.strip() for l in open(os.path.join(root, reg["file"])).read().splitlines()]


def orphans(root, committed):
    """Directories with a generated CMakeLists.txt that no committed jsonl describes."""
    owned = {j["out_dir"] for j in committed}
    for dirpath, dirs, names in os.walk(os.path.join(root, "src")):
        if dirpath == os.path.join(root, "src"):
            dirs[:] = [d for d in dirs if d != "external"]
        rel = os.path.relpath(dirpath, root)
        if "CMakeLists.txt" in names and rel not in owned:
            with open(os.path.join(dirpath, "CMakeLists.txt"), encoding="utf-8", errors="replace") as f:
                if CMAKE_NOTE in f.read():
                    yield rel


def check(root, json_dir):
    problems = []
    committed = {j["install_name"]: j for j in map(load_json, json_paths(json_dir))}
    pending = []
    for path in json_paths(json_dir):
        j = load_json(path)
        if path.endswith(".jsonl") and dump_json(j) != open(path).read():
            problems.append("%s is not in canonical form (regenerate it with ingest)" % path)
            continue
        reg = j["register"]
        # a framework lands in several commits (json chunks, sources, registration last); its line makes it checked
        if not registered(root, reg):
            # CMakeLists.txt is written last: once it exists the framework must be registered
            if os.path.exists(os.path.join(root, j["out_dir"], "CMakeLists.txt")):
                problems.append("%s has %s/CMakeLists.txt but %s lacks '%s'" % (j["name"], j["out_dir"], reg["file"], reg["line"]))
            else:
                pending.append(j["name"])
            continue
        for lib, target, out_dir in j.get("reexport_libs", []):
            dep = committed.get(lib)
            if not dep or [target_name(dep), dep["out_dir"]] != [target, out_dir]:
                problems.append("%s: no committed json installs %s as %s in %s" % (j["name"], lib, target, out_dir))
            elif not registered(root, dep["register"]):
                problems.append("%s: %s is not registered" % (j["name"], dep["name"]))
        try:
            if j.get("reexport_indirect", []) != indirect_reexports(j.get("reexport_libs", []), committed):
                problems.append("%s: reexport_indirect differs from the committed jsonl (ingest it again)" % j["name"])
            files = generate(j)
        except Fail as e:
            problems.append(str(e))
            continue
        for rel, want in files.items():
            if not os.path.exists(os.path.join(root, rel)):
                problems.append("missing " + rel)
            elif open(os.path.join(root, rel)).read() != want:
                problems.append("differs " + rel)
        for dirpath, _, names in os.walk(os.path.join(root, j["out_dir"])):
            for n in names:
                rel = os.path.relpath(os.path.join(dirpath, n), root)
                if rel not in files:
                    problems.append("not generated " + rel)
    problems += ["%s is generated, but no jsonl describes it" % d for d in orphans(root, committed.values())]
    return problems, pending


def main():
    ap = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    sub = ap.add_subparsers(dest="cmd", required=True)
    p = sub.add_parser("ingest")
    p.add_argument("--tbd", required=True)
    p.add_argument("--kinds")
    p.add_argument("--values", help="probed data values, a TSV: a '# columns:' line naming name, kind, value, source. "
                   "kind is n (VersionNumber), v (VersionString) or s (string constant); value is a JSON literal, a number "
                   'for n and a quoted string for v and s (\\n, \\" and \\\\ escapes); source is the probe id')
    p.add_argument("--root", default=REPO)
    p.add_argument("--json-dir", default=HERE)
    p.add_argument("--allow-unpopulated", action="store_true")
    p.add_argument("--abort-on-call", action="store_true", help="for a library whose zero results would pass for "
                   "successes, such as a key store: its functions name themselves and abort")
    p.add_argument("--abort-by-name", action="store_true", help="for a library that is already committed: let the "
                   "functions abort whose names say verify, unlock and so on (the default for a new library)")
    p.add_argument("--abort", action="append", default=[], metavar="NAME", help="let this function abort too; NAME is "
                   "spelled as in the json")
    p = sub.add_parser("gen")
    p.add_argument("name")
    p.add_argument("--root", default=REPO)
    p.add_argument("--json-dir", default=HERE)
    p.add_argument("--allow-unpopulated", action="store_true")
    p = sub.add_parser("check")
    p.add_argument("--root", default=REPO)
    p.add_argument("--json-dir", default=HERE)
    p = sub.add_parser("presence")
    p.add_argument("name")
    p.add_argument("--out", required=True)
    p.add_argument("--json-dir", default=HERE)
    a = ap.parse_args()
    try:
        if a.cmd == "ingest":
            j = ingest(a.tbd, a.kinds, a.json_dir, a.values)
            pick_target(j, a.root, a.json_dir)
            set_abort(j, a.abort_on_call, a.json_dir)
            if not j.get("on_call"):
                pick_aborting(j, a.abort_by_name, a.json_dir, a.abort)
            guard(j, a.root, a.json_dir, a.allow_unpopulated)
            with open(os.path.join(a.json_dir, j["name"] + ".jsonl"), "w") as f:
                f.write(dump_json(j))
        elif a.cmd == "check":
            problems, pending = check(a.root, a.json_dir)
            for p in pending:
                print("stubgen check: pending %s (not registered)" % p, file=sys.stderr)
            for p in problems:
                print("stubgen check:", p, file=sys.stderr)
            return 1 if problems else 0
        else:
            j = load_json(os.path.join(a.json_dir, a.name + ".jsonl"))
            if a.cmd == "presence":
                open(a.out, "w").write(presence_source(j))
            else:
                guard(j, a.root, a.json_dir, a.allow_unpopulated)
                files = generate(j)
                stale = [os.path.relpath(os.path.join(d, n), a.root) for d, _, ns in os.walk(os.path.join(a.root, j["out_dir"]))
                         for n in ns if os.path.relpath(os.path.join(d, n), a.root) not in files]
                if stale:
                    raise Fail("%s: %s holds files stubgen does not generate: %s" % (j["name"], j["out_dir"], " ".join(sorted(stale))))
                for rel, content in files.items():
                    os.makedirs(os.path.dirname(os.path.join(a.root, rel)), exist_ok=True)
                    open(os.path.join(a.root, rel), "w").write(content)
    except Fail as e:
        print("stubgen: %s" % e, file=sys.stderr)
        return 2
    return 0


if __name__ == "__main__":
    sys.exit(main())
