# SPDX-License-Identifier: GPL-3.0-only
# Copyright (C) 2026 Darling Developers
"""Sources of a placeholder framework from its json. The CMake and header shape follows
tools/darling-tier1-stub-gen:258-310; that script reads Mach-O and is not importable."""
import itertools
import os
import re

import swiftkind
from tbd import Fail

LICENSE_C = "// SPDX-License-Identifier: GPL-3.0-only\n// Copyright (C) 2026 Darling Developers\n\n"
LICENSE_CMAKE = "# SPDX-License-Identifier: GPL-3.0-only\n# Copyright (C) 2026 Darling Developers\n\n"
# in every generated CMakeLists.txt; `check` knows them by it
CMAKE_NOTE = "# The names come from 64-bit SDK stubs, and the runtime they call is 64-bit only."
FUNCS_PER_FILE = 400
CLASS_PREFIX = "_OBJC_CLASS_$_"
# metadata accessor of a class, struct or enum
SWIFT_ACCESSOR = re.compile(r"_\$[sS].*([COV])Ma")
SWIFT_KINDS = {"C": "CLASS", "V": "STRUCT", "O": "ENUM"}
# nominal type descriptor of a class, struct or enum, or protocol descriptor
SWIFT_DESCRIPTOR = re.compile(r"_\$[sS].*(?:([COV])Mn|Mp)")
# ContextDescriptorFlags: unique (0x40) and the kind; a protocol's bit 16 says that any type may conform, not only classes
# A class's flags (0x50) are in its macro. A protocol that is class-bound has 0x43.
DESCRIPTOR_FLAGS = {"V": 0x51, "O": 0x52, None: 0x10043}


def imported(s):
    """Whether the accessor's whole type is imported (So, SC); a Swift type in an extension of one is not."""
    m = re.match(r"_\$[sS](?:So|SC)(\d+)", s)
    return bool(m and re.fullmatch(r"(?:Le)?(?:[COV]M[an]|Mp)", s[m.end() + int(m[1]):]))


def guarded(j, rows):
    """Joins the (full .tbd name, source text) rows; neighbours limited to the same architecture share one #ifdef."""
    only = dict(j.get("arch_only", []))
    out = []
    for arch, run in itertools.groupby(rows, key=lambda r: only.get(r[0])):
        text = "".join(t for _, t in run)
        out.append("#ifdef __%s__\n%s#endif\n" % (arch, text) if arch else text)
    return "".join(out)


def identifiers(mangling, words):
    """The identifiers of a mangling, adding to `words` what later ones may refer to (lib/Demangling/Demangler.cpp,
    demangleIdentifier). Punycode and numbers that are not lengths are not told apart: they only fail to match."""
    out, i = [], 0
    while i < len(mangling):
        if not mangling[i].isdigit():
            i += 1
            continue
        name, more = "", mangling[i] == "0"
        i += more
        while True:
            while more and mangling[i:i + 1].isalpha():
                c, i = mangling[i], i + 1
                index = ord(c.lower()) - ord("a")
                name += words[index] if index < len(words) else "?"
                more = c.islower()
            length = re.compile(r"[1-9]\d*|0?").match(mangling, i)[0]
            i += len(length)
            if length in ("", "0"):
                break
            piece = mangling[i:i + int(length)]
            i += len(piece)
            name += piece
            # words: split at _ and before a capital that follows none; two letters at least
            words += [w for w in re.findall(r"[^\d_](?:[^_A-Z]|(?<=[A-Z])[A-Z])*", piece) if len(w) > 1]
            del words[26:]
            if not more:
                break
        out.append(name)
    return out


def class_bound(blobs):
    """The protocol descriptors, of these names, of protocols that inherit Actor or DistributedActor, directly or through
    another of them. The base conformance descriptors (<protocol>P<base>Tb) show what a protocol inherits."""
    bases = {}
    for s in blobs:
        if not s.endswith("Mp"):
            continue
        words = []
        key = tuple(identifiers(s[3:-2], words))
        bases[s] = key, []
        for t in blobs:
            if t.startswith(s[:-2] + "P") and t.endswith("Tb"):
                base, seen = t[len(s) - 1:-2], list(words)
                if base == "ScA":
                    bases[s][1].append(None)
                elif base.startswith("AA"):  # the same module
                    bases[s][1].append(key[:1] + tuple(identifiers(base[2:], seen)))
                elif identifiers(base, seen) == ["Distributed", "DistributedActor"]:
                    bases[s][1].append(None)
    bound, keys = set(), {None}
    while True:
        more = {s for s, (_, inherited) in bases.items() if s not in bound and keys.intersection(inherited)}
        if not more:
            return bound
        bound |= more
        keys |= {bases[s][0] for s in more}


def aborting_functions(j):
    return set(j["functions"] if j.get("on_call") == "abort" else j.get("aborting", []))


def descriptors(j):
    """{symbol: (accessor or None, source)} of the zero blobs that are emitted as Swift context descriptors instead.
    One with an accessor belongs in the accessor's file: x86_64 Mach-O cannot subtract from an undefined symbol."""
    if not j.get("swift_descriptors"):
        return {}
    only, weak = dict(j.get("arch_only", [])), set(j["weak"])
    funcs = set(j["functions"]) - aborting_functions(j)
    bound = class_bound(j.get("zero_blobs", []))
    out = {}
    for s in j.get("zero_blobs", []):
        m = SWIFT_DESCRIPTOR.fullmatch(s)
        if not m or imported(s):
            continue
        accessor, access = s[:-1] + "a", '"0"'
        # an accessor that one architecture lacks would not link there
        if m[1] and accessor in funcs and only.get(accessor) in (None, only.get(s)):
            access = '"\\"%s\\" - ."' % accessor
        else:
            accessor = None
        note = '__asm__(".weak_definition \\"%s\\"");\n' % s if s in weak else ""
        if m[1] == "C":
            text = 'DARLING_STUB_SWIFT_CLASS_DESCRIPTOR("%s", %s)\n' % (s[1:], access)
        else:
            flags = 0x43 if s in bound else DESCRIPTOR_FLAGS[m[1]]
            text = 'DARLING_STUB_SWIFT_DESCRIPTOR("%s", 0x%x, %s)\n' % (s[1:], flags, access)
        out[s] = accessor, note + text
    return out


def padded(version):
    if version is None:
        return "1.0.0"
    parts = str(version).split(".")
    return ".".join((parts + ["0", "0"])[:3])


def dependencies(j):
    deps = ["system", "darlingstubs"]
    if j["classes"]:
        deps += ["objc", "Foundation"]
    if j["strings"]:
        deps.append("CoreFoundation")
    return list(dict.fromkeys(deps))


def cmake_reexports(j):
    direct = "".join("reexport(%s %s ${CMAKE_CURRENT_BINARY_DIR}/%s/%s)\n" % (
        target_name(j), target, os.path.relpath(out_dir, j["out_dir"]), os.path.basename(install))
        for install, target, out_dir in j.get("reexport_libs", []))
    # quoted as reexport() in cmake/use_ld64.cmake quotes its flag: the build path may hold a space
    return direct + "".join('set_property(TARGET %s APPEND_STRING PROPERTY LINK_FLAGS '
                            '" \\"-Wl,-dylib_file,%s:${CMAKE_BINARY_DIR}/%s/%s\\" ")\n'
                            % (target_name(j), install, out_dir, os.path.basename(install))
                            for install, out_dir in j.get("reexport_indirect", []))


def cmake_framework(j, sources, deps):
    parent = '\n\tPARENT "%s"' % j["parent"] if j["parent"] else ""
    above = j["install_name"].split("/%s.framework/Versions/" % j["name"])[0]
    if above.endswith(".framework/Frameworks"):
        parent = '\n\tPARENT_DIR "%s"' % above
    private = "" if j["install_name"].startswith("/System/Library/Frameworks/") else "\n\tPRIVATE"
    target = "\n\tTARGET_NAME %s" % j["target"] if "target" in j else ""
    return LICENSE_CMAKE + """project({n})

set(DYLIB_COMPAT_VERSION "{compat}")
set(DYLIB_CURRENT_VERSION "{cur}")

set(FRAMEWORK_VERSION "{v}")

{note}
set(DARLING_LIB_64BIT_ONLY TRUE)

add_framework({n}
	CURRENT_VERSION{private}{parent}{target}
	VERSION ${{FRAMEWORK_VERSION}}

	SOURCES
{src}

	DEPENDENCIES
{deps}
)
""".format(n=j["name"], note=CMAKE_NOTE, compat=padded(j["compat_version"]), cur=padded(j["current_version"]), v=j["framework_version"],
           private=private, parent=parent, target=target, src="\n".join("\t\t" + s for s in sources),
           deps="\n".join("\t\t" + d for d in deps)) + cmake_reexports(j)


def target_name(j):
    if "target" in j:
        return j["target"]
    return j["name"][3:] if j["kind"] == "dylib" and j["name"].startswith("lib") else j["name"]


def cmake_dylib(j, sources, deps):
    target = target_name(j)
    install_dir = os.path.dirname(j["install_name"])
    # a target that is already named lib<x> must not get the prefix again
    prefix = '\nset_target_properties(%s PROPERTIES PREFIX "")' % target if "target" in j else ""
    return LICENSE_CMAKE + """project({n})

set(DYLIB_INSTALL_NAME "{inst}")
set(DYLIB_COMPAT_VERSION "{compat}")
set(DYLIB_CURRENT_VERSION "{cur}")

{note}
set(DARLING_LIB_64BIT_ONLY TRUE)
add_darling_library({t} SHARED
{src}
){prefix}
set(DARLING_LIB_64BIT_ONLY FALSE)

install(TARGETS {t} DESTINATION libexec/darling{dir})

target_link_libraries({t} PRIVATE {deps})
""".format(n=j["name"], note=CMAKE_NOTE, inst=j["install_name"], compat=padded(j["compat_version"]), cur=padded(j["current_version"]),
           t=target, prefix=prefix, src="\n".join("\t" + s for s in sources), dir=install_dir, deps=" ".join(deps)) + cmake_reexports(j)


CLASS_MACRO = """#import <Foundation/Foundation.h>
#import <darling-stub-forwarding.h>

// Answers every message it does not implement with a zero result and reports it to libdarlingstubs.
#define STUBGEN_CLASS_IMPL(name) \\
	@implementation name \\
	- (NSMethodSignature *)methodSignatureForSelector:(SEL)aSelector \\
	{ \\
		return [super methodSignatureForSelector:aSelector] ?: DarlingStubMethodSignature(aSelector); \\
	} \\
	- (void)forwardInvocation:(NSInvocation *)anInvocation \\
	{ \\
		DarlingStubForwardInvocationLogged(self, anInvocation); \\
	} \\
	+ (NSMethodSignature *)methodSignatureForSelector:(SEL)aSelector \\
	{ \\
		return [super methodSignatureForSelector:aSelector] ?: DarlingStubMethodSignature(aSelector); \\
	} \\
	+ (void)forwardInvocation:(NSInvocation *)anInvocation \\
	{ \\
		DarlingStubForwardInvocationLogged(self, anInvocation); \\
	} \\
	@end

"""


def parents_first(classes):
    """Classes ordered so that a superclass of the same framework precedes its subclasses; otherwise as given."""
    by_name = {c["name"]: c for c in classes}
    out, active = {}, set()

    def visit(c):
        if c["name"] in out:
            return
        if c["name"] in active:
            raise Fail("%s: superclass cycle" % c["name"])
        active.add(c["name"])
        if c["superclass"] in by_name:
            visit(by_name[c["superclass"]])
        active.discard(c["name"])
        out[c["name"]] = c

    for c in classes:
        visit(c)
    return list(out.values())


def c_string(text):
    """A C string literal of the UTF-8 bytes; ? is escaped too, against trigraphs."""
    esc = {10: "\\n", 34: '\\"', 92: "\\\\"}
    return '"%s"' % "".join(esc.get(b) or (chr(b) if 32 <= b < 127 and b != 63 else "\\%03o" % b) for b in text.encode())


def classes_source(j):
    only = dict(j.get("arch_only", []))
    eh = set(j.get("eh_types", []))
    rows = []
    for c in parents_first(j["classes"]):
        if c["superclass"] is None:
            raise Fail("%s: root class %s is not emitted yet" % (j["name"], c["name"]))
        sup = only.get(CLASS_PREFIX + c["superclass"])
        if sup and sup != only.get(CLASS_PREFIX + c["name"]):
            raise Fail("%s: %s has a superclass that only %s has" % (j["name"], c["name"], sup))
        iv = "".join("\tid %s;\n" % v for v in c["ivars"])
        rows.append((CLASS_PREFIX + c["name"], "%s@interface %s : %s {\n%s}\n@end\nSTUBGEN_CLASS_IMPL(%s)\n"
                     % ("__attribute__((objc_exception))\n" if c["name"] in eh else "", c["name"], c["superclass"], iv, c["name"])))
    return LICENSE_C + CLASS_MACRO + guarded(j, rows)


def generate(j):
    """Returns {path relative to the repo root: content} for one framework json."""
    files, sources = {}, []
    base = j["out_dir"]
    weak = set(j["weak"])
    lost = set(j.get("eh_types", [])) - {c["name"] for c in j["classes"]}
    if lost:
        raise Fail("%s: an EH type names no class of the file: %s" % (j["name"], sorted(lost)))

    def attr(sym):
        return "__attribute__((weak)) " if sym in weak else ""

    values = j.get("values", {})

    def cited(sym):
        return " // " + values[sym][1] if sym in values else ""

    funcs = j["functions"]
    spec = dict(j.get("swift_argspecs", []))
    aborting = aborting_functions(j)
    described = descriptors(j)
    typed_by = {accessor: (s, text) for s, (accessor, text) in described.items() if accessor}
    for i in range(0, len(funcs), FUNCS_PER_FILE):
        part = funcs[i:i + FUNCS_PER_FILE]
        fn = "src/Functions.c" if len(funcs) <= FUNCS_PER_FILE else "src/Functions%d.c" % (i // FUNCS_PER_FILE + 1)
        lines = []
        for k, s in enumerate(part):
            typed = j.get("swift_types") and not imported(s) and SWIFT_ACCESSOR.fullmatch(s)
            if s in aborting:
                line = 'DARLING_STUB_ABORT_FUNCTION(stub_f%04d, "%s")\n' % (i + k, s)
            elif typed:
                line = 'DARLING_STUB_SWIFT_TYPE(stub_f%04d, "%s", DARLING_STUB_SWIFT_%s)\n' % (i + k, s, SWIFT_KINDS[typed[1]])
            else:
                macro = "SWIFT_THROWS" if j.get("swift_throws") and swiftkind.throws(s) else "FUNCTION"
                line = 'DARLING_STUB_%s(stub_f%04d, "%s", "%s")\n' % (macro, i + k, s, spec.get(s, ""))
            lines.append(attr(s) + line)
        rows = []
        for s, line in zip(part, lines):
            rows.append((s, line))
            if s in typed_by:
                rows.append(typed_by[s])
        body = guarded(j, rows)
        files[base + "/" + fn] = LICENSE_C + "#include <darling-stubs.h>\n\n" + body
        sources.append(fn)
    zeros = [s for s in j.get("zero_blobs", []) if s not in described]
    untyped = [(s, text) for s, (accessor, text) in described.items() if not accessor]
    if j["pointers"] or j["strings"] or j.get("version_numbers", []) or j.get("version_strings", []) \
            or zeros or untyped or j.get("thread_locals", []):
        out = LICENSE_C + "#include <stddef.h>\n"
        if untyped:
            out += "#include <darling-stubs.h>\n"
        if j["strings"]:
            out += "#include <CoreFoundation/CoreFoundation.h>\n"
        out += "\n"
        if values:
            out += "// A line ending in a probe id has the value that probe read. The other values are guesses (zero data and\n"
            out += "// self-named strings), because the .tbd lists names only.\n"
        else:
            out += "// Zero data and self-named strings: the .tbd lists names only, so values are guesses (see the PR body).\n"
        out += guarded(j, [(s, '%svoid *stub_p%04d __asm__("%s") = NULL;\n' % (attr(s), k, s))
                           for k, s in enumerate(j["pointers"])])
        out += guarded(j, [(s, '%sconst CFStringRef stub_s%04d __asm__("%s") = CFSTR(%s);%s\n' % (
            attr(s), k, s, c_string(values[s][0] if s in values else s[1:]), cited(s)))
            for k, s in enumerate(j["strings"])])
        # <Name>VersionNumber is a double and <Name>VersionString a char array in the real libraries; zero and empty without a probed value
        out += guarded(j, [(s, '%sconst double stub_n%04d __asm__("%s") = %s;%s\n' % (
            attr(s), k, s, repr(float(values[s][0])) if s in values else "0", cited(s)))
            for k, s in enumerate(j.get("version_numbers", []))])
        out += guarded(j, [(s, '%sconst unsigned char stub_v%04d[] __asm__("%s") = %s;%s\n' % (
            attr(s), k, s, c_string(values[s][0] if s in values else ""), cited(s)))
            for k, s in enumerate(j.get("version_strings", []))])
        if any(s.startswith("__Z") for s in zeros):
            out += "// C++ vtables, typeinfo, guard variables and static data: 64 zero bytes. A call through the first 6 virtual slots\n"
            out += "// jumps to address 0 (later ones read past it), and RTTI that walks a zeroed typeinfo reads null pointers.\n"
        if any(not s.startswith(("__Z", "_$s", "_$S")) for s in zeros):
            out += "// C tables, sizes and certificates: 64 zero bytes, so a size reads as 0. A client that expects a fixed length may\n"
            out += "// read past the end.\n"
        if any(s.startswith(("_$s", "_$S")) for s in zeros):
            out += "// Swift data other than async function pointers: 64 zero bytes, so a reader of a small metadata header stays\n"
            out += "// inside the object. A real use of a Swift type still fails.\n"
        out += guarded(j, [(s, '%sunsigned char stub_z%04d[64] __asm__("%s") __attribute__((aligned(16))) = {0};\n'
                            % (attr(s), k, s)) for k, s in enumerate(j.get("zero_blobs", [])) if s not in described])
        out += guarded(j, untyped)
        # pointer-size per thread, which holds every scalar the listed names are
        out += guarded(j, [(s, '%s__thread void *stub_t%04d __asm__("%s") = NULL;\n' % (attr(s), k, s))
                           for k, s in enumerate(j.get("thread_locals", []))])
        files[base + "/src/Data.c"] = out
        sources.append("src/Data.c")
    if j["classes"]:
        files[base + "/src/Classes.m"] = classes_source(j)
        sources.append("src/Classes.m")
    deps = dependencies(j)
    if j["kind"] == "framework":
        files[base + "/CMakeLists.txt"] = cmake_framework(j, sources, deps)
    else:
        files[base + "/CMakeLists.txt"] = cmake_dylib(j, sources, deps)
    return files


def presence_source(j):
    data = (j["pointers"] + j["strings"] + j.get("version_numbers", []) + j.get("version_strings", [])
            + j.get("zero_blobs", []) + j.get("thread_locals", []))
    syms = j["functions"] + data + [CLASS_PREFIX + c["name"] for c in j["classes"]]
    # an EH type is under its class's guard
    eh = [(CLASS_PREFIX + c, '\t"OBJC_EHTYPE_$_%s",\n' % c) for c in j.get("eh_types", [])]
    names = guarded(j, [(s, '\t"%s",\n' % s[1:]) for s in syms] + eh)
    values = j.get("values", {})
    strs = guarded(j, [(s, '\t{ "%s", %s },\n' % (s[1:], c_string(values[s][0] if s in values else s[1:])))
                       for s in j["strings"]])
    return LICENSE_C + """// Generated by `tools/stubgen/stubgen.py presence %(n)s`: dlsyms every name of %(n)s.
// cc -o presence presence.c -framework CoreFoundation
#include <CoreFoundation/CoreFoundation.h>
#include <dlfcn.h>
#include <stdio.h>
#include <string.h>

// functions, data and OBJC_CLASS_$_ names
static const char *const symbols[] = {
%(names)s	NULL
};

// CFStrings and their values: the name itself unless a probe read it
static const char *const strings[][2] = {
%(strs)s	{ NULL, NULL }
};

int main(void)
{
	void *lib = dlopen("%(inst)s", RTLD_NOW);
	int failures = 0;
	char buf[512];

	if (!lib) {
		fprintf(stderr, "FAIL: %%s\\n", dlerror());
		return 1;
	}
	for (size_t i = 0; symbols[i]; i++) {
		if (!dlsym(lib, symbols[i])) {
			fprintf(stderr, "FAIL: symbol %%s\\n", symbols[i]);
			failures++;
		}
	}
	for (size_t i = 0; strings[i][0]; i++) {
		CFStringRef *p = dlsym(lib, strings[i][0]);
		if (!p || !*p || !CFStringGetCString(*p, buf, sizeof(buf), kCFStringEncodingUTF8) || strcmp(buf, strings[i][1])) {
			fprintf(stderr, "FAIL: string %%s\\n", strings[i][0]);
			failures++;
		}
	}
	if (failures) {
		return 1;
	}
	puts("PASS");
	return 0;
}
""" % {"n": j["name"], "names": names, "strs": strs, "inst": j["install_name"]}
