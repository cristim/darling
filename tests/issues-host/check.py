#!/usr/bin/env python3
"""usage, as root, after the guest-test tool's "run.sh setup": check.py <issue> <logs>

Host-side checks of darlinghq/darling issues: Darling is driven from a Linux shell as a user would.
Each prints "RESULT <issue>: reproduced|not reproduced|cannot tell: <detail>". Both verdicts need
positive evidence of the reported scenario; everything else is "cannot tell".
"""
import fcntl
import glob
import json
import os
import pwd
import re
import select
import signal
import subprocess
import sys
import termios
import time
import traceback

WORK = "/work/issues"
CAP = 200_000
issue, LOGS = sys.argv[1], os.path.realpath(sys.argv[2])
PREFIX = "/prefix/" + issue
ENV = ["runuser", "-u", "tester", "--", "env", "DPREFIX=" + PREFIX, "TERM=dumb",
       "PATH=" + os.environ["PATH"] + ":/opt/darling/bin"]
notes = []


def log(name, data):
    with open(f"{LOGS}/{issue}-{name}", "ab") as f:
        room = CAP - f.tell()
        if room > 0:
            f.write((data.encode() if isinstance(data, str) else bytes(data))[:room])


def result(verdict, detail):
    line = f"RESULT {issue}: {verdict}: {' '.join(detail.split())[:600]}"
    if notes:
        line += " [" + "; ".join(notes)[:300] + "]"
    print(line, flush=True)
    with open(f"{LOGS}/results.txt", "a") as f:
        f.write(line + "\n")


def run(argv, seconds):
    """Returns (exit status or None on timeout, output). Into a file, never a pipe: darlingserver keeps a pipe open."""
    path = f"{WORK}/out-{issue}"
    with open(path, "wb") as out:
        p = subprocess.Popen(argv, stdin=subprocess.DEVNULL, stdout=out, stderr=subprocess.STDOUT,
                             start_new_session=True, cwd=WORK)
        try:
            rc = p.wait(seconds)
        except subprocess.TimeoutExpired:
            os.killpg(p.pid, signal.SIGKILL)
            p.wait()
            rc = None
    with open(path, "rb") as f:
        return rc, f.read(2_000_000)


def darling(seconds, *args):
    rc, out = run(ENV + ["darling", *args], seconds)
    log("darling.log", f"$ darling {' '.join(args)[:200]} -> {rc}\n".encode() + out[:2000] + b"\n")
    return rc, out


def boot():
    rc, out = darling(240, "shell", "true")
    if rc != 0:
        raise RuntimeError(f"Darling did not start: exit {rc}: {out[-300:]!r}")


def stop():
    rc, _ = darling(60, "shutdown")
    if rc is None:
        line = f"NOTE {issue}: darling shutdown hung for 60 s"
        print(line, flush=True)
        with open(f"{LOGS}/results.txt", "a") as f:
            f.write(line + "\n")
    subprocess.run(["pkill", "-KILL", "-u", "tester"], check=False)


class Pty:
    """A host terminal with darling on it, as a terminal emulator has."""

    def __init__(self, *args):
        self.master, slave = os.openpty()
        fcntl.ioctl(slave, termios.TIOCSWINSZ, b"\x32\x00\xc8\x00\x00\x00\x00\x00")
        self.p = subprocess.Popen(ENV + ["darling", *args], stdin=slave, stdout=slave, stderr=slave, cwd=WORK,
                                  start_new_session=True,
                                  preexec_fn=lambda: fcntl.ioctl(0, termios.TIOCSCTTY, 0))
        os.close(slave)
        self.buf = bytearray()
        self.eof = False

    def read(self, seconds, size=65536, pause=0.0):
        if self.eof or not select.select([self.master], [], [], seconds)[0]:
            return b""
        try:
            data = os.read(self.master, size)
        except OSError:
            data = b""
        self.eof = not data
        self.buf += data
        if pause:
            time.sleep(pause)
        return data

    def expect(self, needle, seconds, start=0, size=65536, pause=0.0):
        end = time.monotonic() + seconds
        searched = start
        while True:
            at = self.buf.find(needle, searched)
            if at >= 0:
                return at
            searched = max(start, len(self.buf) - len(needle))
            if self.eof or time.monotonic() > end:
                return -1
            self.read(0.2, size, pause)

    def send(self, data):
        os.write(self.master, data)

    def settle(self, seconds):
        end = time.monotonic() + seconds
        while time.monotonic() < end:
            self.read(0.1)
            if self.eof:
                time.sleep(0.1)

    def close(self):
        if self.p.poll() is None:
            os.killpg(self.p.pid, signal.SIGKILL)
        self.p.wait()
        os.close(self.master)


# darling#640. Reported failure: after `cat` of a 5000 line file in `darling shell`, blocks of characters are
# missing from what the host terminal shows (not whole lines), although `| tee` shows cat wrote all of it.
def check_640():
    lines = [f"{i}:\t/System/Library/Frameworks/Ruby.framework/Versions/2.0/usr/share/ri/2.0.0/system/"
             f"DRb/DRbServer/entry_{i % 97}-i.ri" for i in range(1, 5001)]
    data = ("\n".join(lines) + "\n").encode()
    with open(f"{WORK}/foobar.txt", "wb") as f:
        f.write(data)
    os.chmod(f"{WORK}/foobar.txt", 0o644)
    boot()
    rc, out = darling(120, "shell", "cp", f"/Volumes/SystemRoot{WORK}/foobar.txt", "/tmp/foobar.txt")
    if rc != 0:
        return result("cannot tell", f"could not copy the test file into the guest: exit {rc}")
    rc, out = darling(120, "shell", "cat", "/tmp/foobar.txt")
    if rc != 0 or out != data:
        return result("cannot tell", f"control without a terminal failed: exit {rc}, {len(out)} of {len(data)} bytes; "
                      "the report says redirected output is correct, so this is something else")
    want = data.replace(b"\n", b"\r\n")
    expected = want.split(b"\r\n")[:-1]
    done, bad, cut = {}, [], []
    deadline = time.monotonic() + 240

    def judge(mode, got):
        done[mode] = done.get(mode, 0) + 1
        if got == want:
            return
        if mode.startswith("darling shell cat") and want.startswith(got):
            # the launcher leaving before it has drained the terminal: not the loss inside the stream
            cut.append(len(want) - len(got))
            return
        present = set(got.split(b"\r\n"))
        missing = [i for i, line in enumerate(expected, 1) if line not in present]
        if not missing:
            if not any("extra" in n for n in notes):
                notes.append(f"extra bytes around intact lines in {mode}")
                log("extra.bin", got)
            return
        if not bad:
            log("first-bad.bin", got)
        where = "end only" if missing == list(range(missing[0], 5001)) else "inside the output"
        bad.append(f"{mode} round {done[mode]}: {len(missing)} lines lost or garbled, first {missing[0]}, {where}, "
                   f"{len(got)} of {len(want)} bytes")

    shell = Pty("shell")
    try:
        shell.send(b"echo RDY-$((1+1))\r")
        if shell.expect(b"RDY-2\r\n", 120) < 0:
            return result("cannot tell", f"the interactive shell gave no output: {bytes(shell.buf[-200:])!r}")
        n = 0
        # fast reader, then one that takes 1 KiB per millisecond like a busy terminal emulator
        for mode, size, pause in (("interactive fast reader", 65536, 0.0), ("interactive slow reader", 1024, 0.001)):
            for _ in range(25):
                if time.monotonic() > deadline - 60:
                    break
                n += 1
                del shell.buf[:]
                shell.send(f"echo BEG-$(({n})); cat /tmp/foobar.txt; echo END-$(({n}))\r".encode())
                beg, end_mark = f"BEG-{n}\r\n".encode(), f"END-{n}\r\n".encode()
                end = shell.expect(end_mark, 30, size=size, pause=pause)
                start = shell.buf.find(beg)
                if start < 0:
                    log("stuck.bin", shell.buf)
                    return result("cannot tell", f"{mode}: the command did not start in round {n}")
                got = bytes(shell.buf[start + len(beg):end if end >= 0 else len(shell.buf)])
                if end < 0 and want.startswith(got):
                    log("stuck.bin", got[-2000:])
                    return result("cannot tell", f"{mode}: output stopped after {len(got)} of {len(want)} bytes "
                                  "without losing any (a hang, not the reported loss)")
                judge(mode, got)
                if end < 0:
                    break  # the shell's state is unknown after a lost end marker
            if shell.buf.find(f"END-{n}\r\n".encode()) < 0:
                break
    finally:
        shell.close()
    for i in range(20):
        if time.monotonic() > deadline:
            break
        one = Pty("shell", "cat", "/tmp/foobar.txt")
        try:
            end = time.monotonic() + 30
            while time.monotonic() < end:
                if not one.read(0.2, 1024, 0.001 if i % 2 else 0.0) and one.p.poll() is not None:
                    break
            if one.p.poll() is None:
                notes.append("a `darling shell cat` did not end in 30 s")
                break
            if one.p.returncode != 0:
                notes.append(f"a `darling shell cat` failed: {bytes(one.buf[:100])!r}")
                break
            judge("darling shell cat on a terminal", bytes(one.buf))
        finally:
            one.close()
    total = ", ".join(f"{v} rounds {k}" for k, v in done.items())
    if cut:
        notes.append(f"`darling shell cat` lost only its tail in {len(cut)} rounds (up to {max(cut)} bytes), at exit: "
                     "a different defect from the reported gaps")
    if bad:
        result("reproduced", f"{len(bad)} bad rounds ({total}): {'; '.join(bad[:3])}")
    elif len(done) == 3 and min(done.values()) >= 10:
        result("not reproduced", f"no line lost inside the output ({total}); pipe control identical")
    else:
        result("cannot tell", f"too few rounds finished: {total or 'none'}")


# darling#993. Reported failure: in `darling shell`, typing lssss, Tab, Ctrl+C leaves the command line stuck:
# `ls ` + Enter afterwards does nothing.
def check_993():
    boot()
    good = 0
    for session in range(1, 6):
        shell = Pty("shell")
        try:
            shell.send(b"echo RDY-$((1+1))\r")
            if shell.expect(b"RDY-2\r\n", 90) < 0:
                log("pty.bin", shell.buf)
                return result("cannot tell", f"session {session}: the shell gave no output ({good} good sessions before)")
            for attempt in range(1, 4):
                shell.settle(0.5)
                mark = len(shell.buf)
                shell.send(b"lssss")
                if shell.expect(b"lssss", 15, mark) < 0:
                    log("pty.bin", shell.buf)
                    return result("cannot tell", f"session {session}: the typed text was not echoed")
                shell.send(b"\t")
                shell.settle(1.5)
                shell.send(b"\x03")
                shell.settle(1.5)
                after = len(shell.buf)
                shell.send(b"ls /\r")
                listed = shell.expect(b"Volumes", 30, after)
                shell.send(f"echo AFTER-$((40+{attempt}))\r".encode())
                echoed = shell.expect(f"AFTER-{40 + attempt}\r\n".encode(), 30, after)
                if echoed < 0:
                    shell.send(b"\r")
                    echoed = shell.expect(f"AFTER-{40 + attempt}\r\n".encode(), 20, after)
                log("pty.bin", shell.buf[mark:])
                if shell.p.poll() is not None:
                    return result("cannot tell", f"session {session}: darling shell exited {shell.p.returncode} "
                                  "on the key sequence, which is not the reported hang")
                if echoed < 0 and listed < 0:
                    if darling(60, "shell", "true")[0] != 0:
                        return result("cannot tell", f"session {session}: the whole container stopped answering, "
                                      "not only this command line")
                    return result("reproduced", f"session {session} attempt {attempt}: after lssss, Tab, Ctrl+C neither "
                                  "`ls /` nor `echo` produced output in 80 s; the shell had answered before")
                if echoed < 0 or listed < 0:
                    return result("cannot tell", f"session {session}: only one of `ls /` and `echo` answered")
                good += 1
        finally:
            shell.close()
    result("not reproduced", f"{good} times lssss, Tab, Ctrl+C typed on a host pty, then `ls /` ran")


NODE = r"""
const { exec } = require('child_process');
function one(name, command) {
  return new Promise((resolve) => {
    let child;
    const timer = setTimeout(() => {
      console.log(JSON.stringify({ name, hung: true, exited: child.exitCode }));
      for (const s of [child.stdin, child.stdout, child.stderr]) s.destroy();
      child.kill('SIGKILL'); child.unref(); resolve();
    }, Number(process.env.CASE_MS));
    child = exec(command, (error, stdout, stderr) => {
      clearTimeout(timer);
      console.log(JSON.stringify({ name, code: error ? error.code : 0, signal: error ? error.signal : null,
        stdout: stdout.slice(0, 300), stderr: stderr.slice(0, 300) }));
      resolve();
    });
  });
}
(async () => {
  for (const [name, command] of JSON.parse(process.argv[2])) await one(name, command);
  process.exit(0);
})();
"""


def node(cases, case_seconds):
    rc, out = run(ENV + [f"CASE_MS={case_seconds * 1000}", "node", f"{WORK}/exec.js", json.dumps(cases)],
                  case_seconds * len(cases) + 20)
    log("node.log", out)
    found = {}
    for line in out.decode(errors="replace").splitlines():
        if line.startswith('{"name"'):
            r = json.loads(line)
            found[r["name"]] = r
    return found


# darling#1404. Reported failure: Node's child_process.exec("darling shell <command> <arg>") on the host
# ends with error code 1, although the same command works typed in a shell.
def check_1404():
    with open(f"{WORK}/exec.js", "w") as f:
        f.write(NODE)
    os.chmod(f"{WORK}/exec.js", 0o644)
    if node([["plain", "echo node-works"]], 20).get("plain", {}).get("stdout") != "node-works\n":
        return result("cannot tell", "node cannot exec a host command")
    # the prefix exists before the first call, so that call only starts the container
    boot()
    stop()
    cold = node([["cold", "darling shell echo cold-marker"]], 90).get("cold", {})
    stop()
    time.sleep(2)
    boot()
    cases = {"echo": (["echo", "exec-marker"], b"exec-marker"), "sw_vers": (["sw_vers"], b"ProductName"),
             "ls": (["ls", "/"], b"Volumes")}
    for name, (args, marker) in cases.items():
        rc, out = darling(120, "shell", *args)
        if rc != 0 or marker not in out:
            return result("cannot tell", f"control `darling shell {' '.join(args)}` without node failed: exit {rc}")
    warm = node([[n, "darling shell " + " ".join(a)] for n, (a, _) in cases.items()] +
                [["false", "darling shell false"]], 30)
    def reported(r):  # error code 1, not a signal
        return r.get("code") == 1 and not r.get("signal")

    # warm calls have a passing control without node; the first call has none, so a launcher that failed
    # to start Darling there is not the report
    failed = [r for r in warm.values() if r["name"] in cases and reported(r)]
    if reported(cold) and not re.search("Timed out|Cannot |Error |darlingserver|did not", cold.get("stderr", "")):
        failed.insert(0, cold)
    cold_text = ("did not return" if cold.get("hung") else f"code {cold.get('code')}") if cold else "no answer"
    good = [n for n, (_, m) in cases.items() if warm.get(n, {}).get("code") == 0
            and m.decode() in warm[n].get("stdout", "")]
    if failed:
        r = failed[0]
        result("reproduced", f"exec of `{r['name']}` got error code {r.get('code')} signal {r.get('signal')}, stderr "
               f"{r.get('stderr', '')[:200]!r}, while the command works without node; cold exec: {cold_text}")
    elif len(good) == len(cases) and cold.get("code") == 0:
        result("not reproduced", f"exec returned 0 and the right output for {', '.join(good)} and for a first, "
               f"container-starting call; `false` gave code {warm.get('false', {}).get('code')}")
    else:
        odd = [f"{n}: hung={r.get('hung', False)} code={r.get('code')} stderr={r.get('stderr', '')[:100]!r}"
               for n, r in [("first", cold), *warm.items()] if n != "false" and r.get("code") != 0]
        result("cannot tell", f"warm calls right: {good}; first call (starts the container): {cold_text}; no call "
               f"matched the reported code 1; {'; '.join(odd)}")


def files(root):
    sizes = {}
    for path, _, names in os.walk(root):
        for name in names:
            try:
                st = os.lstat(os.path.join(path, name))
            except OSError:
                continue
            sizes[os.path.join(path, name)] = st.st_size
    return sizes


def is_log(path):
    rel = path[len(PREFIX):]
    return "/log/" in rel or "/logs/" in rel.lower() or rel.endswith(".log")


def host_logs():
    return [p for p in ("/hostlog/syslog", "/hostlog/kern.log", "/hostlog/messages") if os.path.isfile(p)]


def dmesg_lines():
    return subprocess.run(["dmesg"], capture_output=True, timeout=20).stdout.splitlines()


OURS = re.compile(rb"darlingserver|dserver|mldr|shellspawn|iokitd|Darling Mach|darling-host-test", re.I)


# darling#374. Reported failure: /var/log "exploding" with Darling's messages during ordinary use.
# Judged by growth over a 4 min session: 1 MiB or more (over 300 MiB a day) is that, under 64 KiB is not.
def check_374():
    try:
        with open("/dev/kmsg", "w") as f:
            f.write("darling-host-test-marker\n")
    except OSError as e:
        notes.append(f"cannot write the kernel log: {e}")
    time.sleep(5)
    seen_host = [p for p in host_logs() if b"darling-host-test-marker" in open(p, "rb").read()[-500_000:]]
    boot()
    time.sleep(30)
    before = files(PREFIX)
    offsets = {p: os.path.getsize(p) for p in host_logs()}
    kernel_before = len(dmesg_lines())
    host_before = sum(files("/hostlog").values())
    end, commands, failures = time.monotonic() + 240, 0, 0
    script = "ls -l /usr/bin | head -5; sw_vers; date; echo x | cat; sleep 1; ps ax | head -3"
    while time.monotonic() < end and failures < 3:
        rc, _ = run(ENV + ["darling", "shell", "sh", "-c", script], 60)
        commands += rc == 0
        failures += rc != 0
        time.sleep(2)
    time.sleep(60)
    alive = darling(60, "shell", "true")[0] == 0
    stop()
    after = files(PREFIX)
    grown = {p: s - before.get(p, 0) for p, s in after.items() if is_log(p) and s > before.get(p, 0)}
    prefix_logs = sum(grown.values())
    host_new = b""
    for path, offset in offsets.items():
        with open(path, "rb") as f:
            f.seek(offset if os.path.getsize(path) >= offset else 0)
            host_new += b"".join(line for line in f.read(20_000_000).splitlines(True) if OURS.search(line))
    kernel = [line for line in dmesg_lines()[kernel_before:] if OURS.search(line)]
    host = max(len(host_new), sum(map(len, kernel)))
    log("host-lines.log", host_new + b"\n".join(kernel))
    for path in sorted(grown, key=grown.get, reverse=True)[:20]:
        log("growth.log", f"{grown[path]}\t{path}\n")
        with open(path, "rb") as f:
            log("growth.log", f.read(2000) + b"\n")
    top = ", ".join(f"{p[len(PREFIX):]} +{grown[p]}" for p in sorted(grown, key=grown.get, reverse=True)[:3])
    detail = (f"{commands} commands in 4 min plus 1 min idle: logs in the prefix +{prefix_logs} B ({top or 'none'}); "
              f"host log lines from Darling +{host} B (host /var/log {'observable' if seen_host else 'NOT observable'}, "
              f"whole host /var/log with the runner's own logging +{sum(files('/hostlog').values()) - host_before} B); "
              f"whole prefix +{sum(after.values()) - sum(before.values())} B")
    if prefix_logs + host >= 1 << 20:
        result("reproduced", detail)
    elif commands < 20 or failures or not alive:
        result("cannot tell", f"the session was not normal ({failures} failed commands); {detail}")
    elif prefix_logs + host < 64 << 10 and seen_host:
        result("not reproduced", detail)
    else:
        result("cannot tell", "between the thresholds or host log not observable: " + detail)


# darling#1759. Reported failure: after `darling shell` and `exit`, coredumpctl lists SIGSEGV of
# `mldr /usr/sbin/iokitd`, while the shell seemed to work.
def check_1759():
    cores = "/prefix/cores"
    os.makedirs(cores, exist_ok=True)
    pattern, dumpable = "/proc/sys/kernel/core_pattern", "/proc/sys/fs/suid_dumpable"
    saved = {p: open(p).read() for p in (pattern, dumpable)}
    try:
        # the pipe helper runs on the runner, outside the container: /prefix is /mnt/prefix there
        with open(pattern, "w") as f:
            f.write("|/usr/bin/dd of=/mnt/prefix/cores/%P.%s.%e bs=64k count=1 iflag=fullblock status=none")
        with open(dumpable, "w") as f:
            f.write("2")
        subprocess.run(ENV[:4] + ["python3", "-c", "import os; os.kill(os.getpid(), 11)"], check=False, timeout=30)
        time.sleep(5)
        control = glob.glob(cores + "/*.11.python3*")
        if not control:
            return result("cannot tell", "a deliberate segfault left no core record, so crashes cannot be seen here")
        for path in control:
            os.unlink(path)
        cycles, iokitd = 0, 0
        for _ in range(3):
            pty = Pty("shell")
            try:
                pty.send(b"echo RDY-$((1+1))\r")
                if pty.expect(b"RDY-2\r\n", 100) < 0:
                    break
                time.sleep(15)
                iokitd += subprocess.run(["pgrep", "-f", "iokitd"], capture_output=True).returncode == 0
                pty.send(b"exit\r")
                end = time.monotonic() + 30
                while pty.p.poll() is None and time.monotonic() < end:
                    pty.settle(0.5)
                if pty.p.poll() != 0:
                    break
                cycles += 1
            finally:
                pty.close()
            time.sleep(10)
            stop()
        time.sleep(5)
        found = []
        for path in sorted(glob.glob(cores + "/*")):
            _, sig, comm = os.path.basename(path).split(".", 2)
            with open(path, "rb") as f:
                head = f.read()
            who = re.search(rb"/usr/sbin/iokitd", head) or re.search(rb"(?:\S*/mldr|darlingserver)[^\x00]{0,80}", head)
            found.append(f"signal {sig} of {comm}" + (f" ({who.group().decode(errors='replace')})" if who else ""))
        if found:
            log("cores.log", "\n".join(found) + "\n")
        bad = [c for c in found if c.startswith("signal 11 ") and "/usr/sbin/iokitd" in c]
        detail = f"{cycles} of 3 shell and exit cycles, iokitd running in {iokitd}"
        if bad:
            result("reproduced", f"{len(bad)} crashes during {detail}: {'; '.join(bad[:4])}")
        else:
            result("cannot tell", f"no crash in {detail}" + (f" (other dumps: {found[:3]})" if found else "")
                   + "; the reported stack is in the NVIDIA Wayland EGL library, which a runner without GPU or "
                   "Wayland never loads")
    finally:
        for path, value in saved.items():
            with open(path, "w") as f:
                f.write(value)


try:
    os.makedirs(WORK, exist_ok=True)
    os.chmod(WORK, 0o755)
    pwd.getpwnam("tester")
    {"640": check_640, "993": check_993, "1404": check_1404, "374": check_374, "1759": check_1759}[issue]()
except Exception as e:
    log("error.log", traceback.format_exc())
    result("cannot tell", f"the check itself failed: {type(e).__name__}: {e}")
finally:
    stop()
