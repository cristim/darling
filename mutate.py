# Five broken copies at once; each must make its own test fail.
def edit(path, old, new):
    s = open(path).read()
    assert old in s, (path, old)
    open(path, "w").write(s.replace(old, new))
p = "Sources/OpenSwiftUI/"
edit(p + "View/Menu/MenuButton.swift", "        Menu {\n            content\n        } label: {\n            label\n        }\n", "        label\n")
edit(p + "View/Control/Picker/PickerStyle.swift", "isBordered: false)", "isBordered: true)")
# The first version, which replaced the app's own focus binding.
f = p + "Event/Focus/OnFocusModifier.swift"
s = open(f).read()
a, b = s.index("        // Not `focused`"), s.index("            .onChange(of: isFocused)")
open(f, "w").write(s[:a] + "        content\n            .focused($isFocused)\n" + s[b:])
f = p + "View/Control/AccessoryBarModifier.swift"
edit(f, "            HStack { bar }\n            self\n", "            self\n            HStack { bar }\n")
edit(f, "            Button(action: action) { Image(systemName: \"info.circle\") }\n                .buttonStyle(.plain)\n", "")
