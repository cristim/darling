# autofix.py: build OpenSwiftUI; where Darling's headers have a method and Apple's a property, drop the () and retry.
import re, subprocess, sys
for attempt in range(8):
    run = subprocess.run("swift build -c debug -Xswiftc -continue-building-after-errors --target OpenSwiftUI".split(),
                         capture_output=True, text=True)
    out = run.stdout + run.stderr
    if run.returncode == 0:
        sys.exit(0)
    found = set(re.findall(r"^(/[^:\n]+\.swift):(\d+):(\d+): error: cannot call value of non-function type", out, re.M))
    fixed = 0
    for path, line, column in sorted(found, key=lambda e: (e[0], int(e[1]), -int(e[2]))):
        lines = open(path).read().split("\n")
        text, i = lines[int(line) - 1], int(column) - 1
        if text[i:i + 2] == "()":
            lines[int(line) - 1] = text[:i] + text[i + 2:]
            open(path, "w").write("\n".join(lines))
            print("CI-only fix:", path.split("/osui/")[-1], line, text.strip())
            fixed += 1
    if not fixed:
        break
print("\n".join(sorted(set(re.findall(r"^/[^\n]*: error: [^\n]*", out, re.M)))) or out[-4000:])
sys.exit(1)
