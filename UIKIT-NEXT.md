# UIKIT-NEXT (branch feat/uikit-next, from pr/uikit-10-responder 64b10c543)

Source only. Nothing built, compiled, syntax-checked or run. Not pushed.

## Commits
| sha | what | test |
|-----|------|------|
| 9fdb513e3 | 6 keyboard notification names (Will/Did Show, Hide, ChangeFrame) | tests/keyboard-notifications.m |
| 3e0dfa8ab | UIDevice (name, systemVersion, model, orientation, multitasking, orientation-notification members), UIDeviceOrientation, UIDeviceOrientationDidChangeNotification | tests/device.m |
| 2a520ada0 | UIWindowScene (windows = empty, keyWindow = nil) | tests/window-scene.m |

Each commit also touches src/frameworks/UIKit/CMakeLists.txt (SOURCES) and include/UIKit/UIKit.h.
Per-test provenance and the list of guessed or omitted members: tests/{keyboard-notifications,device,window-scene}.md.
Docs were read from the DocC JSON (developer.apple.com/tutorials/data/documentation/...), cached under
../uikit-next-docs (fetch is flaky; truncated downloads were retried until they parsed).

## Unresolved (listed, not guessed)
- Notification string values (keyboard, orientation): docs do not give them; set to symbol names per Chameleon.
- UIDevice: systemName, userInterfaceIdiom + UIUserInterfaceIdiom enum values, localizedModel, identifierForVendor omitted.
  name=model (generic, per docs; hostname would leak), systemVersion=dotted host version, model="Mac" are rung-6 choices;
  isMultitaskingSupported=YES is rung 6 too.
- UIWindowScene: no UIScene superclass, no screen (UIScreen is another agent's), no other members.
- Not touched: UIApplication, UIScreen, UIScrollView, UIButton, UIAlertController.

## Validation for the builder
Focused driver (globs src/*.m, does not exercise CMakeLists.txt), one run per test under the heavy-build lock:

    flock -w 1800 /tmp/agent-locks/darling-heavy-build.lock python3 src/frameworks/UIKit/tests/build-layout-values.py \
      --source-root . --runtime-root <runtime> --build-dir <dir> --linker <ld64> \
      --test-source src/frameworks/UIKit/tests/<keyboard-notifications|device|window-scene>.m

Run the produced test in a guest with the built UIKit path as argv[1] (see lib-uikit/STATUS.md for the command shape).
Expected: each prints a PASS line and exits 0. Baseline: the same test against the pr/uikit-10-responder UIKit should exit 1.
Then confirm the CMake build with the full UIKit target. Things most likely to need a fix on first compile:
dispatch_once include path in UIDevice.m, NSNotificationName typedef use, NSProcessInfo hostName under Darling Foundation,
NSNotificationCenter addObserverForName:object:queue:usingBlock: in the keyboard test.

## Review fixes (2026-10-09, after the FAIL review)
Review fixes are folded into the three commits above (backup: feat/uikit-next-prefix at 64942047a); each commit now stands alone.
UIKeyboardDidChangeFrameNotification is not in Chameleon (value extrapolated, rung 6). Still unbuilt: gate 1 (build and run) is open.

## Integration notes (do not merge; rebase)
- feature/uikit-screen (lib-imsharedutilities/source, tip 79c2cc051) conflicts textually with this branch in
  src/frameworks/UIKit/CMakeLists.txt line 11 (single-line SOURCES) and at the end of include/UIKit/UIKit.h.
  Resolve as the union of both sides; no symbol overlap.
- The stacks diverge at the UISceneConfiguration commit (a2f2cc630 here, one role; screen has 3ec80115e, three roles),
  so rebase these commits onto the canonical stack instead of merging.
- When rebasing, apply the NSCollectionLayoutSpacing selector fix (isFixedSpacing/isFlexibleSpacing), see
  ../uikit-fix/FOLLOWUP.md (fix commit c429d2953); this branch still has the wrong isFixed/isFlexible names.
- Depends on PR #1124 and the ~10 unmerged stack commits below it.
