#!/usr/bin/env python3
# CI proof only. Checks the installed Swift SDK overlays of a build tree.
#   check.py --stage DIR --build DIR --swift DIR --archs "x86_64 arm64"
#   --stage  the installed usr/lib/swift directory     --build  the CMake build tree
#   --swift  the darling-swift checkout (holds the prebuilt dylibs, the export lists and exact_exports.py)
# Only this build's results are read with nm and objdump. Of the checked-in prebuilt dylibs only the architectures are
# read and the bytes compared. Needs llvm-nm, llvm-lipo, llvm-objdump and swift-demangle (NM, LIPO, OBJDUMP,
# SWIFT_DEMANGLE override them).
import argparse
import filecmp
import glob
import os
import re
import subprocess
import sys
import tempfile

SOURCE = ["AVFoundation", "CloudKit", "Contacts", "CoreLocation", "CryptoTokenKit", "GLKit", "MapKit", "MetalKit",
          "OpenCL", "Photos", "SafariServices",
          "SceneKit", "SpriteKit", "Vision"]
MARKERS = ["CoreImage", "GameplayKit", "Intents", "Metal", "ModelIO"]
# Overlays with no source stay the x86_64 prebuilt in every configuration, with no arm64 slice. None is left.
PREBUILT = []
# SceneKit (darling-swift#214) has no export list.
NO_EXPORT_LIST = ["SceneKit"]

LOADS = {"LC_ID_DYLIB", "LC_LOAD_DYLIB", "LC_LOAD_WEAK_DYLIB", "LC_REEXPORT_DYLIB", "LC_LOAD_UPWARD_DYLIB",
         "LC_LAZY_LOAD_DYLIB"}

failures = []


def fail(message):
    failures.append(message)
    print("FAIL: " + message)


def tool(variable, default):
    return os.environ.get(variable, default)


def run(*args, **kwargs):
    return subprocess.run(args, check=True, capture_output=True, text=True, **kwargs).stdout


def archs_of(path):
    return run(tool("LIPO", "llvm-lipo"), "-archs", path).split()


def load_names(path, arch):
    names, command = [], None
    for line in run(tool("OBJDUMP", "llvm-objdump"), "--macho", "--arch=" + arch, "-p", path).splitlines():
        line = line.strip()
        match = re.match(r"cmd (LC_\w+)", line)
        if match:
            command = match.group(1)
        match = re.match(r"name (\S+)", line)
        if match and command in LOADS:
            names.append(match.group(1))
    return names


def uuids(path):
    out = run(tool("OBJDUMP", "llvm-objdump"), "--macho", "--arch=all", "-p", path)
    return re.findall(r"^\s*uuid (\S+)", out, re.M)


def same(a, b):
    return os.path.exists(a) and os.path.exists(b) and filecmp.cmp(a, b, shallow=False)


def slice_of(path, arch, directory):
    """The arch slice of path as a thin file."""
    if len(archs_of(path)) == 1:
        return path
    out = os.path.join(directory, os.path.basename(path) + "." + arch)
    run(tool("LIPO", "llvm-lipo"), path, "-thin", arch, "-output", out)
    return out


def main():
    parser = argparse.ArgumentParser()
    for name in ("stage", "build", "swift", "archs"):
        parser.add_argument("--" + name, required=True)
    args = parser.parse_args()
    wanted = sorted(args.archs.split())
    built_dir = os.path.join(args.build, "src/external/swift")
    assert len(set(SOURCE + MARKERS + PREBUILT)) == 19

    with tempfile.TemporaryDirectory() as tmp:
        for name in sorted(SOURCE + MARKERS + PREBUILT):
            file = "libswift%s.dylib" % name
            path = os.path.join(args.stage, file)
            repo = os.path.join(args.swift, file)
            rewritten = os.path.join(built_dir, "prebuilt", file)
            if not os.path.isfile(path):
                fail("%s is not installed" % file)
                continue
            archs = sorted(archs_of(path))
            expected = ["x86_64"] if name in PREBUILT else wanted
            if archs != expected:
                fail("%s has %s, expected %s" % (file, archs, expected))
            else:
                print("ok: %s is %s%s" % (file, " ".join(archs), " (prebuilt, no source yet)" if name in PREBUILT else ""))

            original = rewritten if os.path.exists(rewritten) else repo
            if name in PREBUILT and not same(path, original):
                fail("%s is not the prebuilt" % file)
            if name in MARKERS:
                if "arm64" not in wanted:
                    if not same(path, original):
                        fail("%s is not the prebuilt" % file)
                    continue
                if "arm64" in archs:
                    nm = run(tool("NM", "llvm-nm"), "-gjU", "--arch=arm64", path).split()
                    if nm != ["__swift_FORCE_LOAD_$_swift" + name]:
                        fail("%s arm64 slice is not the marker, it exports %s" % (file, nm[:5]))
                if "x86_64" in wanted and "x86_64" in archs:
                    prebuilt = os.path.join(built_dir, "prebuilt", file + ".x86_64")
                    if not os.path.exists(prebuilt) or not filecmp.cmp(
                            slice_of(path, "x86_64", tmp), slice_of(prebuilt, "x86_64", tmp), shallow=False):
                        fail("%s x86_64 slice is not the rewritten prebuilt" % file)
            if name not in SOURCE:
                continue
            # Proof that the file is the source build and not a silent fallback to the prebuilt. The install step may rewrite
            # the file's rpaths, so the link UUIDs are compared, not the bytes.
            built = os.path.join(built_dir, file)
            if same(path, repo) or same(path, rewritten) or not os.path.exists(built) or not uuids(built) \
                    or uuids(path) != uuids(built):
                fail("%s is not the file built from source (%s)" % (file, built))
                continue
            exports = os.path.join(args.swift, "overlays/tests", name.lower() + ".exports")
            if not os.path.exists(exports):
                if name in NO_EXPORT_LIST:
                    print("note: %s has no export list, exports not checked" % file)
                else:
                    fail("%s: export list %s is missing" % (file, exports))
                continue
            for arch in archs:
                result = subprocess.run(
                    [sys.executable, os.path.join(args.swift, "overlays/tests/exact_exports.py"), exports, path],
                    env=dict(os.environ, ARCH=arch), capture_output=True, text=True)
                print("%s %s: %s" % (file, arch, result.stdout.strip() or result.stderr.strip()))
                if result.returncode:
                    fail("%s %s exports differ from %s" % (file, arch, os.path.basename(exports)))

    # No library built here may name a libswift through @rpath; the overlays may name nothing through it. The prebuilt
    # dylibs are left out: only their architectures are read and their bytes compared, never their contents.
    skipped = []
    for path in sorted(glob.glob(os.path.join(args.stage, "libswift*.dylib"))):
        if os.path.islink(path):
            continue
        file = os.path.basename(path)
        name = file[len("libswift"):-len(".dylib")]
        archs = archs_of(path)
        if name not in SOURCE and os.path.exists(os.path.join(args.swift, file)):
            skipped.append(name)
            # A marker overlay's arm64 slice is built here; its x86_64 slice is the prebuilt.
            archs = [arch for arch in archs if name in MARKERS and arch == "arm64"]
        prefix = "@rpath/" if name in SOURCE + MARKERS else "@rpath/libswift"
        for arch in archs:
            for load in load_names(path, arch):
                if load.startswith(prefix):
                    fail("%s %s loads %s" % (file, arch, load))
    print("note: load commands of the prebuilt parts not checked: " + " ".join(skipped))

    if failures:
        print("%d check(s) failed" % len(failures))
        return 1
    print("PASS: the 19 overlays are installed as expected for %s" % " ".join(wanted))
    return 0


if __name__ == "__main__":
    sys.exit(main())
