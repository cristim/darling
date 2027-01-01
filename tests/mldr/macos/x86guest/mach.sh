#!/bin/bash
# SPDX-License-Identifier: GPL-3.0-only
# mach.c under a built fex_host: HOST=/path/to/fex_host tests/mldr/macos/x86guest/mach.sh. Env: OUT.
set -euo pipefail
HERE="$(cd "$(dirname "$0")" && pwd)"
REPO="$(cd "$HERE/../../../.." && pwd)"
LIBSYS_DIR="$REPO/src/startup/mldr/macos/libsystem"
OUT="${OUT:-$REPO/build-macos/tests}/x86_mach"
HOST="${HOST:?set HOST to a built fex_host}"
rm -rf "$OUT/lib"; mkdir -p "$OUT/lib/tbd"
"$LIBSYS_DIR/build.sh" "$LIBSYS_DIR" "$OUT/lib" x86_64 > "$OUT/lib/build.log" 2>&1 || { cat "$OUT/lib/build.log"; exit 1; }
cp "$LIBSYS_DIR/libSystem_x86_64.tbd" "$OUT/lib/tbd/libSystem.tbd"
clang -arch x86_64 -O1 -Wall -Wextra -Werror -fno-stack-protector -ffreestanding -fno-builtin -mno-red-zone -nostdlib -Wl,-e,_main \
	-Wl,-no_fixup_chains -Wl,-bind_at_load -L"$OUT/lib/tbd" -lSystem "$HERE/mach.c" -o "$OUT/mach"
codesign -s - -f "$OUT/mach" 2> /dev/null
run() { rc=0; perl -e 'alarm 25; exec @ARGV' "$HOST" --alarm 20 --libsystem "$OUT/lib/libSystem.B.dylib" "$OUT/mach" "$@" > "$OUT/o.out" 2> "$OUT/o.err" || rc=$?; }
run
[ "$rc" = 0 ] || { echo "FAIL: step $rc: $(tail -3 "$OUT/o.err")"; exit 4; }
echo "  ok: traps, mach_msg, mach_msg2 and a kernel call from an x86_64 guest"
run unknown
[ "$rc" = 70 ] && grep -q "unsupported mach trap 70" "$OUT/o.err" || { echo "FAIL: unknown trap: rc=$rc $(tail -3 "$OUT/o.err")"; exit 4; }
echo "  ok: an unknown trap ends the guest by name"
echo "x86_64 mach guest OK"
