# names.py WANTED NMFILE: compare the demangled names, with the module OpenSwiftUI(Core) read as SwiftUI
import re, subprocess, sys
def demangle(names):
    out = subprocess.run(["xcrun", "swift-demangle"], input="\n".join(names), capture_output=True, text=True, check=True).stdout
    return [re.sub(r"\bOpenSwiftUI(Core)?\b", "SwiftUI", l) for l in out.splitlines()]
wanted = open(sys.argv[1]).read().split()
have = {}
for line in open(sys.argv[2]):
    name = line.split()[-1] if line.split() else ""
    if name.startswith("_$s") and "private external" not in line:
        have[name[1:]] = None
for name, text in zip(have, demangle(list(have))):
    have[name] = text
texts = {t: n for n, t in have.items()}
missing = 0
for name, text in zip(wanted, demangle(wanted)):
    print("OK  " if text in texts else "MISS", name, "=>", texts.get(text, text))
    missing += text not in texts
print(len(wanted) - missing, "of", len(wanted))
sys.exit(missing != 0)
