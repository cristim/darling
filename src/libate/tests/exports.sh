#!/bin/sh
# SPDX-License-Identifier: GPL-3.0-only
# Export parity of a built libate dylib against the names the SDK's libate.tbd lists.
# usage: exports.sh DYLIB (TBD | -n NAME...)
#   TBD      an SDK .tbd file; the names come from its "symbols:" list
#   -n NAME  the expected names given directly (leading underscore included)
# Prints "extra" (exported by us, not expected) and "missing" (expected, not exported) with their
# counts. Exits 1 when anything is extra; missing names are reported only, as the dylib grows task
# by task and must have none at the end.
set -eu
[ $# -ge 2 ] || { echo "usage: $0 DYLIB (TBD | -n NAME...)" >&2; exit 2; }
dylib=$1; shift
dir=${TMPDIR:-.}
work=$(mktemp -d "$dir/exports.XXXXXX")
trap 'rm -rf "$work"' EXIT
if [ "$1" = "-n" ]; then
	shift
	printf '%s\n' "$@" | sort -u >"$work/want"
else
	# symbols: [ _a, _b,\n _c ] spans lines; keep the names after the first "symbols:" up to "]"
	awk '/symbols:/ {on=1} on {print} on && /\]/ {exit}' "$1" |
		sed 's/^.*symbols:[[:space:]]*\[//; s/\].*//' | tr ',' '\n' |
		sed 's/^[[:space:]]*//; s/[[:space:]]*$//' | grep . | sort -u >"$work/want"
fi
[ -s "$work/want" ] || { echo "no expected names" >&2; exit 2; }
llvm-nm -gU "$dylib" | awk '$2 ~ /^[TDSBAtdsba]$/ {print $3}' | sort -u >"$work/have" ||
	{ echo "cannot read exports of $dylib" >&2; exit 2; }
comm -13 "$work/want" "$work/have" >"$work/extra"
comm -23 "$work/want" "$work/have" >"$work/missing"
echo "extra: $(wc -l <"$work/extra" | tr -d ' ')"; cat "$work/extra"
echo "missing: $(wc -l <"$work/missing" | tr -d ' ')"; cat "$work/missing"
[ ! -s "$work/extra" ]
