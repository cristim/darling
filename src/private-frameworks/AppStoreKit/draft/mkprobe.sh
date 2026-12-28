#!/bin/bash
# mkprobe.sh <gen dir with A/ and C/> <probe dir>: the files of one hosted compile.
set -eu
H=$(cd "$(dirname "$0")" && pwd); G=$1; P=$2; D=${DEPS:?set DEPS to the folder with je/ and ju/, the JetEngine and JetUI sources of the feature branches}
mkdir -p "$P"
for t in A C; do for f in "$G/$t"/ask_*.swift; do cp "$f" "$P/$t-$(basename "$f")"; done; done
for f in "$G"/C/standins/*; do cp "$f" "$P/s-$(basename "$f")"; done
for f in "$D"/je/*.swift; do cp "$f" "$P/je-$(basename "$f")"; done
for f in "$D"/ju/*.swift; do cp "$f" "$P/ju-$(basename "$f")"; done
cp "$D/ju/JetUI.h" "$P/JetUI.h"
cut -f1 "$H/../names-AppStoreKit.tsv" > "$P/need.h"
{ sed '/^#PRUNE$/,$d' "$H/probe/run.tmpl"; echo "cat > prune.py <<'PYEND'"; cat "$H/probe/prune.py"; echo PYEND; sed '1,/^#PRUNE$/d' "$H/probe/run.tmpl"; } > "$P/run.txt"
