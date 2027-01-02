#!/bin/bash
# Self-test for tools/ci/nightly-macos-userland.sh and nightly_macos_userland.py using synthetic
# trees and planted defects covering every verification, hygiene, determinism, and CLI contract rule.
set -euo pipefail

here=$(cd "$(dirname "$0")" && pwd)
work=$(mktemp -d "${TMPDIR:-/tmp}/test-nightly-macos-userland.XXXXXX")
trap 'rm -rf -- "$work"' EXIT

tree=$work/tree
mkdir -p "$tree/tools/ci"
cp "$here/nightly-macos-userland.sh" "$here/nightly_macos_userland.py" "$here/nightly_archive.py" "$tree/tools/ci/"
chmod +x "$tree/tools/ci/nightly-macos-userland.sh"
driver=$tree/tools/ci/nightly-macos-userland.sh
py=$tree/tools/ci/nightly_archive.py

fail() { echo "FAIL: $*" >&2; exit 1; }
expect_fail() {
	local name=$1; shift
	if "$@" > "$work/err" 2>&1; then fail "expected failure not caught: $name"; fi
	echo "ok: caught: $name"
}

# 1. Absent tree: all 6 report absent; non-strict assemble + verify pass; --strict fails.
in_abs=$work/in-absent
for a in arm64 x86_64 i386 ppc; do
	bash "$driver" guest "$a" "$in_abs/guest-$a" > "$work/log"
	grep -q "^absent   guest/$a " "$work/log" || fail "guest/$a not reported absent"
done
for h in arm64 x86_64; do
	bash "$driver" engine "$h" "$in_abs/engine-$h" > "$work/log"
	grep -q "^absent   engine/$h " "$work/log" || fail "engine/$h not reported absent"
done
bash "$driver" assemble "$in_abs" "$work/nightly-abs" --commit abcdef0123 --date 20270102 > "$work/log"
grep -q "0 built, 0 partial, 6 absent" "$work/log" || fail "unexpected absent summary"
bash "$driver" verify "$work/nightly-abs" > "$work/log"
expect_fail "assemble --strict rejects absent components" \
	bash "$driver" assemble "$in_abs" "$work/nightly-abs-strict" --strict --commit abcdef0123 --date 20270102

# 2. Partial mode with build_darlinghost.sh (key-value manifest) + positional build_host.sh.
mkdir -p "$tree/src/startup/mldr/macos/userland" "$tree/src/desktop-integration/darlinghost/tools"
cat > "$tree/src/startup/mldr/macos/userland/build_darlinghost.sh" <<'SH'
#!/bin/bash
set -euo pipefail
arch=$1 out=$2
mkdir -p "$out/$arch/usr/lib"
printf 'dh-%s\n' "$arch" > "$out/$arch/usr/lib/libdarlinghost.dylib"
sha=$(shasum -a 256 "$out/$arch/usr/lib/libdarlinghost.dylib" | awk '{print $1}')
printf 'arch %s\nkind stub\ninstall_name /usr/lib/libdarlinghost.dylib\nminos 10.6\nsha256 %s\n' "$arch" "$sha" > "$out/$arch/manifest.txt"
SH
cat > "$tree/src/desktop-integration/darlinghost/tools/build_host.sh" <<'SH'
#!/bin/bash
set -euo pipefail
[ $# -ge 2 ] || exit 2
printf 'dh-provider-%s\n' "$1" > "$2/dh-provider"
SH
chmod +x "$tree/src/startup/mldr/macos/userland/build_darlinghost.sh" \
	"$tree/src/desktop-integration/darlinghost/tools/build_host.sh"
in_part=$work/in-part
for a in arm64 x86_64 i386 ppc; do
	bash "$driver" guest "$a" "$in_part/guest-$a" > "$work/log"
	grep -q "^partial  guest/$a " "$work/log" || fail "guest/$a not reported partial"
done
for h in arm64 x86_64; do
	bash "$driver" engine "$h" "$in_part/engine-$h" > "$work/log"
	grep -q "^partial  engine/$h " "$work/log" || fail "engine/$h not reported partial"
done
bash "$driver" assemble "$in_part" "$work/nightly-part" --commit abcdef0123 --date 20270102 > "$work/log"
grep -q "0 built, 6 partial, 0 absent" "$work/log" || fail "unexpected partial summary"
bash "$driver" verify "$work/nightly-part" > "$work/log"
expect_fail "assemble --strict rejects partial components" \
	bash "$driver" assemble "$in_part" "$work/nightly-part-strict" --strict --commit abcdef0123 --date 20270102

# 3. Full synthetic tree with .framework directory symlink + real SHA-256 manifest + determinism check.
mkdir -p "$tree/src/startup/mldr/macos/dmac"
cat > "$tree/src/startup/mldr/macos/userland/build_userland.sh" <<'SH'
#!/bin/bash
set -euo pipefail
arch="" out=""
while [ $# -gt 0 ]; do
	case $1 in --arch) arch=$2; shift 2 ;; --out) out=$2; shift 2 ;; *) exit 64 ;; esac
done
mkdir -p "$out/usr/lib" "$out/System/Library/Frameworks/Foo.framework/Versions/A"
printf 'slice-%s\n' "$arch" > "$out/usr/lib/libdarlinghost.dylib"
printf 'fw-%s\n' "$arch" > "$out/System/Library/Frameworks/Foo.framework/Versions/A/Foo"
ln -s A "$out/System/Library/Frameworks/Foo.framework/Versions/Current"
ln -s Versions/Current/Foo "$out/System/Library/Frameworks/Foo.framework/Foo"
sha=$(shasum -a 256 "$out/usr/lib/libdarlinghost.dylib" | awk '{print $1}')
printf '%s  %s  usr/lib/libdarlinghost.dylib\n' "$sha" "$arch" > "$out/manifest.txt"
SH
cat > "$tree/src/startup/mldr/macos/dmac/build.sh" <<'SH'
#!/bin/bash
set -euo pipefail
printf 'dmac-%s\n' "$HOST_ARCH" > "$OUT/dmac"
SH
chmod +x "$tree/src/startup/mldr/macos/userland/build_userland.sh" "$tree/src/startup/mldr/macos/dmac/build.sh"

in_full=$work/in-full
for a in arm64 x86_64 i386 ppc; do
	bash "$driver" guest "$a" "$in_full/guest-$a" > "$work/log"
	grep -q "^built    guest/$a " "$work/log" || fail "guest/$a not reported built"
done
for h in arm64 x86_64; do
	bash "$driver" engine "$h" "$in_full/engine-$h" > "$work/log"
	grep -q "^built    engine/$h " "$work/log" || fail "engine/$h not reported built"
done
python3 -c '
import sys, tarfile
with tarfile.open(sys.argv[1], "r:gz") as tf:
    names = {m.name: m.linkname for m in tf.getmembers() if m.issym()}
assert names.get("System/Library/Frameworks/Foo.framework/Versions/Current") == "A", names
assert names.get("System/Library/Frameworks/Foo.framework/Foo") == "Versions/Current/Foo", names
' "$in_full/guest-arm64/guest-arm64.tar.gz"
echo "ok: framework directory symlinks preserved"

GITHUB_STEP_SUMMARY=$work/summary bash "$driver" assemble "$in_full" "$work/nightly-full" --strict --commit 1234567890 --date 20270102 > "$work/log"
grep -q "6 built, 0 partial, 0 absent" "$work/log" || fail "unexpected full summary"
grep -q "| guest/ppc | built |" "$work/summary" || fail "summary missing guest/ppc"
grep -q "| engine/x86_64 | built |" "$work/summary" || fail "summary missing engine/x86_64"
bash "$driver" verify "$work/nightly-full" > "$work/log"
sleep 2
bash "$driver" assemble "$in_full" "$work/nightly-full-2" --strict --commit 1234567890 --date 20270102 > "$work/log"
cmp -s "$work/nightly-full/darling-macos-userland-1234567890-20270102.tar.gz" \
	"$work/nightly-full-2/darling-macos-userland-1234567890-20270102.tar.gz" || fail "tarball not deterministic across 2s"
echo "ok: full 6/6 strict assemble + verify + gzip determinism"

# 4. Planted defects: assemble, verify, summary escaping, tar traversal, symlinks, manifest, status.json.
cp -R "$in_full" "$work/in-missing"; rm -rf "$work/in-missing/guest-ppc"
expect_fail "missing expected component" bash "$driver" assemble "$work/in-missing" "$work/n-missing" --commit 1234567890 --date 20270102

cp -R "$in_full" "$work/in-badsha"; printf 'corrupt\n' >> "$work/in-badsha/guest-arm64/guest-arm64.tar.gz"
expect_fail "corrupted component tarball SHA-256" bash "$driver" assemble "$work/in-badsha" "$work/n-badsha" --commit 1234567890 --date 20270102

cp -R "$in_full" "$work/in-failed"
python3 -c 'import json,sys; p=sys.argv[1]; json.dump({"component":"guest/ppc","state":"failed","reason":"boom|line\nnext"}, open(p,"w"))' "$work/in-failed/guest-ppc/status.json"
expect_fail "assemble rejects failed component" bash "$driver" assemble "$work/in-failed" "$work/n-failed" --commit 1234567890 --date 20270102

cp -R "$in_full" "$work/in-dup"; cp -R "$work/in-dup/guest-ppc" "$work/in-dup/guest-ppc-dup"
expect_fail "assemble rejects duplicate status.json" bash "$driver" assemble "$work/in-dup" "$work/n-dup" --commit 1234567890 --date 20270102

cp -R "$in_abs" "$work/in-esc"
python3 -c 'import json,sys; p=sys.argv[1]; json.dump({"component":"guest/ppc","state":"absent","reason":"a|b\nc"}, open(p,"w"))' "$work/in-esc/guest-ppc/status.json"
GITHUB_STEP_SUMMARY=$work/sum-esc bash "$driver" assemble "$work/in-esc" "$work/n-esc" --commit 1234567890 --date 20270102 > "$work/log"
grep -q 'a\\|b c' "$work/sum-esc" || fail "summary did not escape pipe/newline"
echo "ok: GITHUB_STEP_SUMMARY escapes pipe and newline"

cp -R "$work/nightly-full" "$work/nightly-badsum"; printf 'x' >> "$work/nightly-badsum/darling-macos-userland-1234567890-20270102.tar.gz"
expect_fail "corrupted final tarball rejected by verify" bash "$driver" verify "$work/nightly-badsum"

cp -R "$work/nightly-full" "$work/nightly-leak"; printf '/Users/example/secret\n' >> "$work/nightly-leak/MANIFEST.txt"
expect_fail "home-dir path leak rejected by verify" bash "$driver" verify "$work/nightly-leak"

python3 - "$py" "$work/nightly-full" "$work/nightly-inner-bad" "$work/nightly-inner-mf" <<'PY'
import hashlib, io, os, shutil, sys, tarfile
py_path, src, dst_bad, dst_mf = sys.argv[1], sys.argv[2], sys.argv[3], sys.argv[4]
def rewrite(dst, mutator):
    shutil.copytree(src, dst)
    tname = "darling-macos-userland-1234567890-20270102.tar.gz"
    old = os.path.join(dst, tname)
    new = os.path.join(dst, "new.tar.gz")
    with tarfile.open(old, "r:gz") as ti, tarfile.open(new, "w:gz") as to:
        for m in ti.getmembers():
            data = ti.extractfile(m).read()
            data = mutator(m.name, data)
            m.size = len(data)
            to.addfile(m, io.BytesIO(data))
    os.replace(new, old)
    lines = []
    for fn in (tname, "MANIFEST.json", "MANIFEST.txt"):
        h = hashlib.sha256(open(os.path.join(dst, fn), "rb").read()).hexdigest()
        lines.append("%s  %s" % (h, fn))
    open(os.path.join(dst, "SHA256SUMS"), "w").write("\n".join(lines) + "\n")
rewrite(dst_bad, lambda n, d: d + b"Z" if n == "guest/arm64.tar.gz" else d)
rewrite(dst_mf, lambda n, d: d + b"\ntamper\n" if n == "MANIFEST.txt" else d)
PY
expect_fail "corrupted inner archive rejected by verify" bash "$driver" verify "$work/nightly-inner-bad"
expect_fail "inner/outer MANIFEST.txt mismatch rejected by verify" bash "$driver" verify "$work/nightly-inner-mf"

# Direct check_tar_safe tests for ./../ traversal, symlink escape, FIFO, hardlink.
python3 - "$py" "$work" <<'PY'
import importlib.util, io, os, sys, tarfile
spec = importlib.util.spec_from_file_location("nightly_archive", sys.argv[1])
mod = importlib.util.module_from_spec(spec)
spec.loader.exec_module(mod)
work = sys.argv[2]
cases = [
    ("dot-slash-dot-dot", lambda tf: tf.addfile(tarfile.TarInfo("./../etc/passwd"), io.BytesIO(b"x"))),
    ("dot-dot", lambda tf: tf.addfile(tarfile.TarInfo("../evil"), io.BytesIO(b"x"))),
    ("abs", lambda tf: tf.addfile(tarfile.TarInfo("/abs"), io.BytesIO(b"x"))),
    ("sym-escape", lambda tf: (lambda i: (setattr(i, "type", tarfile.SYMTYPE), setattr(i, "linkname", "../../outside"), tf.addfile(i)))(tarfile.TarInfo("a/b"))),
    ("hardlink", lambda tf: (lambda i: (setattr(i, "type", tarfile.LNKTYPE), setattr(i, "linkname", "a"), tf.addfile(i)))(tarfile.TarInfo("b"))),
    ("fifo", lambda tf: (lambda i: (setattr(i, "type", tarfile.FIFOTYPE), tf.addfile(i)))(tarfile.TarInfo("p"))),
]
for label, add in cases:
    tp = os.path.join(work, label + ".tar.gz")
    with tarfile.open(tp, "w:gz") as tf:
        add(tf)
    try:
        mod.check_tar_safe(tp)
    except SystemExit:
        print("ok: caught: tar %s" % label)
    else:
        sys.exit("FAIL: check_tar_safe accepted %s" % label)
PY

# Guest manifest hash mismatch, _elfcalls, and home-dir leak must fail AND write status.json state=failed.
for case in badhash elfcalls homeleak; do
	# shellcheck disable=SC2016
	case $case in
	badhash) body='mkdir -p "$out/usr/lib"; echo x > "$out/usr/lib/liba.dylib"; echo "0000000000000000000000000000000000000000000000000000000000000000  arm64  usr/lib/liba.dylib" > "$out/manifest.txt"' ;;
	elfcalls) body='mkdir -p "$out"; echo "bad symbol _elfcalls" > "$out/manifest.txt"' ;;
	homeleak) body='mkdir -p "$out"; echo "/Users/alice/build/libfoo.dylib" > "$out/manifest.txt"' ;;
	esac
	# shellcheck disable=SC2016
	printf '#!/bin/bash\nset -euo pipefail\nout=""\nwhile [ $# -gt 0 ]; do case $1 in --out) out=$2; shift 2;; *) shift;; esac; done\n%s\n' "$body" > "$tree/src/startup/mldr/macos/userland/build_userland.sh"
	chmod +x "$tree/src/startup/mldr/macos/userland/build_userland.sh"
	expect_fail "guest $case rejected" bash "$driver" guest arm64 "$work/in-$case"
	python3 -c 'import json,sys; d=json.load(open(sys.argv[1])); assert d["state"]=="failed", d' "$work/in-$case/status.json"
done
echo "ok: failed guest runs write status.json state=failed"

# Engine nonzero exit writes status.json state=failed.
printf '#!/bin/bash\nexit 7\n' > "$tree/src/startup/mldr/macos/dmac/build.sh"
chmod +x "$tree/src/startup/mldr/macos/dmac/build.sh"
expect_fail "engine nonzero exit rejected" bash "$driver" engine arm64 "$work/in-engfail"
python3 -c 'import json,sys; d=json.load(open(sys.argv[1])); assert d["state"]=="failed", d' "$work/in-engfail/status.json"
echo "ok: failed engine run writes status.json state=failed"

echo "test-nightly-macos-userland: all as expected"
