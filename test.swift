import Foundation
import UIKit
let fw = "/Applications/Xcode.app/Contents/Developer/Platforms/MacOSX.platform/Developer/SDKs/MacOSX.sdk/System/iOSSupport/System/Library/Frameworks/UIKit.framework"
let keys = ["UIApplicationMain", "UITabBarControllerSidebarLayout", "systemTraitsAffectingColorAppearance", "changedTraits", "springDuration", "preferredElementSize", "selectedImage", "setSymbolImage", "UISceneSessionActivationRequest", "ParagraphStyleAttribute", "activateSceneSession", "target: Swift.AnyObject?, action", "UITraitBridgedEnvironmentKey", "UICornerConfiguration", "TrackConfiguration", "addSymbolEffect"]
let base = FileManager.default
var seen = Set<String>()
for dir in ["/Modules/UIKit.swiftmodule", "/Headers"] {
    for f in ((try? base.contentsOfDirectory(atPath: fw + dir)) ?? []).sorted() where f == "x86_64-apple-ios-macabi.swiftinterface" || f.hasPrefix("UITab") {
        let lines = ((try? String(contentsOfFile: fw + dir + "/" + f, encoding: .utf8)) ?? "").components(separatedBy: "\n")
        for (i, l) in lines.enumerated() where keys.contains(where: { l.contains($0) }) && seen.insert(l).inserted {
            if l.contains("struct UISceneSessionActivationRequest") || l.contains("struct TrackConfiguration") || l.contains("NS_ENUM") || l.contains("ParagraphStyleAttribute :") { print(lines[max(0, i - 1)...min(i + 16, lines.count - 1)].joined(separator: "\n").prefix(1500)) }
            else { print(f.prefix(6), i, l.trimmingCharacters(in: .whitespaces).prefix(420)) }
        }
    }
}
MainActor.assumeIsolated {
    print("color traits", UITraitCollection.systemTraitsAffectingColorAppearance.map { "\($0)" })
    print("image traits", UITraitCollection.systemTraitsAffectingImageLookup.map { "\($0)" })
    let dark = UITraitCollection(userInterfaceStyle: .dark), none = UITraitCollection()
    let both = UITraitCollection { $0.userInterfaceStyle = .dark; $0.displayScale = 3; $0.horizontalSizeClass = .compact }
    print("changed", dark.changedTraits(from: none).map { "\($0)" }, dark.changedTraits(from: dark).map { "\($0)" }, both.changedTraits(from: dark).map { "\($0)" }, dark.changedTraits(from: nil).map { "\($0)" }, none.changedTraits(from: nil).map { "\($0)" })
    let a = UIAction(title: "T", subtitle: "S", image: nil, selectedImage: UIImage(systemName: "star"), identifier: nil, discoverabilityTitle: "D", attributes: .destructive, state: .on) { _ in }
    print("action", a.subtitle ?? "nil", a.selectedImage != nil, a.discoverabilityTitle ?? "nil", a.attributes == .destructive, a.state == .on)
    let m = UIMenu(title: "T", subtitle: "S", image: nil, identifier: nil, options: .displayInline, preferredElementSize: .small, children: [a])
    print("menu", m.subtitle ?? "nil", m.preferredElementSize == .small, UIMenu().preferredElementSize.rawValue, m.identifier.rawValue.hasPrefix("com.apple"))
    print("paragraph", AttributeScopes.UIKitAttributes.ParagraphStyleAttribute.name, AttributeScopes.UIKitAttributes.FontAttribute.name, AttributeScopes.UIKitAttributes.ForegroundColorAttribute.name)
}
