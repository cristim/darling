# Four broken copies at once; each must make its own test fail.
def edit(path, old, new):
    s = open(path).read()
    assert old in s, (path, old)
    open(path, "w").write(s.replace(old, new))
p = "Sources/OpenSwiftUI/"
edit(p + "View/Menu/MenuButton.swift", "        Menu {\n            content\n        } label: {\n            label\n        }\n", "        label\n")
edit(p + "View/Control/Picker/PickerStyle.swift", "isBordered: false)", "isBordered: true)")
edit(p + "Event/Focus/OnFocusModifier.swift", "            .focused($isFocused)\n", "")
edit(p + "View/Control/AccessoryBarModifier.swift", "            HStack { bar }\n            self\n", "            self\n            HStack { bar }\n")
