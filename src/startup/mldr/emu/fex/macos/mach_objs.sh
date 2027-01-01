#!/bin/bash
# SPDX-License-Identifier: GPL-3.0-only
# mach_objs.sh OUT_DIR: the guest Mach files that fex_host links, as OUT_DIR/guest_mach.a, for the host's architecture.
# Every script that links fex_host from its own objects calls this one.
set -euo pipefail
SRC="$(cd "$(dirname "$0")/../../../macos" && pwd)"
. "$SRC/host/host_arch.sh"
OUT="$1"
mkdir -p "$OUT/guest_mach"
objs=()
for f in guest_mach guest_mach_calls guest_mach_vm guest_mach_sync guest_mach_msg guest_mach_kmsg; do
	clang -arch "$HOST_ARCH" -O2 -Wall -Wextra -Werror -I"$SRC" -c "$SRC/$f.c" -o "$OUT/guest_mach/$f.o"
	objs+=("$OUT/guest_mach/$f.o")
done
rm -f "$OUT/guest_mach.a"
ar -rcs "$OUT/guest_mach.a" "${objs[@]}"
