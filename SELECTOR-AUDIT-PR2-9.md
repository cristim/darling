# Selector/property audit, UIKit stack PR2-10 (rebased tips), 2026-10-09

Source: declarations in include/UIKit/*.h at pr/uikit-10-responder (af7f97a44), the superset of PR2-9.
Docs: developer.apple.com/tutorials/data/documentation/uikit/<page>.json, fetched this session; each page retried
once or more. The network dropped mid-run (curl http 000 for every later request), so some pages are UNVERIFIABLE
here, not wrong. Method: exact selector/property/enum-name match against the page's reference titles and identifiers.
No signature (nullability, attribute) check beyond name and arity was done.

| Class / symbol group | Page | Result |
|---|---|---|
| UIImage: +imageWithCGImage:, +imageWithCGImage:scale:orientation:, -initWithCGImage:, -initWithCGImage:scale:orientation:, CGImage, size, scale, imageOrientation | uiimage | all names found |
| UIImageOrientation: Up/Down/Left/Right and the four Mirrored cases | uiimage/orientation | all 8 names found; raw values not stated in the page (the enum order in UIImage.h is unchecked, rung 6) |
| UIResponder: nextResponder, canBecomeFirstResponder, canResignFirstResponder, canPerformAction:withSender: | uiresponder | all found |
| UISceneConfiguration: +configurationWithName:sessionRole:, -initWithName:sessionRole:, name, role, sceneClass, delegateClass | uisceneconfiguration | all found |
| UISceneSessionRole type, UIWindowSceneSessionRoleApplication | uiscenesessionrole, uiwindowscenesessionroleapplication | UNVERIFIABLE (fetch failed; the constant is not referenced on the configuration page) |
| NSCollectionLayoutSize: +sizeWithWidthDimension:heightDimension:, widthDimension, heightDimension | nscollectionlayoutsize | all found |
| NSCollectionLayoutEdgeSpacing: +spacingForLeading:top:trailing:bottom:, leading, top, trailing, bottom | nscollectionlayoutedgespacing | all found |
| NSCollectionLayoutSpacing: +fixedSpacing:, +flexibleSpacing:, spacing, isFixedSpacing, isFlexibleSpacing | nscollectionlayoutspacing | isFixedSpacing/isFlexibleSpacing confirmed earlier this session (fix c429d2953); page not refetched in this run |
| NSCollectionLayoutDimension: four factories, dimension, isAbsolute/isEstimated/isFractionalWidth/isFractionalHeight | nscollectionlayoutdimension | independent reviewer's table (coordination/REVIEWS/darling-1124.md) lists these as matching; not refetched here |
| NSCollectionLayoutItem: +itemWithLayoutSize:, layoutSize, edgeSpacing, contentInsets | nscollectionlayoutitem | UNVERIFIABLE (fetch failed) |
| UIColor: +colorWithRed:green:blue:alpha:, +colorWithWhite:alpha:, +colorWithCGColor:, init variants, CGColor, -colorWithAlphaComponent:, -getRed:green:blue:alpha:, -getWhite:alpha: | uicolor | UNVERIFIABLE (fetch failed) |
| UIGraphicsPushContext, UIGraphicsPopContext, UIGraphicsGetCurrentContext | per-function pages | UNVERIFIABLE (fetch failed) |
| UIGraphicsBeginImageContextWithOptions, UIGraphicsEndImageContext, UIGraphicsGetImageFromCurrentImageContext, UIImagePNGRepresentation | per-function pages | UNVERIFIABLE (fetch failed; first attempt for the End/PNG pages returned a non-JSON placeholder) |
| NSStringFromCGSize | nsstringfromcgsize | UNVERIFIABLE (fetch failed) |

Result: no wrong selector found among the verified rows; 6 groups remain unverified. Re-run the fetch for those pages
when the network is back (cached verified pages: ~/.local/share/agent-tmp/ma-fix/docs).
