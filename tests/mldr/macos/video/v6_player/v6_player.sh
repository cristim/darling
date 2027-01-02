#!/bin/bash
# SPDX-License-Identifier: GPL-3.0-only
# End-to-end test for darling_vplay: real 640x360 H.264/AAC MP4 (faststart + moov-at-end)
# and High-profile bt709 MOV playback via Darling AVFoundation + VideoToolbox + dh-provider
# with ZERO FFmpeg and ZERO Apple AVFoundation/VideoToolbox linkage.
# Usage: v6_player.sh [ARCH]   (env: DH_VDEC_TREE, DH_WIN_TREE, EXTRA_CFLAGS). Prints "v6_player OK".
set -euo pipefail

HERE=$(cd "$(dirname "$0")" && pwd)
ROOT=$(cd "$HERE/../../../../.." && pwd)
DH_VDEC=${DH_VDEC_TREE:-$ROOT/src/desktop-integration/darlinghost}
DH_WIN=${DH_WIN_TREE:-$ROOT/src/desktop-integration/darlinghost}
V2=${V2_DIR:-$HERE/../v2}
if [ ! -f "$V2/vref_nv12.m" ]; then V2="$DH_VDEC/../../../tests/mldr/macos/video/v2"; fi
[ -f "$V2/vref_nv12.m" ] || { echo "v6_player: vref_nv12.m not found (set V2_DIR)" >&2; exit 1; }
. "$ROOT/src/startup/mldr/macos/host/host_arch.sh"
ARCH=${1:-${ARCH:-$HOST_ARCH}}
FFMPEG=${FFMPEG:-$(command -v ffmpeg || true)}
fail() { echo "v6_player: $*" >&2; exit 1; }
run() { if [ "$ARCH" = "$HOST_ARCH" ]; then "$@"; else arch -"$ARCH" "$@"; fi; }
[ -n "$FFMPEG" ] && [ -x "$FFMPEG" ] || fail "ffmpeg not found"

mkdir -p /tmp/claude
T=$(mktemp -d /tmp/claude/v6-player.XXXXXX)
echo "v6_player: work dir $T (arch=$ARCH)"
mkdir -p "$T/clips"

BF='bframes=2:b-adapt=0:scenecut=0:ref=2'
BT709='bframes=3:b-adapt=0:scenecut=0:ref=4:colorprim=bt709:transfer=bt709:colormatrix=bt709'
# 640x360 H.264 + 48kHz stereo AAC: faststart MP4, moov-at-end MP4, High-profile bt709 MOV
"$FFMPEG" -v error -y -f lavfi -i "testsrc2=size=640x360:rate=30" -f lavfi -i "sine=frequency=440:sample_rate=48000" \
	-t 2 -shortest -pix_fmt yuv420p -c:v libx264 -threads 1 -preset medium -profile:v main -x264-params "$BF" \
	-c:a aac -ac 2 -ar 48000 -b:a 128k -movflags +faststart -map_metadata -1 -fflags +bitexact -flags:v +bitexact "$T/clips/faststart.mp4"
"$FFMPEG" -v error -y -f lavfi -i "testsrc2=size=640x360:rate=30" -f lavfi -i "sine=frequency=440:sample_rate=48000" \
	-t 2 -shortest -pix_fmt yuv420p -c:v libx264 -threads 1 -preset medium -profile:v main -x264-params "$BF" \
	-c:a aac -ac 2 -ar 48000 -b:a 128k -map_metadata -1 -fflags +bitexact -flags:v +bitexact "$T/clips/moov_end.mp4"
"$FFMPEG" -v error -y -f lavfi -i "testsrc2=size=640x360:rate=30" -f lavfi -i "sine=frequency=440:sample_rate=48000" \
	-t 2 -shortest -pix_fmt yuv420p -c:v libx264 -threads 1 -preset medium -profile:v high -x264-params "$BT709" \
	-colorspace bt709 -color_primaries bt709 -color_trc bt709 \
	-c:a aac -ac 2 -ar 48000 -b:a 128k -map_metadata -1 -fflags +bitexact -flags:v +bitexact "$T/clips/bframes.mov"
python3 - "$T/clips/faststart.mp4" "$T/clips/moov_end.mp4" <<'PY'
import struct, sys
def atom_order(path):
    d = open(path, "rb").read()
    off, out = 0, []
    while off + 8 <= len(d):
        sz, typ = struct.unpack_from(">I4s", d, off)
        if sz == 1: sz = struct.unpack_from(">Q", d, off + 8)[0]
        elif sz == 0: sz = len(d) - off
        assert sz >= 8 and off + sz <= len(d), f"bad atom in {path}"
        out.append(typ.decode("latin1"))
        off += sz
    return out
fs, me = atom_order(sys.argv[1]), atom_order(sys.argv[2])
assert fs.index("moov") < fs.index("mdat"), f"faststart.mp4 moov not before mdat: {fs}"
assert me.index("moov") > me.index("mdat"), f"moov_end.mp4 moov not after mdat: {me}"
PY

FW_REF=(-framework AVFoundation -framework CoreMedia -framework CoreVideo -framework VideoToolbox -framework Foundation)
OBJC=(-arch "$ARCH" -fobjc-arc -O2 -Wall -Wextra -Werror -Wno-deprecated-declarations)
clang "${OBJC[@]}" -I"$V2" "$V2/vref_nv12.m" -o "$T/vref" "${FW_REF[@]}"
for c in faststart.mp4 moov_end.mp4 bframes.mov; do
	run "$T/vref" reader BGRA "$T/clips/$c" | cut -d' ' -f2- >"$T/$c.BGRA.ref"
done

mkdir -p "$T/comb/include" "$T/comb/provider/window" "$T/comb/provider/vdec" "$T/comb/client" "$T/comb/obj"
cp "$DH_VDEC/include/dh_vdec_proto.h" "$DH_WIN/include/"*.h "$T/comb/include/"
cp -R "$DH_WIN/provider/window/." "$T/comb/provider/window/"
cp -R "$DH_VDEC/provider/vdec/." "$T/comb/provider/vdec/"
cp "$DH_WIN/provider/"*.c "$DH_WIN/provider/"*.h "$T/comb/provider/"
cp "$DH_VDEC/client/dh_client_vdec.c" "$DH_WIN/client/"*.c "$DH_WIN/client/"*.h "$T/comb/client/"
python3 - "$T/comb/provider/dh_channel.c" "$T/comb/provider/vdec/vdec_ctl.m" "$T/comb/client/dh_client.c" <<'PY'
import sys
ch_p, vc_p, cl_p = sys.argv[1], sys.argv[2], sys.argv[3]
s = open(ch_p).read()
if "vdec_channel_ops" not in s:
    s2 = s.replace("#ifdef DH_ONSCREEN\n\t&dh_window_ops,\n#endif",
                   "#ifdef DH_ONSCREEN\n\t&dh_window_ops,\n#endif\n#ifdef DH_KIND_VDEC\n\t&vdec_channel_ops,\n#endif")
    s2 = s2.replace("#ifdef DH_TEST_KIND\nextern const dh_channel_ops dh_test_kind",
                    "#ifdef DH_KIND_VDEC\nextern const dh_channel_ops vdec_channel_ops;\n#endif\n#ifdef DH_TEST_KIND\nextern const dh_channel_ops dh_test_kind")
    assert "&vdec_channel_ops," in s2 and "extern const dh_channel_ops vdec_channel_ops;" in s2, "dh_channel.c patch failed"
    s = s2
open(ch_p, "w").write(s)
v = open(vc_p).read()
if "DH_MSG_VDEC_DESTROY,\n\tvdec_schema," in v:
    v2 = v.replace("DH_MSG_VDEC_DESTROY,\n\tvdec_schema,", "DH_MSG_VDEC_DESTROY,\n\t0, 0,\n\tvdec_schema,")
    assert v2 != v, "vdec_ctl.m patch failed"
    open(vc_p, "w").write(v2)
cl = open(cl_p).read()
cl_new = "".join(ln for ln in cl.splitlines(True) if not ln.startswith("int32_t dh_vdec_"))
if cl_new != cl:
    open(cl_p, "w").write(cl_new)
PY

MS=$ROOT/src/startup/mldr/macos/machsrv
INC=(-I"$T/comb/include" -I"$T/comb/provider" -I"$MS")
EXTRA=()
if [ -n "${EXTRA_CFLAGS:-}" ]; then read -r -a EXTRA <<< "$EXTRA_CFLAGS"; fi
CF=(-arch "$ARCH" -O2 -Wall -Wextra -Werror "${INC[@]}" ${EXTRA[@]+"${EXTRA[@]}"})

VOBJS=()
for f in "$T/comb/provider/vdec"/vdec_{ctl,engine,deliver,fmt}.m "$T/comb/provider/vdec"/vdec_{avcc,rings}.c; do
	o="$T/comb/obj/$(basename "$f").o"
	case $f in *.m) A=(-fobjc-arc -Wno-deprecated-declarations) ;; *) A=() ;; esac
	clang "${CF[@]}" ${A[@]+"${A[@]}"} -I"$T/comb/provider/vdec" -c "$f" -o "$o"
	VOBJS+=("$o")
done
W="$T/comb/provider/window"
clang "${CF[@]}" -DDH_ONSCREEN -DDH_KIND_VDEC -I"$W" -fobjc-arc \
	"$T/comb/provider/dh_provider.c" "$T/comb/provider/dh_bootstrap_raw.c" "$T/comb/provider/dh_region.c" \
	"$W/dh_window.c" "$W/dh_window_draw.c" "$W/dh_draw.c" "$W/dh_window_screen.m" "$W/dh_window_menu.m" \
	"${VOBJS[@]}" -framework AppKit -framework Carbon -framework QuartzCore -framework IOSurface \
	-framework Foundation -framework CoreMedia -framework CoreVideo -framework VideoToolbox -o "$T/dh-provider"
clang "${CF[@]}" "$T/comb/provider/dh_run.c" "$T/comb/provider/dh_bootstrap_raw.c" \
	"$MS/machsrv.c" "$MS/xpc_lookup.c" "$MS/xpc_dict.c" "$MS/proxy.c" -o "$T/dh-run"

CL_OBJS=()
for f in "$T/comb/client/"*.c; do
	o="$T/comb/obj/cl_$(basename "$f" .c).o"
	clang "${CF[@]}" -DDH_HOST_SIDE -Wno-unused-parameter -I"$T/comb/client" -c "$f" -o "$o"
	CL_OBJS+=("$o")
done
clang "${CF[@]}" -DDH_HOST_SIDE -c "$T/comb/provider/dh_bootstrap_raw.c" -o "$T/comb/obj/cl_bs.o"
libtool -static -o "$T/libdarlinghost_host.a" "${CL_OBJS[@]}" "$T/comb/obj/cl_bs.o"

AVF=$ROOT/src/frameworks/AVFoundation/src
VT=$ROOT/src/frameworks/VideoToolbox
QT=$ROOT/src/frameworks/QuickTime/src
COMPAT=$HERE/../v3_vt_window/compat
clang -arch "$ARCH" -O2 -Wall -Wextra -Werror -Wno-unused-parameter -Wno-deprecated-declarations \
	-Wno-macro-redefined -Wno-nullability-completeness \
	-DDARLING_VDEC_DARLINGHOST -DDH_HOST_SIDE ${EXTRA[@]+"${EXTRA[@]}"} \
	-I"$COMPAT" -I"$AVF" -I"$VT/include" -I"$VT/src" -I"$QT" \
	-I"$T/comb/include" -I"$T/comb/client" \
	"$HERE/darling_vplay.m" "$AVF/AVPlaybackEngine.m" "$AVF/avpe_demux_mp4.c" \
	"$VT/src/VTSessions.c" "$VT/src/vt_backend_darlinghost.c" "$VT/src/VTDecompressionProperties.c" \
	"$QT/qt_mov_probe.c" "$T/libdarlinghost_host.a" \
	-framework Foundation -framework CoreFoundation -framework CoreMedia -framework CoreVideo \
	-framework CoreGraphics -framework AudioToolbox -o "$T/darling_vplay"
for b in dh-provider dh-run darling_vplay; do codesign -s - -f "$T/$b"; done

libs="$(otool -L "$T/darling_vplay")"
printf '%s\n' "$libs" | grep -E 'VideoToolbox\.framework|AVFoundation\.framework' && fail "linked Apple VT/AVF" || true
printf '%s\n' "$libs" | grep -iE 'libavformat|libavcodec|libavutil|libswscale' && fail "linked FFmpeg" || true
syms="$(nm -gU "$T/darling_vplay")"
printf '%s\n' "$syms" | grep -q '_AVPEMediaOpen$' || fail "missing local AVPEMediaOpen"
printf '%s\n' "$syms" | grep -q '_AVPEEngineCreate$' || fail "missing local AVPEEngineCreate"
printf '%s\n' "$syms" | grep -q '_VTDecompressionSessionCreate$' || fail "missing local VTDecompressionSessionCreate"

for c in faststart.mp4 moov_end.mp4 bframes.mov; do
	run perl -e 'alarm 120; exec @ARGV' "$T/dh-run" --provider "$T/dh-provider" -- \
		"$T/darling_vplay" --rate 4.0 --seek-sec 1.0 --min-presents 2 --verify-ref "$T/$c.BGRA.ref" "$T/clips/$c"
done
echo "v6_player OK"
