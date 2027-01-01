#!/bin/bash
# SPDX-License-Identifier: GPL-3.0-only
# fex_host starts a guest dynamic linker as the kernel does: our own stand-in (dyld_stub.c) prints the whole start stack
# and enters the program. Env: OUT, HOST (a built fex_host; without it run.sh builds one), MLDR_DIR.
set -euo pipefail
HERE="$(cd "$(dirname "$0")" && pwd)"
REPO="$(cd "$HERE/../../../.." && pwd)"
OUT="${OUT:-$REPO/build-macos/x86dyld}"
MLDR="${MLDR_DIR:-$REPO/src/startup/mldr/macos}"
mkdir -p "$OUT"
OUT="$(cd "$OUT" && pwd -P)"
if [ -z "${HOST:-}" ]; then
	env BUILD_ONLY=1 HOST_OUT="$OUT/host" MLDR_DIR="$MLDR" "$REPO/src/startup/mldr/emu/fex/macos/run.sh" > "$OUT/host.log" 2>&1 || { tail -30 "$OUT/host.log"; exit 1; }
	HOST="$OUT/host/fex_host"
fi

fail=0
bad() { echo "FAIL: $*"; fail=1; }

clang -O1 -Wall -Wextra -Werror -I"$MLDR" "$HERE/guest_start_unit.c" -o "$OUT/unit"
"$OUT/unit" || bad "unit: guest_start"

R="$OUT/root"; R2="$OUT/root2"
mkdir -p "$R/usr/lib" "$R/app" "$R2/app" "$OUT/tbd" "$OUT/lib"
cp "$REPO/src/startup/mldr/macos/libsystem/libSystem_x86_64.tbd" "$OUT/tbd/libSystem.tbd"
CF=(-target x86_64-apple-macos10.13 -O1 -fno-stack-protector -ffreestanding -fno-builtin -nostdlib)
clang "${CF[@]}" -Wl,-dylinker -Wl,-dylinker_install_name,/usr/lib/dyld -Wl,-e,__dyld_start "$HERE/dyld_stub.c" -o "$R/usr/lib/dyld"
cp "$R/usr/lib/dyld" "$R/usr/lib/other"
clang "${CF[@]}" -L"$OUT/tbd" -lSystem -Wl,-e,_main -Wl,-no_fixup_chains -Wl,-bind_at_load "$HERE/dyld_prog.c" -o "$R/app/main"
clang -target x86_64-apple-macos10.6 -O1 -fno-stack-protector -ffreestanding -fno-builtin -nostdlib -DUNIXTHREAD -L"$OUT/tbd" -lSystem \
	-Wl,-e,start -Wl,-no_pie -Wl,-bind_at_load "$HERE/dyld_prog.c" -o "$R/app/ut"
cp "$R/app/main" "$R2/app/main"
# for the one row that keeps the small binder
"$REPO/src/startup/mldr/macos/libsystem/build.sh" "$REPO/src/startup/mldr/macos/libsystem" "$OUT/lib" x86_64 > "$OUT/lib.log" 2>&1 || { cat "$OUT/lib.log"; exit 1; }
LIB="$OUT/lib/libSystem.B.dylib"
[ "$(otool -l "$R/app/main" | grep -c LC_MAIN)" = 1 ] && [ "$(otool -l "$R/app/ut" | grep -c LC_UNIXTHREAD)" = 1 ] || bad "link: wrong entry commands"
otool -hv "$R/app/main" | grep -q PIE && ! otool -hv "$R/app/ut" | grep -q PIE || bad "link: wrong PIE flags"

# run NAME=VALUE... -- HOST ARGS...: a clean environment in the given order; stdout, stderr and status in o, e, rc
run() {
	local env=()
	while [ "$1" != -- ]; do env+=("$1"); shift; done
	shift
	rc=0
	env -i HOME="$OUT" TMPDIR="$OUT" CFFIXED_USER_HOME="$OUT" ${env[@]+"${env[@]}"} "$HOST" --alarm 20 "$@" > "$OUT/o" 2> "$OUT/e" || rc=$?
}

# stack MH_SLID ENTRY EXE "ARGV..." "ENV...": what the stand-in prints
stack() {
	local slid="$1" entry="$2" exe="$3" a n=0 argv="$4" envs="$5"
	for a in $argv; do n=$((n + 1)); done
	printf 'registers 0\nargc_align 0\nmh_magic_ok 1\nmh_filetype 2\nargc %d\n' "$n"
	for a in $argv; do printf 'argv %s\n' "$a"; done
	printf 'argv_end 1\n'
	for a in $envs; do printf 'env %s\n' "$a"; done
	printf 'env_dyld 0\napple executable_path=%s\napple stack_guard 1\napple malloc_entropy 1\napple ptr_munge 1\napple main_stack 1\n' "$exe"
	printf 'strings_in_stack 1\nstack whole\nprogram_slid %s\nentry %s\n' "$slid" "$entry"
}

# expect ROW STATUS TEXT
expect() {
	if [ "$rc" != "$2" ]; then bad "$1: status $rc, want $2: $(tail -3 "$OUT/e")"; return; fi
	[ "$3" = "$(cat "$OUT/o")" ] || bad "$1: output differs: $(diff <(printf '%s\n' "$3") "$OUT/o" | head -6 | tr '\n' ' ')"
}
# refused ROW MESSAGE
refused() {
	[ "$rc" = 70 ] && grep -qF -- "$2" "$OUT/e" && [ ! -s "$OUT/o" ] || bad "$1: status $rc, want 70 and '$2': $(tail -2 "$OUT/e")"
}

run DT_A=1 GUEST_DT_B=2 DYLD_DT=3 -- --root "$R" --vchroot "$R/app/main" a bb
expect lc_main 43 "$(stack 1 LC_MAIN /app/main "/app/main a bb" "DT_A=1 DT_B=2")"

run DT_ROOT="$R/etc" GUEST_DT_P="$R" -- --root "$R" --vchroot "$R/app/main" "$R/x"
expect root_hidden 42 "$(stack 1 LC_MAIN /app/main "/app/main /x" "DT_ROOT=/etc DT_P=/")"
grep -qF "$(basename "$OUT")/root" "$OUT/o" && bad "root_hidden: the root's path shows"

run DT_A=1 -- --root "$R" --vchroot "$R/app/ut"
expect unixthread 41 "$(stack 0 LC_UNIXTHREAD /app/ut "/app/ut" "DT_A=1")"

run -- --root "$R" --dyld /usr/lib/other "$R/app/ut" q
expect option_no_vchroot 42 "$(stack 0 LC_UNIXTHREAD "$R/app/ut" "$R/app/ut q" "")"

run -- --root "$R" --vchroot --dyld /usr/lib/none "$R/app/main"
refused no_such_linker "dynamic linker /usr/lib/none is not in the root"
run -- --root "$R" --vchroot --dyld /app/ut "$R/app/main"
refused not_a_linker "/app/ut is not a dynamic linker"
run -- --dyld /usr/lib/dyld "$R/app/main"
refused no_root "--dyld needs --root"
run -- --root "$R" --dyld /usr/lib/dyld --libsystem "$LIB" "$R/app/main"
refused with_libsystem "--dyld needs --root"
run -- --root "$R2" --vchroot "$R2/app/main"
refused root_without_linker "no mapping for dependency /usr/lib/libSystem.B.dylib"

# the small binder stays: --libsystem given, so the program's linker is not used
run -- --root "$R" --vchroot --libsystem "$LIB" "$R/app/main" a
[ "$rc" = 42 ] && [ ! -s "$OUT/o" ] || bad "binder_default: status $rc: $(head -c 200 "$OUT/o") $(tail -2 "$OUT/e")"

# the calls of guest_bsd.h, made by a program the stand-in entered
clang "${CF[@]}" -L"$OUT/tbd" -lSystem -Wl,-e,_main -Wl,-no_fixup_chains -Wl,-bind_at_load "$HERE/dyld_bsd.c" -o "$R/app/bsd"
run -- --root "$R" --vchroot "$R/app/bsd"
[ "$rc" = 0 ] || bad "bsd: status $rc: $(tail -3 "$OUT/e")"
sed -n '/^entry /,$p' "$OUT/o" | tail -n +2 > "$OUT/bsd.out"
bsd_want() {
	cat <<'ROWS'
osrelease 0 25.4.0
osrelease_len 0 7
hostname 0 localhost
machine 0 x86_64
pagesize 0 4096
mib_pagesize 0 4096
size_only 0 7
short 12 3
short_kept 0 1
set 1 0
translated 2 0
ncpu 0 1
usrstack 0 1
bad_old 14 0
bad_name 14 0
bad_len 14 0
pidpath 0 /app/bsd
pidpath_is_apple0 0 1
pidpath_other 3 0
pidpath_small 12 0
csops 0 0
csops_other 3 0
madvise 0 0
madvise_unaligned 22 0
sigaction_first 0 0
sigaction_back 0 466052
sigaction_kill 22 0
mask_block 0 0
mask_read 0 16384
socket 1 0
connect 9 0
getattrlist 45 0
fsgetpath 45 0
shared_region 22 0
mac_syscall 78 0
getxattr 93 0
chmod 1 0
commpage_translated 0 0
ROWS
}
while read -r name rest; do
	got="$(grep -m1 "^$name " "$OUT/bsd.out" || true)"
	[ "$got" = "$name $rest" ] || bad "bsd_$name: '$got', want '$name $rest'"
done < <(bsd_want)
# loud ends
for c in "n:unsupported guest sysctlbyname hw.nosuch" "m:unsupported guest sysctl 6.99" "a:guest aborted: namespace 6 code 1: boom" \
	"p:unsupported guest proc_info call 2 flavor 3"; do
	run -- --root "$R" --vchroot "$R/app/bsd" "${c%%:*}"
	[ "$rc" = 70 ] && grep -qF -- "${c#*:}" "$OUT/e" || bad "loud_${c%%:*}: status $rc: $(tail -2 "$OUT/e")"
done

[ "$fail" = 0 ] && echo "x86guest dyld: all rows passed"
exit "$fail"
