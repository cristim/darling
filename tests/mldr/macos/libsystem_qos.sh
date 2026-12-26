#!/bin/bash
# SPDX-License-Identifier: GPL-3.0-only
# Differential test: the same QoS / workloop / setschedparam matrix runs as a host probe against the live macOS libSystem and as a
# -O2 guest under dyld + launch against the private libSystem; the outputs must be identical. Mutation probes must each break it.
. "$(dirname "$0")/mach_common.sh"
DYLD_DIR="$MLDR/dyld-port"
PREBUILT_DYLD_DIR="${PREBUILT_DYLD_DIR:-${DYLD_OUT:-$REPO/build-macos/dyld/out}}"
TM="$OUT/libsystem/qos_rt"
R="$TM/root"
cleanup() {
	if [ -n "${OUT:-}" ]; then
		rm -rf "$OUT/libsystem"/msrc_qos_* "$OUT/libsystem"/mm_qos_*
	fi
}
trap cleanup EXIT
mach_build

mkdir -p "$TM" "$R/usr/lib" "$R/app"
if [ ! -x "$PREBUILT_DYLD_DIR/dyld" ]; then
	OUT="$PREBUILT_DYLD_DIR" "$DYLD_DIR/build.sh" > "$TM/dyld.build" 2>&1 || { tail -20 "$TM/dyld.build"; exit 2; }
fi
CF=(-arch arm64 -O2 -Wall -Wextra -Werror -fno-stack-protector -ffreestanding -fno-builtin -I"$MLDR" -I"$REPO/src/startup/mldr")
clang "${CF[@]}" -c "$MLDR/macho_map.c" -o "$TM/macho_map.o"
clang "${CF[@]}" -c "$MLDR/gmem.c" -o "$TM/gmem.o"
clang "${CF[@]}" -c "$DYLD_DIR/launch.c" -o "$TM/launch.o"
clang -arch arm64 -nostdlib -Wl,-e,_start -L"$SDK/usr/lib" -lSystem "$TM/macho_map.o" "$TM/gmem.o" "$TM/launch.o" -o "$TM/launch"
codesign -s - -f "$TM/launch" 2> /dev/null
cp "$PREBUILT_DYLD_DIR/dyld" "$TM/dyld"
codesign -s - -f "$TM/dyld" 2> /dev/null

echo "== host probe"
clang -O2 -Wall -Werror -I"$HERE" "$HERE/libsystem_qos_host.c" -o "$TM/qos_host"
bound "$TM/qos_host" > "$TM/host.out" || { echo "FAIL: host probe rc=$?"; exit 4; }

clang -arch arm64 -O2 -fno-stack-protector -ffreestanding -fno-builtin -Wall -Werror -nostdlib -Wl,-e,_main \
	-Wl,-no_fixup_chains -L"$MD/tbd" -lSystem -I"$HERE" "$HERE/libsystem_qos_guest.c" -o "$R/app/qos"
codesign -s - -f "$R/app/qos" 2> /dev/null
R="$(cd "$R" && pwd -P)"

# qos_diff DYLIB: guest output must equal the host's and be long enough to mean something; the diff is left in $TM/diff.out
qos_diff() {
	rc=0
	cp "$1" "$R/usr/lib/libSystem.B.dylib" || return 1
	bound "$TM/launch" --root "$R" "$TM/dyld" "$R/app/qos" > "$TM/guest.out" 2> "$TM/guest.err" || rc=$?
	[ "$rc" = 0 ] && [ "$(wc -l < "$TM/host.out")" -gt 100 ] && diff "$TM/host.out" "$TM/guest.out" > "$TM/diff.out"
}

echo "== guest vs host (differential)"
qos_diff "$MD/libSystem.B.dylib" || { echo "FAIL: guest rc=$rc differs from host"; cat "$TM/diff.out"; head -c 300 "$TM/guest.err"; exit 4; }
echo "  ok: $(wc -l < "$TM/host.out" | tr -d ' ') lines identical"

echo "== mutation probes (each must break the differential)"
probe() { # NAME FILE SED
	mach_mutate "qos_$1" "$2" "$3"
	! qos_diff "$MUT" || { echo "FAIL: mutation $1 not caught"; exit 6; }
	echo "  ok: $1 caught (rc=$rc)"
}
probe tier_0x05 libsystem_pthread.c 's/case 0x05: tier = 1; break;/case 0x05: tier = 3; break;/'
probe bsdthread_cmd libsystem_pthread.c 's/return __bsdthread_ctl(0x800, tier, kflags, 0);/return __bsdthread_ctl(0x801, tier, kflags, 0);/'
probe rr_count libsystem_pthread.c 's/policy == SCHED_RR ? 2 : 1/policy == SCHED_RR ? 1 : 1/'
probe set_limit_fixed libsystem_mach.c 's/m.body\[4 + count\] = 1;/m.body[9] = 1;/'
probe wl_version libsystem_pthread.c 's/= { 32, 0, handle, 0, 0, 0, 0 };/= { 28, 0, handle, 0, 0, 0, 0 };/'
probe wl_ret libsystem_pthread.c 's/return __kqueue_workloop_ctl(2, 0, &p, sizeof p) < 0 ? \*__error() : 0;/return __kqueue_workloop_ctl(2, 0, \&p, sizeof p) < 0 ? 0 : 0;/'
probe qos_unspec libsystem_pthread.c 's/case 0: case 0x15: tier = 4; break;/case 0x15: tier = 4; break;/'

# registration after the done signal: the parent returns while the child is still unregistered (the delay makes the race certain)
probe done_before_reg_delay libsystem_thread.c 's/^\tregister_self((void \*)((u64)&stack_marker & ~15ul));$/\t(void)stack_marker;/; s/^\tlibsystem_wake_word(&b->done, 1);$/\tlibsystem_wake_word(\&b->done, 1); for (volatile int i_ = 0; i_ < 3000000; i_++) {} { volatile char sm_ = 0; register_self((void *)((u64)\&sm_ \& ~15ul)); }/'

mach_no_strays
[ "$fail" = 0 ] && echo "libsystem_qos OK"
