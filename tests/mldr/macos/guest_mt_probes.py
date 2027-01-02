#!/usr/bin/env python3
# SPDX-License-Identifier: GPL-3.0-only
"""Planted defects for tests/mldr/macos/guest_mt_run.sh: each builds a mutated copy of the host, and the named row must
fail with the named exit status or line. Env: FEX_OUT or FEX_PREBUILT as for the run script, OUT (default
build-macos/guest_mt_probes). Arguments: names of the probes to run (default all)."""
import os
import re
import shutil
import subprocess
import sys

HERE = os.path.dirname(os.path.abspath(__file__))
REPO = os.path.abspath(os.path.join(HERE, "../../.."))
MLDR = os.path.join(REPO, "src/startup/mldr/macos")
FEX = os.path.join(REPO, "src/startup/mldr/emu/fex/macos")
OUT = os.environ.get("OUT", os.path.join(REPO, "build-macos/guest_mt_probes"))
TH, BT = "fex:fex_threads.h", "mldr:guest_bsdthread.c"

# name, file, old text, new text, row, what the row must print
PROBES = [
    ("one lock around every call", "fex:fex_host.cpp", "    guest_stop_enter_host();\n",
     "    static std::mutex one;\n    std::lock_guard g(one);\n    guest_stop_enter_host();\n", "pipe_block", "status 70"),
    ("port not written", BT, "	if (!p->tsd_offset || !p->self_offset) return 0;", "	return 0;", "tsd", "status 20"),
    ("one TSD base for all", TH, "  if (e.tsd_base) s.gs_cached = e.tsd_base;",
     "  static uint64_t one = e.tsd_base;\n  s.gs_cached = one;", "tsd", "status 20"),
    ("main's end ends the process", TH, "    g_threads_cv.wait(lk, [] { return g_live == 1; });\n", "", "main_ends", "status 0"),
    ("thread state kept", TH, "  fex_thread_unmake(f);\n  guest_thr_release(t);\n  guest_thr_set_current(nullptr);",
     "  guest_thr_release(t);\n  guest_thr_set_current(nullptr);", "burst", "status 0"),
    ("no cap", TH, "    if (!leaving) return ENOMEM;", "    if (!leaving) return EAGAIN;", "burst", "status 40"),
    ("register twice", BT, "	if (p->registered) return EINVAL;\n", "", "checks", "status 51"),
    ("create without custom start", BT, "!(flags & GUEST_PTHREAD_START_CUSTOM)", "0", "checks", "status 52"),
    ("unwritable port slot accepted", TH, "    start.err = err;", "    start.err = 0;", "checks", "status 53"),
    ("failed create keeps its slot", TH, "    fex_thread_unmake(f);\n    guest_thr_release(t);\n    guest_thr_unlock();",
     "    fex_thread_unmake(f);\n    t->engine = nullptr;\n    guest_thr_unlock();", "checks", "status 6"),
    ("workq setup flags ignored", TH, "    if (n >= 8 && cfg[1] != 0) return ENOTSUP;",
     "    if (0) return ENOTSUP;", "workq", "status 75"),
    ("workq thread_return no keep_rip", TH, "    *keep_rip = true;",
     "    *keep_rip = false;", "workq", "status 70"),
    ("kevent memorystatus rejected", "fex:fex_host.cpp", "  case kEvfiltMemorystatus:\n    return 0;",
     "  case kEvfiltMemorystatus:\n    die(\"mut\");", "kevent", "status 70"),
    ("kevent machtime untranslated", "fex:fex_host.cpp", "  if (filter != EVFILT_TIMER || !(*fflags & NOTE_MACHTIME)) return;",
     "  return;", "kevent", "status 92"),
    ("gethostuuid skips timespec check", "fex:fex_host.cpp", "      if (sec < 0 || nsec < 0 || nsec >= 1000000000) {",
     "      if (0) {", "app", "status 101"),
    ("sigaltstack accepts short stack", "fex:fex_host.cpp", "      } else if (next.size < MINSIGSTKSZ) {",
     "      } else if (0) {", "app", "status 105"),
    ("pthread_kill accepts bogus port", "fex:fex_host.cpp", "    else if (static_cast<uint32_t>(a0) != pthread_mach_thread_np(pthread_self())) err = ESRCH;",
     "    else if (0) err = ESRCH;", "app", "status 121"),
    ("fstatat64 accepts bad flag", "mldr:guest_sys.c", "	if (flag & ~AT_SYMLINK_NOFOLLOW) return EINVAL;",
     "	if (0) return EINVAL;", "app", "status 126"),
    ("fstatat64 drops AT_SYMLINK_NOFOLLOW", "mldr:guest_sys.c",
     "	const int use_flag = (gs->vchroot && path[0] == '/') ? AT_SYMLINK_NOFOLLOW_ANY : flag;",
     "	const int use_flag = 0;", "app", "status 134"),
]


def main():
    picked = sys.argv[1:]
    failed = 0
    for name, where, old, new, row, want in PROBES:
        if picked and name not in picked:
            continue
        top = os.path.join(OUT, re.sub(r"\W+", "_", name))
        shutil.rmtree(top, ignore_errors=True)  # our own directory under OUT
        mldr, fex = os.path.join(top, "mldr"), os.path.join(top, "fex")
        shutil.copytree(MLDR, mldr, ignore=shutil.ignore_patterns("libc", "libdispatch", "libcxx*", "dyld-port"))
        shutil.copytree(FEX, fex)
        kind, leaf = where.split(":")
        path = os.path.join(mldr if kind == "mldr" else fex, leaf)
        text = open(path).read()
        if text.count(old) != 1:
            print(f"FAIL {name}: the anchor matches {text.count(old)} times")
            failed += 1
            continue
        open(path, "w").write(text.replace(old, new))
        env = dict(os.environ, OUT=os.path.join(top, "out"), MLDR_DIR=mldr, ROWS=row,
                   FEX_HOST_SRC=os.path.join(fex, "fex_host.cpp"))
        r = subprocess.run([os.path.join(HERE, "guest_mt_run.sh")], env=env, capture_output=True, text=True)
        out = r.stdout + r.stderr
        if r.returncode == 1 and f"FAIL {row}: {want}" in out:
            print(f"caught {name}: {row} {out.split(chr(10))[0][len('FAIL ' + row) + 2:]}")
        else:
            print(f"FAIL {name}: rc={r.returncode}\n{out[-800:]}")
            failed += 1
    sys.exit(1 if failed else 0)


if __name__ == "__main__":
    main()
