#!/usr/bin/env python3
# SPDX-License-Identifier: GPL-3.0-only
# Copyright (C) 2026 Darling Developers
"""stubgen ingest: .tbd reading, symbol kinds, the G-17 kinds TSV and what must fail loudly. Exit 77 without PyYAML."""
import contextlib
import io
import json
import os
import re
import shutil
import subprocess
import sys
import tempfile

try:
    import yaml  # noqa: F401
except ImportError:
    sys.exit(77)

root = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
sys.dont_write_bytecode = True
sys.path.insert(0, os.path.join(root, "tools", "stubgen"))
import classify  # noqa: E402
import emit  # noqa: E402
import stubgen  # noqa: E402
from tbd import Fail  # noqa: E402

TBD = """--- !tapi-tbd
tbd-version:     4
targets:         [ x86_64-macos, arm64-macos ]
install-name:    '/System/Library/PrivateFrameworks/Synth.framework/Versions/A/Synth'
current-version: 12.5
compatibility-version: 1
exports:
  - targets:         [ x86_64-macos, arm64-macos ]
    symbols:         [ _synthFunction, '$ld$hide$os10.5$_synthFunction', '$ld$previous$/x$1$1.0$$_kSynthKey', _kSynthKey, _kSynthFlag ]
    weak-symbols:    [ _synthWeak ]
    objc-classes:    [ Foo, Bar, Baz, Qux, Quux, Lost ]
%s...
"""
HEAD = "# probe: G-17\n# columns: library\ttbd_name\tkind\tsuperclass\tother_image\tdocument\n"
LIBS = "# columns: library\tpath\tstate\tnames\n"


def tbd_ingest(extra="", kinds=None, libs="Synth.dylib\t/x\tcomplete\t9\n", text=TBD):
    with tempfile.TemporaryDirectory() as d:
        stem = re.search(r"install-name:\s*'?([^'\n]+)", text)[1].rsplit("/", 1)[1].removesuffix(".dylib")
        path = os.path.join(d, stem + ".tbd")
        open(path, "w").write(text % extra if "%s" in text else text)
        if kinds:
            open(os.path.join(d, "k.tsv"), "w").write(kinds)
            if libs is not None:
                open(os.path.join(d, "k.libs.tsv"), "w").write(LIBS + libs)
        return stubgen.ingest(path, None if kinds is None else os.path.join(d, "k.tsv"))


def fails(want, *args, **kw):
    try:
        tbd_ingest(*args, **kw)
    except Fail as e:
        assert want in str(e), e
        return
    raise AssertionError("no failure for " + want)


FAKE_DEMANGLE = """#!/bin/sh
while read -r l; do
	case "$l" in
	*yySi_SdtF) echo "Synth.f(Swift.Int, Swift.Double) -> ()" ;;
	*) echo "$l" ;;
	esac
done
"""
SWIFT = "_$s5Synth1fyySi_SdtF, _$s5Synth3FooVMn, _$s5Synth1fyySi_SdtFTu, _$s5Synth1fyySi_SdtFTQ0_"


def swift_ingest(demangler, json_dir=None, names=SWIFT, text=None):
    """ingest with PATH holding only a swift-demangle stub (or nothing)."""
    with tempfile.TemporaryDirectory() as bindir, tempfile.TemporaryDirectory() as d:
        if demangler:
            exe = os.path.join(bindir, "swift-demangle")
            open(exe, "w").write(FAKE_DEMANGLE)
            os.chmod(exe, 0o755)
        path = os.path.join(d, "Synth.tbd")
        open(path, "w").write(text or (TBD % "").replace("_kSynthKey,", names + ","))
        saved, os.environ["PATH"] = os.environ["PATH"], bindir
        try:
            return stubgen.ingest(path, None, json_dir)
        finally:
            os.environ["PATH"] = saved


def reexport_case():
    """The first document is emitted and re-exports the committed library that installs at the listed path."""
    both = "targets: [ x86_64-macos, arm64-macos ]"
    inner = ("--- !tapi-tbd\ntbd-version: 4\n%s\ninstall-name: /usr/lib/libInner.dylib\n"
             "exports:\n  - %s\n    symbols: [ _inner ]\n" % (both, both))
    outer = (TBD % "").replace("exports:", "reexported-libraries:\n  - %s\n    libraries: [ /usr/lib/libInner.dylib ]\nexports:"
                               % both)
    with tempfile.TemporaryDirectory() as d:
        def ingest(name, text):
            path = os.path.join(d, name + ".tbd")
            open(path, "w").write(text)
            return stubgen.ingest(path, None, d)

        def refused(want, text):
            try:
                ingest("Synth", text)
            except Fail as e:
                assert want in str(e), e
            else:
                raise AssertionError("no failure for " + want)

        refused("no committed json installs /usr/lib/libInner.dylib", outer + inner)
        dep = stubgen.dump_json(ingest("libInner", inner))
        open(os.path.join(d, "libInner.jsonl"), "w").write(dep)
        j = ingest("Synth", outer + inner)
        assert j["reexport_libs"] == [["/usr/lib/libInner.dylib", "Inner", "src/libInner"]] and "_inner" not in j["functions"], j
        cmake = emit.generate(j)["src/private-frameworks/Synth/CMakeLists.txt"]
        assert "\nreexport(Synth Inner ${CMAKE_CURRENT_BINARY_DIR}/../../libInner/libInner.dylib)\n" in cmake, cmake
        refused("has no document", outer)
        refused("nothing re-exports the document of /usr/lib/libInner.dylib", (TBD % "") + inner)
        refused("no install-name of its own", outer + inner + inner)
        refused("on one architecture", outer.replace("%s\n    libraries" % both, "targets: [ arm64-macos ]\n    libraries")
                + inner)
        refused("an empty document", outer + inner + "---\n")
        refused("not Synth", inner)
        # a library re-exported in turn needs its path on the outer link, the direct one does not
        mid = outer.replace("Synth.framework/Versions/A/Synth", "Mid.framework/Versions/A/Mid")
        dep = stubgen.dump_json(ingest("Mid", mid + inner))
        open(os.path.join(d, "Mid.jsonl"), "w").write(dep)
        pfw = "/System/Library/PrivateFrameworks/Mid.framework/Versions/A/Mid"
        top = outer.replace("/usr/lib/libInner.dylib ]", "%s ]" % pfw)
        text = top + mid.split("...\n")[0] + inner
        j = ingest("Synth", text)
        assert j["reexport_indirect"] == [["/usr/lib/libInner.dylib", "src/libInner"]], j
        cmake = emit.generate(j)["src/private-frameworks/Synth/CMakeLists.txt"]
        assert cmake.count("-dylib_file") == 1 and ('set_property(TARGET Synth APPEND_STRING PROPERTY LINK_FLAGS " \\"-Wl,'
            '-dylib_file,/usr/lib/libInner.dylib:${CMAKE_BINARY_DIR}/src/libInner/libInner.dylib\\" ")\n') in cmake, cmake
        os.remove(os.path.join(d, "libInner.jsonl"))
        try:
            ingest("Synth", text)
        except Fail as e:
            assert "no committed json installs /usr/lib/libInner.dylib" in str(e), e
        else:
            raise AssertionError("no failure for a missing indirect json")


def main():
    j = tbd_ingest()
    assert j["current_version"] == "12.5" and j["compat_version"] == "1", j  # versions stay strings
    assert j["functions"] == ["_synthFunction", "_synthWeak"] and j["weak"] == ["_synthWeak"]
    assert j["strings"] == ["_kSynthFlag", "_kSynthKey"] and j["doubtful"] == ["_kSynthFlag"], j
    assert j["ld_directives_dropped"] == 2 and j["probe"] == {}
    assert [c["superclass"] for c in j["classes"]] == ["NSObject"] * 6

    j = tbd_ingest(text=TBD.replace("_kSynthKey,", "_SynthVersionNumber, _SynthVersionString, _AMSupportGetLibraryVersionString,"))
    assert j["version_numbers"] == ["_SynthVersionNumber"] and j["version_strings"] == ["_SynthVersionString"], j
    assert "_SynthVersionNumber" not in j["functions"] + j["pointers"] + j["strings"], j
    assert "_AMSupportGetLibraryVersionString" in j["functions"], j

    # Swift names: async pointer records are pointer data, other data is a 64-byte blob, functions (and resume parts) keep an argspec
    j = swift_ingest(True)
    assert j["pointers"] == ["_$s5Synth1fyySi_SdtFTu"] and j["zero_blobs"] == ["_$s5Synth3FooVMn"], j
    assert j["swift_argspecs"] == [["_$s5Synth1fyySi_SdtF", "id"], ["_$s5Synth1fyySi_SdtFTQ0_", ""]], j
    text = stubgen.dump_json(j)
    assert '["z", "_$s5Synth3FooVMn"]' in text and '["a", "_$s5Synth1fyySi_SdtF", "id"]' in text, text
    assert swift_ingest(True, names="_synthFunction")["swift_argspecs"] == []
    # a new library gets typed metadata accessors and descriptors, a committed one keeps what its header says
    for key in ("swift_types", "swift_descriptors"):
        assert j[key] is True and '"%s": true' % key in text, text
        for committed, want in ((j, True), ({k: v for k, v in j.items() if k != key}, None)):
            with tempfile.TemporaryDirectory() as jd:
                open(os.path.join(jd, "Synth.jsonl"), "w").write(stubgen.dump_json(committed))
                assert swift_ingest(True, jd).get(key) is want
    # without swift-demangle the committed json must already carry every argspec
    with tempfile.TemporaryDirectory() as jd:
        open(os.path.join(jd, "Synth.jsonl"), "w").write(stubgen.dump_json(j))
        assert swift_ingest(False, jd)["swift_argspecs"] == j["swift_argspecs"]
        try:
            swift_ingest(False, jd, names=SWIFT + ", _$s5Synth1gyyF")
        except Fail as e:
            assert "swift-demangle is not on PATH" in str(e) and "_$s5Synth1gyyF" in str(e), e
        else:
            raise AssertionError("no failure for a Swift name without an argspec")
    try:
        swift_ingest(False)
    except Fail as e:
        assert "swift-demangle is not on PATH" in str(e), e
    else:
        raise AssertionError("no failure without swift-demangle")
    assert classify.classify("_$s5Synth1fyyF", "Synth") == ("func", False) and classify.classify("$S5Synth3FooVMn", "Synth") == ("blob", False)
    try:
        classify.classify("_$s3Mod1xXX", "Synth")
    except Fail as e:
        assert "swiftkind cannot place" in str(e), e
    else:
        raise AssertionError("an unknown Swift kind passed")

    # Itanium C++: the data special-names and a variable's nested name are blobs, thunks and functions stay functions
    data = ["__ZTV1A", "__ZTT1A", "__ZTI1A", "__ZTS1A", "__ZTC1A0_1B", "__ZTAXtl1AEE", "__ZGVN1A1xE", "__ZGRN1A1rE_",
            "__ZN1A1xE", "__ZNSt3__17nulloptE", "__ZN3Key4MaskE",
            # template arguments, variable templates and ABI tags
            "__ZN1AIiE1xE", "__ZN5boost6system6detail17system_cat_holderIvE8instanceE", "__Z2vtIiE", "__ZN2ns2vtIPKcEE",
            "__ZN1AIN1B1CINS_1DELj4EEEJifEE1xE", "__ZN1AIFvRKS0_EA4_S_E1xE", "__ZNSt3__15ctypeIcE2idE",
            "__ZN3Tag2tgB5cxx11E", "__Z3tagB5cxx11",
            "__ZNSt3__112basic_stringIDsNS_11char_traitsIDsEENS_9allocatorIDsEEE4nposE"]
    code = ["__ZThn8_N1A1fEv", "__ZTv0_n24_N1A1fEv", "__ZTch0_h8_N1A1fEv", "__ZTWN1A1tE", "__ZTHN1A1tE", "__ZN1A1fEv",
            "__ZN1A1fENS_1BE", "__ZN1AC1Ev", "__ZNK1A1xE", "__ZN1A9xE", "__Z3fooi", "__Z1f1A", "__Z1fIiEvv",
            "__ZN1A1fIiEEvv", "__ZN1AC1ENS_1BE", "__ZN1AcvNS_1BEEv", "__ZN1AplERKS_", "__ZNK1AcvN1B1CEEv",
            "__ZN1AIiE1fB5cxx11Ev", "__ZplRK1AS1_",
            "__ZN1AIZ1fvE1BE1gEv"]
    for name in data:
        assert classify.classify(name, "Synth") == ("blob", False), name
    for name in code:
        assert classify.classify(name, "Synth") == ("func", False), name
    # not scanned (a local name, an expression, an enum literal as argument): a function, and listed if it can be a variable
    for name in ("__ZZ1fvE1x", "__ZN1AIZ1fvE1BE1xE", "__ZN1AIXadL_Z1yEEE1xE", "__ZN1AILNS_1EE0EE1xE"):
        assert classify.classify(name, "Synth") == ("func", True), name
    # a guard makes its variable data, whatever the variable's own name shows
    j = tbd_ingest(text=TBD.replace("_kSynthKey,", "__ZGVZ1fvE1x, __ZZ1fvE1x, __ZZ1fvE1y, __ZTI1A, __ZN1A1fEv,"))
    assert j["zero_blobs"] == ["__ZGVZ1fvE1x", "__ZTI1A", "__ZZ1fvE1x"] and j["doubtful"] == ["__ZZ1fvE1y", "_kSynthFlag"], j
    assert "__ZN1A1fEv" in j["functions"] and "__ZZ1fvE1y" in j["functions"], j
    data = emit.generate(j)["src/private-frameworks/Synth/src/Data.c"]
    assert "// C++ vtables" in data and "// Swift data" not in data and "// C tables" not in data, data
    assert re.search(r'stub_z\d+\[64\] __asm__\("__ZTI1A"\)', data), data
    # probed C++ data is a blob, not a pointer, so that the guard rule cannot leave it at 8 bytes
    names = ["__ZGVZ1fvE1x", "__ZZ1fvE1x", "__ZZ1fvE1y"]
    j = tbd_ingest(text=TBD.replace("_kSynthKey,", ", ".join(names) + ","),
                   kinds=HEAD + "".join("Synth.dylib\t%s\tdata-rw\t\t\t\n" % n for n in names))
    assert j["zero_blobs"] == names and j["pointers"] == [], j
    # weak C++ names are dropped, listed and counted, also when one architecture has them; weak C and Swift are emitted
    weak = """  - targets:         [ x86_64-macos ]
    weak-symbols:    [ __ZTI1W, __ZN1W1fEv, _x86Weak, '_$s5Synth3FooVMn' ]
"""
    j = tbd_ingest(text=(TBD % weak).replace("_synthWeak", "_synthWeak, __ZTS1W"))
    assert j["weak_cxx"] == ["__ZN1W1fEv", "__ZTI1W", "__ZTS1W"] and j["weak_cxx_dropped"] == 3, j
    assert j["weak"] == ["_$s5Synth3FooVMn", "_synthWeak", "_x86Weak"] and '["x", "__ZTI1W"]' in stubgen.dump_json(j), j
    out = [emit.presence_source(j), *emit.generate(j).values()]
    assert not any("ZTI1W" in t or "ZTS1W" in t or "N1W1f" in t for t in out) and all(a != "__ZTI1W" for a, _ in j["arch_only"])
    assert "weak_cxx_dropped" not in tbd_ingest()
    both = """  - targets:         [ x86_64-macos ]
    weak-symbols:    [ __ZTI1W ]
  - targets:         [ arm64-macos ]
    symbols:         [ __ZTI1W ]
"""
    j = tbd_ingest(text=TBD % both)
    assert j["weak_cxx"] == j["zero_blobs"] == ["__ZTI1W"] and ["__ZTI1W", "arm64"] in j["arch_only"], j
    with tempfile.TemporaryDirectory() as d:
        path = os.path.join(d, "Synth.jsonl")

        def load(j):
            open(path, "w").write(stubgen.dump_json(j))
            return stubgen.load_json(path)

        assert load(j)["weak_cxx"] == ["__ZTI1W"]
        for want, bad in (("other than a C++", dict(j, weak_cxx=["_foo"])),
                          ("two x lines", dict(j, weak_cxx=j["weak_cxx"] * 2, weak_cxx_dropped=2)),
                          ("number of x lines", dict(j, weak_cxx_dropped=2)),
                          ("also emitted", dict(j, arch_only=[])),
                          ("names no symbol", dict(j, zero_blobs=[]))):
            try:
                load(bad)
            except Fail as e:
                assert want in str(e), e
            else:
                raise AssertionError("no failure for " + want)

    j = tbd_ingest(extra="    thread-local-symbols: [ _tls ]\n")
    assert j["thread_locals"] == ["_tls"] and "_tls" not in j["functions"] and '["t", "_tls"]' in stubgen.dump_json(j), j
    assert '__thread void *stub_t0000 __asm__("_tls") = NULL;' in emit.generate(j)["src/private-frameworks/Synth/src/Data.c"]
    assert '"tls",' in emit.presence_source(j)
    armonly = "  - targets: [ arm64-macos ]\n    %s\n"
    j = tbd_ingest(extra=armonly % "thread-local-symbols: [ _tls ]")
    assert ["_tls", "arm64"] in j["arch_only"], j
    fails("limited differently", extra=armonly % "objc-eh-types: [ Foo ]")
    try:
        emit.generate(dict(tbd_ingest(), classes=[], eh_types=["Foo"]))
    except Fail as e:
        assert "names no class" in str(e), e
    else:
        raise AssertionError("no failure for an EH type without classes")
    j = tbd_ingest(extra="    objc-eh-types: [ Foo ]\n")
    m = emit.generate(j)["src/private-frameworks/Synth/src/Classes.m"]
    assert j["eh_types"] == ["Foo"] and "__attribute__((objc_exception))\n@interface Foo :" in m, m
    assert m.count("objc_exception") == 1 and '"OBJC_EHTYPE_$_Foo",' in emit.presence_source(j)
    assert '["e", "Foo"]' in stubgen.dump_json(j)
    fails("classes not listed", extra="    objc-eh-types: [ Nope ]\n")
    fails("thread-local and listed twice", extra="    thread-local-symbols: [ _synthFunction ]\n")
    # a class or metaclass listed as a plain symbol is the whole class
    for prefix in ("_OBJC_CLASS_$_", "_OBJC_METACLASS_$_"):
        j = tbd_ingest(text=TBD.replace("[ _synthFunction,", "[ _synthFunction, '%sLone'," % prefix) % "")
        assert {"name": "Lone", "superclass": "NSObject", "ivars": []} in j["classes"], j["classes"]
    j = tbd_ingest(extra="  - targets: [ arm64-macos ]\n    symbols: [ '_OBJC_CLASS_$_Lone' ]\n")
    assert ["_OBJC_CLASS_$_Lone", "arm64"] in j["arch_only"], j["arch_only"]
    fails("classes listed twice", text=TBD.replace("[ _synthFunction,", "[ _synthFunction, '_OBJC_CLASS_$_Foo',"))
    fails("special symbol", text=TBD.replace("[ _synthFunction,", "[ _synthFunction, '_OBJC_IVAR_$_Foo.x',"))
    fails("unsupported YAML tag", text=TBD.replace("!tapi-tbd", "!tapi-tbd-v3"))
    reexport_case()
    fails("tbd-version 3", text=TBD.replace("version:     4", "version:     3"))

    # <Framework>VersionNumber is a zero double, <Framework>VersionString an empty char array; a name merely ending
    # in Version, or another library's stamp, is a function
    assert classify.classify("_SynthVersionNumber", "Synth") == ("vnum", False)
    for name in ("_DERAlgorithmIdItemSpecs", "_DERNumAlgorithmIdItemSpecs", "_SYNTH_ROOT_CA_CERTIFICATE",
                 "_SYNTH_ROOT_CA_CERTIFICATE_SIZE", "_SynthG1Rsa4kSha384IM4C", "_SynthG1Rsa4kSha384IM4C_len"):
        assert classify.classify(name, "Synth") == ("blob", False), name
    for name in ("_SYNTH_ROOT_CA_CERTIFICATE_X1_SIZE", "_synth_pubkey_pad1"):
        assert classify.classify(name, "Synth") == ("blob", False), name
    for name in ("_BMSynthColumn", "_BMSynthIdentifier", "_IDSVCPropertySynth", "_SynthMachServiceName"):
        assert classify.classify(name, "Synth") == ("ptr", False), name
    for name in ("_BMSynthSQLColumn", "_BMSynthForStreamIdentifier", "_SynthGetIdentifier", "_DERDecodeItem", "_DERImg4DecodeCertificate", "_Img4DecodeSynthG1Rsa4kSha384IM4C", "_SynthCopyItemSpecs"):
        assert classify.classify(name, "Synth") == ("func", False), name
    assert classify.classify("_kImg4DecodeSynthG1Rsa4kSha384IM4C", "Synth") == ("string", True)
    assert classify.classify("_kSynthMachServiceName", "Synth") == ("string", False)
    assert classify.classify("_SynthVersionString", "Synth") == ("vstr", False)
    assert classify.classify("_HIDVersionNumber", "HID") == ("vnum", False)
    assert classify.classify("_SWSystemWakeVersionString", "SystemWake") == ("vstr", False)
    assert classify.classify("_CHSUnknownSDKVersionString", "ChronoServices") == ("func", False)
    assert classify.classify("_AMSupportGetLibraryVersionString", "HID") == ("func", False)
    assert classify.classify("_AMSupportGetLibraryVersionString", "AMSupport") == ("func", False)
    assert classify.classify("_HIDVersionNumber", "Synth")[0] == "func"
    assert classify.classify("_fooVersionNumber", "Foo")[0] == "func" and classify.classify("_FooVersion", "Foo") == ("func", True)
    assert classify.classify("_kFooKey", "Foo") == ("string", False) and classify.classify("_gFoo", "Foo") == ("ptr", False)
    assert classify.classify("_FooSetKey", "Foo")[0] == "func" and classify.classify("_FooFlag", "Foo") == ("func", True)
    # a leading verb makes a name ending in Key a function, doubtful (AMFI's Copy...SigningKey); data names stay data
    assert classify.classify("_AMFICopySwiftPlaygroundsSigningKey", "AMFI") == ("func", True)
    assert classify.classify("_CopySigningKey", "Foo") == ("func", True) and classify.classify("_FOOGetSigningKey", "Foo") == ("func", True)
    assert classify.classify("_FOOCopyContextKey", "Foo") == ("func", True) and classify.classify("_FooSigningKey", "Foo") == ("string", False)
    assert classify.classify("_SMCopyEngineFileCopierErrorDomain", "Foo") == ("string", False)
    assert classify.classify("_GKSetMatchRequestRecipientsNotification", "Foo") == ("string", False)
    assert classify.classify("_ioSetBoolPropertyWithNotification", "Foo") == ("func", False)
    assert classify.classify("_FooDidPinPairWithDeviceNotification", "Foo") == ("string", False)
    # a verb anywhere in the name makes a function only before a key-kind noun, as a whole word
    for fn in ("_PCSDeleteBoundaryKey", "_PCSIdentityGetPublicKey", "_PCSFPUpdateZoneKey", "_CSFDEUnlockWithPrivateRecoveryKey",
               "_CSFDEStoreKey", "_PCSShareProtectionAddPCSKey", "_PCSIdentityCheckValidPublicKey"):
        assert classify.classify(fn, "Foo") == ("func", True), fn
    # one name per word that needs it: deleting any verb or noun from classify.py fails one of these
    for fn in ("_DERImg4DecodeCertificatePropertiesAndPubKey", "_AMFDRDataLocalCreateFullKey", "_AMFDRDataPutForSysCfgKey",
               "_PCSIdentityCopyExportedPrivateKey", "_PCSKeyCreateWithPCSSPKey", "_PCSFPRemoveMasterKey",
               "_PCSGuitarfishUnwrapKeysUsingWrappingKey", "_PCSFPRollMasterKey", "_PCSIdentityCopyWrappedKey",
               "_PCSServiceIdentityCopyUnwrappedKey"):
        assert classify.classify(fn, "Foo") == ("func", True), fn
    # known false positive: a URL bag key string that the rule reads as a function (a function-emitted string is a crash, so
    # the rule leans to functions)
    assert classify.classify("_AKURLBagKeyDeleteRecoveryKey", "Foo") == ("func", True)
    for data in ("_FooGetterPublicKey", "_FooSettingPublicKey", "_FooStoragePublicKey", "_FooAddressPublicKey",
                 "_kFooDeletePublicKey", "_FooDeleteNotification", "_HMAddRoomRequestKey"):
        assert classify.classify(data, "Foo")[0] != "func", data
    # no pointer is in executable memory: k and g names are constants there, others functions
    assert classify.apply_probe_kind("_kSynthSize", "string", False, "exec-mapped") == ("blob", True)
    assert classify.apply_probe_kind("_gSynthToken", "ptr", False, "exec-mapped") == ("blob", True)
    assert classify.apply_probe_kind("__kSynthMax", "func", False, "exec-mapped") == ("blob", True)
    for name, kind in (("_SynthGetKey", "string"), ("_weak_kSynthKey", "string"), ("_kernelSynthKey", "string"),
                       ("_get_synth_log", "ptr")):
        assert classify.apply_probe_kind(name, kind, False, "exec-mapped") == ("func", True), name
    assert classify.apply_probe_kind("_kSynthSize", "string", False, "data-rw") == ("string", False)
    # other kinds stay: read-only data is mapped with the code
    for kind in ("vnum", "vstr", "blob", "func"):
        assert classify.apply_probe_kind("_x", kind, False, "exec-mapped") == (kind, False), kind
    # a Swift name is what its mangling says, an async pointer record included
    for name in ("_$s5Synth1fyySiYaFTu", "_$S5Synth1fyySiYaFTu"):
        assert classify.apply_probe_kind(name, "ptr", False, "exec-mapped") == ("ptr", False), name
    assert classify.apply_probe_kind("_x", "vnum", True, "exec-mapped") == ("vnum", True)  # a name rule's mark stays

    # kinds: columns are read by name; `.dylib` is dropped from the library name; the superclass cases
    rows = [("Synth.dylib", "_synthFunction", "data-ro", "", "", ""),
            ("Synth.dylib", "_kSynthKey", "data-ro", "", "", ""),
            ("Synth.dylib", "_kSynthFlag", "data-ro", "", "/usr/lib/libother.dylib", "secondary"),
            ("Synth.dylib", "_OBJC_CLASS_$_Foo", "class", "-", "", ""),
            ("Synth.dylib", "_OBJC_CLASS_$_Bar", "class", "Foo", "", ""),
            ("Synth.dylib", "_OBJC_CLASS_$_Baz", "class", "NSProxy", "", ""),
            ("Synth.dylib", "_OBJC_CLASS_$_Qux", "class", "NSView", "", ""),
            ("Synth.dylib", "_OBJC_CLASS_$_Quux", "class", "", "", ""),
            ("Synth.dylib", "_OBJC_CLASS_$_Lost", "missing", "", "", ""),
            ("Other.dylib", "_synthWeak", "missing", "", "", "")]

    def tsv(rows):
        return HEAD + "".join("\t".join(r) + "\n" for r in rows)

    j = tbd_ingest(kinds=tsv(rows))
    p = j["probe"]
    assert j["pointers"] == ["_synthFunction"] and j["strings"] == ["_kSynthFlag", "_kSynthKey"], j
    assert j["doubtful"] == ["_kSynthFlag"], j  # a data-ro hit keeps CFSTR and does not clear doubtful
    assert p["not_judged"] == ["_synthWeak"] and p["missing"] == ["_OBJC_CLASS_$_Lost"] and p["secondary"] == ["_kSynthFlag"], p
    assert p["other_image"] == [["_kSynthFlag", "/usr/lib/libother.dylib"]], p
    assert {c["name"]: c["superclass"] for c in j["classes"]} == {
        "Foo": None, "Bar": "Foo", "Baz": "NSObject", "Qux": "NSObject", "Quux": "NSObject", "Lost": "NSObject"}
    assert p["superclass_fallback"] == [["Baz", "NSProxy"], ["Quux", ""], ["Qux", "NSView"]], p
    r2 = rows[:1] + [("Synth", "_kSynthKey", "data-rw", "", "", ""), ("Synth", "_synthWeak", "missing", "", "", ""),
                     ("Synth", "_kSynthFlag", "exec-mapped", "", "", "")]
    j = tbd_ingest(kinds=tsv(r2))
    assert j["doubtful"] == ["_kSynthFlag"] == j["zero_blobs"] and j["probe"]["missing"] == ["_synthWeak"], j  # writable is normal for a string
    # ingest passes the name on: a Swift async pointer record in executable memory gets no mark
    record = "_$s5Synth1fyySi_SdtFTu"
    j = tbd_ingest(kinds=tsv([("Synth", record, "exec-mapped", "", "", "")]), text=TBD.replace("_kSynthKey,", record + ","))
    assert record in j["pointers"] and record not in j["doubtful"], j
    # state `names`: the rows of the plain names count, and the classes without one stay NSObject and are listed
    j = tbd_ingest(kinds=tsv([("Synth", "_synthFunction", "data-rw", "", "", "")]), libs="Synth\t/x\tnames\t9\n")
    assert j["probe"]["state"] == "names" and "_synthFunction" in j["pointers"], j
    assert {"_OBJC_CLASS_$_" + c["name"] for c in j["classes"]} <= set(j["probe"]["not_judged"]), j
    assert {c["superclass"] for c in j["classes"]} == {"NSObject"}, j
    j = tbd_ingest(kinds=tsv(rows), libs="Synth\t/x\tpartial:rows-not-run\t9\n")
    assert j["probe"]["state"] == "partial:rows-not-run" and j["pointers"] == ["_synthFunction"], j  # seen before the probe stopped
    assert j["probe"]["missing"] == [] and "_OBJC_CLASS_$_Lost" in j["probe"]["not_judged"], j  # a partial probe cannot tell that a name is missing
    j = tbd_ingest(kinds=tsv([("Synth", "_synthWeak", "no-region", "", "", "")]), libs="Synth\t/x\tpartial:rows-not-run\t9\n")
    assert j["probe"]["no_region"] == [], j
    j = tbd_ingest(kinds=tsv([]), libs="Synth\t/x\tpartial:rows-not-run\t9\n")
    assert j["functions"] == ["_synthFunction", "_synthWeak"] and j["probe"]["not_judged"] == [], j
    j = tbd_ingest(kinds=HEAD.replace("library\ttbd_name\tkind", "kind\ttbd_name\tlibrary")
                   + "data-rw\t_synthFunction\tSynth.dylib\t\t\t\n")
    assert j["pointers"] == ["_synthFunction"], j

    fails("thread-local in --kinds", kinds=tsv([("Synth", "_synthFunction", "thread-local", "", "", "")]))
    fails("unknown kind", kinds=tsv([("Synth", "_x", "unknown", "", "", "")]))
    fails("no '# columns:' line", kinds="library\ttbd_name\tkind\n")
    fails("needs this file", kinds=tsv([]), libs=None)
    fails("needs this file", kinds="")  # no kinds file at all
    # the json is JSON Lines (a header, then one symbol or class per line), reads back unchanged, and every prefix parses
    j = tbd_ingest(text=TBD.replace("objc-classes:    [ Foo", "objc-ivars:      [ Foo.x ]\n    objc-classes:    [ Foo"))
    text = stubgen.dump_json(j)
    lines = text.splitlines()
    assert '["f", "_synthFunction"]' in lines and '["c", "Foo", "NSObject", ["x"]]' in lines, text
    assert json.loads(lines[0])["name"] == "Synth" and "functions" not in json.loads(lines[0]), lines[0]
    with tempfile.TemporaryDirectory() as d:
        path = os.path.join(d, "Synth.jsonl")
        open(path, "w").write(text)
        assert stubgen.load_json(path) == j and stubgen.dump_json(stubgen.load_json(path)) == text
        open(path, "w").write("\n".join(lines[:4]) + "\n")
        assert stubgen.load_json(path)["functions"] == ["_synthFunction", "_synthWeak"]
        # ingest writes the .jsonl and gen reads it back
        open(os.path.join(d, "Synth.tbd"), "w").write(TBD % "")
        r = subprocess.run([sys.executable, "-I", os.path.join(root, "tools", "stubgen", "stubgen.py"), "ingest", "--tbd",
                            os.path.join(d, "Synth.tbd"), "--root", d, "--json-dir", d], capture_output=True, text=True)
        assert r.returncode == 0 and stubgen.load_json(os.path.join(d, "Synth.jsonl"))["name"] == "Synth", r

    # a framework whose target or install name another CMake file under src/ defines is refused
    tool = os.path.join(root, "tools", "stubgen", "stubgen.py")
    j = tbd_ingest()
    with tempfile.TemporaryDirectory() as d:
        def cmake(rel, text):
            os.makedirs(os.path.join(d, os.path.dirname(rel)), exist_ok=True)
            open(os.path.join(d, rel), "w").write(text)

        def guard(**kw):
            try:
                stubgen.guard(j, d, d, kw.get("allow", False))
            except Fail as e:
                return str(e)

        # its own out_dir is refused too unless a committed json owns it
        cmake("src/private-frameworks/Synth/CMakeLists.txt", "add_framework(Synth\n)\n")
        assert "no committed json owns it" in guard() and "target Synth already defined" in guard()
        open(os.path.join(d, "Synth.jsonl"), "w").write(stubgen.dump_json(j))
        assert guard() is None
        os.remove(os.path.join(d, "Synth.jsonl"))
        # an existing json of another framework does not own this out_dir
        open(os.path.join(d, "Other.jsonl"), "w").write(stubgen.dump_json(dict(j, out_dir="src/other-owned")))
        assert "no committed json owns it" in guard()
        os.remove(os.path.join(d, "Other.jsonl"))
        shutil.rmtree(os.path.join(d, "src", "private-frameworks"))
        # every definition form is seen, a CMake comment is not
        for form in ("add_darling_static_library", "add_darling_library", "add_darling_object_library",
                     "add_darling_bundle", "add_darling_swift_library", "add_darling_executable", "add_framework",
                     "add_circular", "add_library", "darling_ppc_framework"):
            cmake("src/other/CMakeLists.txt", "%s(Synth\n)\n" % form)
            assert "src/other/CMakeLists.txt" in guard(), form
        cmake("src/other/CMakeLists.txt", "# add_library(Synth)\nadd_library(Synthetic)\nadd_darling_library(Synth)  # x\n")
        assert "target Synth already defined" in guard()
        cmake("src/other/CMakeLists.txt", "# add_library(Synth)\n# set(X \"%s\")\n" % j["install_name"])
        assert guard() is None
        cmake("src/other/CMakeLists.txt", "add_darling_static_library(Synth\n)\n")
        cmake("src/elsewhere/CMakeLists.txt", 'set(DYLIB_INSTALL_NAME "%s")\n' % j["install_name"])
        got = stubgen.foreign_collisions(j, d, d)
        assert len(got) == 2 and any("target Synth" in g for g in got) and any("install name" in g for g in got), got
        assert "src/other/CMakeLists.txt" in guard()
        # unpopulated submodules hide targets: loud unless allowed
        shutil.rmtree(os.path.join(d, "src", "other"))
        shutil.rmtree(os.path.join(d, "src", "elsewhere"))
        open(os.path.join(d, ".gitmodules"), "w").write('[submodule "x"]\n\tpath = src/external/x\n\turl = ../x.git\n'
                                                       '[submodule "y"]\n\tpath = src/external/y\n\turl = ../y.git\n')
        os.makedirs(os.path.join(d, "src", "external", "x"))
        cmake("src/external/y/CMakeLists.txt", "project(y)\n")
        assert stubgen.unpopulated(d) == ["src/external/x"]
        assert "src/external/x" in guard() and "src/external/y" not in guard()
        assert guard(allow=True) is None
    # the real tree: src/MobileKeyBag defines a static target of that name
    mkb = dict(j, name="MobileKeyBag", out_dir="src/private-frameworks/MobileKeyBag")
    assert any("target MobileKeyBag already defined in src/MobileKeyBag" in g
               for g in stubgen.foreign_collisions(mkb, root, os.path.join(root, "tools", "stubgen")))

    def run(*args):
        return subprocess.run([sys.executable, "-I", tool, *args], capture_output=True, text=True)

    def snapshot(top):
        return sorted((os.path.join(dp, n), os.stat(os.path.join(dp, n)).st_mtime_ns)
                      for dp, _, ns in os.walk(top) for n in ns)

    # an out_dir the tree already has, hand-written (src/private-frameworks/CoreSymbolication): ingest and gen fail and write nothing
    with tempfile.TemporaryDirectory() as d:
        before = snapshot(os.path.join(root, "src", "private-frameworks", "CoreSymbolication"))
        assert before
        open(os.path.join(d, "CoreSymbolication.tbd"), "w").write(TBD.replace("Synth", "CoreSymbolication") % "")
        os.makedirs(os.path.join(d, "json"))
        r = run("ingest", "--tbd", os.path.join(d, "CoreSymbolication.tbd"), "--json-dir", os.path.join(d, "json"),
                "--allow-unpopulated")
        assert r.returncode == 2 and "no committed json owns it" in r.stderr, r
        assert os.listdir(os.path.join(d, "json")) == []
        assert snapshot(os.path.join(root, "src", "private-frameworks", "CoreSymbolication")) == before
        # gen from a json of its own: the tree it would write into holds files stubgen does not generate
        cs = tbd_ingest(text=TBD.replace("Synth", "CoreSymbolication"))
        open(os.path.join(d, "json", "CoreSymbolication.jsonl"), "w").write(stubgen.dump_json(cs))
        copy = os.path.join(d, "tree")
        shutil.copytree(os.path.join(root, "src", "private-frameworks", "CoreSymbolication"),
                        os.path.join(copy, "src", "private-frameworks", "CoreSymbolication"))
        before = snapshot(copy)
        r = run("gen", "CoreSymbolication", "--root", copy, "--json-dir", os.path.join(d, "json"), "--allow-unpopulated")
        assert r.returncode == 2 and "holds files stubgen does not generate" in r.stderr, r
        assert snapshot(copy) == before
    # gen refuses a foreign target before writing anything
    with tempfile.TemporaryDirectory() as d:
        stub = dict(mkb, kind="dylib", register={}, functions=[], pointers=[], strings=[], classes=[], weak=[])
        open(os.path.join(d, "MobileKeyBag.jsonl"), "w").write(stubgen.dump_json(stub))
        os.makedirs(os.path.join(d, "src", "MobileKeyBag"))
        open(os.path.join(d, "src", "MobileKeyBag", "CMakeLists.txt"), "w").write("add_darling_static_library(MobileKeyBag)\n")
        r = run("gen", "MobileKeyBag", "--root", d, "--json-dir", d)
        assert r.returncode == 2 and "already defined" in r.stderr, r
        assert not os.path.exists(os.path.join(d, stub["out_dir"])), "gen wrote files"
    check_values()
    check_arch()
    check_nested()
    check_folders()
    check_catalyst()
    print("PASS")


def check_folders():
    """Public frameworks and the /usr/lib/swift and /usr/lib/usd dylibs."""
    default = "/System/Library/PrivateFrameworks/Synth.framework/Versions/A/Synth"
    public = "/System/Library/Frameworks/Synth.framework/Versions/A/Synth"
    j = tbd_ingest(text=TBD.replace(default, public))
    assert (j["kind"], j["out_dir"]) == ("framework", "src/frameworks/Synth"), j
    assert j["register"] == {"file": "src/frameworks/CMakeLists.txt", "line": "darling_add_unit(fw-Synth Synth)"}, j
    cmake = emit.generate(j)["src/frameworks/Synth/CMakeLists.txt"]
    assert "add_framework(Synth\n\tCURRENT_VERSION\n\tVERSION" in cmake and "PRIVATE" not in cmake, cmake
    assert 'dlopen("%s"' % public in emit.presence_source(j)
    j = tbd_ingest()
    assert j["register"]["file"] == "src/private-frameworks/CMakeLists.txt", j
    assert j["register"]["line"] == "darling_add_unit(pfw-Synth Synth)", j
    assert "\tCURRENT_VERSION\n\tPRIVATE\n\tVERSION" in emit.generate(j)["src/private-frameworks/Synth/CMakeLists.txt"]

    for folder in ("swift", "usd"):
        install = "/usr/lib/%s/libSynth.dylib" % folder
        j = tbd_ingest(text=TBD.replace(default, install))
        assert (j["kind"], j["out_dir"]) == ("dylib", "src/libSynth"), j
        assert j["register"]["line"] == "darling_add_unit(libSynth libSynth)", j
        cmake = emit.generate(j)["src/libSynth/CMakeLists.txt"]
        assert "install(TARGETS Synth DESTINATION libexec/darling/usr/lib/%s)\n" % folder in cmake, cmake

    # a hand-written Swift library is seen by its target swift<X> and by the path that it installs
    with tempfile.TemporaryDirectory() as d:
        os.makedirs(os.path.join(d, "src", "other"))
        other = os.path.join(d, "src", "other", "CMakeLists.txt")

        def hits(install, args):
            open(other, "w").write("add_darling_swift_library(Synth\n\t%s\n\tSOURCES a.swift\n)\n" % args)
            j = tbd_ingest(text=TBD.replace(default, install))
            stubgen.pick_target(j, d, d)
            return j.get("target"), " ".join(stubgen.foreign_collisions(j, d, d))

        swift = "/usr/lib/swift/libswiftSynth.dylib"
        # ingest then takes the full name as the target, which leaves only the shared path
        target, got = hits(swift, "")
        assert target == "libswiftSynth" and "install name " + swift in got and "target" not in got, (target, got)
        # a framework installs nothing under /usr/lib/swift, but still takes the target name
        assert hits(swift, "FRAMEWORK") == ("libswiftSynth", "")
        assert "framework Synth already built" in hits(public, "FRAMEWORK")[1]

    # an included .cmake file, a prebuilt dylib and the Darwin functions of darling-swift name libraries too
    with tempfile.TemporaryDirectory() as d:
        def put(rel, text):
            os.makedirs(os.path.dirname(os.path.join(d, rel)), exist_ok=True)
            open(os.path.join(d, rel), "w").write(text)

        def found(install):
            return " ".join(stubgen.foreign_collisions(tbd_ingest(text=TBD.replace(default, install)), d, d))

        swift = "/usr/lib/swift/libswift%s.dylib"
        put("src/other/overlays/x.cmake", "add_darling_swift_library(Synth\n\tFRAMEWORK\n)\n")
        assert "src/other/overlays/x.cmake" in found(public), found(public)
        assert found(swift % "Metal") == ""
        put("src/external/swift/libswiftMetal.dylib", "")
        assert "already used by src/external/swift/libswiftMetal.dylib" in found(swift % "Metal")
        assert found("/usr/lib/libswiftMetal.dylib") == ""
        put("src/other/CMakeLists.txt", "function(add_swift_darwin_reexport name target)\nendfunction()\n"
            "add_swift_darwin_foundation(swift_Split${n} ${objects})\nadd_swift_darwin_reexport(swift_math x)\n")
        for hit in ("_Split1", "_Split3", "_math"):
            assert "already used in src/other/CMakeLists.txt" in found(swift % hit), hit
        for miss in ("_Split", "_maths"):
            assert found(swift % miss) == "", miss


def check_catalyst():
    """An entry without a macos target is skipped and reported; one that also has macOS is kept."""
    doc = TBD.replace("arm64-macos ]\ninstall", "arm64-macos, arm64-maccatalyst ]\ninstall") % ""
    extra = ("  - targets:         [ %s ]\n    symbols:         [ _catalystFunction, _kCatalystKey ]\n"
             "    objc-classes:    [ Catalyst ]\n...\n")
    said = io.StringIO()
    with contextlib.redirect_stderr(said):
        j = tbd_ingest(text=doc.replace("...\n", extra % "arm64-maccatalyst"))
    assert said.getvalue() == "stubgen: Synth: 3 names of Mac Catalyst entries skipped\n", said.getvalue()
    assert j == tbd_ingest(text=doc), j
    said = io.StringIO()
    with contextlib.redirect_stderr(said):
        j = tbd_ingest(text=doc.replace("...\n", extra % "x86_64-macos, arm64-macos, arm64-maccatalyst"))
    assert "_catalystFunction" in j["functions"] and "_kCatalystKey" in j["strings"] and not said.getvalue(), j
    assert "Catalyst" in [c["name"] for c in j["classes"]], j
    for other in ("arm64-ios", "arm64-driverkit", "arm64-macso", "arm64-maccatalyst, arm64-ios", ""):
        fails("limited to targets", text=doc.replace("...\n", extra % other))


def check_nested():
    """The nested install-name shapes, from ingest to the CMake that installs them; any other shape fails."""
    default = "/System/Library/PrivateFrameworks/Synth.framework/Versions/A/Synth"
    pfw, sl = "/System/Library/PrivateFrameworks/", "/System/Library/Frameworks/"
    tool = os.path.join(root, "tools", "stubgen", "stubgen.py")
    for install in ("/usr/lib/libSynth.dylib", "/usr/lib/updaters/libSynth.dylib",
                    pfw + "P.framework/libSynth.dylib", pfw + "P.framework/Versions/A/Libraries/libSynth.dylib",
                    sl + "P.framework/Versions/A/Frameworks/Q.framework/Versions/A/Libraries/libSynth.dylib"):
        j = tbd_ingest(text=TBD.replace(default, install))
        assert (j["kind"], j["name"], j["out_dir"]) == ("dylib", "libSynth", "src/libSynth"), j
        text = emit.generate(j)["src/libSynth/CMakeLists.txt"]
        assert 'set(DYLIB_INSTALL_NAME "%s")' % install in text, text
        assert "install(TARGETS Synth DESTINATION libexec/darling%s)\n" % os.path.dirname(install) in text, text
        assert 'dlopen("%s"' % install in emit.presence_source(j)

    # a dylib whose default target a hand-written file defines is built under its full name; a committed one is kept
    with tempfile.TemporaryDirectory() as d:
        os.makedirs(os.path.join(d, "src", "other"))
        open(os.path.join(d, "src", "other", "CMakeLists.txt"), "w").write("add_framework(Synth)\n")
        j = tbd_ingest(text=TBD.replace(default, "/usr/lib/libSynth.dylib"))
        plain = dict(j)
        stubgen.pick_target(j, d, d)
        cmake = emit.generate(j)["src/libSynth/CMakeLists.txt"]
        assert j["target"] == "libSynth" and stubgen.foreign_collisions(j, d, d) == [], j
        assert 'add_darling_library(libSynth SHARED' in cmake and 'PROPERTIES PREFIX "")\n' in cmake, cmake
        assert 'set(DYLIB_INSTALL_NAME "/usr/lib/libSynth.dylib")' in cmake, cmake
        open(os.path.join(d, "libSynth.jsonl"), "w").write(stubgen.dump_json(plain))
        stubgen.pick_target(plain, d, d)
        assert "target" not in plain and "PREFIX" not in emit.generate(plain)["src/libSynth/CMakeLists.txt"], plain
        # a committed target stays when the hand-written one is gone, and ingest is what picks it
        open(os.path.join(d, "libSynth.jsonl"), "w").write(stubgen.dump_json(j))
        os.remove(os.path.join(d, "src", "other", "CMakeLists.txt"))
        stubgen.pick_target(plain, d, d)
        assert plain["target"] == "libSynth", plain
        os.remove(os.path.join(d, "libSynth.jsonl"))
        open(os.path.join(d, "src", "other", "CMakeLists.txt"), "w").write("add_framework(Synth)\n")
        path = os.path.join(d, "libSynth.tbd")
        open(path, "w").write(TBD.replace(default, "/usr/lib/libSynth.dylib") % "")
        r = subprocess.run([sys.executable, "-I", tool, "ingest", "--tbd", path, "--root", d, "--json-dir", d],
                           capture_output=True, text=True)
        assert r.returncode == 0, r.stderr
        assert stubgen.load_json(os.path.join(d, "libSynth.jsonl"))["target"] == "libSynth"
    # a library ingested with --abort-on-call keeps it, and classes are refused
    with tempfile.TemporaryDirectory() as d:
        bare = re.sub(r"    objc-classes:.*\n", "", TBD)
        path = os.path.join(d, "Synth.tbd")
        for text, flag, rc in ((bare, ["--abort-on-call"], 0), (bare, [], 0), (TBD, [], 2)):
            open(path, "w").write(text.replace("[ _synthFunction,", "[ _synthFunction, _synthVerify,") % "")
            r = subprocess.run([sys.executable, "-I", tool, "ingest", "--tbd", path, "--root", d, "--json-dir", d, *flag],
                               capture_output=True, text=True)
            assert r.returncode == rc and (rc == 0 or "covers functions only" in r.stderr), r
            j = stubgen.load_json(os.path.join(d, "Synth.jsonl"))
            assert j["aborting"] == [], j  # the whole library aborts, so no function is listed
            source = emit.generate(j)["src/private-frameworks/Synth/src/Functions.c"]
            assert 'DARLING_STUB_ABORT_FUNCTION(stub_f0000, "' in source and "DARLING_STUB_FUNCTION" not in source, source
    # functions whose own name has one of the words abort; other forms of the words do not count
    for name, text, want in (("_XUnlockVolume", None, True), ("_verify_chain", None, True), ("_RSAVerify", None, True),
                             ("_XInvalidateCache", None, False), ("_XIsTrusted", None, False), ("_XSealedCopy", None, False),
                             ("_XSealData", None, True), ("_X_VERIFY_KEY", None, True), ("_XAuthenticate", None, True), ("_XValidateKey", None, True),
                             ("_XCopyTrust", None, True), ("__Z1", "X::verify", True), ("__Z1", "X::invalidate", False),
                             ("__Z1", "A::K<(A::Mode)3>::verify", True), ("__Z1", "A::Trust::count", False),
                             ("__Z1", "non-virtual thunk to A::V::verify(char const*, int)", True),
                             ("__Z1", "A::create<A::Trust<int> >", False), ("__Z1", "A::f<A::B<int>, A::Trust>", False),
                             ("__Z1", "A::verify<A::B<A::C<int> >, int>", True), ("__Z1", "X[abi:ne200000]::verify", True), ("__Z1", "X::verify[abi:ne200000]", True),
                             ("_$s1", "M.f<A where A: M.P<() -> M.Trust>>(A) -> ()", False),
                             ("_$s1", "M.K.verify<A where A: M.P, A.A == (Swift.Int) -> Swift.Bool>(A) -> Swift.Bool", True),
                             ("_$s1", "method lookup function for M.Trust", False), ("_$s1", "M.Key.trust.setter : Swift.Bool", True),
                             ("_$s1", "M.Key.trust.modify : Swift.Bool", True),
                             ("__Z1", "(anonymous namespace)::verify", True), ("__Z1", "A::Trust::operator()", False),
                             ("_$s1", "dispatch thunk of M.Lock.unlock() -> ()", True), ("_$s1", "M.Trust.count.getter : Swift.Int", False),
                             ("_$s1", "M.Key.trust.getter : Swift.Bool", True), ("_$s1", "M.K.(verify in _0A)(Swift.Int) -> ()", True),
                             ("_$s1", "type metadata accessor for M.Trust", False), ("_$s1", "static M.Trust.== infix(M.Trust, M.Trust) -> Swift.Bool", False),
                             ("_$s1", "default argument 0 of M.K.verify(a: Swift.Int) -> ()", False),
                             ("_$s1", "M.f<A where A: M.Trust>(A) -> ()", False), ("_$s1", "M.K.verify<A where A: M.P>(A) -> ()", True),
                             ("_$s1", "M.Lock.unlock() -> Swift.Bool", True), ("_$s1", "M.Lock.open(M.Trust) -> M.Trust", False),
                             ("_$s1", "(extension in M):N.Key.validate(at: Swift.Int) -> ()", True),
                             ("_$s1", "M.Key.owner.getter : M.Trust", False)):
        assert classify.aborts(name, text) is want, (name, text)
    # a new library follows that rule; a committed one keeps its list until --abort-by-name
    with tempfile.TemporaryDirectory() as d:
        path, committed = os.path.join(d, "Synth.tbd"), os.path.join(d, "Synth.jsonl")
        open(path, "w").write(TBD.replace("[ _synthFunction,", "[ _synthFunction, _synthVerify,") % "")
        said = ""
        def aborting(*flag):
            nonlocal said
            r = subprocess.run([sys.executable, "-I", tool, "ingest", "--tbd", path, "--root", d, "--json-dir", d, *flag],
                               capture_output=True, text=True)
            assert r.returncode == 0, r.stderr
            said = r.stderr
            return stubgen.load_json(committed)["aborting"]
        assert aborting() == ["_synthVerify"]
        source = emit.generate(stubgen.load_json(committed))["src/private-frameworks/Synth/src/Functions.c"]
        assert re.search(r'ABORT_FUNCTION\(stub_f\d+, "_synthVerify"\)', source) and source.count("ABORT") == 1, source
        old = open(committed).read().replace('["b", "_synthVerify"]\n', "")
        open(committed, "w").write(old)
        assert aborting() == [] and open(committed).read() == old
        assert "1 functions return 0 although" in said and "_synthVerify" in said, said
        assert aborting("--abort-by-name") == ["_synthVerify"] and aborting() == ["_synthVerify"]
        assert "functions" not in said, said
        # a b line that the rule would not set stays, and --abort-by-name says that it goes
        open(committed, "a").write('["b", "_synthFunction"]\n')
        assert aborting() == ["_synthFunction", "_synthVerify"]
        assert aborting("--abort-by-name") == ["_synthVerify"] and "1 functions no longer abort: _synthFunction" in said, said
        # --abort adds one function, which then stays, and refuses a name that is no function
        assert aborting("--abort", "_synthFunction") == ["_synthFunction", "_synthVerify"] == aborting()
        r = subprocess.run([sys.executable, "-I", tool, "ingest", "--tbd", path, "--root", d, "--json-dir", d, "--abort", "_synthTypo"],
                           capture_output=True, text=True)
        assert r.returncode and "--abort _synthTypo: no such function" in r.stderr, r
        assert aborting("--abort-by-name") == ["_synthVerify"]
        # a name that stops being a function leaves the list
        probe = os.path.join(d, "k.tsv")
        open(probe, "w").write(HEAD + "Synth\t_synthVerify\tdata-rw\t\t\t\n")
        open(os.path.join(d, "k.libs.tsv"), "w").write(LIBS + "Synth\t/x\tcomplete\t9\n")
        assert aborting("--kinds", probe) == [] and "no longer abort: _synthVerify" in said, said
        assert aborting() == [] and aborting("--abort-by-name") == ["_synthVerify"]
        open(committed, "a").write('["b", "_synthVerify"]\n')
        try:
            stubgen.load_json(committed)
        except Fail as e:
            assert "or repeats" in str(e), e
        else:
            raise AssertionError("a repeated b line passed")
        aborting_text = open(committed).read().removesuffix('["b", "_synthVerify"]\n')
        open(committed, "w").write(aborting_text + '["b", "_kSynthKey"]\n')
        try:
            stubgen.load_json(committed)
        except Fail as e:
            assert "other than a function" in str(e), e
        else:
            raise AssertionError("a b line for data passed")
    # Swift and C++ names are judged by their demangled text, and without the tool a new library fails
    j = {"name": "Synth", "functions": ["_$s1", "__Z2", "_x"], "aborting": []}
    real = stubgen.demangled
    try:
        stubgen.demangled = lambda names, tool="swift-demangle", *o: {"_$s1": ["M.K.unlock() -> ()"], "__Z2": ["K::seal"]}[names[0]]
        with tempfile.TemporaryDirectory() as d:
            stubgen.pick_aborting(j, False, d)
        assert j["aborting"] == ["_$s1", "__Z2"], j
        # so does one that a tool prints back unread; a committed library keeps its list, unless --abort-by-name asks
        for gone in ("swift-demangle", "c++filt"):
            for bad, want in ((lambda names: None, " is not on PATH"), (list, " cannot read ")):
                stubgen.demangled = lambda names, tool="swift-demangle", *o: bad(names) if tool == gone else ["K.x"]
                with tempfile.TemporaryDirectory() as d:
                    for committed, by_name in ((False, False), (True, True)):
                        if committed:
                            open(os.path.join(d, "Synth.jsonl"), "w").write('{"name": "Synth"}\n["f", "_x"]\n["b", "_x"]\n')
                        try:
                            stubgen.pick_aborting(j, by_name, d)
                        except Fail as e:
                            assert gone + want in str(e), e
                        else:
                            raise AssertionError("no failure without " + gone)
                    stubgen.pick_aborting(j, False, d)
                    assert j["aborting"] == ["_x"], j
    finally:
        stubgen.demangled = real
    if shutil.which("c++filt"):
        j = {"name": "Synth", "functions": ["__ZN1X6verifyEi", "__ZN5Trust1xEi", "__Z6verifyIiEDTcl1gfp_EET_"], "aborting": []}
        with tempfile.TemporaryDirectory() as d:
            stubgen.pick_aborting(j, False, d)
        assert j["aborting"] == ["__ZN1X6verifyEi", "__Z6verifyIiEDTcl1gfp_EET_"], j
    # a framework gets another target only when the other definition is not a framework
    with tempfile.TemporaryDirectory() as d:
        os.makedirs(os.path.join(d, "src", "other"))
        other = os.path.join(d, "src", "other", "CMakeLists.txt")
        open(other, "w").write("add_darling_static_library(Synth\n)\n")
        j = tbd_ingest()
        stubgen.pick_target(j, d, d)
        cmake = emit.generate(j)["src/private-frameworks/Synth/CMakeLists.txt"]
        assert "add_framework(Synth\n" in cmake and "\tTARGET_NAME SynthFramework\n" in cmake, cmake
        assert stubgen.foreign_collisions(j, d, d) == [], j
        open(other, "w").write("add_framework(Synth\n)\n")
        assert "framework Synth already built" in stubgen.foreign_collisions(j, d, d)[0], j
        open(other, "w").write("add_darling_swift_library(Synth\n\tPRIVATE_FRAMEWORK\n\tSOURCES a.swift\n)\n")
        assert "framework Synth already built" in " ".join(stubgen.foreign_collisions(j, d, d)), j
    for install, line in ((pfw + "P.framework/Frameworks/Synth.framework/Versions/A/Synth",
                           'PARENT_DIR "%sP.framework/Frameworks"' % pfw),
                          (pfw + "P.framework/Versions/A/Frameworks/Synth.framework/Versions/A/Synth", 'PARENT "P"')):
        j = tbd_ingest(text=TBD.replace(default, install))
        text = emit.generate(j)["src/private-frameworks/Synth/CMakeLists.txt"]
        assert "\tPRIVATE\n\t%s\n\tVERSION" % line in text, text
    for install in ("/usr/lib/other/libSynth.dylib", "/usr/local/lib/libSynth.dylib",
                    sl + "P.framework/libSynth.dylib", sl + "P.framework/Versions/A/Libraries/libSynth.dylib",
                    pfw + "P.framework/Versions/B/Libraries/libSynth.dylib", pfw + "P.framework/Libraries/libSynth.dylib",
                    pfw + "P.framework/Versions/B/Frameworks/Synth.framework/Versions/A/Synth",
                    sl + "P.framework/Frameworks/Synth.framework/Versions/A/Synth"):
        fails("public frameworks" if install.startswith(sl) and install.endswith("Synth") else "neither", text=TBD.replace(default, install))

    # check covers a nested shape, and the guard sees the parent's Frameworks symlink that the unversioned one rules out
    install = pfw + "P.framework/Frameworks/Synth.framework/Versions/A/Synth"
    j = tbd_ingest(text=TBD.replace(default, install))
    with tempfile.TemporaryDirectory() as d:
        os.makedirs(os.path.join(d, "src", "private-frameworks"))
        open(os.path.join(d, "Synth.jsonl"), "w").write(stubgen.dump_json(j))
        open(os.path.join(d, j["register"]["file"]), "w").write(j["register"]["line"] + "\n")
        for cmd in (["gen", "Synth", "--allow-unpopulated"], ["check"]):
            r = subprocess.run([sys.executable, "-I", tool, *cmd, "--root", d, "--json-dir", d], capture_output=True, text=True)
            assert r.returncode == 0, r.stderr
        assert stubgen.foreign_collisions(j, d, d) == []
        os.makedirs(os.path.join(d, "src", "other"))
        for text, hit in (('add_framework(K\n\tPARENT "P"\n)\n', True), ("add_framework(K PARENT P)\n", True),
                          ('add_framework(K\n\tPARENT "Px"\n)\n', False)):
            open(os.path.join(d, "src", "other", "CMakeLists.txt"), "w").write(text)
            assert bool(stubgen.foreign_collisions(j, d, d)) == hit, text


VALUES_TBD = TBD.replace("_kSynthKey,", "_kSynthKey, _SynthVersionNumber, _SynthVersionString,") % ""
VALUES_HEAD = "# columns: source\tname\tkind\tvalue\n"  # read by name, so any order


def check_values():
    """--values through ingest, jsonl and gen: stored with its source, escaped for C, kept by a later ingest."""
    text = 'say "hi"\\?\n\u00e9'
    rows = [("_SynthVersionNumber", "n", "2"), ("_SynthVersionString", "v", json.dumps(text)),
            ("_kSynthFlag", "s", json.dumps("Flag \"x\""))]

    def tsv(rows, head=VALUES_HEAD):
        return head + "".join("G-1\t%s\t%s\t%s\n" % r for r in rows)

    with tempfile.TemporaryDirectory() as d:
        path, table = os.path.join(d, "Synth.tbd"), os.path.join(d, "v.tsv")
        open(path, "w").write(VALUES_TBD)

        def ingest(body=None):
            if body is not None:
                open(table, "w").write(body)
            j = stubgen.ingest(path, None, d, None if body is None else table)
            open(os.path.join(d, "Synth.jsonl"), "w").write(stubgen.dump_json(j))
            return j

        plain = stubgen.dump_json(ingest())
        assert '["n", "_SynthVersionNumber"]\n' in plain and "values" not in plain, plain
        assert tbd_ingest()["doubtful"] == ["_kSynthFlag"]
        j = ingest(tsv(rows))
        assert j["doubtful"] == [], j
        assert '["n", "_SynthVersionNumber", 2.0, "G-1"]' in stubgen.dump_json(j), j
        assert stubgen.load_json(os.path.join(d, "Synth.jsonl")) == j
        assert ingest() == j  # no --values: the stored ones stay
        later = ingest(tsv([("_SynthVersionNumber", "n", "3.5")]))  # one row replaces one value
        assert later["values"] == dict(j["values"], _SynthVersionNumber=[3.5, "G-1"]), later
        data = emit.generate(j)["src/private-frameworks/Synth/src/Data.c"]
        assert '__asm__("_SynthVersionNumber") = 2.0; // G-1\n' in data, data
        assert '__asm__("_SynthVersionString") = "say \\"hi\\"\\\\\\077\\n\\303\\251"; // G-1\n' in data, data
        assert '__asm__("_kSynthFlag") = CFSTR("Flag \\"x\\""); // G-1\n' in data, data
        assert '__asm__("_kSynthKey") = CFSTR("kSynthKey");\n' in data, data
        presence = emit.presence_source(j)
        assert '{ "kSynthFlag", "Flag \\"x\\"" }' in presence and '{ "kSynthKey", "kSynthKey" }' in presence, presence

        os.remove(os.path.join(d, "Synth.jsonl"))
        good = ("_SynthVersionNumber", "n", "1.0")
        for body, why in (
                (tsv([("_nope", "n", "1")]), "an unknown name"),
                (tsv([("_SynthVersionNumber", "s", '"1"')]), "which is vnum"),
                (tsv([("_synthFunction", "v", '"1"')]), "which is func"),
                (tsv([("_SynthVersionNumber", "x", "1")]), "is not n, v or s"),
                (tsv([good, good]), "duplicate row"),
                (tsv([]), "no rows"),
                (tsv([("_SynthVersionString", "v", '"\\ud800"')]), "not a JSON string"),
                (tsv([("_SynthVersionNumber", "n", "1.0.0")]), "not a JSON number"),
                (tsv([("_SynthVersionNumber", "n", "NaN")]), "not a JSON number"),
                (tsv([("_SynthVersionNumber", "n", "true")]), "not a JSON number"),
                (tsv([("_SynthVersionString", "v", 'bare "quote"')]), "not a JSON string"),
                (tsv([("_SynthVersionString", "v", "1")]), "not a JSON string"),
                ("# columns: name\tkind\tvalue\n_SynthVersionNumber\tn\t1\n", "missing column source"),
                (VALUES_HEAD + "\t_SynthVersionNumber\tn\t1\n", "not a probe id")):
            try:
                ingest(body)
            except Fail as e:
                assert why in str(e), (why, e)
            else:
                raise AssertionError("no failure for " + why)
        # a stored value and a --kinds row saying there is no data there contradict each other
        ingest(tsv(rows))
        kinds = os.path.join(d, "k.tsv")
        open(os.path.join(d, "k.libs.tsv"), "w").write(LIBS + "Synth\t/x\tcomplete\t9\n")
        for probed in ("exec-mapped", "missing", "no-region"):
            open(kinds, "w").write(HEAD + "Synth\t_kSynthFlag\t%s\t\t\t\n" % probed)
            try:
                stubgen.ingest(path, kinds, d)
            except Fail as e:
                assert "_kSynthFlag has a value, but --kinds says " + probed in str(e), e
            else:
                raise AssertionError("a value hid " + probed)
        # a stored value whose name left the .tbd fails instead of vanishing
        ingest(tsv(rows))
        open(path, "w").write(VALUES_TBD.replace(" _SynthVersionString,", ""))
        try:
            ingest()
        except Fail as e:
            assert "_SynthVersionString, which is an unknown name" in str(e), e
        else:
            raise AssertionError("a stored value was dropped")
        # the command line passes --values through
        open(path, "w").write(VALUES_TBD)
        os.remove(os.path.join(d, "Synth.jsonl"))
        open(table, "w").write(tsv(rows))
        r = subprocess.run([sys.executable, "-I", os.path.join(root, "tools", "stubgen", "stubgen.py"), "ingest", "--tbd",
                            path, "--values", table, "--root", d, "--json-dir", d], capture_output=True, text=True)
        assert r.returncode == 0 and len(stubgen.load_json(os.path.join(d, "Synth.jsonl"))["values"]) == 3, r


def targets(*archs):
    return "[ %s ]" % ", ".join("%s-%s" % (a, p) for a in archs for p in ("macos", "maccatalyst"))


ALL, ARM, X86 = targets("x86_64", "arm64", "arm64e"), targets("arm64", "arm64e"), targets("x86_64")
ARCH_TBD = """--- !tapi-tbd
tbd-version: 4
targets: %s
install-name: '/System/Library/PrivateFrameworks/Synth.framework/Versions/A/Synth'
exports:
  - targets: %s
    symbols: [ _both, _kBothKey, _gBoth ]
    objc-classes: [ Base ]
  - targets: %s
    symbols: [ _armFunction, _kArmKey, _gArm, _SynthVersionNumber, '_$s5Synth1fyySi_SdtF', '_$s5Synth3FooVMn' ]
    objc-classes: [ ArmOnly ]
  - targets: %s
    symbols: [ _SynthVersionString ]
    weak-symbols: [ _x86Weak ]
...
""" % (ALL, ALL, ARM, X86)


def slice_of(text, arch):
    """What the preprocessor keeps of guarded sources on one architecture."""
    return re.sub(r"#ifdef __(\w+)__\n(.*?)#endif\n", lambda m: m[2] if m[1] == arch else "", text, flags=re.S)


def check_arch():
    """Entries limited to one architecture: recorded in the json, and every generated name is guarded."""
    both = ["_both", "_kBothKey", "_gBoth", "_OBJC_CLASS_$_Base"]
    arm = ["_armFunction", "_kArmKey", "_gArm", "_SynthVersionNumber", "_$s5Synth1fyySi_SdtF", "_$s5Synth3FooVMn",
           "_OBJC_CLASS_$_ArmOnly"]
    x86 = ["_SynthVersionString", "_x86Weak"]
    j = swift_ingest(True, text=ARCH_TBD)
    assert j["arch_only"] == sorted([[s, "arm64"] for s in arm] + [[s, "x86_64"] for s in x86]), j["arch_only"]
    assert j["swift_argspecs"] == [["_$s5Synth1fyySi_SdtF", "id"]] and j["weak"] == ["_x86Weak"], j
    with tempfile.TemporaryDirectory() as d:
        open(os.path.join(d, "Synth.jsonl"), "w").write(stubgen.dump_json(j))
        assert stubgen.load_json(os.path.join(d, "Synth.jsonl")) == j
        assert '\n["o", "_armFunction", "arm64"]\n' in stubgen.dump_json(j)
        assert swift_ingest(False, d, text=ARCH_TBD) == j  # the stored argspec serves a limited name too
        table = os.path.join(d, "v.tsv")
        open(table, "w").write(VALUES_HEAD + "G-1\t_SynthVersionNumber\tn\t2\n")
        path = os.path.join(d, "Synth.tbd")
        open(path, "w").write(ARCH_TBD.replace(" '_$s5Synth1fyySi_SdtF',", ""))
        valued = stubgen.ingest(path, values_path=table)
    data = emit.generate(valued)["src/private-frameworks/Synth/src/Data.c"]
    assert "= 2.0; // G-1" in slice_of(data, "arm64") and "stub_n" not in slice_of(data, "x86_64"), data

    files = emit.generate(j)
    sources = "".join(v for k, v in files.items() if "/src/" in k)
    presence = emit.presence_source(j)
    for arch, want in (("arm64", both + arm), ("x86_64", both + x86)):
        text = slice_of(sources, arch)
        got = re.findall(r'__asm__\("([^"]+)"\)|DARLING_STUB_FUNCTION\(\w+, "([^"]+)"', text)
        got = [a or b for a, b in got] + ["_OBJC_CLASS_$_" + c for c in re.findall(r"^@interface (\w+)", text, re.M)]
        got += ["_" + n for n in re.findall(r'DARLING_STUB_SWIFT_DESCRIPTOR\("([^"]+)"', text)]
        assert sorted(got) == sorted(want), (arch, got)
        kept = slice_of(presence, arch)
        expected = sorted(s[1:] for s in want)
        assert sorted(re.findall(r'^\t"([^"]+)",$', kept, re.M)) == expected, (arch, kept)
        assert re.findall(r'^\t\{ "([^"]+)"', kept, re.M) == (["kArmKey", "kBothKey"] if arch == "arm64" else ["kBothKey"]), kept

    # a probe kind still applies to a limited name, which stays limited
    j = tbd_ingest(text=ARCH_TBD.replace(" '_$s5Synth1fyySi_SdtF',", ""),
                   kinds=HEAD + "Synth\t_armFunction\tdata-ro\t\t\t\n")
    assert "_armFunction" in j["pointers"] and ["_armFunction", "arm64"] in j["arch_only"], j
    # only macos targets count; a document without x86_64 has nothing for that slice; unlimited output has no guard
    j = tbd_ingest(text=TBD.replace("targets:         [ x86_64-macos, arm64-macos ]\n    symbols",
                                    "targets:         [ x86_64-macos, arm64-macos, arm64-maccatalyst ]\n    symbols")
                   .replace("arm64-macos ]\ninstall", "arm64-macos, arm64-maccatalyst ]\ninstall"))
    assert j["arch_only"] == [] and '["o"' not in stubgen.dump_json(j), j
    assert "#ifdef" not in "".join(emit.generate(j).values()) + emit.presence_source(j)
    j = tbd_ingest(text=TBD.replace("x86_64-macos", "arm64e-macos"))
    assert {a for _, a in j["arch_only"]} == {"arm64"} and len(j["arch_only"]) == 10, j

    plain = ARCH_TBD.replace(" '_$s5Synth1fyySi_SdtF',", "")
    split = plain.replace(ARM, "[ arm64-macos, arm64e-macos, x86_64-maccatalyst ]")
    assert tbd_ingest(text=split)["arch_only"] == tbd_ingest(text=plain)["arch_only"]
    for old, new, why in (
            (ARM, targets("arm64e"), "limited to targets"),
            (ARM, targets("arm64"), "limited to targets"),
            (ARM, "[ arm64-macos, arm64e-macos, arm64-ios ]", "limited to targets"),
            ("[ ArmOnly ]", "[ ArmOnly ]\n    objc-ivars: [ Base.x ]", "ivars limited differently from their class"),
            ("[ Base ]", "[ Base ]\n    objc-ivars: [ ArmOnly.x ]", "ivars limited differently from their class"),
            ("_x86Weak ]", "_x86Weak ]\n    objc-ivars: [ ArmOnly.x ]", "ivars limited differently from their class"),
            ("_SynthVersionString ]", "_SynthVersionString, _gArm ]", "_gArm is listed twice"),
            ("_SynthVersionString ]", "_SynthVersionString, _gBoth ]", "_gBoth is listed twice")):
        assert old in plain, old
        fails(why, text=plain.replace(old, new, 1))
    j = tbd_ingest(text=plain)
    for c in j["classes"]:
        c["superclass"] = "ArmOnly" if c["name"] == "Base" else "NSObject"
    try:
        emit.generate(j)
    except Fail as e:
        assert "Base has a superclass that only arm64 has" in str(e), e
    else:
        raise AssertionError("a superclass missing on one slice passed")

    # ivars and a superclass limited like their class are inside its guard
    j = tbd_ingest(text=plain.replace("[ ArmOnly ]", "[ ArmOnly, ArmSub ]\n    objc-ivars: [ ArmOnly.x ]"))
    next(c for c in j["classes"] if c["name"] == "ArmSub")["superclass"] = "ArmOnly"
    source = emit.generate(j)["src/private-frameworks/Synth/src/Classes.m"]
    assert "@interface ArmSub : ArmOnly" in slice_of(source, "arm64") and "\tid x;" in slice_of(source, "arm64"), source
    assert "ArmSub" not in slice_of(source, "x86_64") and "id x;" not in slice_of(source, "x86_64"), source
    # a document for arm64 alone is limited as a whole, ivars included
    alone = TBD.replace("x86_64-macos, arm64-macos", "arm64-macos")
    j = tbd_ingest(text=alone.replace("objc-classes:", "objc-ivars:      [ Foo.x ]\n    objc-classes:"))
    assert ["_OBJC_CLASS_$_Foo", "arm64"] in j["arch_only"], j["arch_only"]
    assert next(c for c in j["classes"] if c["name"] == "Foo")["ivars"] == ["x"], j["classes"]
    fails("the document has no macos target", text=TBD.replace("-macos", "-maccatalyst"))

    # an arch line must name something in the file and a slice Darling builds
    text = stubgen.dump_json(tbd_ingest(text=plain))
    with tempfile.TemporaryDirectory() as d:
        path = os.path.join(d, "Synth.jsonl")
        for line in ('["o", "_nope", "arm64"]', '["o", "_both", "arm64e"]', '["o", "Base", "arm64"]'):
            open(path, "w").write(text + line + "\n")
            try:
                stubgen.load_json(path)
            except Fail as e:
                assert "names no symbol of the file or no known slice" in str(e), e
            else:
                raise AssertionError("loaded " + line)


main()
