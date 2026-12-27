import UIKit
import AppIntents
UIGraphicsBeginImageContext(CGSize(width: 4, height: 4)); let im = UIGraphicsGetImageFromCurrentImageContext()!; UIGraphicsEndImageContext()
let p = UIColor(patternImage: im); typealias R = DisplayRepresentation.Image
let conf = UIImage.SymbolConfiguration(hierarchicalColor: p)
let a = R(systemName: "star", tintColor: p, symbolConfiguration: nil), none = R(systemName: "star")
print("pattern tint", a == nil ? "nil" : "made", "equals none", a == none, "equals itself", a == R(systemName: "star", tintColor: p, symbolConfiguration: nil))
let b = R(systemName: "star", tintColor: nil, symbolConfiguration: conf); print("pattern configuration", b == nil ? "nil" : "made", "equals none", b == none)
do { let d = try NSKeyedArchiver.archivedData(withRootObject: p, requiringSecureCoding: false); print("plain archive made", d.count > 0) } catch { print("plain archive fails", (error as NSError).code) }
print("end"); exit(0)
