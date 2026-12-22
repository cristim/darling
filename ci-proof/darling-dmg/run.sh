#!/usr/bin/env bash
# Host tests of five pending darling-dmg branches.
. "$(dirname "$0")/../lib.sh"
need git g++ cmake ctest python3 rsync pkg-config bsdtar 7z fusermount mountpoint curl
versions
[ -e /dev/fuse ] || { echo "MISSING /dev/fuse"; exit 1; }
repo "$GITHUB_REPOSITORY_OWNER" darling-dmg
base=a754d5dda0b0d2859fcfd43364434a669286014b
# the scripts name the base branch origin/HEAD
git -C "$work/repo/darling-dmg" update-ref refs/remotes/origin/master "$base" || exit 1
git -C "$work/repo/darling-dmg" symbolic-ref refs/remotes/origin/HEAD refs/remotes/origin/master || exit 1
tree darling-dmg 4ee8ecadf427d1c772ae12966f231ffa7b09876c fuse
tree darling-dmg b81ed634b3dab88ef6fc3fa192da66bc0008b64f dc42
tree darling-dmg 2568db4e83aba766fb5098a6a5595daa436b269c zlib
tree darling-dmg c235434180e319b4303b1d887804550a438a11f6 iso
tree darling-dmg 2f8e263c5ac75ed36c6350d3065ef94f461652bd table
export DMG_FUSE=$work/fuse DMG_DC42=$work/dc42 DMG_ZLIB=$work/zlib DMG_ISO=$work/iso DMG_GIT=$work/repo/darling-dmg/.git

# branches.sh prints one RESULT line per branch and always exits 0, so the verdict is read from them
branches() {
	bash "$ci/darling-dmg/branches.sh" > "$OUT/out.log" 2>&1
	cat "$OUT/out.log"
	local b bad=0
	for b in A B D C C-history cxx20; do
		grep -qx "RESULT $b: exit 0" "$OUT/out.log" || { echo "not passed: $b"; bad=1; }
	done
	grep -q '\[not seen on master\]' "$OUT/out.log" && { echo "a report which master does not have"; bad=1; }
	[ $bad = 0 ] && echo "VERDICT: PASS" || echo "VERDICT: FAIL"
	return $bad
}
job dmg-branches branches
job dmg-run-table bash "$ci/darling-dmg/run-table.sh"
exit $status
