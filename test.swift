import Foundation
import UIKit
struct Pair: Equatable { var a = 0 }
struct Opaque { var a = 0 }
struct EqTrait: UITraitDefinition { static let defaultValue = Pair() }
struct OpaqueTrait: UITraitDefinition { static let defaultValue = Opaque() }
final class Box { }
struct ClassTrait: UITraitDefinition { static let defaultValue: Box? = nil }
MainActor.assumeIsolated {
    let none = UITraitCollection()
    func n(_ t: [UITrait]) -> [String] { return t.map { "\($0)" } }
    let e = none.replacing(EqTrait.self, value: Pair(a: 1)), e2 = none.replacing(EqTrait.self, value: Pair(a: 1)), e3 = none.replacing(EqTrait.self, value: Pair(a: 2))
    print("equatable same object", n(e.changedTraits(from: e)), "equal", n(e.changedTraits(from: e2)), "other", n(e.changedTraits(from: e3)), "from none", n(e.changedTraits(from: none)))
    let d = none.replacing(EqTrait.self, value: Pair())
    print("default set", n(d.changedTraits(from: none)))
    let o = none.replacing(OpaqueTrait.self, value: Opaque(a: 1)), o2 = none.replacing(OpaqueTrait.self, value: Opaque(a: 1)), od = none.replacing(OpaqueTrait.self, value: Opaque())
    print("opaque same object", n(o.changedTraits(from: o)), "same bytes", n(o.changedTraits(from: o2)), "from none", n(o.changedTraits(from: none)), "default", n(od.changedTraits(from: none)))
    let b = Box(), c1 = none.replacing(ClassTrait.self, value: b), c2 = none.replacing(ClassTrait.self, value: b), c3 = none.replacing(ClassTrait.self, value: Box())
    print("class same", n(c1.changedTraits(from: c2)), "other", n(c1.changedTraits(from: c3)))
    let m = UIMenu(title: "M", subtitle: "S", image: nil, identifier: nil, options: [], preferredElementSize: .small, children: [])
    let r = m.replacingChildren([UIAction(title: "x") { _ in }])
    print("replaced", r.subtitle ?? "nil", r.preferredElementSize.rawValue, r.children.count)
}
