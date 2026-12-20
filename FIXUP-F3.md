# FIXUP-F3: corrected sentences for the three screen-branch commit bodies

Apply by rebase reword AFTER the validation builders report. Fill the bracketed result from their reports
(coordination/REVIEWS, Gate 1 on 7eafe0539 and on the r2 tip). Keep every other sentence; do not touch the trees.
Old base = 035a301ba (lib-uikit). Combined base = 814c8a80a stack + uikit-next/views/views2 (tip before screen 6f8a7cc3a).

## 50419b901 "uikit: add UIScreen main, screens, bounds and scale"
Replace "Verification on the committed tree, frozen56 runtime ... one job:" with:
"Verification, on the pre-rebase commit b1dcd94a4 over base 035a301ba, frozen56 runtime (vibedarling-refresh-20261008/current,
abace086c), heavy-build lock held, one job. This commit has since been rebased onto the combined stack
(6f8a7cc3a); the results below were not repeated at this position. Combined-tree result: TODO(ma-verify2): Gate 1 verdict, tip, date."
Replace "This commit was also compiled on its own: every UIKit SOURCES file and UIKit.h as of this commit." with:
"On base 035a301ba, b1dcd94a4 was compiled on its own with every UIKit SOURCES file and UIKit.h of that tree. At this
position SOURCES and UIKit.h also list UIKeyboardNotifications, UIDevice, UIWindowScene and UIView (UIGeometry was already listed; only its contents grew with the insets/offset additions); that set
was not compiled commit by commit. Under CMake this commit needs the cocotron include added in the cmakefix commit."

## bccdbdf9c "uikit: add UIApplication, UIApplicationDelegate and UIApplicationMain"
Replace "Verification on the committed tree, frozen56 runtime ..." and "build-app.py compiles every file in the UIKit
SOURCES list" with:
"Verification, on the pre-rebase commit 8615221bf over base 035a301ba, frozen56 runtime (...), heavy-build lock held, one
job. build-app.py compiled every file in the UIKit SOURCES list of that tree (not the combined list). Rebased onto the
combined stack; results not repeated at this position. Combined-tree result: TODO(ma-verify2): Gate 1 verdict, tip, date."

## 7eafe0539 "uikit: add the Cocotron include directory to the UIKit target"
Replace "the guest tests passed against that binary" with:
"the independent verifier rebuilt the pre-rebase commit bdf2efbbd (base 035a301ba, frozen superproject copy) with the
real CMake/Ninja UIKit target (5677/5677 steps, rc 0) and the guest tests passed against that binary. The author did not
rebuild it. On the combined tree the in-tree focused script also needs the include (added in 6a3a291cd).
TODO: add the Gate 1 result for the combined tip once ma-verify2 reports (REVIEWS/uikit-combined-feat-messages-uikit-combined.md '## Verification')."
Delete the bullet "delegate is declared assign; Apple's is weak. ..." (false: the documentation says assign, Swift
unowned(unsafe); see tests/application-startup.md). The other two bullets (nil sharedApplication, state raw values)
belong to bccdbdf9c's subject; move them there or drop them.
Optional (review finding 5): fold the include line into 50419b901, the first commit importing AppKit/NSErrors.h, so
50419b901 and bccdbdf9c build under CMake.
