#!/bin/bash
# SPDX-License-Identifier: GPL-3.0-only
# End-to-end test for DH_KIND_GL: Legacy 2.1 cube + Core 3.2 RTT/textured quad + resize + dh_present + hostile inputs.
# Usage: gl_cube_e2e.sh [ARCH]   (env: EXTRA_CFLAGS). Prints "gl_cube_e2e OK".
set -euo pipefail

HERE=$(cd "$(dirname "$0")" && pwd)
ROOT=$(cd "$HERE/../../../.." && pwd)
DH=$ROOT/src/desktop-integration/darlinghost
MS=$ROOT/src/startup/mldr/macos/machsrv
. "$ROOT/src/startup/mldr/macos/host/host_arch.sh"
ARCH=${1:-${ARCH:-$HOST_ARCH}}
run() { if [ "$ARCH" = "$HOST_ARCH" ]; then "$@"; else arch -"$ARCH" "$@"; fi; }

mkdir -p /tmp/claude
T=$(mktemp -d /tmp/claude/gl-e2e.XXXXXX)
echo "gl_cube_e2e: work dir $T (arch=$ARCH)"
mkdir -p "$T/obj"

EXTRA=()
if [ -n "${EXTRA_CFLAGS:-}" ]; then read -r -a EXTRA <<< "$EXTRA_CFLAGS"; fi
CF=(-arch "$ARCH" -O2 -Wall -Wextra -Werror -Wno-deprecated-declarations -I"$DH/include" -I"$DH/provider" -I"$MS" ${EXTRA[@]+"${EXTRA[@]}"})

clang "${CF[@]}" -fobjc-arc "$HERE/gl_ref.m" -framework Foundation -framework OpenGL -o "$T/gl_ref"
run "$T/gl_ref" legacy "$T/legacy.bgra"
run "$T/gl_ref" core "$T/core.bgra"

GOBJS=()
for f in "$DH/provider/gl"/gl_{ctl,exec_state,exec_core}.m; do
	o="$T/obj/$(basename "$f").o"
	clang "${CF[@]}" -fobjc-arc -I"$DH/provider/gl" -c "$f" -o "$o"
	GOBJS+=("$o")
done
W=$DH/provider/window
clang "${CF[@]}" -DDH_ONSCREEN -DDH_KIND_GL -I"$W" -fobjc-arc \
	"$DH/provider/dh_provider.c" "$DH/provider/dh_bootstrap_raw.c" "$DH/provider/dh_region.c" \
	"$W/dh_window.c" "$W/dh_window_draw.c" "$W/dh_draw.c" "$W/dh_window_screen.m" "$W/dh_window_menu.m" \
	"${GOBJS[@]}" -framework AppKit -framework Carbon -framework QuartzCore -framework IOSurface \
	-framework Foundation -framework OpenGL -o "$T/dh-provider"
clang "${CF[@]}" "$DH/provider/dh_run.c" "$DH/provider/dh_bootstrap_raw.c" \
	"$MS/machsrv.c" "$MS/xpc_lookup.c" "$MS/xpc_dict.c" "$MS/proxy.c" -o "$T/dh-run"

CL_OBJS=()
for f in "$DH/client/"*.c; do
	o="$T/obj/cl_$(basename "$f" .c).o"
	clang "${CF[@]}" -DDH_HOST_SIDE -Wno-unused-parameter -I"$DH/client" -c "$f" -o "$o"
	CL_OBJS+=("$o")
done
clang "${CF[@]}" -DDH_HOST_SIDE -c "$DH/provider/dh_bootstrap_raw.c" -o "$T/obj/cl_bs.o"
libtool -static -o "$T/libdarlinghost_host.a" "${CL_OBJS[@]}" "$T/obj/cl_bs.o"

clang "${CF[@]}" -DDH_HOST_SIDE "$HERE/gl_cube_test.c" "$T/libdarlinghost_host.a" -o "$T/gl_cube_test"
for b in dh-provider dh-run gl_cube_test; do codesign -s - -f "$T/$b"; done

run perl -e 'alarm 120; exec @ARGV' "$T/dh-run" --test --offscreen --provider "$T/dh-provider" -- \
	"$T/gl_cube_test" "$T/legacy.bgra" "$T/core.bgra"
echo "gl_cube_e2e OK ($ARCH)"
