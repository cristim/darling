# Caps Lock on private X servers, with and without Caps_Lock in the Lock modifier.
. "$(dirname "$0")/../common.sh"
. "$q/x11/xserver.sh"
head_is d53bcb9cd844f31a57f2b21f5690fd605e769a2f
cc -O2 -Wall "$q/x11/caps-probe.c" -lX11 -lXtst -o "$OUT/probe" || { fail "probe build"; verdict; }
for mode in nolock move both ctrl; do
	start_x 640x480x24 || { fail "Xvfb did not start"; verdict; }
	[ "$mode" != ctrl ] || DISPLAY=$own setxkbmap -option caps:ctrl_modifier
	echo "== $mode on $own"
	DISPLAY=$own timeout 60 "$OUT/probe" "$mode" || fail "$mode"
	stop_x
done
verdict
