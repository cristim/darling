# Breaks of the base commit that only a build with Apple's SDK shows; not part of the change.
sed -i '' 's/^import CoreText$/public import CoreText/' Sources/OpenSwiftUICore/View/Text/Font/ResolvedFont.swift
