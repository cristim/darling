# mutate.py list | ID | restore: one broken copy at a time; the named test must fail on it.
import os, shutil, sys
P = "Sources/OpenSwiftUI/"
M = [
    ("sidebar", "SystemSettingsValuesTests", "sidebarRowSizeIsMediumUnlessSet", P + "View/List/SidebarRowSize.swift",
     "{ .medium }", "{ .small }"),
    ("prominenceValue", "SystemSettingsValuesTests", "badgeProminenceIsStandardUnlessSet", P + "View/List/BadgeProminence.swift",
     "set { badgeLevel = newValue.level }", "set { _ = newValue }"),
    ("rowProminence", "ListBadgeTests", "theProminenceOfARowDecidesHowItsBadgeIsDrawn", P + "View/List/ListBadge.swift",
     "(value: level))", "(value: .standard))"),
    ("decreased", "ListBadgeTests", "theProminenceOfARowDecidesHowItsBadgeIsDrawn", P + "View/List/AppKitList.swift",
     "Color.secondary.opacity(0.5)", "Color.secondary"),
    ("capsule", "ListBadgeTests", "theProminenceOfTheListReachesItsBadges", P + "View/List/AppKitList.swift",
     "Capsule().fill(Color.red) : nil", "Capsule().fill(Color.clear) : nil"),
    ("undoManager", "SystemSettingsValuesTests", "theUndoManagerIsThatOfTheHostingWindow",
     P + "Integration/Hosting/AppKit/View/NSHostingView.swift",
     "environment.undoManager = window.undoManager", "_ = window"),
    ("role", "AccessibilityRoleTests", "theElementHasTheRoleThatWasSet",
     P + "Integration/Hosting/AppKit/View/NSHostingView.swift",
     "setAccessibilityRole(attachment.role ?? .group)", "setAccessibilityRole(.group)"),
    ("roleOnly", "AccessibilityRoleTests", "aRoleAloneMakesAnElement",
     P + "View/LabelContent/AccessibilityLabeledContent.swift",
     "if role != nil {\n            return true", "if role != nil {\n            return false"),
    ("roleMerge", "AccessibilityRoleTests", "mergingKeepsTheRoleAndPrefersTheOuterOne",
     P + "Accessibility/AccessibilityAttachmentMerging.swift", "outer.role ?? role", "role ?? outer.role"),
    ("anchor", "SystemSettingsValuesTests", "anAnchorTransformModifierEditsTheValueOfItsContent",
     "Sources/OpenSwiftUICore/Data/Preference/AnchorWritingModifier.swift",
     "return { transform(&$0, anchor) }", "_ = (anchor, transform)\n        return { _ in }"),
    ("subtitle", "NavigationTitleTests", "aTextSubtitleReachesTheWindow", P + "View/Navigation/NavigationModifiers.swift",
     "value: subtitle)\n", "value: Text(verbatim: \"\"))\n"),
    ("visibility", "SceneDefaultVisibilityTests", "aHiddenSceneIsNotShownAtLaunch", P + "App/Scene/SceneList.swift",
     "item.defaultVisibility != .hidden", "true"),
    ("toolbar", "ToolbarFixedLabelStyleTests", "theFixedStyleDecidesWhatTheToolbarLabelsShow",
     P + "View/Toolbar/AppKitToolbarBridge.swift",
     "AnyView(view.labelStyle(TitleOnlyLabelStyle()))", "AnyView(view)"),
]
if sys.argv[1] == "list":
    for m in M:
        print(*m[:3])
elif sys.argv[1] == "restore":
    path = open("../mutated").read()
    shutil.move("../original", path)
    os.utime(path)
else:
    path, old, new = next(m[3:] for m in M if m[0] == sys.argv[1])
    s = open(path).read()
    assert s.count(old) == 1, (path, old)
    shutil.copy(path, "../original")
    open("../mutated", "w").write(path)
    open(path, "w").write(s.replace(old, new))
