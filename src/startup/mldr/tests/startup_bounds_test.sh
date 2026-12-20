#!/bin/sh
# Extracts vchroot_unexpand_interpreter from mldr.c and checks it.
# usage: startup_bounds_test.sh [scratch-dir]
set -e
here=$(cd "$(dirname "$0")" && pwd)
src=$here/../mldr.c
out=${1:-$(mktemp -d)}
mkdir -p "$out"
start=$(grep -n '^static void vchroot_unexpand_interpreter(struct load_results\* lr) {' "$src" | cut -d: -f1)
end=$(awk -v s="$start" 'NR>s && /^}/ {print NR; exit}' "$src")
sed -n "${start},${end}p" "$src" > "$out/extracted.inc"
${CC:-cc} -O0 -g -Wall -I"$out" -I"$here/.." -o "$out/test" "$here/startup_bounds_test.c"
"$out/test"
