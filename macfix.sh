# CI checkout only, not part of the change.
# Breaks of the base commit that only a build with Apple's SDK shows.
sed -i '' 's/^import CoreText$/public import CoreText/' Sources/OpenSwiftUICore/View/Text/Font/ResolvedFont.swift
sed -i '' 's/NSScroller\.preferredScrollerStyle()/NSScroller.preferredScrollerStyle/' Sources/OpenSwiftUI/View/Scroll/ScrollIndicatorVisibility.swift Sources/OpenSwiftUI/View/Scroll/ScrollView.swift
sed -i '' 's/NSStatusBar\.system() }/NSStatusBar.system }/' Sources/OpenSwiftUI/App/App/AppKit/AppKitMenuBarExtras.swift
# Build only the test files under test: the others were not all written for Apple's SDK.
keep='SystemSettingsValuesTests|AccessibilityRoleTests|SceneDefaultVisibilityTests|ToolbarFixedLabelStyleTests|NavigationTitleTests|ListBadgeTests|PathTokenTests|WindowSceneTests|WindowStyleTests|ToolbarItemTests|ToolbarLabelStyleTests|AccessibilityTraitMergingTests|AppKitAccessibilityModifierTests|AppKitPreferenceLayerTests'
for dir in Tests/*/; do
  files=$(find "$dir" -name '*.swift' | grep -vE "/($keep)\.swift$" || true)
  [ -n "$files" ] || continue
  echo "$files" | while IFS= read -r f; do mkdir -p "../unused/$(dirname "$f")"; mv "$f" "../unused/$f"; done
  echo > "${dir}Placeholder.swift"
done
