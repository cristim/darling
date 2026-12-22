#!/usr/bin/env bash
# X11 modifier mapping and global hot keys: host tests before and after, mutations, tests on private X servers.
. "$(dirname "$0")/../../lib.sh"
q=$ci/queue
need cc python3 git Xvfb setxkbmap xdotool
versions
unset DISPLAY WAYLAND_DISPLAY WAYLAND_SOCKET XAUTHORITY
repo cristim darling-cocotron
tree darling-cocotron d53bcb9cd844f31a57f2b21f5690fd605e769a2f modmap
tree darling-cocotron 91b8393bec9ad62de13601c736d68a95d145e10f hotkey
W=$work/modmap job modmap bash "$q/x11/modmap.sh"
W=$work/modmap job caps bash "$q/x11/caps.sh"
W=$work/modmap job keymap bash "$q/x11/keymap.sh"
W=$work/hotkey job hotkey bash "$q/x11/hotkey.sh"
exit $status
