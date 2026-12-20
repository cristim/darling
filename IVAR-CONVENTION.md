# Ivar convention (upstream 6e4428e69): scan of local branches, 2026-10-13

Convention: ivars are declared in the @interface block in the header (`@package`), never in the @implementation or a
class extension; for the legacy 32-bit (i386) fragile ABI. Enum-typed ivars became NSUInteger there; others keep their type.
Not touched yet. Done already on the replayed stack (wt, branches m-pr3..m-pr10): NSCollectionLayoutItem, UIColor, UIImage,
UIBitmapImageContextFrame (private, interface in the .m), UISceneConfiguration (plus explicit _sceneClass/_delegateClass).

## uikit-combined feat/messages-uikit-combined-r2 (34588c856) needs the change in
- stack part (already fixed in m-pr3..m-pr10, so a rebase onto m-pr10 picks it up): NSCollectionLayoutItem, UIColor, UIImage,
  UIBitmapImageContextFrame, UISceneConfiguration
- UIScreen (ivar `_nativeScreen`, in @implementation; UIScreen.m also has a `()` extension with methods only, fine)
- UIView (ivars in @implementation, UIView.m:4)
- UIApplication: no @implementation ivars, but `@synthesize delegate = _delegate` and `applicationState = _applicationState`
  rely on synthesized ivars; declare `_delegate` and `_applicationState` explicitly in the header @interface
- UIApplicationAppKitBridge (private, .m): `@property delegateOwner` has a synthesized ivar; declare it explicitly in its @interface
- NSCollectionLayoutDimension/Size/Spacing/EdgeSpacing: already upstream (6e4428e69)

## uikit-next2 feat/uikit-next2-controls (ef21ece2f) needs the change in
- same stack set as above (NSCollectionLayoutItem, UIColor, UIImage, UIBitmapImageContextFrame, UISceneConfiguration)
- UIView, UIControl, UIButton (UIButtonType _buttonType, two NSMutableDictionary ivars), UIAlertAction, UIAlertController
- check synthesized-property classes there too (not enumerated here): grep `@property` without matching ivar in
  UIControl/UIButton/UIAlertController headers

Method: `git grep -E '^@implementation [A-Za-z_]+ *\{'` on each tip, plus `@synthesize` / class-extension review.
Not covered: classes in branches other than the two named; uikit-views/views2/next are subsets of uikit-combined.
