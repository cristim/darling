# The keymap change test of the change starts its own Xvfb; a skip counts as a failure.
. "$(dirname "$0")/../common.sh"
head_is d53bcb9cd844f31a57f2b21f5690fd605e769a2f
out=$(bash "$W/tests/x11-keymap-change.sh" 2>&1); r=$?
echo "$out"
[ $r = 0 ] && grep -q '^PASS: x11 keymap change' <<< "$out" && ! grep -q '^SKIP' <<< "$out" || fail "keymap change test"
verdict
