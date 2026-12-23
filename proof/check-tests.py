"""Syntax check of changed tests for each architecture. usage: check-tests.py ROOT REPO LIKE FILE...
Flags are those of the build for LIKE (a source, or the first Objective-C source below a directory, else the first C source)."""
import json, os, shlex, subprocess, sys
root, repo, like, *files = sys.argv[1:]
files = [f for f in files if (f.startswith("tests/") or "/tests/" in f) and f.endswith((".m", ".c", ".mm")) and "-host." not in f]  # host tests are built by their own script
if not files: print("no tests to check"); sys.exit(0)
db = json.load(open(root + "/build/compile_commands.json"))
e = next((x for ext in (".m", ".c") for x in db if (x["file"] == like or like.endswith("/") and x["file"].startswith(like)) and x["file"].endswith(ext)), None)
if e is None: sys.exit("no compile command for " + like)
argv = shlex.split(e["command"]); flags, skip = [], False
for a in argv[1:]:
    if skip: skip = False
    elif a in ("-o", "-arch", "-target", "-MF", "-MT", "-Xarch_arm64"): skip = True
    elif not (a in ("-c", "-MD", "-fobjc-arc", e["file"]) or a.startswith("-mcpu")): flags.append(a)
bad = 0
for arch in ("arm64", "x86_64", "i386"):
    t = "aarch64" if arch == "arm64" else arch
    for f in files:
        # The build's own flags come first: a test that wants ARC says so in its header comment and is reported, not guessed.
        # An Objective-C library's flags may force Objective-C headers in, which a C test cannot take.
        own_flags = [a for i, a in enumerate(flags) if not (f.endswith(".c") and "-include" in (a, flags[i - 1] if i else ""))]
        r = subprocess.run([argv[0], *own_flags, "-target", f"{t}-apple-darwin20", "-arch", arch, "-fsyntax-only",
                            "-Wobjc-designated-initializers", f"{repo}/{f}"], cwd=e["directory"], capture_output=True, text=True)
        own = [l for l in r.stderr.splitlines() if ("warning:" in l or "error:" in l) and os.path.basename(f) + ":" in l]
        print(arch, f, "rc", r.returncode, "warnings/errors", len(own))
        if r.returncode or own: print(r.stderr[-3000:]); bad = 1
sys.exit(bad)
