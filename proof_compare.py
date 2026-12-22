"""proof_compare.py SEED BASE CHANGE: directories of .deb files. Files whose contents differ between two builds of the
same sources (SEED, BASE) are the noise; those that differ only between BASE and CHANGE are the result. Exit status 1
when the JavaScriptCore binaries load different libraries."""
import glob, hashlib, os, subprocess, sys, tempfile


def tree(debs):
    root = tempfile.mkdtemp(dir=os.getcwd())
    found = sorted(glob.glob(os.path.join(debs, "*.deb")))
    if not found:
        sys.exit("no packages in " + debs)
    out = {}
    for deb in found:
        name = os.path.basename(deb).split("_")[0]
        subprocess.run(["dpkg-deb", "-x", deb, os.path.join(root, name)], check=True)
    for d, _, files in os.walk(root):
        for f in files:
            p = os.path.join(d, f)
            out[os.path.relpath(p, root)] = "-> " + os.readlink(p) if os.path.islink(p) else hashlib.sha256(open(p, "rb").read()).hexdigest()
    return root, out


def differing(a, b):
    return {f for f in a.keys() | b.keys() if a.get(f) != b.get(f)}


(_, seed), (base_root, base), (change_root, change) = map(tree, sys.argv[1:4])
noise, result = differing(seed, base), differing(base, change)
print("%d files; differ between two builds without the change: %d; between without and with it: %d" % (len(base), len(noise), len(result)))
print("differ only with the change: %d" % len(result - noise))
for f in sorted(result - noise)[:200]:
    print("  ", f)
bad = checked = 0
for f in sorted(base):
    if os.path.basename(f) == "JavaScriptCore" and not base[f].startswith("->"):
        a, b = (subprocess.run(["llvm-objdump", "--macho", "--arch=all", "--dylibs-used", os.path.join(r, f)], capture_output=True, text=True, check=True, cwd="/").stdout.replace(r, "") for r in (base_root, change_root))
        print(f, "loads the same libraries" if a == b else "LOADS DIFFERENT LIBRARIES", a if a == b else a + b, sep="\n")
        checked += 1
        bad += a != b
sys.exit(1 if bad or not checked else 0)
