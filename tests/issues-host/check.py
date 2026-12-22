#!/usr/bin/env python3
"""usage, as root, after the guest-test tool's "run.sh setup": check.py <issue> <logs>

Host-side checks of darlinghq/darling issues: Darling is driven from a Linux shell as a user would.
Each prints "RESULT <issue>: reproduced|not reproduced|cannot tell: <detail>". Both verdicts need
positive evidence of the reported scenario; everything else is "cannot tell".
"""
import fcntl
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
# #993 is about line editing and completion, which a dumb terminal changes
ENV = ["runuser", "-u", "tester", "--", "env", "DPREFIX=" + PREFIX, "TERM=" + ("xterm" if issue == "993" else "dumb"),
       "PATH=" + os.environ["PATH"] + ":/opt/darling/bin"]
notes = []


def log(name, data):
    with open(f"{LOGS}/{issue}-{name}", "ab") as f:
        room = CAP - f.tell()
        if room > 0:
            f.write((data.encode() if isinstance(data, str) else bytes(data))[:room])


def result(verdict, detail, tag=issue):
    line = f"RESULT {tag}: {verdict}: {' '.join(detail.split())[:900]}"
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

    def resize(self, rows):
        fcntl.ioctl(self.master, termios.TIOCSWINSZ, bytes([rows, 0, 200, 0, 0, 0, 0, 0]))

    def ready(self, seconds):
        """Sends a command every 10 s until one answers: what is typed while Darling starts can get lost."""
        end = time.monotonic() + seconds
        while True:
            self.send(b"echo RDY-$((1+1))\r")
            if self.expect(b"RDY-2\r\n", 10) >= 0:
                return True
            if self.eof or self.p.poll() is not None or time.monotonic() > end:
                return False

    def echoed(self, text, start, seconds):
        """Whether the terminal shows the typed text, with escape sequences and backspaces applied."""
        end = time.monotonic() + seconds
        while True:
            shown = re.sub(rb"\x1b\[[0-9;?]*[ -/]*[@-~]|\x1b\][^\x07]*\x07|\x1b.", b"", bytes(self.buf[start:]))
            erased = 1
            while erased:
                shown, erased = re.subn(rb"[^\x08]\x08", b"", shown)
            if text in shown:
                return True
            if self.eof or time.monotonic() > end:
                return False
            self.read(0.2)

    def expect(self, needle, seconds, start=0, size=65536, pause=0.0, each_read=None):
        end = time.monotonic() + seconds
        searched = start
        while True:
            at = self.buf.find(needle, searched)
            if at >= 0:
                return at
            searched = max(start, len(self.buf) - len(needle))
            if self.eof or time.monotonic() > end:
                return -1
            if self.read(0.2, size, pause) and each_read:
                each_read()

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


ONE_SHOT = "darling shell cat on a terminal"
RESIZED = "interactive slow reader with window resizes"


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
        if mode == ONE_SHOT and want.startswith(got):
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
        if not shell.ready(120):
            return result("cannot tell", f"the interactive shell gave no output: {bytes(shell.buf[-200:])!r}")
        n = 0
        # a fast reader, then one that takes 1 KiB per millisecond like a busy terminal emulator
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
            judge(ONE_SHOT, bytes(one.buf))
        finally:
            one.close()
    total = ", ".join(f"{v} rounds {k}" for k, v in done.items())
    if bad:
        result("reproduced", f"{len(bad)} bad rounds ({total}): {'; '.join(bad[:3])}")
    elif min(done.get(m, 0) for m in ("interactive fast reader", "interactive slow reader", ONE_SHOT)) >= 10:
        result("not reproduced", f"no line lost inside the output ({total}); pipe control identical")
    else:
        result("cannot tell", f"too few rounds finished: {total or 'none'}")
    # its own line: the launcher leaving before it has drained the terminal is another defect than gaps
    rounds = done.get(ONE_SHOT, 0)
    if cut:
        result("reproduced", f"`darling shell cat` on a terminal lost its tail in {len(cut)} of {rounds} rounds, up to "
               f"{max(cut)} bytes", "640-tail")
    elif rounds >= 10:
        result("not reproduced", f"the last line arrived in all {rounds} `darling shell cat` rounds", "640-tail")
    else:
        result("cannot tell", f"only {rounds} `darling shell cat` rounds finished", "640-tail")
    # last, after the verdicts on the report are out: the report has no window resizing
    bad.clear()
    try:
        resized_640(want, judge, done, bad)
    except Exception as e:
        log("error.log", traceback.format_exc())
        result("cannot tell", f"the check itself failed: {type(e).__name__}: {e}", "640-resize")


def resized_640(want, judge, done, bad):
    """The slow reader with the window resized during the output: the launcher ignores short writes,
    which SIGWINCH can cause."""
    shell = Pty("shell")
    reads = [0]

    def resize_now_and_then():
        reads[0] += 1
        if reads[0] % 20 == 0:
            shell.resize(50 + reads[0] // 20 % 2)

    stopped = ""
    confirmed = False
    try:
        if not shell.ready(20):
            return result("cannot tell", "the interactive shell gave no output", "640-resize")
        end_by = time.monotonic() + 30
        for n in range(101, 106):
            if time.monotonic() > end_by:
                stopped = "out of time"
                break
            del shell.buf[:]
            shell.send(f"echo BEG-$(({n})); cat /tmp/foobar.txt; echo END-$(({n}))\r".encode())
            beg, end_mark = f"BEG-{n}\r\n".encode(), f"END-{n}\r\n".encode()
            end = shell.expect(end_mark, 15, size=1024, pause=0.001, each_read=resize_now_and_then)
            start = shell.buf.find(beg)
            if start < 0:
                stopped = "a command did not start"
                break
            got = bytes(shell.buf[start + len(beg):end if end >= 0 else len(shell.buf)])
            if end < 0 and want.startswith(got):
                stopped = f"output stopped after {len(got)} of {len(want)} bytes without losing any"
                break
            judge(RESIZED, got)
            if end < 0:
                stopped = "an end marker never arrived"
                break
        if not stopped:
            shell.resize(61)
            del shell.buf[:]
            shell.send(b"stty size\r")
            confirmed = shell.expect(b"61 200\r\n", 10) >= 0
    finally:
        shell.close()
    rounds = done.get(RESIZED, 0)
    if bad:
        result("reproduced", f"{len(bad)} of {rounds} rounds with window resizes: {'; '.join(bad[:3])}", "640-resize")
    elif rounds == 5 and confirmed:
        result("not reproduced", "no line lost in 5 rounds with window resizes that reached the guest", "640-resize")
    else:
        result("cannot tell", f"{rounds} of 5 rounds; {stopped or 'the resizes are not confirmed to reach the guest'}",
               "640-resize")


# darling#993. Reported failure: in `darling shell`, typing lssss, Tab, Ctrl+C leaves the command line stuck:
# `ls ` + Enter afterwards does nothing.
def check_993():
    boot()
    good = 0
    for session in range(1, 6):
        shell = Pty("shell")
        try:
            if not shell.ready(90):
                log("pty.bin", shell.buf)
                return result("cannot tell", f"session {session}: the shell gave no output ({good} good sessions before)")
            for attempt in range(1, 4):
                shell.settle(0.5)
                mark = len(shell.buf)
                shell.send(b"lssss")
                if not shell.echoed(b"lssss", mark, 15):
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
    boot()
    cases = {"echo": (["echo", "exec-marker"], b"exec-marker"), "sw_vers": (["sw_vers"], b"ProductName"),
             "ls": (["ls", "/"], b"Volumes")}
    for name, (args, marker) in cases.items():
        rc, out = darling(120, "shell", *args)
        if rc != 0 or marker not in out:
            return result("cannot tell", f"control `darling shell {' '.join(args)}` without node failed: exit {rc}")
    warm = node([[n, "darling shell " + " ".join(a)] for n, (a, _) in cases.items()] +
                [["false", "darling shell false"]], 30)
    # Last and only as a note: the call that starts the container has no control, and what Darling leaves
    # running can keep node's pipes open, so that exec does not return.
    stop()
    cold = node([["cold", "darling shell echo cold-marker"]], 30).get("cold")
    notes.append("first call, which starts the container, not judged: " + (
        "no answer" if cold is None else "did not return in 30 s" if cold.get("hung") else f"code {cold.get('code')}"))
    failed = [r for r in warm.values() if r["name"] in cases and r.get("code") == 1 and not r.get("signal")]
    good = [n for n, (_, m) in cases.items() if warm.get(n, {}).get("code") == 0
            and m.decode() in warm[n].get("stdout", "")]
    if failed:
        r = failed[0]
        result("reproduced", f"exec of `{r['name']}` got error code 1, stderr {r.get('stderr', '')[:200]!r}, while the "
               "command works without node")
    elif len(good) == len(cases):
        result("not reproduced", f"plain commands work from exec: {', '.join(good)} returned 0 with the right output "
               f"(container already running; the report names no command); `false` gave code "
               f"{warm.get('false', {}).get('code')}")
    else:
        odd = [f"{n}: hung={r.get('hung', False)} code={r.get('code')} stderr={r.get('stderr', '')[:100]!r}"
               for n, r in warm.items() if n != "false" and r.get("code") != 0]
        result("cannot tell", f"calls right: {good}; none matched the reported code 1; {'; '.join(odd)}")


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


def kmsg(text):
    try:
        with open("/dev/kmsg", "w") as f:
            f.write(text + "\n")
        return True
    except OSError as e:
        notes.append(f"cannot write the kernel log: {e}")
        return False


OURS = re.compile(rb"darlingserver|dserver|mldr|shellspawn|iokitd|Darling Mach|Darling TID", re.I)


# darling#374. Reported failure: /var/log "exploding" with Darling's messages during ordinary use.
# Judged on Darling's lines in the host's logs over a 5 min session (4 min of commands, 1 min idle): 1 MiB or
# more per session (about 290 MiB a day) is that, under 64 KiB per session (about 18 MiB a day) is not.
# Growth of the logs inside the prefix is reported, not judged: the report names the host's /var/log.
def check_374():
    kmsg("darling-host-test-marker")
    time.sleep(5)
    seen_host = [p for p in host_logs() if b"darling-host-test-marker" in open(p, "rb").read()[-500_000:]]
    boot()
    time.sleep(30)
    before = files(PREFIX)
    offsets = {p: os.path.getsize(p) for p in host_logs()}
    # the kernel's buffer wraps, so new lines are found by a marker, not by counting
    marked = kmsg("darling-host-test-start")
    started = time.monotonic()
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
    lines = dmesg_lines() if marked else []
    # without the marker in it, the whole buffer is newer than the marker
    first = max((i + 1 for i, line in enumerate(lines) if b"darling-host-test-start" in line), default=0)
    kernel = [line for line in lines[first:] if OURS.search(line)]
    host = max(len(host_new), sum(map(len, kernel)))
    log("host-lines.log", host_new + b"\n".join(kernel))
    for path in sorted(grown, key=grown.get, reverse=True)[:20]:
        log("growth.log", f"{grown[path]}\t{path}\n")
        with open(path, "rb") as f:
            log("growth.log", f.read(2000) + b"\n")
    top = ", ".join(f"{p[len(PREFIX):]} +{grown[p]}" for p in sorted(grown, key=grown.get, reverse=True)[:3])
    daily = host * 86400 / (time.monotonic() - started) / (1 << 20)
    detail = (f"{commands} commands in a session of 4 min plus 1 min idle: Darling lines in the host's logs +{host} B, "
              f"about {daily:.1f} MiB a day at that rate (reproduced from 1 MiB a session, about 290 MiB a day; not "
              f"reproduced under 64 KiB a session, about 18 MiB a day). Separately, logs inside the prefix "
              f"+{prefix_logs} B ({top or 'none'}); (host /var/log {'observable' if seen_host else 'NOT observable'}, "
              f"whole host /var/log with the runner's own logging +{sum(files('/hostlog').values()) - host_before} B); "
              f"whole prefix +{sum(after.values()) - sum(before.values())} B")
    if host >= 1 << 20:
        result("reproduced", detail)
    elif commands < 20 or failures or not alive:
        result("cannot tell", f"the session was not normal ({failures} failed commands); {detail}")
    elif host < 64 << 10 and seen_host:
        result("not reproduced", detail)
    else:
        result("cannot tell", "between the thresholds or host log not observable: " + detail)


try:
    os.makedirs(WORK, exist_ok=True)
    os.chmod(WORK, 0o755)
    pwd.getpwnam("tester")
    {"640": check_640, "993": check_993, "1404": check_1404, "374": check_374}[issue]()
except Exception as e:
    log("error.log", traceback.format_exc())
    result("cannot tell", f"the check itself failed: {type(e).__name__}: {e}")
finally:
    stop()
