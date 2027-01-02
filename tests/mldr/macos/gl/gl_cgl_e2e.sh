#!/bin/bash
# SPDX-License-Identifier: GPL-3.0-only
# End-to-end test for DARLING_HOST_GL (OpenGL.framework over dh_gl_*):
# compiles libOpenGL_host.dylib with zero host OpenGL linkage, checks OpenLara 65/65 + Cocotron CGL exports,
# and runs gl_cgl_test against dh-provider under dh-run --offscreen.
set -euo pipefail

HERE=$(cd "$(dirname "$0")" && pwd)
ROOT=$(cd "$HERE/../../../.." && pwd)
DH=$ROOT/src/desktop-integration/darlinghost
OGL=$ROOT/src/frameworks/OpenGL
MS=$ROOT/src/startup/mldr/macos/machsrv
. "$ROOT/src/startup/mldr/macos/host/host_arch.sh"
ARCH=${1:-${ARCH:-$HOST_ARCH}}
run() { if [ "$ARCH" = "$HOST_ARCH" ]; then "$@"; else arch -"$ARCH" "$@"; fi; }

mkdir -p /tmp/claude
T=$(mktemp -d /tmp/claude/gl-cgl-e2e.XXXXXX)
echo "gl_cgl_e2e: work dir $T (arch=$ARCH)"
mkdir -p "$T/obj"

EXTRA=()
if [ -n "${EXTRA_CFLAGS:-}" ]; then read -r -a EXTRA <<< "$EXTRA_CFLAGS"; fi
CF=(-arch "$ARCH" -O2 -Wall -Wextra -Werror -Wno-deprecated-declarations -I"$DH/include" -I"$DH/provider" -I"$MS" ${EXTRA[@]+"${EXTRA[@]}"})

# 1. Host reference frames (links Apple OpenGL only for ground-truth comparison)
clang "${CF[@]}" -fobjc-arc "$HERE/gl_ref.m" -framework Foundation -framework OpenGL -o "$T/gl_ref"
run "$T/gl_ref" legacy "$T/legacy.bgra"
run "$T/gl_ref" core "$T/core.bgra"

# 2. Provider + dh-run (from #7562)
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

# 3. darlinghost host-side client library (shared so libOpenGL_host.dylib and gl_cgl_test share one resolved port)
CL_OBJS=()
for f in "$DH/client/"*.c; do
	o="$T/obj/cl_$(basename "$f" .c).o"
	clang "${CF[@]}" -DDH_HOST_SIDE -Wno-unused-parameter -I"$DH/client" -c "$f" -o "$o"
	CL_OBJS+=("$o")
done
clang "${CF[@]}" -DDH_HOST_SIDE -c "$DH/provider/dh_bootstrap_raw.c" -o "$T/obj/cl_bs.o"
clang "${CF[@]}" -dynamiclib -install_name "@rpath/libdarlinghost_host.dylib" \
	"${CL_OBJS[@]}" "$T/obj/cl_bs.o" -o "$T/libdarlinghost_host.dylib"

# 4. DARLING_HOST_GL libOpenGL_host.dylib (NO host -framework OpenGL!)
# Use Darling's OpenGL/ headers and a minimal CoreGraphicsPrivate.h shim (Cocotron is a separate repo).
mkdir -p "$T/shim/CoreGraphics"
cat > "$T/shim/CoreGraphics/CoreGraphicsPrivate.h" <<'H'
#ifndef _COREGRAPHICS_PRIVATE_SHIM_H_
#define _COREGRAPHICS_PRIVATE_SHIM_H_
#include <stdint.h>
typedef uint32_t CGSConnectionID;
typedef uint32_t CGSWindowID;
typedef int CGSSurfaceID;
#endif
H
OGL_CF=(-arch "$ARCH" -O2 -Wall -Wextra -Werror -Wno-deprecated-declarations -DDH_HOST_SIDE
        -I"$OGL/include" -I"$OGL/host_gl" -I"$DH/include" -I"$T/shim" ${EXTRA[@]+"${EXTRA[@]}"})
clang "${OGL_CF[@]}" -dynamiclib -install_name "@rpath/libOpenGL_host.dylib" \
	"$OGL/host_gl/cgl_host.c" "$OGL/host_gl/cgl_host_window.c" \
	"$OGL/host_gl/gl_api_state.c" "$OGL/host_gl/gl_api_shader_tex.c" \
	"$T/libdarlinghost_host.dylib" -Wl,-rpath,"$T" -framework CoreFoundation -o "$T/libOpenGL_host.dylib"

# 5. Verify zero host OpenGL dependency and 65/65 OpenLara gl* + Cocotron CGL* exports
if otool -L "$T/libOpenGL_host.dylib" | grep -q "OpenGL.framework"; then
	echo "FAIL: libOpenGL_host.dylib links host OpenGL.framework" >&2; exit 1
fi
nm -gU "$T/libOpenGL_host.dylib" | awk '{print $3}' | sort -u > "$T/exports.txt"
python3 - "$T/exports.txt" <<'PY'
import sys
exp = set(open(sys.argv[1]).read().splitlines())
openlara_gl = [
    "_glActiveTexture","_glAttachShader","_glBindAttribLocation","_glBindBuffer","_glBindFramebuffer",
    "_glBindRenderbuffer","_glBindTexture","_glBindVertexArrayAPPLE","_glBlendFunc","_glBufferData",
    "_glBufferSubData","_glCheckFramebufferStatus","_glClear","_glClearColor","_glColorMask",
    "_glCompileShader","_glCopyTexSubImage2D","_glCreateProgram","_glCreateShader","_glCullFace",
    "_glDeleteBuffers","_glDeleteFramebuffers","_glDeleteProgram","_glDeleteRenderbuffers",
    "_glDeleteShader","_glDeleteTextures","_glDeleteVertexArraysAPPLE","_glDepthFunc","_glDepthMask",
    "_glDisable","_glDrawElements","_glEnable","_glEnableVertexAttribArray",
    "_glFramebufferRenderbuffer","_glFramebufferTexture2D","_glGenBuffers","_glGenFramebuffers",
    "_glGenRenderbuffers","_glGenTextures","_glGenVertexArraysAPPLE","_glGenerateMipmap",
    "_glGetIntegerv","_glGetProgramBinary","_glGetProgramInfoLog","_glGetProgramiv",
    "_glGetShaderInfoLog","_glGetString","_glGetUniformLocation","_glLinkProgram","_glPixelStorei",
    "_glProgramBinary","_glReadPixels","_glRenderbufferStorage","_glScissor","_glShaderSource",
    "_glTexImage2D","_glTexImage3D","_glTexParameteri","_glTexSubImage2D","_glUniform1iv",
    "_glUniform4fv","_glUniformMatrix4fv","_glUseProgram","_glVertexAttribPointer","_glViewport",
]
cgl_need = [
    "_CGLChoosePixelFormat","_CGLDescribePixelFormat","_CGLReleasePixelFormat","_CGLRetainPixelFormat",
    "_CGLCreateContext","_CGLRetainContext","_CGLReleaseContext","_CGLDestroyContext",
    "_CGLSetCurrentContext","_CGLGetCurrentContext","_CGLGetParameter","_CGLSetParameter",
    "_CGLFlushDrawable","_CGLUpdateContext","_CGLGetWindowForContext","_CGLDestroyWindow",
    "_CGLContextMakeCurrentAndAttachToWindow","_CGLSetDrawableRefreshRate","_CGLCopyWindowLastSwapBGRA",
    "_CGLGetWindowForMacOSSurface",
]
miss_gl = [s for s in openlara_gl if s not in exp]
miss_cgl = [s for s in cgl_need if s not in exp]
if miss_gl or miss_cgl:
    print("FAIL missing gl:", miss_gl, "cgl:", miss_cgl, file=sys.stderr)
    sys.exit(1)
print(f"gl_cgl_e2e: exports OK ({len(openlara_gl)}/{len(openlara_gl)} OpenLara gl*, {len(cgl_need)}/{len(cgl_need)} CGL*)")
PY

# 6. Link gl_cgl_test solely against libOpenGL_host.dylib + libdarlinghost_host.dylib
clang "${OGL_CF[@]}" "$HERE/gl_cgl_test.c" "$T/libOpenGL_host.dylib" "$T/libdarlinghost_host.dylib" \
	-Wl,-rpath,"$T" -framework CoreFoundation -o "$T/gl_cgl_test"
for b in dh-provider dh-run libdarlinghost_host.dylib libOpenGL_host.dylib gl_cgl_test; do codesign -s - -f "$T/$b"; done

run perl -e 'alarm 120; exec @ARGV' "$T/dh-run" --test --offscreen --provider "$T/dh-provider" -- \
	"$T/gl_cgl_test" "$T/legacy.bgra" "$T/core.bgra"
echo "gl_cgl_e2e OK ($ARCH)"
