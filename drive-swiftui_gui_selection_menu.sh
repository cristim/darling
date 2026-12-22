#!/usr/bin/env bash
# usage: drive.sh <display> <log> : performs the DRIVE lines the guest program appends to <log>,
# until it prints "A4 done" or a FAIL line, or for 120 seconds.
set -euo pipefail
usage="usage: drive.sh <display> <log>"
export DISPLAY=${1:?$usage}
log=${2:?$usage}
trap 'xdotool keyup ctrl mouseup 1 mouseup 3' EXIT
done_lines=0
deadline=$((SECONDS + 120))
# The first item of a menu, seen from the click that opened it.
item_dx=25
item_dy=10

press() {
	xdotool mousedown "$1"
	sleep 0.1
	xdotool mouseup "$1"
}

choose() {
	sleep 0.7
	xdotool mousemove "$(($1 + item_dx))" "$(($2 + item_dy))"
	sleep 0.3
	press 1
}

while ((SECONDS < deadline)); do
	mapfile -t lines < <(grep -E '^(DRIVE |A4 done$|FAIL:)' "$log" || true)
	while ((done_lines < ${#lines[@]})); do
		read -r tag op x y <<<"${lines[done_lines]}"
		done_lines=$((done_lines + 1))
		[[ $tag == DRIVE ]] || exit 0
		xdotool mousemove "$x" "$y"
		sleep 0.3
		case $op in
		click) press 1 ;;
		double)
			press 1
			sleep 0.1
			press 1
			;;
		menu)
			press 3
			choose "$x" "$y"
			;;
		control-menu)
			xdotool keydown ctrl
			press 1
			xdotool keyup ctrl
			choose "$x" "$y"
			;;
		*)
			echo "drive.sh: unknown operation $op" >&2
			exit 1
			;;
		esac
	done
	sleep 0.2
done
echo "drive.sh: no final line within 120 seconds" >&2
exit 1
