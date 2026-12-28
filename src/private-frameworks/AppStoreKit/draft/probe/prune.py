# Compiles AppStoreKit, takes out the declarations the errors point at, and repeats. Every removal is logged.
import base64, collections, glob, gzip, os, re, subprocess, sys, time

label, src, out, mode, cmd = sys.argv[1], sys.argv[2], sys.argv[3], sys.argv[4], sys.argv[5:]
start, log = time.time(), []
ERR = re.compile(r"^([^:\s|`]+\.swift):(\d+):(\d+): error: (.*)$", re.M)


def block(lines, i):
    """The lines that go away with line i: the block it opens, or itself."""
    m = re.search(r"//@([HB]) (\S+)", lines[i])
    if not m:
        return [i], lines[i].rsplit("//@", 1)[-1] if "//@" in lines[i] else None
    if m[1] == "B":
        end = next(j for j in range(i + 1, len(lines)) if lines[j].strip() == "//@E " + m[2])
    else:
        indent = len(lines[i]) - len(lines[i].lstrip("\t"))
        end = next(j for j in range(i + 1, len(lines)) if re.match(r"\t{%d}\}( //@E \S+)?$" % indent, lines[j]))
    return list(range(i, end + 1)), m[2]


flags = ["-typecheck"]
for it in range(12):
    files = sorted(glob.glob(src + "/*.swift"))
    args = cmd + ["-wmo"] + (flags if flags == ["-typecheck"] else flags + ["-o", out]) + files
    r = subprocess.run(args, capture_output=True, text=True)
    errors = ERR.findall(r.stderr)
    stage = flags[0]
    print("SY %s iter %d %s exit %d errors %d files %d at %ds" % (label, it, stage, r.returncode, len(errors), len(files), time.time() - start), flush=True)
    if r.returncode == 0:
        if flags == ["-typecheck"]:
            flags = ["-emit-object"]
            continue
        break
    if mode == "strict" or not errors:
        print("\n".join("SY %s ERR %s" % (label, l[:300]) for l in r.stderr.splitlines() if "error" in l)[:8000])
        break
    by_file, stuck = collections.defaultdict(list), 0
    for f, ln, col, msg in errors:
        by_file[f].append((int(ln) - 1, msg))
    for f, es in by_file.items():
        lines = open(f).read().split("\n")
        drop = {}
        for i, msg in es:
            if not os.path.basename(f).startswith("ask_") or "Support" in f:
                stuck += 1
                log.append("%s\t%s:%d\t%s\t%s" % (it, os.path.basename(f), i + 1, msg, lines[i].strip()[:200]))
                continue
            j = i
            while j > 0 and "//@" not in lines[j]:
                j -= 1
            if "'override'" in msg and " override " not in lines[i]:
                lines[i] = re.sub(r"^(\s*)", r"\1override ", lines[i])
                log.append("%s\tOVERRIDE\t%s\t%s" % (it, msg, lines[i].strip()[-200:]))
                continue
            ids, name = block(lines, j)
            if name is None:
                stuck += 1
                continue
            if ids[0] not in drop:
                drop[ids[0]] = ids
                log.append("%s\t%s\t%s\t%s" % (it, name, msg, lines[i].strip()[:260]))
        gone = {k for ids in drop.values() for k in ids}
        open(f, "w").write("\n".join(l for k, l in enumerate(lines) if k not in gone))
    if stuck:
        print("SY %s unprunable %d" % (label, stuck))
    if time.time() - start > float(os.environ.get("BUDGET", "150")):
        print("SY %s out of time" % label)
        break
blob = base64.b64encode(gzip.compress("\n".join(log).encode())).decode()
print("SY %s pruned %d" % (label, len(log)))
for i in range(0, min(len(blob), 200 * 900), 200):
    print("SY %s Z %s" % (label, blob[i:i + 200]))
