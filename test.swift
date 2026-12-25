import DeveloperToolsSupport
import UIKit
setvbuf(stdout, nil, _IONBF, 0)
struct Key: Hashable { let n: Int }
MainActor.assumeIsolated {
    if let f = dlsym(UnsafeMutableRawPointer(bitPattern: -2), "$sSo31UITabBarControllerSidebarLayoutV5UIKitE13_insetOverlapABvgZ") {
        print("insetOverlap", unsafeBitCast(f, to: (@convention(c) () -> Int).self)())
    } else { print("insetOverlap not found") }
    print("layouts", UITabBarController.Sidebar.Layout.automatic.rawValue, UITabBarController.Sidebar.Layout.overlap.rawValue, UITabBarController.Sidebar.Layout.tile.rawValue)
    let r = CGRect(x: 1, y: 2, width: 3, height: 4)
    let a = UIPointerRegion(rect: r), b = UIPointerRegion(rect: r, identifier: 5), c = UIPointerRegion(rect: r, identifier: Key(n: 1))
    print("region", a.rect, a.identifier as Any, b.identifier as Any, c.identifier as Any, b.identifier == AnyHashable(5), c.identifier == AnyHashable(Key(n: 1)), UIPointerRegion(rect: r, identifier: "x").identifier == AnyHashable("x"))
    print("equal", b == UIPointerRegion(rect: r, identifier: 5), b == a, b.hash == UIPointerRegion(rect: r, identifier: 5).hash, b == UIPointerRegion(rect: .zero, identifier: 5), c == UIPointerRegion(rect: r, identifier: Key(n: 1)))
    print("copy", (b.copy() as! UIPointerRegion) === b, (b.copy() as! UIPointerRegion) == b)
    let color = #colorLiteral(red: 0.25, green: 0.5, blue: 0.75, alpha: 0.5)
    print("color", type(of: color), color, color == UIColor(red: 0.25, green: 0.5, blue: 0.75, alpha: 0.5))
    let k = UIConfigurationStateCustomKey("k"); var s = UICellConfigurationState(traitCollection: UITraitCollection()); s[k] = 3
    print("key", s[k] as Any, k.rawValue, type(of: k)); s[k] = nil; print("key nil", s[k] as Any)
    let v = UIView(); print("corner", v.cornerConfiguration, v.layer.cornerRadius); v.frame = CGRect(x: 0, y: 0, width: 40, height: 20)
    v.cornerConfiguration = .corners(radius: 7); print("corner 7", v.cornerConfiguration, v.layer.cornerRadius, v.layer.masksToBounds)
    v.cornerConfiguration = .capsule(); print("capsule", v.cornerConfiguration, v.layer.cornerRadius, v.layer.masksToBounds, v.clipsToBounds)
    print("PASS (missing image next)")
    let image = UIImage(resource: ImageResource(name: "missing", bundle: .main)); print("missing image", image, image.size)
}
