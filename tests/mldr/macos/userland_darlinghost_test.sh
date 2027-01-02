#!/bin/bash
# SPDX-License-Identifier: GPL-3.0-only
# Verifies build_darlinghost.sh and check_userland.py across arm64, x86_64, i386 and ppc,
# including dynamic table-hash handling and planted-defect checks on check_userland.py.
# Env: LD64 (required: cctools-port powerpc-apple-darwin8-ld; default build-macos/toolchain/prefix/bin/powerpc-apple-darwin8-ld).
# Prints "userland_darlinghost_test OK".
set -euo pipefail

HERE="$(cd "$(dirname "$0")" && pwd)"
REPO="$(cd "$HERE/../../.." && pwd)"
UL="$REPO/src/startup/mldr/macos/userland"
CHECK="$UL/check_userland.py"
BUILD="$UL/build_darlinghost.sh"
LD64="${LD64:-$REPO/build-macos/toolchain/prefix/bin/powerpc-apple-darwin8-ld}"
[ -x "$LD64" ] || { echo "FAIL: no cctools-port ld64 at $LD64 (set LD64)" >&2; exit 2; }
T="${LD64%-ld}"
export LD64
. "$REPO/src/startup/mldr/macos/host/host_arch.sh"

TMP="$(mktemp -d "${TMPDIR:-/tmp}/userland_dh.XXXXXX")"
trap 'rm -rf "$TMP"' EXIT
fail() { echo "FAIL: $*" >&2; exit 1; }

echo "== 1. build all 4 arches from canonical libdarlinghost.c"
"$BUILD" all "$TMP/all"

HASH="$(awk '$1 == "hash" { print $2; exit }' "$TMP/all/work/dump.txt")"
FN_COUNT="$(awk '$1 == "func" { c++ } END { print c + 0 }' "$TMP/all/work/dump.txt")"
[ -n "$HASH" ] && [ "$FN_COUNT" -ge 31 ] || fail "unexpected dump hash='$HASH' fns='$FN_COUNT'"

for a in arm64 x86_64 i386 ppc; do
	[ -f "$TMP/all/$a/manifest.txt" ] || fail "$a missing manifest.txt"
	if grep -qE '^/(Users|home|opt|var|tmp|private)/|/Users/' "$TMP/all/$a/manifest.txt"; then
		fail "$a manifest leaked a host path"
	fi
done
amhash="$(awk '$1 == "table_abi_hash" { print $2 }' "$TMP/all/arm64/manifest.txt")"
amcount="$(awk '$1 == "table_fn_count" { print $2 }' "$TMP/all/arm64/manifest.txt")"
aexp="$(awk '$1 == "exported_count" { print $2 }' "$TMP/all/arm64/manifest.txt")"
[ "$amhash" = "$HASH" ] && [ "$amcount" = "$FN_COUNT" ] && [ "${aexp:-0}" -gt 0 ] || fail "arm64 manifest fields invalid: $amhash/$amcount/$aexp"
for a in x86_64 i386 ppc; do
	mhash="$(awk '$1 == "abi_hash" { print $2 }' "$TMP/all/$a/manifest.txt")"
	mcount="$(awk '$1 == "fn_count" { print $2 }' "$TMP/all/$a/manifest.txt")"
	[ "$mhash" = "$HASH" ] || fail "$a manifest hash $mhash != $HASH"
	[ "$mcount" = "$FN_COUNT" ] || fail "$a manifest count $mcount != $FN_COUNT"
done
for a in x86_64 i386; do
	otool -l "$TMP/all/$a/usr/lib/libdarlinghost.dylib" | grep -q 'sdk 10\.6$' || fail "$a stub did not pin -sdk_version 10.6"
done

# All three emulated stubs must export the exact same sorted symbol set.
for a in x86_64 i386 ppc; do
	nm_bin="$T-nm"
	"$nm_bin" -gU "$TMP/all/$a/usr/lib/libdarlinghost.dylib" | awk '{ print $3 }' | LC_ALL=C sort > "$TMP/exp_$a.txt"
done
cmp -s "$TMP/exp_x86_64.txt" "$TMP/exp_i386.txt" || fail "x86_64 and i386 exports differ"
cmp -s "$TMP/exp_x86_64.txt" "$TMP/exp_ppc.txt" || fail "x86_64 and ppc exports differ"
[ "$(wc -l < "$TMP/exp_ppc.txt" | tr -d ' ')" -eq "$((FN_COUNT + 1))" ] || fail "expected $((FN_COUNT + 1)) stub exports"
echo "ok: all 4 arches built cleanly (hash=$HASH fns=$FN_COUNT, identical 3-stub export sets)"

echo "== 2. EXPECT_HASH match and mismatch"
EXPECT_HASH="$HASH" "$BUILD" ppc "$TMP/pin_ok" > /dev/null
if EXPECT_HASH="deadbeefdeadbeef" "$BUILD" ppc "$TMP/pin_bad" > "$TMP/pin_bad.log" 2>&1; then
	fail "build_darlinghost.sh accepted wrong EXPECT_HASH"
fi
grep -q "ABI hash mismatch" "$TMP/pin_bad.log" || fail "missing ABI hash mismatch message"
echo "ok: EXPECT_HASH pins exact table digest"

echo "== 3. dynamic table upgrade check (synthetic trivial table)"
TABLE="$HERE/hostlib/gen/trivial.c" LIB_NAME="trivial" LIB_INDEX="HL_LIB_TEST_TRIVIAL" SKIP_ARM64_CLIENT=1 \
	"$BUILD" all "$TMP/triv" > /dev/null
thash="$(awk '$1 == "abi_hash" { print $2 }' "$TMP/triv/ppc/manifest.txt")"
tcount="$(awk '$1 == "fn_count" { print $2 }' "$TMP/triv/ppc/manifest.txt")"
[ "$tcount" = "14" ] && [ "$thash" != "$HASH" ] || fail "trivial table mismatch: hash=$thash count=$tcount"
echo "ok: builder dynamically tracks alternate hostlib table (hash=$thash fns=$tcount)"

echo "== 4. check_userland.py planted defects"
expect_wrong() { # expect_wrong LABEL SUBSTR CMD...
	local label="$1" want="$2"; shift 2
	if "$@" > "$TMP/$label.out" 2>&1; then
		fail "defect '$label' unexpectedly passed"
	fi
	grep -qF -- "WRONG:" "$TMP/$label.out" || { cat "$TMP/$label.out" >&2; fail "defect '$label' did not emit WRONG:"; }
	grep -qF -- "$want" "$TMP/$label.out" || { cat "$TMP/$label.out" >&2; fail "defect '$label' lacked '$want'"; }
	echo "ok: caught $label"
}

# 4a. Wrong architecture slice
expect_wrong wrong_arch "arch is x86_64, not arm64" \
	python3 -I "$CHECK" "$TMP/all/x86_64/usr/lib/libdarlinghost.dylib" --arch arm64

# 4b. Wrong install name
expect_wrong wrong_install_name "install name is" \
	python3 -I "$CHECK" "$TMP/all/arm64/usr/lib/libdarlinghost.dylib" --arch arm64 --install-name /usr/lib/libother.dylib

# 4c. Flipped byte in ___dh_abi_hash (___DATA,__data) on PPC and x86_64
expect_wrong wrong_hash_ppc "___dh_abi_hash is" \
	python3 -I "$CHECK" "$TMP/all/ppc/usr/lib/libdarlinghost.dylib" --arch ppc --nm "$T-nm" --expect-abi-hash 0000000000000000

cp "$TMP/all/x86_64/usr/lib/libdarlinghost.dylib" "$TMP/flipped_x86_64.dylib"
python3 - "$TMP/flipped_x86_64.dylib" "$HASH" <<'PY'
import sys
p, h = sys.argv[1], bytes.fromhex(sys.argv[2])
d = bytearray(open(p, "rb").read())
i = d.find(h)
assert i != -1, "hash bytes not found"
d[i] ^= 0x01
open(p, "wb").write(d)
PY
expect_wrong flipped_hash_byte "___dh_abi_hash is" \
	python3 -I "$CHECK" "$TMP/flipped_x86_64.dylib" --arch x86_64 --nm "$T-nm" --expect-abi-hash "$HASH"

# 4d. Missing expected export
printf '_dh_missing_sym\n' | cat - "$TMP/all/work/exports_stub.txt" > "$TMP/want_extra.txt"
expect_wrong missing_export "exports differ" \
	python3 -I "$CHECK" "$TMP/all/i386/usr/lib/libdarlinghost.dylib" --arch i386 --nm "$T-nm" --expect-exports "$TMP/want_extra.txt"

# 4e. PPC 10.6 (contains LC_DYLD_INFO_ONLY) rejected by --ppc-105
"$LD64" -arch ppc -dylib -macosx_version_min 10.6 -install_name /usr/lib/libdarlinghost.dylib \
	-o "$TMP/ppc106.dylib" "$TMP/all/ppc/work/stub.o"
expect_wrong ppc_106_dyld_info "forbidden LC_DYLD_INFO" \
	python3 -I "$CHECK" "$TMP/ppc106.dylib" --arch ppc --nm "$T-nm" --ppc-105

# 4f. Chained fixups rejected
printf 'int x = 1; int *p = &x;\n' > "$TMP/cf.c"
clang -arch "$HOST_ARCH" -mmacosx-version-min=11.0 -dynamiclib -Wl,-fixup_chains -install_name /usr/lib/libcf.dylib \
	"$TMP/cf.c" -o "$TMP/cf.dylib"
expect_wrong chained_fixups "forbidden LC_DYLD_CHAINED_FIXUPS" \
	python3 -I "$CHECK" "$TMP/cf.dylib" --arch "$HOST_ARCH"

# 4g. _elfcalls reference rejected
printf 'extern void *elfcalls; void *f(void) { return elfcalls; }\n' > "$TMP/elf.c"
clang -arch "$HOST_ARCH" -mmacosx-version-min=11.0 -dynamiclib -Wl,-not_for_dyld_shared_cache -Wl,-undefined,dynamic_lookup -install_name /usr/lib/libelf.dylib \
	"$TMP/elf.c" -o "$TMP/elf.dylib"
expect_wrong elfcalls_ref "forbidden elfcalls symbol" \
	python3 -I "$CHECK" "$TMP/elf.dylib" --arch "$HOST_ARCH"

# 4h. Host path load command rejected
printf 'int h(void) { return 1; }\n' > "$TMP/h.c"
clang -arch "$HOST_ARCH" -mmacosx-version-min=11.0 -dynamiclib -Wl,-not_for_dyld_shared_cache -install_name /opt/local/lib/libfake.dylib \
	"$TMP/h.c" -o "$TMP/libfake.dylib"
printf 'int h(void); int g(void) { return h(); }\n' > "$TMP/g.c"
clang -arch "$HOST_ARCH" -mmacosx-version-min=11.0 -dynamiclib -Wl,-not_for_dyld_shared_cache -install_name /usr/lib/libg.dylib \
	"$TMP/g.c" "$TMP/libfake.dylib" -o "$TMP/libg.dylib"
expect_wrong host_leak "loads host path: /opt/local/lib/libfake.dylib" \
	python3 -I "$CHECK" "$TMP/libg.dylib" --arch "$HOST_ARCH"

# 4i. Wrong minos rejected
expect_wrong wrong_minos "minos is 11.0, not 10.13" \
	python3 -I "$CHECK" "$TMP/all/arm64/usr/lib/libdarlinghost.dylib" --arch arm64 --minos 10.13

# 4j. Host dependency path with spaces rejected
clang -arch "$HOST_ARCH" -mmacosx-version-min=11.0 -dynamiclib -Wl,-not_for_dyld_shared_cache -install_name "/opt/local/My Lib/libspace.dylib" \
	"$TMP/h.c" -o "$TMP/libspace.dylib"
clang -arch "$HOST_ARCH" -mmacosx-version-min=11.0 -dynamiclib -Wl,-not_for_dyld_shared_cache -install_name /usr/lib/libgs.dylib \
	"$TMP/g.c" "$TMP/libspace.dylib" -o "$TMP/libgs.dylib"
expect_wrong host_leak_spaces "loads host path: /opt/local/My Lib/libspace.dylib" \
	python3 -I "$CHECK" "$TMP/libgs.dylib" --arch "$HOST_ARCH"

# 4k. Host LC_RPATH rejected
clang -arch "$HOST_ARCH" -mmacosx-version-min=11.0 -dynamiclib -Wl,-rpath,/opt/local/lib -install_name /usr/lib/librp.dylib \
	"$TMP/h.c" -o "$TMP/librp.dylib"
expect_wrong host_rpath "contains host LC_RPATH: /opt/local/lib" \
	python3 -I "$CHECK" "$TMP/librp.dylib" --arch "$HOST_ARCH"

# 4l. Forbidden libelfcalls load command rejected
clang -arch "$HOST_ARCH" -mmacosx-version-min=11.0 -dynamiclib -Wl,-not_for_dyld_shared_cache -install_name /usr/lib/libelfcalls.dylib \
	"$TMP/h.c" -o "$TMP/libelfcalls.dylib"
clang -arch "$HOST_ARCH" -mmacosx-version-min=11.0 -dynamiclib -Wl,-not_for_dyld_shared_cache -install_name /usr/lib/libge.dylib \
	"$TMP/g.c" "$TMP/libelfcalls.dylib" -o "$TMP/libge.dylib"
expect_wrong elfcalls_load "loads forbidden Linux/elfcalls library: /usr/lib/libelfcalls.dylib" \
	python3 -I "$CHECK" "$TMP/libge.dylib" --arch "$HOST_ARCH"

# 4m. --subset-of extra symbol rejected
printf '_dh_connect\n' > "$TMP/tiny_superset.txt"
expect_wrong subset_extra "exports outside allowed superset" \
	python3 -I "$CHECK" "$TMP/all/arm64/usr/lib/libdarlinghost.dylib" --arch arm64 --subset-of "$TMP/tiny_superset.txt"

# 4n. --expect-exports rejects extra exported symbol
tail -n +2 "$TMP/all/work/exports_stub.txt" > "$TMP/want_fewer.txt"
expect_wrong extra_export "exports differ" \
	python3 -I "$CHECK" "$TMP/all/i386/usr/lib/libdarlinghost.dylib" --arch i386 --nm "$T-nm" --expect-exports "$TMP/want_fewer.txt"

# 4o. Fat binary rejected
lipo -create "$TMP/all/x86_64/usr/lib/libdarlinghost.dylib" "$TMP/all/i386/usr/lib/libdarlinghost.dylib" -output "$TMP/fat.dylib"
expect_wrong fat_binary "arch is x86_64 i386, not x86_64" \
	python3 -I "$CHECK" "$TMP/fat.dylib" --arch x86_64

# 4p. --ppc-105 on non-ppc arch rejected
expect_wrong ppc105_wrong_arch "--ppc-105 requires --arch ppc" \
	python3 -I "$CHECK" "$TMP/all/x86_64/usr/lib/libdarlinghost.dylib" --arch x86_64 --ppc-105

# 4q. Malformed --expect-abi-hash fails with exit 2
if python3 -I "$CHECK" "$TMP/all/ppc/usr/lib/libdarlinghost.dylib" --arch ppc --nm "$T-nm" --expect-abi-hash bad > "$TMP/badhash.out" 2>&1; then
	fail "check_userland.py accepted malformed --expect-abi-hash"
fi
grep -qF "must be 16 hex digits" "$TMP/badhash.out" || fail "missing malformed hash message"
echo "ok: caught malformed_abi_hash"

echo "userland_darlinghost_test OK"
