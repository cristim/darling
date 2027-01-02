#!/bin/bash
# SPDX-License-Identifier: GPL-3.0-only
# guest_mach_calls.c on a real gmem window, for the host's architecture, then planted defects that a named row must catch.
# No emulator. Env: OUT, MUT=0 skips the planted defects, ONLY="name ..." runs those alone.
set -euo pipefail
HERE="$(cd "$(dirname "$0")" && pwd)"
REPO="$(cd "$HERE/../../.." && pwd)"
SRC="$REPO/src/startup/mldr/macos"
. "$SRC/host/host_arch.sh"
OUT="${OUT:-$REPO/build-macos/tests}/guest_mach_calls"
mkdir -p "$OUT"
FILES=(guest_mach_calls.c guest_mach_vm.c guest_mach_sync.c guest_mach_msg.c guest_mach_kmsg.c guest_mach.c gmem.c guest_sys.c winalloc.c)
unit() { # SRC_DIR NAME: build against that source dir and run; output in $OUT/NAME.out
	local objs=() f
	for f in "${FILES[@]}"; do
		local extra=()
		[ "$f" != gmem.c ] || extra=(-fno-builtin -ffreestanding -fno-stack-protector)
		clang -arch "$HOST_ARCH" -O2 -Wall -Wextra -Werror "${extra[@]+"${extra[@]}"}" -I"$1" -I"$SRC" -c "$1/$f" -o "$OUT/$2.$f.o" || return 99
		objs+=("$OUT/$2.$f.o")
	done
	clang -arch "$HOST_ARCH" -O2 -Wall -Wextra -Werror -I"$1" -I"$SRC" "$HERE/guest_mach_calls_unit.c" "${objs[@]}" -o "$OUT/$2" || return 99
	perl -e 'alarm 60; exec @ARGV' "$OUT/$2" > "$OUT/$2.out" 2>&1
}
echo "== guest_mach_calls unit ($HOST_ARCH)"
unit "$SRC" unit || { echo "FAIL: rc=$?"; cat "$OUT/unit.out"; exit 4; }
echo "  $(tail -1 "$OUT/unit.out")"
[ "${MUT:-1}" = 1 ] || exit 0
nfail=0
probe() { # NAME FILE OLD NEW: a copy of the sources with OLD (once in FILE) replaced must fail a named row
	[ -z "${ONLY:-}" ] || case " $ONLY " in *" $1 "*) ;; *) return 0 ;; esac
	local d; d="$(mktemp -d "$OUT/mut_$1.XXXXXX")"; cp "$SRC"/*.c "$SRC"/*.h "$d"; cp -R "$SRC/host" "$d/host"
	python3 -I - "$d/$2" "$3" "$4" <<'PY' || { echo "FAIL: probe $1: pattern not unique"; nfail=$((nfail+1)); return 0; }
import sys
p, old, new = sys.argv[1:]
s = open(p).read()
assert s.count(old) == 1
open(p, "w").write(s.replace(old, new))
PY
	local rc=0; unit "$d" "mt_$1" || rc=$?
	if [ "$rc" = 99 ]; then echo "FAIL: probe $1 did not build"; nfail=$((nfail+1))
	elif [ "$rc" = 0 ] || ! grep -q '^FAIL .*guest_mach_calls_unit\.c:[0-9]*: ' "$OUT/mt_$1.out"; then
		echo "FAIL: probe $1 made no row fail by name (rc=$rc)"; nfail=$((nfail+1))
	else echo "  ok: probe $1 caught ($(grep -m1 '^FAIL' "$OUT/mt_$1.out" | sed "s|^FAIL [^ ]*/||" | cut -c1-70))"; fi
}
echo "== planted defects"
C=guest_mach_calls.c
probe timebase_order $C 'gmc_store(g, b, g->clock.numer, 4);' 'memcpy(b, &g->clock.numer, 4);'
probe host_kind $C 'gmc_give(g, g->host, GMC_HOST);' 'gmc_give(g, g->host, GMC_PORT);'
probe foreign_name $C 'if (!gmc_has(g, name)) return KERN_INVALID_NAME;' '(void)0;'
probe self_dropped $C 'if (self) return KERN_SUCCESS;' '(void)0;'
probe second_word $C 'return be_of(c->g) ? first << 32 | second : second << 32 | first;' 'return second << 32 | first;'
probe vm_overwrite guest_mach_vm.c 'if (!anywhere && (flags & VM_FLAGS_OVERWRITE)) {' 'if (!anywhere) {'
probe vm_mask guest_mach_vm.c 'const uint64_t align = mask + 1 > GMEM_PAGE ? mask + 1 : 0;' 'const uint64_t align = 0;'
probe vm_task guest_mach_vm.c 'if ((mach_port_name_t)gmc_word(c) != mach_task_self()) return KERN_INVALID_TASK;' '(void)gmc_word(c);'
probe dest_unchecked guest_mach_msg.c 'if (to == GMC_NONE) goto out;' '(void)0;'
probe rights_unchecked guest_mach_msg.c 'if (c.bad) {' 'if (0) {'
probe msg2_header guest_mach_msg.c 'if (m->hdr) {' 'if (0) {'
probe retried_in_host guest_mach_msg.c 'MACH_RCV_MSG | MACH_RCV_INTERRUPT |' 'MACH_RCV_MSG |'
probe reply_id guest_mach_kmsg.c 'gmc_store(g, out + 20, id + 100, 4);' 'gmc_store(g, out + 20, id, 4);'
probe cpu_type guest_mach_kmsg.c 'info[3] = g->abi' '(void)g->abi; if (0) info[3] = g->abi'
probe no_name_check guest_mach_sync.c 'if (!gmc_has(g, a) || !gmc_has(g, b)) return KERN_INVALID_NAME;' '(void)0;'
probe clock_deadline guest_mach_sync.c 'mach_wait_until(deadline(g, gmc_u64(c), true));' 'mach_wait_until(gmc_u64(c));'
probe clock_arm guest_mach_sync.c 'mk_timer_arm(name, deadline(g, gmc_u64(c), true));' 'mk_timer_arm(name, gmc_u64(c));'
probe clock_timebase $C 'gmc_store(g, b, g->clock.numer, 4);' 'gmc_store(g, b, 125, 4);'
probe special_reply_port $C 'const mach_port_t p = thread_get_special_reply_port();' 'const mach_port_t p = mach_reply_port();'
probe task_threads_3402 guest_mach_kmsg.c 'r->empty_ool_ports = true;' 'r->empty_ool_ports = false;'
[ "$nfail" = 0 ] || { echo "FAIL: $nfail planted defects were not caught"; exit 6; }
echo "guest_mach_calls_unit OK"
