"""proof_compare_packs.py BUILT_ASSETS UNITS_JSON ARCH PLAN OLD_ASSETS: every pack this job built against the pack of the
same key that a job of the old shards built. Exit status 1 when the files, or the libraries or the symbols
of a Mach-O file, differ. The same libraries in another order, and other differences in contents (debug map, UUID,
signature, times), are listed: the order depends on which units the job builds and which ones it imports."""
import hashlib, json, os, subprocess, sys

assets, units, arch, plan, old_assets = sys.argv[1:6]
entries = {(e["unit"], e["arch"]): e for e in json.load(open(plan))["entries"]}
MACHO = {b"\xcf\xfa\xed\xfe", b"\xce\xfa\xed\xfe", b"\xca\xfe\xba\xbe"}


def unpack(pack, dest):
    os.makedirs(dest)
    subprocess.run(["tar", "-I", "zstd -d", "-xf", pack, "-C", dest], check=True)
    out = {}
    for d, dirs, files in os.walk(dest):
        for f in files + [x for x in dirs if os.path.islink(os.path.join(d, x))]:
            p = os.path.join(d, f)
            out[os.path.relpath(p, dest)] = "-> " + os.readlink(p) if os.path.islink(p) else hashlib.sha256(open(p, "rb").read()).hexdigest()
    return out


def interface(path):
    """The libraries a Mach-O file loads and its external symbols, without their addresses."""
    libs = subprocess.run(["llvm-objdump", "--macho", "--dylibs-used", path], capture_output=True, text=True, check=True).stdout.splitlines()[1:]
    syms = subprocess.run(["llvm-nm", "-g", "--format=just-symbols", path], capture_output=True, text=True, check=True).stdout.splitlines()
    return libs, sorted(s for s in syms if not s.endswith(":"))


bad = 0
for unit in json.loads(units):
    e = entries[unit, arch]
    new, old = (unpack(p, "cmp/%s/%s" % (n, unit)) for n, p in (("new", "%s/%s/%s.tar.zst" % (assets, unit, e["base"])), ("old", "%s/%s/%s.tar.zst" % (old_assets, unit, e["base"]))))
    lists = sorted(new.keys() ^ old.keys())
    differ = [f for f in sorted(new.keys() & old.keys()) if new[f] != old[f]]
    macho = [f for f in differ if not new[f].startswith("->") and open("cmp/new/%s/%s" % (unit, f), "rb").read(4) in MACHO]
    faces = {f: [interface("cmp/%s/%s/%s" % (n, unit, f)) for n in ("new", "old")] for f in macho}
    changed = [f for f, (a, b) in faces.items() if (sorted(a[0]), a[1]) != (sorted(b[0]), b[1])]
    order = [f for f, (a, b) in faces.items() if a[0] != b[0] and f not in changed]
    print("%s: %d files, only in one: %d, other contents: %d, of them Mach-O: %d, Mach-O with only another load order: %d, Mach-O with other libraries or symbols: %d"
          % (unit, len(new), len(lists), len(differ), len(macho), len(order), len(changed)))
    for title, names in (("only in one", lists), ("libraries or symbols differ", changed), ("other load order", order), ("contents differ, not Mach-O", [f for f in differ if f not in macho])):
        for f in names[:30]:
            print("   %s: %s" % (title, f))
    bad += bool(lists or changed)
sys.exit(1 if bad else 0)
