# abi.py NAME: both modules under the ABI name NAME (Darling builds them as SwiftUI).
import sys
s = open("Package.swift").read()
old = '["-module-abi-name", "OpenSwiftUI"]'
new = '["-module-abi-name", "%s"]' % sys.argv[1]
assert s.count(old) == 1
s = s.replace(old, new)
a = s.index("let openSwiftUITarget = Target.target(")
line = "    swiftSettings: sharedSwiftSettings,\n"
b = s.index(line, a)
s = s[:b] + "    swiftSettings: sharedSwiftSettings + [.unsafeFlags(%s)],\n" % new + s[b + len(line):]
open("Package.swift", "w").write(s)
