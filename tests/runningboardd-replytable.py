#!/usr/bin/env python3
# Host test: the runningboardd reply-table parser accepts every documented type, rejects malformed tables with a
# message, and is clean under ASan/UBSan.
# usage: python3 tests/runningboardd-replytable.py [REPO_ROOT]

import os
import subprocess
import sys
import tempfile

root = sys.argv[1] if len(sys.argv) > 1 else os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
sources = [os.path.join(root, "tests/runningboardd-replytable.c"), os.path.join(root, "src/runningboardd/replytable.c"), os.path.join(root, "src/runningboardd/jsonread.c")]

with tempfile.TemporaryDirectory(prefix="rb-replytable-") as tmp:
    binary = os.path.join(tmp, "replytable-test")
    res = subprocess.run(["cc", "-std=gnu11", "-Wall", "-Wextra", "-Werror", "-fsanitize=address,undefined", "-fno-sanitize-recover=all",
                          "-g", "-o", binary] + sources, capture_output=True, text=True)
    if res.returncode != 0:
        sys.exit(f"Compilation failed:\n{res.stderr}")
    res = subprocess.run([binary], capture_output=True, text=True, timeout=60)
    if res.returncode != 0 or "PASS:" not in res.stdout:
        sys.exit(f"Test failed (code {res.returncode}):\n{res.stderr}\n{res.stdout}")
    print(res.stdout.strip())
