#!/bin/bash
# SPDX-License-Identifier: GPL-3.0-only
# Builds /usr/lib/libdarlinghost.dylib across all 4 macOS-host guest architectures from one hostlib table:
#   arm64   native guest client (src/desktop-integration/darlinghost/tools/build_client.sh guest)
#   x86_64  trap stub (hostlib-stubgen.py x86_64, minos 10.6)
#   i386    trap stub (hostlib-stubgen.py i386, minos 10.6, requires cctools ld64)
#   ppc     trap stub (hostlib-stubgen.py ppc, minos 10.5 without LC_DYLD_INFO, requires cctools ld64/as/nm)
#
# Usage: build_darlinghost.sh <arm64|x86_64|i386|ppc|all> <OUT>
# Env:
#   LD64         path to cctools-port powerpc-apple-darwin8-ld (auto-detected under build-macos/toolchain)
#   TABLE        path to gen/<lib>.c (default: src/startup/mldr/emu/hostlib/gen/libdarlinghost.c)
#   LIB_NAME     symbol suffix of emu_hl_lib_<name> (default: libdarlinghost)
#   LIB_INDEX    slot index macro from hl_slots.h (default: HL_LIB_LIBDARLINGHOST)
#   EXPECT_HASH  optional 16-hex digest; build fails if hl_dump reports a different hash
#   SKIP_ARM64_CLIENT=1  skip arm64 client build (useful only when testing custom non-libdarlinghost tables)
set -euo pipefail

HERE="$(cd "$(dirname "$0")" && pwd)"
REPO="$(cd "$HERE/../../../../.." && pwd)"
MH="$REPO/src/startup/mldr/macos/hostlib"
. "$REPO/src/startup/mldr/macos/host/host_arch.sh"

usage() {
	echo "usage: build_darlinghost.sh <arm64|x86_64|i386|ppc|all> <OUT>" >&2
	exit 2
}

[ $# -eq 2 ] || usage
ARCH_REQ="$1"
OUT_ARG="$2"

case "$ARCH_REQ" in
arm64 | x86_64 | i386 | ppc) ARCHS=("$ARCH_REQ") ;;
all) ARCHS=(arm64 x86_64 i386 ppc) ;;
*) echo "FAIL: unknown arch '$ARCH_REQ' (want arm64, x86_64, i386, ppc, or all)" >&2; exit 2 ;;
esac

TABLE="${TABLE:-$REPO/src/startup/mldr/emu/hostlib/gen/libdarlinghost.c}"
LIB_NAME="${LIB_NAME:-libdarlinghost}"
LIB_INDEX="${LIB_INDEX:-HL_LIB_LIBDARLINGHOST}"
EXPECT_HASH="${EXPECT_HASH:-}"

[ -f "$TABLE" ] || { echo "FAIL: missing hostlib table $TABLE" >&2; exit 2; }
[[ "$LIB_NAME" =~ ^[A-Za-z_][A-Za-z0-9_]*$ ]] || { echo "FAIL: invalid LIB_NAME '$LIB_NAME'" >&2; exit 2; }
[[ "$LIB_INDEX" =~ ^[A-Za-z_][A-Za-z0-9_]*$ ]] || { echo "FAIL: invalid LIB_INDEX '$LIB_INDEX'" >&2; exit 2; }
if [ -n "$EXPECT_HASH" ] && ! [[ "$EXPECT_HASH" =~ ^[0-9a-fA-F]{16}$ ]]; then
	echo "FAIL: EXPECT_HASH must be 16 hex digits, got '$EXPECT_HASH'" >&2
	exit 2
fi
EXPECT_HASH="$(printf '%s' "$EXPECT_HASH" | tr 'A-F' 'a-f')"

if [ -z "${LD64:-}" ]; then
	cand="$REPO/build-macos/toolchain/prefix/bin/powerpc-apple-darwin8-ld"
	if [ -x "$cand" ]; then LD64="$cand"; fi
fi

mkdir -p "$OUT_ARG"
OUT="$(cd "$OUT_ARG" && pwd -P)"
WORK="$OUT/work"
mkdir -p "$WORK"

# Build hl_dump for HOST_ARCH so the same script runs on arm64 and x86_64 macOS hosts.
clang -arch "$HOST_ARCH" -O2 -Wall -Werror \
	-DHL_LIB="$LIB_NAME" -DHL_LIB_INDEX="$LIB_INDEX" \
	"$MH/hl_dump.c" "$TABLE" -o "$WORK/hl_dump"

"$WORK/hl_dump" > "$WORK/dump.txt"
ABI_HASH="$(awk '$1 == "hash" { print $2; exit }' "$WORK/dump.txt")"
FN_COUNT="$(awk '$1 == "func" { c++ } END { print c + 0 }' "$WORK/dump.txt")"
[ -n "$ABI_HASH" ] && [ "$FN_COUNT" -gt 0 ] || { echo "FAIL: malformed hl_dump output in $WORK/dump.txt" >&2; exit 1; }

if [ -n "$EXPECT_HASH" ] && [ "$ABI_HASH" != "$EXPECT_HASH" ]; then
	echo "FAIL: ABI hash mismatch: table has $ABI_HASH ($FN_COUNT fns), EXPECT_HASH=$EXPECT_HASH" >&2
	exit 1
fi

{
	awk '$1 == "func" { print "_" $3 }' "$WORK/dump.txt"
	echo "___dh_abi_hash"
} | LC_ALL=C sort > "$WORK/exports_stub.txt"

awk '$1 == "func" { print "_" $3 }' "$WORK/dump.txt" | LC_ALL=C sort > "$WORK/exports_client.txt"

write_manifest() { # write_manifest ARCH DYLIB MINOS KIND
	local a="$1" dylib="$2" minos="$3" kind="$4" sha exp_count
	sha="$(shasum -a 256 "$dylib" | awk '{ print $1 }')"
	{
		printf 'arch %s\n' "$a"
		printf 'kind %s\n' "$kind"
		printf 'install_name /usr/lib/libdarlinghost.dylib\n'
		printf 'minos %s\n' "$minos"
		if [ "$kind" = client ]; then
			exp_count="$(nm -gU "$dylib" | awk 'NF { c++ } END { print c + 0 }')"
			printf 'table_abi_hash %s\n' "$ABI_HASH"
			printf 'table_fn_count %s\n' "$FN_COUNT"
			printf 'exported_count %s\n' "$exp_count"
		else
			printf 'abi_hash %s\n' "$ABI_HASH"
			printf 'fn_count %s\n' "$FN_COUNT"
		fi
		printf 'sha256 %s\n' "$sha"
	} > "$OUT/$a/manifest.txt"
}

for a in "${ARCHS[@]}"; do
	mkdir -p "$OUT/$a/usr/lib" "$OUT/$a/work"
	DST="$OUT/$a/usr/lib/libdarlinghost.dylib"
	case "$a" in
	arm64)
		if [ "${SKIP_ARM64_CLIENT:-0}" = 1 ]; then
			echo "skip: arm64 client (SKIP_ARM64_CLIENT=1)"
			continue
		fi
		"$REPO/src/desktop-integration/darlinghost/tools/build_client.sh" guest "$OUT/$a/work"
		cp "$OUT/$a/work/libdarlinghost.dylib" "$DST"
		python3 -I "$HERE/check_userland.py" "$DST" \
			--arch arm64 \
			--install-name /usr/lib/libdarlinghost.dylib \
			--minos 11.0 \
			--subset-of "$WORK/exports_client.txt"
		write_manifest arm64 "$DST" 11.0 client
		echo "ok: arm64 client $DST (table=$ABI_HASH fns=$FN_COUNT)"
		continue
		;;
	esac

	python3 -I "$MH/hostlib-stubgen.py" "$a" "$WORK/dump.txt" > "$OUT/$a/work/stub.s"

	if [ "$a" = ppc ]; then
		[ -n "${LD64:-}" ] && [ -f "${LD64}" ] && [ -x "${LD64}" ] || { echo "FAIL: ppc requires LD64 (cctools-port powerpc-apple-darwin8-ld)" >&2; exit 2; }
		T="${LD64%-ld}"
		[ -f "$T-as" ] && [ -x "$T-as" ] && [ -f "$T-nm" ] && [ -x "$T-nm" ] || { echo "FAIL: ppc requires $T-as and $T-nm alongside $LD64" >&2; exit 2; }
		"$T-as" -arch ppc -o "$OUT/$a/work/stub.o" "$OUT/$a/work/stub.s"
		"$LD64" -arch ppc -dylib -macosx_version_min 10.5 -sdk_version 10.5 \
			-install_name /usr/lib/libdarlinghost.dylib \
			-o "$DST" "$OUT/$a/work/stub.o"
		python3 -I "$HERE/check_userland.py" "$DST" \
			--arch ppc \
			--nm "$T-nm" \
			--install-name /usr/lib/libdarlinghost.dylib \
			--minos 10.5 \
			--ppc-105 \
			--expect-abi-hash "$ABI_HASH" \
			--expect-exports "$WORK/exports_stub.txt"
		write_manifest ppc "$DST" 10.5 stub
	elif [ "$a" = i386 ]; then
		[ -n "${LD64:-}" ] && [ -f "${LD64}" ] && [ -x "${LD64}" ] || { echo "FAIL: i386 requires LD64 (cctools-port powerpc-apple-darwin8-ld)" >&2; exit 2; }
		T="${LD64%-ld}"
		[ -f "$T-nm" ] && [ -x "$T-nm" ] || { echo "FAIL: i386 requires $T-nm alongside $LD64" >&2; exit 2; }
		clang -target i386-apple-macos10.6 -c "$OUT/$a/work/stub.s" -o "$OUT/$a/work/stub.o"
		"$LD64" -arch i386 -dylib -macosx_version_min 10.6 -sdk_version 10.6 \
			-install_name /usr/lib/libdarlinghost.dylib \
			-o "$DST" "$OUT/$a/work/stub.o"
		python3 -I "$HERE/check_userland.py" "$DST" \
			--arch i386 \
			--nm "$T-nm" \
			--install-name /usr/lib/libdarlinghost.dylib \
			--minos 10.6 \
			--expect-abi-hash "$ABI_HASH" \
			--expect-exports "$WORK/exports_stub.txt"
		write_manifest i386 "$DST" 10.6 stub
	else
		[ -n "${LD64:-}" ] && [ -f "${LD64}" ] && [ -x "${LD64}" ] || { echo "FAIL: x86_64 stub requires LD64 (cctools-port powerpc-apple-darwin8-ld)" >&2; exit 2; }
		T="${LD64%-ld}"
		[ -f "$T-nm" ] && [ -x "$T-nm" ] || { echo "FAIL: x86_64 stub requires $T-nm alongside $LD64" >&2; exit 2; }
		clang -target x86_64-apple-macos10.6 -c "$OUT/$a/work/stub.s" -o "$OUT/$a/work/stub.o"
		"$LD64" -arch x86_64 -dylib -macosx_version_min 10.6 -sdk_version 10.6 \
			-install_name /usr/lib/libdarlinghost.dylib \
			-o "$DST" "$OUT/$a/work/stub.o"
		python3 -I "$HERE/check_userland.py" "$DST" \
			--arch x86_64 \
			--nm "$T-nm" \
			--install-name /usr/lib/libdarlinghost.dylib \
			--minos 10.6 \
			--expect-abi-hash "$ABI_HASH" \
			--expect-exports "$WORK/exports_stub.txt"
		write_manifest x86_64 "$DST" 10.6 stub
	fi
	echo "ok: $a stub $DST (hash=$ABI_HASH fns=$FN_COUNT)"
done
