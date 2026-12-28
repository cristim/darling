# Both modules under the ABI name SwiftUI, as Darling builds them.
s = open("Package.swift").read()
old = '["-module-abi-name", "OpenSwiftUI"]'
new = '["-module-abi-name", "SwiftUI"]'
assert s.count(old) == 1
s = s.replace(old, new)
a = s.index("let openSwiftUITarget = Target.target(")
b = s.index("    swiftSettings: sharedSwiftSettings,\n", a)
e = b + len("    swiftSettings: sharedSwiftSettings,\n")
s = s[:b] + "    swiftSettings: sharedSwiftSettings + [.unsafeFlags(%s)],\n" % new + s[e:]
open("Package.swift", "w").write(s)
