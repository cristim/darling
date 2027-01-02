#!/usr/bin/env python3
# SPDX-License-Identifier: GPL-3.0-only
"""Verify macOS-host Darling userland Mach-O outputs against per-arch ABI and hygiene rules.

Runs nothing it inspects. Checks thin architecture slice, install name, minimum macOS version,
forbidden fixups/load commands (chained fixups, LC_DYLD_INFO on PPC 10.5, _elfcalls, host paths),
optional exact or subset export lists, and exact raw big-endian ___dh_abi_hash bytes.
"""
import argparse
import os
import re
import struct
import subprocess
import sys

ALLOWED_ARCHS = ("arm64", "x86_64", "i386", "ppc")
HOST_LEAK_PREFIXES = (
    "/Applications/",
    "/Library/Developer/",
    "/home/",
    "/opt/",
    "/private/",
    "/tmp/",
    "/usr/local/",
    "/Users/",
    "/var/",
)
FORBIDDEN_LOAD_SUBSTRS = (
    "libelfcalls",
    "/usr/lib/native/libpulse",
    "libwayland-",
    "libX11",
    "libxcb",
)
MH_MAGIC = 0xFEEDFACE
MH_CIGAM = 0xCEFAEDFE
MH_MAGIC_64 = 0xFEEDFACF
MH_CIGAM_64 = 0xCFFAEDFE
LC_SEGMENT = 0x1
LC_SEGMENT_64 = 0x19


class CheckError(Exception):
    pass


def run_tool(cmd):
    r = subprocess.run(cmd, stdout=subprocess.PIPE, stderr=subprocess.PIPE, universal_newlines=True)
    if r.returncode != 0:
        msg = (r.stderr or r.stdout).strip()
        raise CheckError("%s failed: %s" % (" ".join(cmd), msg))
    return r.stdout


def parse_version(text):
    parts = text.split(".")
    if len(parts) < 2 or not all(p.isdigit() for p in parts):
        return text
    while len(parts) > 2 and parts[-1] == "0":
        parts.pop()
    return ".".join(parts)


def read_macho_sections(path):
    """Return (data, sections) with (segname, sectname, addr, size, offset) from a thin Mach-O file."""
    with open(path, "rb") as f:
        data = f.read()
    if len(data) < 28:
        raise CheckError("%s: file too small for Mach-O header" % path)
    magic = struct.unpack_from(">I", data, 0)[0]
    if magic == MH_MAGIC:
        endian, is64, hdr_size = ">", False, 28
    elif magic == MH_CIGAM:
        endian, is64, hdr_size = "<", False, 28
    elif magic == MH_MAGIC_64:
        endian, is64, hdr_size = ">", True, 32
    elif magic == MH_CIGAM_64:
        endian, is64, hdr_size = "<", True, 32
    else:
        raise CheckError("%s: not a thin Mach-O file (magic 0x%08x)" % (path, magic))
    if len(data) < hdr_size:
        raise CheckError("%s: truncated Mach-O header" % path)
    ncmds, sizeofcmds = struct.unpack_from(endian + "II", data, 16)
    pos = hdr_size
    end = pos + sizeofcmds
    if end > len(data):
        raise CheckError("%s: load commands extend past EOF" % path)
    sections = []
    for _ in range(ncmds):
        if pos + 8 > end:
            raise CheckError("%s: truncated load command" % path)
        cmd, cmdsize = struct.unpack_from(endian + "II", data, pos)
        if cmdsize < 8 or pos + cmdsize > end:
            raise CheckError("%s: invalid load command size %d" % (path, cmdsize))
        if cmd == LC_SEGMENT and not is64:
            if cmdsize < 56:
                raise CheckError("%s: truncated LC_SEGMENT" % path)
            nsects = struct.unpack_from(endian + "I", data, pos + 48)[0]
            spos = pos + 56
            if spos + nsects * 68 > pos + cmdsize:
                raise CheckError("%s: truncated section headers" % path)
            for _ in range(nsects):
                sect = data[spos:spos + 16].split(b"\0", 1)[0].decode("ascii", "replace")
                seg = data[spos + 16:spos + 32].split(b"\0", 1)[0].decode("ascii", "replace")
                addr, size, offset = struct.unpack_from(endian + "III", data, spos + 32)
                sections.append((seg, sect, addr, size, offset))
                spos += 68
        elif cmd == LC_SEGMENT_64 and is64:
            if cmdsize < 72:
                raise CheckError("%s: truncated LC_SEGMENT_64" % path)
            nsects = struct.unpack_from(endian + "I", data, pos + 64)[0]
            spos = pos + 72
            if spos + nsects * 80 > pos + cmdsize:
                raise CheckError("%s: truncated 64-bit section headers" % path)
            for _ in range(nsects):
                sect = data[spos:spos + 16].split(b"\0", 1)[0].decode("ascii", "replace")
                seg = data[spos + 16:spos + 32].split(b"\0", 1)[0].decode("ascii", "replace")
                addr, size, offset = struct.unpack_from(endian + "QQI", data, spos + 32)
                sections.append((seg, sect, addr, size, offset))
                spos += 80
        pos += cmdsize
    return data, sections


def read_abi_hash_bytes(path, nm_bin):
    nm_m = run_tool([nm_bin, "-m", path])
    found = False
    for line in nm_m.splitlines():
        if line.rstrip().endswith("(__DATA,__data) external ___dh_abi_hash"):
            found = True
            break
    if not found:
        return None, "___dh_abi_hash is not external in (__DATA,__data)"
    nm_n = run_tool([nm_bin, "-g", path])
    sym_addr = None
    for line in nm_n.splitlines():
        parts = line.split()
        if len(parts) >= 3 and parts[-1] == "___dh_abi_hash":
            try:
                sym_addr = int(parts[0], 16)
            except ValueError:
                return None, "invalid ___dh_abi_hash address %r" % parts[0]
            break
    if sym_addr is None:
        return None, "___dh_abi_hash address missing in nm -g"
    data, sections = read_macho_sections(path)
    for seg, sect, addr, size, offset in sections:
        if seg == "__DATA" and sect == "__data" and addr <= sym_addr and sym_addr + 8 <= addr + size:
            file_off = offset + (sym_addr - addr)
            if file_off + 8 > len(data):
                return None, "___dh_abi_hash bytes extend past EOF"
            return data[file_off:file_off + 8].hex(), None
    return None, "___dh_abi_hash address 0x%x not inside (__DATA,__data) with 8 bytes" % sym_addr


def load_sym_file(path):
    syms = set()
    with open(path, encoding="utf-8") as f:
        for raw in f:
            line = raw.split("#", 1)[0].strip()
            if line:
                syms.add(line)
    return syms


def check_binary(args):
    wrong = []

    def fail(msg):
        wrong.append(msg)

    path = args.binary
    if not os.path.isfile(path):
        return ["missing binary: %s" % path]

    nm_bin = args.nm or "nm"
    archs = run_tool(["lipo", "-archs", path]).split()
    if archs != [args.arch]:
        fail("arch is %s, not %s" % (" ".join(archs) or "none", args.arch))

    otool_d = run_tool(["otool", "-D", path]).splitlines()
    install_name = otool_d[-1].strip() if len(otool_d) >= 2 else ""
    if args.install_name is not None and install_name != args.install_name:
        fail("install name is %r, not %r" % (install_name, args.install_name))

    otool_l = run_tool(["otool", "-l", path])
    if args.forbid_chained_fixups and "LC_DYLD_CHAINED_FIXUPS" in otool_l:
        fail("contains forbidden LC_DYLD_CHAINED_FIXUPS")

    lc_version_min = re.findall(r"cmd LC_VERSION_MIN_MACOSX\s+cmdsize \d+\s+version ([\d.]+)", otool_l)
    lc_build_minos = re.findall(r"cmd LC_BUILD_VERSION\s+cmdsize \d+\s+platform \S+\s+minos ([\d.]+)", otool_l)

    if args.ppc_105:
        if args.arch != "ppc":
            fail("--ppc-105 requires --arch ppc")
        if re.search(r"cmd LC_DYLD_INFO(_ONLY)?\b", otool_l):
            fail("ppc 10.5 binary contains forbidden LC_DYLD_INFO")
        if not lc_version_min or parse_version(lc_version_min[0]) != "10.5":
            fail("ppc 10.5 binary lacks LC_VERSION_MIN_MACOSX 10.5 (got %s)" % (lc_version_min or lc_build_minos or "none"))

    if args.minos is not None:
        want_minos = parse_version(args.minos)
        got = lc_build_minos[0] if lc_build_minos else (lc_version_min[0] if lc_version_min else "")
        if not got or parse_version(got) != want_minos:
            fail("minos is %s, not %s" % (got or "none", args.minos))

    if args.forbid_host_leaks:
        for rpath in re.findall(r"cmd LC_RPATH\s+cmdsize \d+\s+path (.+) \(offset \d+\)", otool_l):
            if any(rpath.startswith(p) for p in HOST_LEAK_PREFIXES):
                fail("contains host LC_RPATH: %s" % rpath)

    otool_big_l = run_tool(["otool", "-L", path])
    loads = re.findall(r"^\t(.+?) \(compatibility version", otool_big_l, re.M)
    dep_loads = loads[1:] if (loads and loads[0] == install_name) else loads
    for dep in dep_loads:
        if args.forbid_host_leaks and any(dep.startswith(p) for p in HOST_LEAK_PREFIXES):
            fail("loads host path: %s" % dep)
        if args.forbid_elfcalls and any(s in dep for s in FORBIDDEN_LOAD_SUBSTRS):
            fail("loads forbidden Linux/elfcalls library: %s" % dep)

    undef = {l.split()[-1] for l in run_tool([nm_bin, "-u", path]).splitlines() if l.strip() and not l.rstrip().endswith(":")}
    if args.forbid_elfcalls:
        bad_elf = sorted(s for s in undef if s in ("_elfcalls", "__elfcalls") or s.startswith(("_elfcalls_", "__elfcalls_")))
        if bad_elf:
            fail("references forbidden elfcalls symbol: %s" % ", ".join(bad_elf))

    exports = {l.split()[-1] for l in run_tool([nm_bin, "-gU", path]).splitlines() if l.strip() and not l.rstrip().endswith(":")}
    if args.expect_exports:
        want = load_sym_file(args.expect_exports)
        if exports != want:
            missing = sorted(want - exports)[:6]
            extra = sorted(exports - want)[:6]
            fail("exports differ (missing=%s extra=%s)" % (missing, extra))

    if args.subset_of:
        if not exports:
            fail("exports are empty")
        superset = load_sym_file(args.subset_of)
        extra = sorted(exports - superset)
        if extra:
            fail("exports outside allowed superset: %s" % extra[:6])

    if args.expect_abi_hash is not None:
        want_hash = args.expect_abi_hash.lower()
        if not re.fullmatch(r"[0-9a-f]{16}", want_hash):
            raise CheckError("--expect-abi-hash must be 16 hex digits, got %r" % args.expect_abi_hash)
        got_hash, err = read_abi_hash_bytes(path, nm_bin)
        if err:
            fail(err)
        elif got_hash != want_hash:
            fail("___dh_abi_hash is %s, not %s" % (got_hash, want_hash))

    return wrong


def main():
    ap = argparse.ArgumentParser(description="Verify macOS-host Darling userland Mach-O invariants.")
    ap.add_argument("binary")
    ap.add_argument("--arch", required=True, choices=ALLOWED_ARCHS)
    ap.add_argument("--install-name")
    ap.add_argument("--minos")
    ap.add_argument("--nm")
    ap.add_argument("--ppc-105", action="store_true")
    ap.add_argument("--expect-abi-hash")
    ap.add_argument("--expect-exports")
    ap.add_argument("--subset-of")
    ap.add_argument("--forbid-chained-fixups", action="store_true", default=True)
    ap.add_argument("--allow-chained-fixups", action="store_false", dest="forbid_chained_fixups")
    ap.add_argument("--forbid-elfcalls", action="store_true", default=True)
    ap.add_argument("--allow-elfcalls", action="store_false", dest="forbid_elfcalls")
    ap.add_argument("--forbid-host-leaks", action="store_true", default=True)
    ap.add_argument("--allow-host-leaks", action="store_false", dest="forbid_host_leaks")
    args = ap.parse_args()
    try:
        wrong = check_binary(args)
    except CheckError as e:
        print("FAIL: %s" % e, file=sys.stderr)
        return 2
    if wrong:
        for msg in wrong:
            print("WRONG: %s: %s" % (os.path.basename(args.binary), msg), file=sys.stderr)
        return 1
    print("ok: %s (%s)" % (os.path.basename(args.binary), args.arch))
    return 0


if __name__ == "__main__":
    sys.exit(main())
