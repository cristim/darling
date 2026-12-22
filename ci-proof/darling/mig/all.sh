#!/usr/bin/env bash
# All checks of the #1438 (darling, darling-Libc) and Gestalt branches, on the SHAs below.
set -u
S=$(cd "$(dirname "$0")" && pwd)
M=${DARLING_MIG:?}
L=${LIBC_DIR:?}
G=${DARLING_GESTALT:?}
export TMPDIR=${OUT:?}/tmp; mkdir -p "$TMPDIR"
bad=0
step() { # name, command...
	local name=$1; shift
	echo "===== $name"
	if timeout 900 "$@"; then echo "RESULT $name ok"; else echo "RESULT $name UNEXPECTED (exit $?)"; bad=1; fi
}
at() { [ "$(git -C "$1" rev-parse HEAD)" = "$2" ] && [ -z "$(git -C "$1" status --porcelain)" ] || { echo "UNEXPECTED: $1 is not clean at $2"; exit 1; }; }
at $M 73faab7d4ad1f44a8d9e008c3561ec8737b32076
at $L 4b41215769a4ec1fec129ed0b5f42c2ed6d5aad3
at $G 04ad1616fd02442003efd20eac627e23a2cec472
step "mig 73faab7d4ad1f44a8d9e008c3561ec8737b32076" python3 $S/mig-compare.py $M $TMPDIR
step "link 73faab7d4ad1f44a8d9e008c3561ec8737b32076" python3 $S/link-compare.py $M $TMPDIR
step architecture cmake -P $M/tests/architecture.cmake
step darling_unit cmake -P $M/tests/darling-unit.cmake
step swift_toolchain python3 $M/tests/swift-toolchain.py
step "Libc 4b41215769a4ec1fec129ed0b5f42c2ed6d5aad3" python3 $S/libc-probe.py $L $TMPDIR
step "Gestalt 04ad1616fd02442003efd20eac627e23a2cec472" bash $S/run-gestalt.sh
if [ $bad = 0 ]; then echo "VERDICT OK"; else echo "VERDICT UNEXPECTED"; fi
exit $bad
