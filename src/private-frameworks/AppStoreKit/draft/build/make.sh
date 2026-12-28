#!/bin/bash
# make.sh <gen C dir> <new probe dir>: the flat files of one hosted build; then: python3 -I build/apiprobe_ask.py <probe dir> <name>
set -eu
H=$(cd "$(dirname "$0")/.." && pwd); G=$1; P=$2; D=$H/deps
mkdir "$P"
for f in "$G"/ask_*.swift; do cp "$f" "$P/C-$(basename "$f")"; done
for f in "$G"/standins/*; do cp "$f" "$P/s-$(basename "$f")"; done
for m in je ju gc; do for f in "$D"/$m/*.swift "$D"/$m/*.h "$D"/$m/*.m; do if [ -f "$f" ]; then cp "$f" "$P/$m-$(basename "$f")"; fi; done; done
cp "$D/as/AppState.swift" "$P/as-AppState.swift"
cp "$D/je/aliases.txt" "$P/je-aliases.h"
cp "$H/hand/ASKObjC.m" "$H/client/client.swift" "$P/"
cut -f1 "$H/../names-AppStoreKit.tsv" > "$P/need.h"
{ sed '/^build() {/,$d' "$H/build/run.tmpl"; echo "cat > prune.py <<'PYEND'"; cat "$H/probe/prune.py"; echo PYEND; sed -n '/^build() {/,$p' "$H/build/run.tmpl"; } > "$P/run.txt"
printf '      - uses: actions/upload-artifact@v4\n        with: { name: art, path: art, retention-days: 3 }\n' > "$P/extra.yml"
