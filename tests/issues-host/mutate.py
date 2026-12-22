#!/usr/bin/env python3
# usage: mutate.py <out> <tree>: one copy of darling.c per part of the fix taken out; prints their names.
# shell-loop.py has to fail on each.
import pathlib, sys
d, w = pathlib.Path(sys.argv[1]), pathlib.Path(sys.argv[2])
after = (w / "src/startup/darling.c").read_text()
mutations = {
    "output-short-write": ('writeAll(STDOUT_FILENO, buf, rd);\n			}', 'write(STDOUT_FILENO, buf, rd);\n			}'),
    "writeall-gives-up-on-eagain": ('else if (written < 0 && errno == EAGAIN)', 'else if (written < 0 && errno == EAGAIN && 0)'),
    "writeall-gives-up-on-eintr": ('else if (written == 0 || errno != EINTR)', 'else if (written == 0 || errno != 0)'),
    "input-dropped": ('inputStart += written;', 'inputStart = inputEnd;'),
    "input-blocking": ('if (master != -1)\n		fcntl(master, F_SETFL, O_NONBLOCK);', 'if (master != -1)\n		fcntl(master, F_SETFL, 0);'),
    "no-drain": ('				drainOutput(master);\n', '				;\n'),
    "handler-ends-launcher": ('send(_shSockfd, command, sizeof(command), MSG_NOSIGNAL);', 'if (send(_shSockfd, command, sizeof(command), MSG_NOSIGNAL) < 0) exit(EXIT_FAILURE);'),
    "handler-sigpipe": ('MSG_NOSIGNAL', '0'),
    "drain-unbounded": ('while (total < PTY_DRAIN_LIMIT)', 'while (1)'),
}
for name, (a, b) in mutations.items():
    assert after.count(a) == 1, name
    out = d / name / "src/startup"
    out.mkdir(parents=True, exist_ok=True)
    (d / name / "src/shellspawn").mkdir(exist_ok=True)
    (d / name / "src/shellspawn/shellspawn.h").write_text((w / "src/shellspawn/shellspawn.h").read_text())
    (out / "darling.c").write_text(after.replace(a, b))
print(" ".join(mutations))
