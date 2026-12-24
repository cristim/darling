#!/usr/bin/env python3
# SPDX-License-Identifier: GPL-3.0-only
# Copyright (C) 2026 Darling Developers
"""Generated stubgen sources equal what the committed json regenerates; the emitter's weak and class output."""
import json
import os
import re
import subprocess
import sys
import tempfile

root = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
tool = os.path.join(root, "tools", "stubgen")
sys.dont_write_bytecode = True
sys.path.insert(0, tool)
import emit  # noqa: E402
import stubgen  # noqa: E402
import swiftkind  # noqa: E402
from tbd import Fail  # noqa: E402


def check(check_root, json_dir):
    return subprocess.run([sys.executable, "-I", os.path.join(tool, "stubgen.py"), "check", "--root", check_root,
                           "--json-dir", json_dir], capture_output=True, text=True)


def cls(name, sup, ivars=()):
    return {"name": name, "superclass": sup, "ivars": list(ivars)}


def reexport_check():
    """A re-exported library must be committed as the header says and registered, in any order."""
    def lib(name, **extra):
        return {"name": name, "kind": "dylib", "install_name": "/usr/lib/%s.dylib" % name, "out_dir": "src/" + name,
                "register": {"file": "reg.txt", "line": "darling_add_unit(%s %s)" % (name, name)},
                "current_version": "1", "compat_version": "1", "functions": ["_f"], "pointers": [], "strings": [],
                "weak": [], "classes": [], **extra}

    inner = lib("libInner")
    good = [inner["install_name"], "Inner", "src/libInner"]
    outer = lib("libOuter", reexport_libs=[good])
    with tempfile.TemporaryDirectory() as d:
        def put(j):
            for rel, content in {**emit.generate(j), "json/%s.jsonl" % j["name"]: stubgen.dump_json(j)}.items():
                os.makedirs(os.path.dirname(os.path.join(d, rel)), exist_ok=True)
                open(os.path.join(d, rel), "w").write(content)

        def result(want, *libs):
            open(os.path.join(d, "reg.txt"), "w").write("".join(j["register"]["line"] + "\n" for j in libs))
            r = check(d, os.path.join(d, "json"))
            assert (r.returncode, want in r.stderr) == (1 if want else 0, True), (want, r.stderr)

        put(inner)
        put(outer)
        result("", outer, inner)
        result("libInner is not registered", outer)
        for field, bad in ((1, "Other"), (2, "src/other")):
            put(dict(outer, reexport_libs=[good[:field] + [bad] + good[field + 1:]]))
            result("no committed json installs /usr/lib/libInner.dylib", outer, inner)
        put(dict(outer, reexport_indirect=[["/x", "src/x"]]))
        result("reexport_indirect differs", outer, inner)
        for bad in ("abc", [["/x"]], [["/x", 1, "y"]]):
            path = os.path.join(d, "json", "libOuter.jsonl")
            open(path, "w").write(stubgen.dump_json(dict(outer, reexport_libs=bad)))
            try:
                stubgen.load_json(path)
            except Fail as e:
                assert "not a list of 3 strings" in str(e), e
            else:
                raise AssertionError(bad)


def main():
    # a zero result of a key store would read as success
    for name in ("AppleKeyStore", "MobileKeyBag"):
        assert stubgen.load_json(os.path.join(tool, name + ".jsonl")).get("on_call") == "abort", name
    r = check(root, tool)  # the committed frameworks, if any
    assert r.returncode == 0, r.stderr
    line = "darling_add_unit(pfw-Synth Synth)"
    j = {"name": "Synth", "kind": "framework", "parent": None, "framework_version": "A", "install_name": "/x",
         "out_dir": "src/private-frameworks/Synth", "current_version": "1", "compat_version": "1",
         "register": {"file": "reg.txt", "line": line},
         "functions": ["_a", "_w"], "pointers": ["_p"], "strings": ["_kS"],
         "version_numbers": ["_SVersionNumber"], "version_strings": ["_SVersionString"], "weak": ["_w", "_p"], "classes": []}

    # a generated tree checks clean; the register line must be a whole uncommented line of its file
    with tempfile.TemporaryDirectory() as d:
        os.makedirs(os.path.join(d, "json"))
        open(os.path.join(d, "json", "Synth.jsonl"), "w").write(stubgen.dump_json(j))
        for rel, content in emit.generate(j).items():
            os.makedirs(os.path.dirname(os.path.join(d, rel)), exist_ok=True)
            open(os.path.join(d, rel), "w").write(content)
        # the register line must be a whole uncommented line of its file; a framework with a CMakeLists.txt that
        # lacks it fails (a registration line deleted from a complete framework), one without is pending
        cmakelists = os.path.join(d, j["out_dir"], "CMakeLists.txt")
        for text, registered in (("%s\n" % line, True), ("#%s\n" % line, False), ("# x\n  # %s\n" % line, False),
                                 ("%s)\n" % line, False), ("", False)):
            open(os.path.join(d, "reg.txt"), "w").write(text)
            r = check(d, os.path.join(d, "json"))
            assert (r.returncode == 0) == registered and "pending" not in r.stderr, (text, r.stderr)
            assert registered or "CMakeLists.txt but reg.txt lacks" in r.stderr, (text, r.stderr)
        saved = open(cmakelists).read()
        os.remove(cmakelists)
        open(os.path.join(d, "reg.txt"), "w").write("%s\n" % line)
        r = check(d, os.path.join(d, "json"))
        assert r.returncode == 1 and "missing src/private-frameworks/Synth/CMakeLists.txt" in r.stderr, r.stderr
        open(os.path.join(d, "reg.txt"), "w").write("# x\n")
        r = check(d, os.path.join(d, "json"))
        assert r.returncode == 0 and "pending Synth" in r.stderr, r.stderr
        open(cmakelists, "w").write(saved)

        # without its json the generated library is reported, registered or not
        jsonl = os.path.join(d, "json", "Synth.jsonl")
        os.rename(jsonl, jsonl + ".away")
        for text in ("%s\n" % line, ""):
            open(os.path.join(d, "reg.txt"), "w").write(text)
            r = check(d, os.path.join(d, "json"))
            assert r.returncode == 1 and "src/private-frameworks/Synth is generated, but no jsonl" in r.stderr, r.stderr
        os.rename(jsonl + ".away", jsonl)

        # a truncated json (a chunk of a large library) is pending until its sources are complete and registered
        path = os.path.join(d, "json", "Synth.jsonl")
        lines = open(path).read().splitlines(True)
        assert len(lines) > 3 and json.loads(lines[0])["name"] == "Synth", lines
        open(path, "w").write("".join(lines[:3]))
        os.remove(cmakelists)
        r = check(d, os.path.join(d, "json"))
        assert r.returncode == 0 and "pending Synth" in r.stderr, r.stderr
        open(os.path.join(d, "reg.txt"), "w").write("%s\n" % line)
        r = check(d, os.path.join(d, "json"))
        assert r.returncode == 1 and "differs" in r.stderr, r.stderr
        open(path, "w").write("".join(lines))
        open(cmakelists, "w").write(saved)
        assert check(d, os.path.join(d, "json")).returncode == 0

        # the json is read strictly and must be in canonical form: what dump_json writes, byte for byte
        good = "".join(lines)
        for bad, why in (("", "empty"), (good + "\n", "not JSON"), (good.replace("\n", "\n\n", 1), "not JSON"),
                         (good.splitlines()[0] + '\n["f"]\n', "has 1 fields"), (good + '["c", "A", null]\n', "has 3 fields"),
                         (good + '["q", "x"]\n', "not a stubgen line"), (good + "{\n", "not JSON"),
                         ("[]\n", "not a stubgen header"), (good.rstrip("\n"), "canonical"),
                         (good.replace('["f", "_a"]', '["f",  "_a"]'), "canonical"),
                         (good.replace('"name": "Synth"', '"name":"Synth"'), "canonical")):
            open(path, "w").write(bad)
            r = check(d, os.path.join(d, "json"))
            assert r.returncode in (1, 2) and why in r.stderr, (why, r.returncode, r.stderr)
            try:
                stubgen.load_json(path)
            except Fail:
                assert why != "canonical"
            except Exception as e:
                raise AssertionError((why, repr(e)))
            else:
                assert why == "canonical", why
        open(path, "w").write(good)
        assert check(d, os.path.join(d, "json")).returncode == 0

    reexport_check()

    j["out_dir"] = "o"
    files = emit.generate(j)
    assert '__attribute__((weak)) DARLING_STUB_FUNCTION(stub_f0001, "_w", "")' in files["o/src/Functions.c"]
    assert '\nDARLING_STUB_FUNCTION(stub_f0000' in files["o/src/Functions.c"]
    assert '__attribute__((weak)) void *stub_p0000' in files["o/src/Data.c"]
    assert "const CFStringRef stub_s0000" in files["o/src/Data.c"] and "weak)) const" not in files["o/src/Data.c"]

    data = files["o/src/Data.c"]
    assert 'const double stub_n0000 __asm__("_SVersionNumber") = 0;' in data, data
    assert 'const unsigned char stub_v0000[] __asm__("_SVersionString") = "";' in data, data
    assert '"SVersionNumber",' in emit.presence_source(j) and '"SVersionString",' in emit.presence_source(j)
    del j["version_numbers"], j["version_strings"]  # jsons written before the rule still generate
    assert "stub_n0000" not in emit.generate(j)["o/src/Data.c"]

    j["zero_blobs"] = ["_$s1x1yVMn"]
    blob = emit.generate(j)["o/src/Data.c"]
    assert 'unsigned char stub_z0000[64] __asm__("_$s1x1yVMn") __attribute__((aligned(16))) = {0};' in blob, blob
    j["swift_argspecs"] = [["_w", "id"]]
    funcs = emit.generate(j)["o/src/Functions.c"]
    assert 'DARLING_STUB_FUNCTION(stub_f0001, "_w", "id")' in funcs and 'stub_f0000, "_a", "")' in funcs, funcs

    # Swift metadata accessors return metadata where the header asks for it; imported and other names do not
    names = ["_$s1x1CCMa", "_$s1x1SVMa", "_$s1x1EOMa", "_$sSo8NSStringCMa", "_$sSC3FooLeVMa", "_$s1x1PMa", "_$s1x1fCMaTm",
             "_xCMa", "_$sSo3FooC1xE1SVMa"]
    typed = dict(j, functions=names, weak=["_$s1x1SVMa"], swift_argspecs=[])
    assert "SWIFT_TYPE" not in emit.generate(typed)["o/src/Functions.c"]
    funcs = emit.generate(dict(typed, swift_types=True))["o/src/Functions.c"]
    assert [l for l in funcs.splitlines() if "SWIFT_TYPE" in l] == [
        'DARLING_STUB_SWIFT_TYPE(stub_f0000, "_$s1x1CCMa", DARLING_STUB_SWIFT_CLASS)',
        '__attribute__((weak)) DARLING_STUB_SWIFT_TYPE(stub_f0001, "_$s1x1SVMa", DARLING_STUB_SWIFT_STRUCT)',
        'DARLING_STUB_SWIFT_TYPE(stub_f0002, "_$s1x1EOMa", DARLING_STUB_SWIFT_ENUM)',
        'DARLING_STUB_SWIFT_TYPE(stub_f0008, "_$sSo3FooC1xE1SVMa", DARLING_STUB_SWIFT_STRUCT)'], funcs
    assert funcs.count("DARLING_STUB_FUNCTION(") == len(names) - 4, funcs

    # descriptors where the header asks for them; imported and other names stay zero data
    blobs = ["_$s1x1PMp", "_$s1x1CCMn", "_$s1x1SVMn", "_$s1x1EOMn", "_$s1x1GVMn", "_$sSo9NSCopyingMp", "_$sSo3FooVMn",
             "_$sSo3FooC1xE1SVMn", "_$s1x1CCMm", "__ZTV1x"]
    described = dict(j, zero_blobs=blobs, functions=["_$s1x1CCMa", "_$s1x1SVMa", "_$s1x1EOMa", "_$s1x1PMa"],
                     weak=["_$s1x1SVMn"], swift_argspecs=[], classes=[], arch_only=[["_$s1x1EOMa", "arm64"]])
    plain = emit.generate(described)["o/src/Data.c"]
    assert "DESCRIPTOR" not in plain and "darling-stubs.h" not in plain, plain
    files = emit.generate(dict(described, swift_descriptors=True))

    def lines(name):
        return [l for l in files[name].splitlines() if "DESCRIPTOR" in l or "weak_definition" in l]

    # beside the accessor where there is one: x86_64 Mach-O cannot subtract from an undefined symbol
    assert lines("o/src/Functions.c") == [
        'DARLING_STUB_SWIFT_CLASS_DESCRIPTOR("$s1x1CCMn", "\\"_$s1x1CCMa\\" - .")',
        '__asm__(".weak_definition \\"_$s1x1SVMn\\"");',
        'DARLING_STUB_SWIFT_DESCRIPTOR("$s1x1SVMn", 0x51, "\\"_$s1x1SVMa\\" - .")'], files["o/src/Functions.c"]
    data = files["o/src/Data.c"]
    assert lines("o/src/Data.c") == [
        'DARLING_STUB_SWIFT_DESCRIPTOR("$s1x1PMp", 0x10043, "0")',
        'DARLING_STUB_SWIFT_DESCRIPTOR("$s1x1EOMn", 0x52, "0")',  # its accessor is arm64 only
        'DARLING_STUB_SWIFT_DESCRIPTOR("$s1x1GVMn", 0x51, "0")',  # no accessor
        'DARLING_STUB_SWIFT_DESCRIPTOR("$sSo3FooC1xE1SVMn", 0x51, "0")'], data
    assert "#include <darling-stubs.h>" in data, data
    assert [b for b in blobs if '__asm__("%s")' % b in data] == ["_$sSo9NSCopyingMp", "_$sSo3FooVMn", "_$s1x1CCMm", "__ZTV1x"], data

    # an accessor that aborts is no access function: a type lookup must not end the process
    for how in ({"aborting": ["_$s1x1CCMa"]}, {"on_call": "abort"}):
        files = emit.generate(dict(described, swift_descriptors=True, **how))
        assert 'DARLING_STUB_SWIFT_CLASS_DESCRIPTOR("$s1x1CCMn", "0")' in files["o/src/Data.c"], files["o/src/Data.c"]

    # a protocol is class-bound when it inherits Actor or DistributedActor, directly or through one of the library
    flags = {"_$s1x1AMp": "0x43", "_$s1x1BMp": "0x10043", "_$s14XPCDistributed9XPCSystemC32RestrictedAccessDistributedActorMp": "0x43",
             "_$s26AccessibilitySharedSupport0A13ActionHandlerMp": "0x43",
             "_$s26AccessibilitySharedSupport0A18ActionAsyncHandlerMp": "0x43",
             "_$s26AccessibilitySharedSupport0A14ResolvedActionMp": "0x10043"}
    conformances = ["_$s1x1APScATb", "_$s1x1BPSHTb",
                    "_$s14XPCDistributed9XPCSystemC32RestrictedAccessDistributedActorP0E00eF0Tb",
                    "_$s26AccessibilitySharedSupport0A13ActionHandlerPScATb",
                    "_$s26AccessibilitySharedSupport0A18ActionAsyncHandlerPAA0adF0Tb",
                    "_$s26AccessibilitySharedSupport0A14ResolvedActionPSHTb"]
    data = emit.generate(dict(described, zero_blobs=list(flags) + conformances, swift_descriptors=True))["o/src/Data.c"]
    got = {"_" + n: f for n, f in re.findall(r'SWIFT_DESCRIPTOR\("([^"]+)", (\w+),', data)}
    assert got == flags, got

    # synchronous untyped throws: the function's own K, not that of a closure, a typed or async one, or inside a name
    throwing = ["_$s1x1fyyKF", "_$s1x1CCACyKcfC", "_$s1x1CCACyKcfc", "_$s1x1CC1f1aSiSS_tKFZ", "_$s1x1CC1fyyKFTj",
                "_$s1x1fyyxKlF", "_$s1x1f1gyyyKXE_tKF", "_$s1x1SV1fSayxGyKSkRd__7ElementQyd__AHRSlF",
                "_$s1x0A11MaintenanceV05ratedB0yyKF",
                "_$s1x10_verifySHAyyKF", "_$s1x7_loadCAyS2iKF", "_$s1x1SV1g_ACyxGqd___qd__yKXEtKcSHRd__lufC", "_$s1x1fyySi_A3_tKF",
                "_$s1x2q6yyx_q_q0_q1_q2_q3_tKr4_lF",
                "_$s10Foundation4DataV4VDAFE3xoryA2CKF", "_$s12PoirotSQLite0B9StatementV7executeyyKF",
                "_$s9PromptKit0A0V9ComponentV5ValueO10CustomDataV5value4typexxm_tKAA0acdeF11ConvertibleRzlF",
                "_$s8Dendrite19SegmentedDataRegionV4from5tupleACx_q_q0_q1_t_tKAA0C13RepresentableRzAaFR_AaFR0_AaFR1_r2_lFZ"]
    other = ["_$s1x1fyyF", "_$s1x1fyyyKcF", "_$s1x1fyyKcyF", "_$s1x1fyyyKXEF", "_$s1x1CCyACyyKccfC", "_$s1x1CCACyxGyxKctcs8SendableRzlufC", "_$s1x1fyyYaKF",
             "_$s1x1fyyYaYbKF", "_$s1x1fyys5NeverOYKF", "_$s1x1fSiAKF", "_$s1x1fyySKF", "_$s1x1fySi1KVF",
             "_$s1x1f1gyxyKXE_t7ElementRtzlF", "_$s1x1CC1pyyKcvg", "_$s1x1CCACyKcfCTq", "_$s1x0A11MaintenanceV05ratedK0yyF",
             "_$s1x5_isOKyyxlF", "_$s1x1fyySiyXKF",
             "__Z1KF"]
    assert [n for n in throwing + other if swiftkind.throws(n)] == throwing, [n for n in throwing + other if swiftkind.throws(n)]
    thrown = dict(j, functions=["_$s1x1fyyKF", "_$s1x1fyyF"], weak=[], swift_argspecs=[["_$s1x1fyyKF", "i"]], classes=[])
    assert "SWIFT_THROWS" not in emit.generate(thrown)["o/src/Functions.c"]
    funcs = emit.generate(dict(thrown, swift_throws=True))["o/src/Functions.c"]
    assert 'DARLING_STUB_SWIFT_THROWS(stub_f0000, "_$s1x1fyyKF", "i")' in funcs, funcs
    assert 'DARLING_STUB_FUNCTION(stub_f0001, "_$s1x1fyyF", "")' in funcs, funcs
    assert "SWIFT_THROWS" not in emit.generate(dict(thrown, swift_throws=True, on_call="abort"))["o/src/Functions.c"]

    # a superclass of the same framework comes first, whatever the name order; the rest keeps its order
    j["classes"] = [cls("A", "C"), cls("B", "NSObject"), cls("C", "B", ["x"]), cls("D", "A")]
    src = emit.generate(j)["o/src/Classes.m"]
    order = [src.index("@interface " + n) for n in "BCAD"]
    assert order == sorted(order), src
    assert "@interface D : A" in src and "@interface C : B {\n\tid x;\n}" in src
    for bad, why in (([cls("A", "B"), cls("B", "A")], "cycle"), ([cls("A", None)], "root class")):
        j["classes"] = bad
        try:
            emit.generate(j)
        except Fail as e:
            assert why in str(e), e
        else:
            raise AssertionError(why)
    print("PASS")


main()
