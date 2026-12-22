# Sourced: start_x starts a private Xvfb on a fixed free display from 200 up, sets $own; stop_x stops it.
start_x() {
	local n=200
	while [ -e /tmp/.X$n-lock ] || [ -e /tmp/.X11-unix/X$n ]; do n=$((n + 1)); done
	Xvfb :$n -nolisten tcp -noreset -screen 0 "$1" >"$OUT/xvfb.log" 2>&1 &
	server=$!
	for _ in $(seq 100); do [ -S /tmp/.X11-unix/X$n ] && break; sleep 0.1; done
	[ -S /tmp/.X11-unix/X$n ] && kill -0 $server || { cat "$OUT/xvfb.log"; return 1; }
	own=:$n
}
stop_x() { kill "$server"; wait "$server" 2>/dev/null; }
