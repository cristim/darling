#!/bin/sh
# SPDX-License-Identifier: GPL-3.0-only
# Export parity of a built libate dylib against the names the SDK's libate.tbd lists.
# usage: exports.sh DYLIB (TBD | -n NAME...)
#   TBD      an SDK .tbd file; the names are the "symbols:" lists inside its "exports:" blocks
#   -n NAME  one or more expected names given directly (leading underscore included)
# Prints "extra" (exported by us, not expected) and "missing" (expected, not exported) with their
# counts. Exits 1 when anything is extra, 2 on bad input or when nothing could be read. Missing
# names are reported only: the dylib grows task by task and must have none at the end.
set -eu
export LC_ALL=C
[ $# -ge 2 ] || { echo "usage: $0 DYLIB (TBD | -n NAME...)" >&2; exit 2; }
dylib=$1; shift
work=$(mktemp -d "${TMPDIR:-.}/exports.XXXXXX")
trap 'rm -rf "$work"' EXIT
if [ "$1" = "-n" ]; then
	shift
	[ $# -ge 1 ] || { echo "-n needs at least one name" >&2; exit 2; }
	printf '%s\n' "$@" | sort -u >"$work/want"
else
	# A list "symbols: [ _a, _b,\n _c ]" may span lines; weak-symbols and the lists of other
	# top-level sections (undefineds, reexports) are not exports.
	awk '
		/^[^[:space:]-]/ { inexp = ($1 == "exports:"); collecting = 0 }
		inexp && !collecting && /(^|[[:space:]])symbols:[[:space:]]*\[/ {
			sub(/^.*symbols:[[:space:]]*\[/, ""); collecting = 1
		}
		collecting {
			line = $0; done = (line ~ /\]/); sub(/\].*/, "", line)
			n = split(line, parts, ",")
			for (i = 1; i <= n; i++) { gsub(/[[:space:]]/, "", parts[i]); if (parts[i] != "") print parts[i] }
			if (done) collecting = 0
		}' "$1" | sort -u >"$work/want"
fi
[ -s "$work/want" ] || { echo "no expected names" >&2; exit 2; }
llvm-nm -gU "$dylib" >"$work/nm" || { echo "cannot read exports of $dylib" >&2; exit 2; }
awk '$2 ~ /^[TDSBAtdsba]$/ {print $3}' "$work/nm" | sort -u >"$work/have"
[ -s "$work/have" ] || { echo "no exports read" >&2; exit 2; }
comm -13 "$work/want" "$work/have" >"$work/extra"
comm -23 "$work/want" "$work/have" >"$work/missing"
echo "extra: $(wc -l <"$work/extra" | tr -d ' ')"; cat "$work/extra"
echo "missing: $(wc -l <"$work/missing" | tr -d ' ')"; cat "$work/missing"
[ ! -s "$work/extra" ]
