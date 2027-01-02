#!/bin/bash
# SPDX-License-Identifier: GPL-3.0-only
# Self-contained i386 --dyld / --vchroot test suite (zero ld64 dependency).
# Env: OUT, HOST (built fex_host; without it run.sh builds one).
set -euo pipefail
HERE="$(cd "$(dirname "$0")" && pwd)"
REPO="$(cd "$HERE/../../../.." && pwd)"
OUT="${OUT:-$REPO/build-macos/i386dyld}"
mkdir -p "$OUT"
OUT="$(cd "$OUT" && pwd -P)"
if [ -z "${HOST:-}" ]; then
	env BUILD_ONLY=1 HOST_OUT="$OUT/host" "$REPO/src/startup/mldr/emu/fex/macos/run.sh" >"$OUT/host.log" 2>&1 || { tail -30 "$OUT/host.log"; exit 1; }
	HOST="$OUT/host/fex_host"
fi

fail=0
bad() { echo "FAIL: $*"; fail=1; }

R="$OUT/root"
H="$OUT/home"
mkdir -p "$R/usr/lib" "$R/app" "$H"

clang -target i386-apple-macos10.6 -O2 -Wall -Wextra -Werror -ffreestanding -fno-builtin \
	-fno-stack-protector -fno-pic -fno-common -mno-sse -c "$HERE/dyld32_stub.c" -o "$OUT/dyld32_stub.o"

python3 - "$OUT/dyld32_stub.o" "$R/usr/lib/dyld" "$R/app/prog" "$OUT/x_int82.bin" <<'PY'
import struct, sys

obj_path, dyld_path, prog_path, neg_path = sys.argv[1:5]
data = open(obj_path, "rb").read()
magic, cputype, cpusub, ftype, ncmds, sizeofcmds, flags = struct.unpack_from("<7I", data, 0)
assert magic == 0xFEEDFACE and cputype == 7 and ftype == 1, f"bad obj: {magic:#x} {cputype} {ftype}"

seg_bytes = None
entry_off = None
off = 28
for _ in range(ncmds):
    cmd, cmdsize = struct.unpack_from("<2I", data, off)
    if cmd == 1:  # LC_SEGMENT
        seg_vmaddr, seg_vmsize, seg_foff, seg_fsz = struct.unpack_from("<4I", data, off + 24)
        assert seg_vmaddr == 0 and seg_bytes is None
        seg_bytes = data[seg_foff:seg_foff + seg_fsz]
        nsects = struct.unpack_from("<I", data, off + 48)[0]
        soff = off + 56
        for _ in range(nsects):
            sname, segname, addr, size, foff, align, reloff, nreloc, sflags = struct.unpack_from("<16s16s7I", data, soff)
            for r in range(nreloc):
                r_addr, r_info = struct.unpack_from("<II", data, reloff + r * 8)
                assert (r_addr & 0x80000000) == 0, f"scattered reloc unsupported: {r_addr:#x}"
                r_pcrel = (r_info >> 24) & 1
                assert r_pcrel == 1, f"non-pcrel reloc unsupported in PIC stub: {r_addr:#x} {r_info:#x}"
            soff += 68
    elif cmd == 2:  # LC_SYMTAB
        symoff, nsyms, stroff, strsize = struct.unpack_from("<4I", data, off + 8)
        for i in range(nsyms):
            n_strx, n_type, n_sect, n_desc, n_value = struct.unpack_from("<IBBHI", data, symoff + i * 12)
            name = data[stroff + n_strx:data.index(b"\0", stroff + n_strx)]
            if (n_type & 0x0E) == 0:
                raise AssertionError(f"undefined symbol in dyld32_stub.o: {name!r}")
            if name == b"_start":
                entry_off = n_value
    off += cmdsize
assert seg_bytes is not None and entry_off is not None

def seg(name, vmaddr, vmsize, foff, fsz, maxp, initp):
    return struct.pack("<II16s8I", 1, 56, name.ljust(16, b"\0"), vmaddr, vmsize, foff, fsz, maxp, initp, 0, 0)

def unixthread(eip):
    return struct.pack("<IIII16I", 5, 80, 1, 16, *([0] * 10 + [eip] + [0] * 5))

def dylinker(path):
    raw = path.encode() + b"\0"
    size = (12 + len(raw) + 3) & ~3
    return struct.pack("<III", 0xE, size, 12) + raw.ljust(size - 12, b"\0")

code_off = 0x200
filesz = (code_off + len(seg_bytes) + 0xFFF) & ~0xFFF
dyld_base = 0x1FE00000
d_cmds = seg(b"__TEXT", dyld_base, filesz, 0, filesz, 7, 5) + unixthread(dyld_base + code_off + entry_off)
d_hdr = struct.pack("<7I", 0xFEEDFACE, 7, 3, 7, 2, len(d_cmds), 1)
open(dyld_path, "wb").write((d_hdr + d_cmds).ljust(code_off, b"\0") + seg_bytes.ljust(filesz - code_off, b"\0"))

prog_base = 0x1000
prog_code = b"\x0F\x0B"
p_cmds = (seg(b"__PAGEZERO", 0, 0x1000, 0, 0, 0, 0)
          + seg(b"__TEXT", prog_base, 0x1000, 0, 0x1000, 7, 5)
          + dylinker("/usr/lib/dyld")
          + unixthread(prog_base + code_off))
p_hdr = struct.pack("<7I", 0xFEEDFACE, 7, 3, 2, 4, len(p_cmds), 1)
open(prog_path, "wb").write((p_hdr + p_cmds).ljust(code_off, b"\0") + prog_code.ljust(0x1000 - code_off, b"\0"))

open(neg_path, "wb").write(b"\xCD\x82".ljust(32, b"\xCC"))
PY
cp "$R/usr/lib/dyld" "$R/usr/lib/other"

run_case() {
	rc=0
	env -i HOME="$H" TMPDIR="$H" CFFIXED_USER_HOME="$H" DYLD_DROP=1 GUEST_GOK=yes \
		"$HOST" --alarm 20 "$@" >"$OUT/o" 2>"$OUT/e" || rc=$?
}

# 1. --mode i386 --root --vchroot (auto-select /usr/lib/dyld)
run_case --mode i386 --root "$R" --vchroot "$R/app/prog" arg1
if [ "$rc" != 42 ]; then bad "vchroot: rc=$rc (want 42): $(tail -3 "$OUT/e")"; fi
grep -qx 'argv0=/app/prog' "$OUT/o" || bad "vchroot: bad argv0: $(cat "$OUT/o")"
grep -qx 'argv1=arg1' "$OUT/o" || bad "vchroot: bad argv1"
grep -qx 'executable_path=/app/prog' "$OUT/o" || bad "vchroot: bad executable_path"
grep -qx 'sysenter ok' "$OUT/o" || bad "vchroot: missing sysenter ok"
grep -qx 'ok' "$OUT/o" || bad "vchroot: missing ok"
grep -q '^tid=0x[0-9a-f]\{8\}0x[0-9a-f]\{8\}$' "$OUT/o" || bad "vchroot: bad tid line"
grep -q '^fex_host: span dyld 0x0000000080000000 ' "$OUT/e" || bad "vchroot: dyld not mapped at 0x80000000"

# 2. --mode i386 --root --dyld /usr/lib/other (explicit override)
run_case --mode i386 --root "$R" --dyld /usr/lib/other "$R/app/prog"
if [ "$rc" != 42 ]; then bad "explicit_dyld: rc=$rc (want 42): $(tail -3 "$OUT/e")"; fi
grep -qx "argv0=$R/app/prog" "$OUT/o" || bad "explicit_dyld: bad argv0"
grep -qx 'ok' "$OUT/o" || bad "explicit_dyld: missing ok"

# 3. Negative gates: x86_64 int 0x82 (#GP), invalid int 0x82 nr, invalid sysenter mask, INT32_MIN mach trap
run_case --mode x86_64 "$OUT/x_int82.bin"
if [ "$rc" != 70 ] || ! grep -q 'guest exception: trap 13 ' "$OUT/e"; then
	bad "x86_64_int82: rc=$rc (want 70 + trap 13): $(tail -3 "$OUT/e")"
fi

python3 - "$OUT/neg_i82.bin" "$OUT/neg_se.bin" "$OUT/neg_min.bin" <<'PY'
import struct, sys
def mk32(path, code):
    base, off = 0x1000, 0x200
    seg = lambda n, a, s, fo, fs, mp, ip: struct.pack("<II16s8I", 1, 56, n.ljust(16, b"\0"), a, s, fo, fs, mp, ip, 0, 0)
    cmds = seg(b"__PAGEZERO", 0, 0x1000, 0, 0, 0, 0) + seg(b"__TEXT", base, 0x1000, 0, 0x1000, 7, 5) + struct.pack("<IIII16I", 5, 80, 1, 16, *([0]*10 + [base+off] + [0]*5))
    open(path, "wb").write((struct.pack("<7I", 0xFEEDFACE, 7, 3, 2, 3, len(cmds), 1) + cmds).ljust(off, b"\0") + code.ljust(0x1000 - off, b"\xCC"))
mk32(sys.argv[1], b"\xB8\x63\x00\x00\x00\xCD\x82\x0F\x0B")
mk32(sys.argv[2], b"\xB8\x04\x00\x40\x00\x89\xE1\xBA\x00\x00\x00\x00\x0F\x34")
mk32(sys.argv[3], b"\xB8\x00\x00\x00\x80\x89\xE1\x0F\x34")
PY
run_case --mode i386 "$OUT/neg_i82.bin"
if [ "$rc" != 70 ] || ! grep -q 'unsupported i386 machdep syscall 0x63 ' "$OUT/e"; then bad "neg_i82: rc=$rc $(tail -2 "$OUT/e")"; fi
run_case --mode i386 "$OUT/neg_se.bin"
if [ "$rc" != 70 ] || ! grep -q 'unsupported guest syscall 0x400004 ' "$OUT/e"; then bad "neg_se: rc=$rc $(tail -2 "$OUT/e")"; fi
run_case --mode i386 "$OUT/neg_min.bin"
if [ "$rc" != 70 ] || ! grep -q 'unsupported guest mach trap -2147483648 ' "$OUT/e"; then bad "neg_min: rc=$rc $(tail -2 "$OUT/e")"; fi

[ "$fail" = 0 ] && echo "i386guest dyld32: all rows passed"
exit "$fail"
