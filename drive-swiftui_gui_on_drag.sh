#!/usr/bin/env bash
# usage: drive.sh <display> <log> : performs the DRIVE lines the guest program appends to <log>,
# until its last line or for 120 seconds.
set -euo pipefail
usage="usage: drive.sh <display> <log>"
export DISPLAY=${1:?$usage}
log=${2:?$usage}
# A script that stops mid-drag must not leave the button down.
trap 'xdotool mouseup 1' EXIT
done_lines=0
deadline=$((SECONDS + 120))
while ((SECONDS < deadline)); do
	mapfile -t lines < <(grep -E '^(DRIVE |(PASS|FAIL): swiftui_gui_on_drag|FAIL: (watchdog|no |[0-9]+ check))' "$log" || true)
	while ((done_lines < ${#lines[@]})); do
		read -r tag op x y to_x to_y <<<"${lines[done_lines]}"
		done_lines=$((done_lines + 1))
		[[ $tag == DRIVE ]] || exit 0
		xdotool mousemove "$x" "$y"
		sleep 0.3
		if [[ $op == click ]]; then
			xdotool mousedown 1
			sleep 0.1
			xdotool mouseup 1
		else
			xdotool mousedown 1
			sleep 0.2
			for step in 1 2 3 4 5 6 7 8 9 10; do
				xdotool mousemove $((x + (to_x - x) * step / 10)) $((y + (to_y - y) * step / 10))
				sleep 0.1
			done
			sleep 0.5
			xdotool mouseup 1
		fi
	done
	sleep 0.2
done
echo "drive.sh: no final line within 120 seconds" >&2
exit 1
