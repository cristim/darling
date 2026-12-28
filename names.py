# names.py WANTED NMFILE: compare raw mangled names, of a build whose modules have the ABI name SwiftUI
import sys
wanted = open(sys.argv[1]).read().split()
have = set()
for line in open(sys.argv[2]):
    name = line.split()[-1] if line.split() else ""
    if name.startswith("_$s") and "private external" not in line:
        have.add(name[1:])
missing = [n for n in wanted if n not in have]
for n in wanted:
    print("MISS" if n in missing else "OK  ", n)
print(len(wanted) - len(missing), "of", len(wanted))
# What the build has under the same base names, to see how a missed name differs.
import re
words = ["SidebarRowSize", "idebarRowSize", "adgeProminence", "undoManager", "accessibilityRole", "AnchorTransformModifier",
         "navigationSubtitle", "defaultVisibility", "ToolbarLabelStyle"]
for n in sorted(have):
    if missing and any(w in n for w in words) and len(n) < 200:
        print("  have", n)
sys.exit(bool(missing))
