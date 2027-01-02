#!/bin/bash
# SPDX-License-Identifier: GPL-3.0-only
# Guest threads of an x86_64 guest under fex_host, by raw system calls (x86guest/mt_raw.c).
# Env: FEX_OUT (FEXCore build), FEX_PREBUILT (see emu/fex/macos/run.sh), OUT (default build-macos/guest_mt), MLDR_DIR,
# FEX_HOST_SRC (both for mutants), ROWS (default all), REPEAT (default 1).
set -euo pipefail
HERE="$(cd "$(dirname "$0")" && pwd)"
REPO="$(cd "$HERE/../../.." && pwd)"
FEX_DIR="$REPO/src/startup/mldr/emu/fex/macos"
OUT="${OUT:-$REPO/build-macos/guest_mt}"
. "$REPO/src/startup/mldr/macos/host/host_arch.sh"
require_host_arch arm64 "FEX is arm64-host only"
mkdir -p "$OUT/host"
env BUILD_ONLY=1 OUT="${FEX_OUT:-$REPO/build-macos/fex}" HOST_OUT="$OUT/host" "$FEX_DIR/run.sh" > "$OUT/build.log" 2>&1 || { tail -30 "$OUT/build.log"; exit 1; }
clang -arch x86_64 -O1 -static -nostdlib -ffreestanding -fno-stack-protector -fno-builtin -Wall -Werror -Wno-unused-parameter \
	-Wl,-e,_start "$HERE/x86guest/mt_raw.c" -o "$OUT/mt_raw"

ln -sfn /dev/null "$OUT/app_lnk"
fail=0
# row, guest argument, exit status, line wanted on stderr
for spec in pipe_block:p:0:'guest_threads made=2 ended=' tsd:t:0:'guest_threads made=5 ended=' main_ends:m:5:'guest_threads made=2 ended=0$' \
	exit_worker:e:3:'guest_threads made=2 ended=0$' burst:b:0:'guest_threads made=364 ended=363$' checks:c:0:'guest_threads made=' \
	workq:w:0:'guest_threads made=2 ended=1$' kevent:k:0:'translated_blocks=.* guest_syscalls=7$' app:a:0:'translated_blocks='; do
	IFS=: read -r row arg want line <<< "$spec"
	[[ " ${ROWS:-pipe_block tsd main_ends exit_worker burst checks workq kevent app} " == *" $row "* ]] || continue
	bad=0
	for ((n = 0; n < ${REPEAT:-1}; n++)); do
		rc=0; perl -e 'alarm 60; exec @ARGV' "$OUT/host/fex_host" --alarm 30 "$OUT/mt_raw" "$arg" "$OUT/app_lnk" > "$OUT/$row.out" 2> "$OUT/$row.err" || rc=$?
		if [ "$rc" != "$want" ] || ! grep -q "^fex_host: $line" "$OUT/$row.err"; then
			echo "FAIL $row: status $rc (want $want), run $n"; grep -v '^fex_host: span' "$OUT/$row.err" | tail -4; fail=1; bad=1; break
		fi
	done
	[ "$bad" != 0 ] || echo "ok $row"
done
exit "$fail"
