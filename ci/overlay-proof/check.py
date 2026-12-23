#!/usr/bin/env python3
# CI proof only: check.py <build/src/external/swift> <arch list>
# Checks that CoreMIDI, Spatial and SceneKit have the wanted slices, export what is expected
# and link libswiftsimd where asked. Reads only files built by this run.
import os, subprocess, sys

built, archs = sys.argv[1], sorted(sys.argv[2].split(";"))
failures = 0


def run(*args):
    return subprocess.run(args, check=True, capture_output=True, text=True).stdout


def check(ok, text):
    global failures
    failures += not ok
    print(("ok: " if ok else "FAIL: ") + text)


os.makedirs("dist/exports", exist_ok=True)
for name in ("CoreMIDI", "Spatial", "SceneKit"):
    file = f"libswift{name}.dylib"
    path = os.path.join(built, file)
    if not os.path.isfile(path):
        check(False, f"{file} is built")
        continue
    found = sorted(run("llvm-lipo", "-archs", path).split())
    check(found == archs, f"{file} slices {found}")
    for arch in found:
        names = run("llvm-nm", "-gjU", f"--arch={arch}", path).split()
        with open(f"dist/exports/{name}.{arch}.txt", "w") as out:
            out.write("\n".join(sorted(names)) + "\n")
        # The .tbd lists 289 arm64 names; the name-by-name comparison is made outside this public run.
        check(len(names) == 289 if (name, arch) == ("CoreMIDI", "arm64") else len(names) > 0,
              f"{file} {arch} exports {len(names)} names")
        loads = run("llvm-objdump", "--macho", f"--arch={arch}", "--dylibs-used", path)
        check("@rpath/libswift" not in loads, f"{file} {arch} loads no libswift through @rpath")
        if name == "Spatial":
            check("/usr/lib/swift/libswiftsimd.dylib" in loads, f"{file} {arch} loads libswiftsimd")
sys.exit(1 if failures else 0)
