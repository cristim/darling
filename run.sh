#!/bin/bash
cd "$(dirname "$0")" || exit 1
F="-framework Foundation -framework UniformTypeIdentifiers"
clang -Wall private_stub_names.m $F -o names && clang -Wall photosformats_functions.m $F -o functions && clang -fobjc-arc extra.m $F -o extra || exit 1
run() { echo "=== $1"; perl -e 'alarm 60; exec @ARGV' "./$1"; r=$?; echo "status $r"; return $r; }
run extra; run names; a=$?; run functions; b=$?
exit $((a | b))
