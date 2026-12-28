# apiprobe.py <dir> <branch>: pushes a Mac probe through the API only; nothing is written to disk.
import json, os, subprocess, sys, time
R = "repos/cristim/darling/git/"; d, name = sys.argv[1:3]
def api(p, b=None, m=None, ok=False):
    time.sleep(1); r = subprocess.run(["gh", "api", p] + (["-X", m] if m else []) + (["--input", "-"] if b else []), input=json.dumps(b).encode() if b else None, capture_output=True)
    if r.returncode:
        if ok: return None
        raise SystemExit(p + " " + r.stderr.decode()[:200])
    return json.loads(r.stdout)
HEAD = """name: mac-probe
on:
  push:
    branches: ['ci-proof/NAME']
concurrency:
  group: ${{ github.ref }}
  cancel-in-progress: true
permissions: {}
jobs:
  probe:
    runs-on: macos-26-intel
    timeout-minutes: 45
    steps:
      - uses: actions/checkout@v4
      - run: |"""
y = HEAD.replace("NAME", name).split("\n")
y += ["          " + l for l in open(d + "/run.txt").read().rstrip("\n").split("\n")]
if os.path.exists(d + "/extra.yml"): y += open(d + "/extra.yml").read().rstrip("\n").split("\n")
files = {".github/workflows/mac-probe.yml": "\n".join(y) + "\n", **{f: open(d + "/" + f).read() for f in os.listdir(d) if f.endswith((".swift", ".m", ".c", ".h"))}}
t = api(R + "trees", {"tree": [{"path": p, "mode": "100644", "type": "blob", "content": c} for p, c in files.items()]})["sha"]
old = api(R + "ref/heads/ci-proof/" + name, ok=True); parents = [old["object"]["sha"]] if old else []
c = api(R + "commits", {"message": "ci-proof: " + name, "tree": t, "parents": parents})["sha"]
api(R + "refs/heads/ci-proof/" + name, {"sha": c, "force": False}, "PATCH") if old else api(R + "refs", {"ref": "refs/heads/ci-proof/" + name, "sha": c})
print(c)
