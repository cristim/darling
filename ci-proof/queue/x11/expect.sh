# Sourced: expect pass|fail label command...; a failed build is never an expected failure.
expect() {
	local want=$1 label=$2; shift 2
	local out r; out=$("$@" 2>&1); r=$?
	echo "== $label: rc $r (expected $want)"; echo "$out" | tail -8
	if [ "$want" = fail ] && grep -Eq '(^|[: ])error:' <<< "$out"; then fail "$label did not build"; fi
	if [ "$want" = pass ]; then [ $r = 0 ] || fail "$label"
	else [ $r != 0 ] && grep -q '^FAIL' <<< "$out" || fail "$label"; fi
}
