# UIKIT-VIEWS2 (ma-uikit-views2, non-builder)

Branch feat/uikit-views2, based on feat/uikit-views tip 71f8a82d9. Nothing was compiled or run.
Slice chosen: UIVIEW-PLAN S2 (data model) and S3 (coordinate conversion) in a form with no CALayer,
no QuartzCore dependency and no window or display hosting. Plan R1/R2 (CALayer gaps at the cocotron pin,
unhosted layer creation) are therefore not touched; a layer-backed UIView is a later slice.

## Done (4 commits, each <= 400 lines including tests)

| SHA | Commit | Files |
|-----|--------|-------|
| af9b42420 | UIView with frame, bounds, center and transform (+ CMake SOURCES, UIKit.h) | UIView.h, UIView.m, tests/view-geometry.{m,md} |
| cc4ff379b | tag, hidden, alpha, opaque, clipsToBounds, backgroundColor, window (nil) | tests/view-state.{m,md} |
| a0aa5de96 (tests: 9a452d3e7) | superview/subviews, add/insert/remove/bring/send/exchange, isDescendantOfView:, viewWithTag:, 4 hooks, nextResponder | tests/view-hierarchy.{m,md} |
| 1eddedcfa | convertPoint:/convertRect: toView:/fromView: | tests/view-convert.{m,md} |

No Chameleon code was copied, so no BSD notice was needed (all new files are original, written from DocC text).
Every guess is labelled "rung 6" in the source comment, the commit body and the test .md. Summary of guesses:
-init forwards to initWithFrame:CGRectZero; frame under non-identity transform (bounding box) and setter;
alpha default 1.0 and unclamped; exception types for nil/self/ancestor/bad index/non-sibling; re-adding an
existing subview; bring/send of a non-subview ignored; callback order; viewWithTag: tie-break;
nil view in convert means top-most ancestor; bounds origin effect on conversion; rect conversion is the bounding
box of converted corners; different hierarchies or singular transform raise.

## Omitted (and why)

- window callbacks willMove(toWindow:)/didMoveToWindow and a real `window`: no UIWindow (window returns nil, documented as truthful).
- layer, layerClass, transform3D, anchorPoint, masksToBounds/cornerRadius, any drawing (draw(_:), setNeedsDisplay), contentMode: need QuartzCore hosting (S1/S6).
- hitTest:withEvent:, pointInside:withEvent: (need UIEvent), gestures, userInteractionEnabled.
- layoutSubviews/setNeedsLayout, autoresizing, sizeThatFits:, Auto Layout, safe area, margins.
- convertPoint:toCoordinateSpace: / UICoordinateSpace, animation APIs, trait collection.
- hidden/alpha cascading and first-responder changes (only stored state).

## Unbuilt / unverified

- Nothing compiled. Syntax and ARC details (unsafe_unretained superview, `__strong keepAlive`, class_addMethod
  with imp_implementationWithBlock in view-hierarchy.m) are unchecked; expect possible small compile fixes.
- Assumed available in cocotron CoreGraphics at pin b3ed9a74 (grep only): CGAffineTransformIsIdentity, Invert,
  MakeScale/MakeRotation, CGPointApplyAffineTransform (static inline), CGRectEqualToRect. Not linked-checked.
- Tests use runtime class lookup (NSClassFromString) because the harness links no UIKit; the typed `UIView *` is only
  for declarations and property syntax.
- Dealloc safety test relies on ARC releasing the parent at the inner @autoreleasepool end.
- Expected numbers are hand arithmetic; check them first if a test fails before suspecting the implementation.
- Possible conflict: CMakeLists.txt SOURCES line and UIKit.h are shared with feature/uikit-screen (plan R8): rebase, union.

## Test commands for a builder

Per test (one at a time; heavy-build lock; independent source clone with populated submodules, not this partial clone):

```sh
flock /tmp/agent-locks/darling-heavy-build.lock python3 \
  src/frameworks/UIKit/tests/build-layout-values.py \
  --source-root <independent-source> --runtime-root <immutable-runtime-libexec/darling> \
  --build-dir <own-output> --linker <native-Darwin-linker> \
  --test-source src/frameworks/UIKit/tests/view-geometry.m
```

Repeat with view-state.m, view-hierarchy.m, view-convert.m. Then run each built executable in a fresh sanitized
prefix: first with no argument (expect exit 1, CHECK(argc == 2)), then with the guest path of the built UIKit dylib
(expect `PASS UIKit UIView ...`). The test .m files are force-added (tests/ is gitignored, as for the siblings).

## DocC URL table (fetched 2026-10-09 via developer.apple.com/tutorials/data/documentation/uikit/<path>.json; network flaky, retried)

All under https://developer.apple.com/documentation/uikit/ ; Objective-C declarations from variantOverrides.

| Page | Used for |
|------|----------|
| uiview | topic list, member names |
| uiview/init(frame:) | initWithFrame: |
| uiview/frame, bounds, center, transform | geometry relations and defaults |
| uiview/tag, ishidden, alpha, isopaque, clipstobounds, backgroundcolor, window | state properties and defaults |
| uiview/superview, subviews | hierarchy properties, ordering |
| uiview/addsubview(_:), insertsubview(_:at:), insertsubview(_:abovesubview:), insertsubview(_:belowsubview:) | insertion, single superview, next responder |
| uiview/removefromsuperview() | removal |
| uiview/bringsubviewtofront(_:), sendsubviewtoback(_:), exchangesubview(at:withsubviewat:) | reordering |
| uiview/isdescendant(of:), viewwithtag(_:) | queries |
| uiview/willmove(tosuperview:), didmovetosuperview(), didaddsubview(_:), willremovesubview(_:) | hooks |
| uiview/convert(_:to:)-1xizt, convert(_:from:)-8neo1, convert(_:to:)-2kf3d, convert(_:from:)-7irzk | point/rect conversion |

Pages for which only the topic-list entry (not the full page) was read: none used for behaviour. Not fetched (omitted
features): willmove(towindow:), didmovetowindow(), hittest, layer pages.

## Review fixes (feat/uikit-views2-prefix holds the pre-fix tip a3a65d524)

view-state.m uses NSClassFromString for UIColor; same-superview add/insert only repositions (no hooks), index == count accepted; reparenting sends one willMove pair (no nil step); tests for sibling == view, keepAlive, reparent hooks; hidden/opaque absence assertion dropped. Hierarchy tests split into their own commit (size).
