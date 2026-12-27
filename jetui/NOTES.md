State at the hold (23:59). Repo paths: src/private-frameworks/JetUI/{CMakeLists.txt, include/JetUI/JetUI.h, src/JetUI.m (+ keep src/JetUI.c),
swift/*.swift, swift/shims/module.modulemap, tests/jetui_layout.swift, PROVENANCE.md}. Base darling master 9fccf90aa78d. No branch yet.
probe/ = exact files of ci-proof/appstore-jetui-build 30f94bfe8d09, Mac run 52183664703 completed success, LOG NOT READ.
Next: read the log (names both CPUs, checks, planted fault, const equal/differs), fix, commit with Sonnet 5.6 trailer in this order:
1 CMake+JetUI.h+JetUI.m+modulemap+Dimensions+Traits; 2 Geometry+Measuring; 3 Views; 4 Stacks; 5 Positions+Flow; 6 test+PROVENANCE.md.
Kinds run 52181769277: all protocols opaque except JetTraitEnvironment (8 bytes, @objc) and DiffableDataPresenter; JUMeasurements 32 bytes.
INFERRED: JUMeasurements field order (size, first, last baseline from top); top-left origin; topMargin/bottomMargin measured to baselines;
rounding up; size Large; storefront = current locale; empty children take no spacing; AspectRatio fractions; Pin centring; option set raw
values; JUMeasuringSizeExpanded 10000x10000; UICTContentSizeCategory strings (check with const lines of the log).
Forced extras: JetTraitEnvironment.traitCollection, CustomTextStyle.scaledValue, CustomLayout.Layout constraint, stack Alignment enums,
DisjointStack.EdgePosition.unanchored, JUUserInterfaceSizeClass, JUTraitCollection properties/constructors.
Local Linux run (stand-in AppKit): 33 checks 0 failures; planted fault failed 2; 229 of 230 Swift names of groups 1-2 (the 1 is Linux Foundation mangling).
Remaining: fonts; text; Separator/ReusePool/ViewRecycler; view controllers; diffable data (needs JetEngine).
