#!/bin/sh
# Extracts socket_bitmap_get/put from mldr.c and runs them against a reference model.
# usage: socket_bitmap_test.sh [mldr.c] [scratch-dir]
set -e
here=$(cd "$(dirname "$0")" && pwd)
src=${1:-$here/../mldr.c}
out=${2:-$(mktemp -d)}
mkdir -p "$out"
start=$(grep -n '^typedef struct socket_bitmap' "$src" | cut -d: -f1)
end=$(grep -n '^int __mldr_create_rpc_socket' "$src" | cut -d: -f1)
sed -n "${start},$((end-1))p" "$src" > "$out/extracted.inc"
${CC:-cc} -O0 -g -Wall -I"$out" -o "$out/test" "$here/socket_bitmap_test.c"
"$out/test"
