#!/bin/bash
# SPDX-License-Identifier: GPL-3.0-only
# Planted defects: each changes one thing in a copy of the sources, and dyld.sh must fail at the named row.
# Env: OUT; PROBES, names to run (default all); HOSTBUILD, a command "HOSTBUILD OUTDIR TREE" that leaves OUTDIR/fex_host (default: run.sh).
set -euo pipefail
HERE="$(cd "$(dirname "$0")" && pwd)"
REPO="$(cd "$HERE/../../../.." && pwd)"
OUT="${OUT:-$REPO/build-macos/x86dyld-probes}"
mkdir -p "$OUT/tree/src/startup"
OUT="$(cd "$OUT" && pwd -P)"
T="$OUT/tree"
cp -R "$REPO/src/startup/mldr" "$T/src/startup/"
M=src/startup/mldr/macos
F=src/startup/mldr/emu/fex/macos/fex_host.cpp

hostbuild() {
	if [ -n "${HOSTBUILD:-}" ]; then
		$HOSTBUILD "$1" "$T"
	else
		env BUILD_ONLY=1 HOST_OUT="$1" MLDR_DIR="$T/$M" FEX_HOST_SRC="$T/$F" "$REPO/src/startup/mldr/emu/fex/macos/run.sh"
	fi
}

fail=0
# probe NAME ROW FILE OLD NEW
probe() {
	local name="$1" row="$2" file="$3"
	case " ${PROBES:-$1} " in *" $1 "*) ;; *) return ;; esac
	cp "$T/$file" "$OUT/saved"
	python3 -I -c '
import sys
p, a, b = sys.argv[1:]
s = open(p).read()
assert s.count(a) == 1, "probe text found %d times: %s" % (s.count(a), a)
open(p, "w").write(s.replace(a, b))' "$T/$file" "$4" "$5"
	rm -f "$OUT/h/fex_host"
	hostbuild "$OUT/h" > "$OUT/build-$name.log" 2>&1 || true
	cp "$OUT/saved" "$T/$file"
	if [ ! -x "$OUT/h/fex_host" ]; then
		echo "FAIL: $name: no host, see $OUT/build-$name.log"
		fail=1
		return
	fi
	# the file stays changed for the unit test's build of the headers too
	cp "$T/$file" "$OUT/saved"
	python3 -I -c 'import sys; p, a, b = sys.argv[1:]; s = open(p).read(); open(p, "w").write(s.replace(a, b))' "$T/$file" "$4" "$5"
	local rc=0
	env HOST="$OUT/h/fex_host" OUT="$OUT/run" MLDR_DIR="$T/$M" "$HERE/dyld.sh" > "$OUT/run-$name.log" 2>&1 || rc=$?
	cp "$OUT/saved" "$T/$file"
	if [ "$rc" != 0 ] && grep -q "^FAIL: $row:" "$OUT/run-$name.log"; then
		echo "ok: $name caught by $row"
	else
		echo "FAIL: $name: rc=$rc, no row $row"
		grep '^FAIL' "$OUT/run-$name.log" | head -3 || true
		fail=1
	fi
}

mkdir -p "$OUT/h"
probe misaligned lc_main $M/guest_start.h '+ 16 - s->word;' '+ 16;'
probe wrong_mh lc_main $M/guest_dyld.h 'in->prog->header, (' 'in->prog->header + 4096, ('
probe keeps_dyld_vars lc_main $M/guest_dyld.h 'if (strncmp(v, "DYLD_", 5) == 0)' 'if (strncmp(v, "DYLD_", 5) == 99999)'
probe guard_no_nul lc_main $M/guest_start.h '& mask & ~0xffull));' '& mask) | 1);'
probe half_stack lc_main $M/guest_dyld.h 'in->stack_hi, GUEST_DYLD_STACK, random' 'in->stack_hi, GUEST_DYLD_STACK / 2, random'
probe no_root_hiding_of_exe unixthread $F 'guest_sys_show(&g_sys, realpath(path, real) ? real : path, shown, sizeof shown),' 'realpath(path, real) ? real : path,'
probe binder_lost binder_default $F 'if (!g_sys.vchroot || g_is32 || g_ndylibs ||' 'if (!g_sys.vchroot || g_is32 ||'
probe translated_bit bsd_commpage_translated $F '&= ~0x40;' '&= ~0;'
probe sees_others bsd_pidpath_other $M/guest_bsd.h 'if (pid != getpid())' 'if (pid == 0)'
probe short_ok bsd_short $M/guest_bsd.h 'return old && n < len ? ENOMEM : 0;' 'return 0;'
probe host_page bsd_pagesize $M/guest_bsd.h '{ "hw.pagesize", 6, 7, GB_U64, 0, GUEST_BSD_PAGE },' '{ "hw.pagesize", 6, 7, GB_U64, 0, 16384 },'
probe kill_blocked bsd_mask_read $M/guest_bsd.h 'b->sigmask &= ~((1u << 8) | (1u << 16));' 'b->sigmask &= ~(1u << 16);'

[ "$fail" = 0 ] && echo "x86guest dyld: all planted defects caught"
exit "$fail"
