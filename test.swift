import UIKit
func show<T: UITraitDefinition>(_ t: T.Type) { print(T.name, T.identifier, T.defaultValue, "color", T.affectsColorAppearance, "unspecified", T._defaultValueRepresentsUnspecified, "private", T._isPrivate) }
MainActor.assumeIsolated {
    show(UITraitForceTouchCapability.self); show(UITraitLegibilityWeight.self); show(UITraitToolbarItemPresentationSize.self)
    let none = UITraitCollection()
    print(none.forceTouchCapability.rawValue, none.legibilityWeight.rawValue, none.toolbarItemPresentationSize.rawValue)
    let all = none.modifyingTraits { $0.forceTouchCapability = .available; $0.legibilityWeight = .bold; $0.toolbarItemPresentationSize = .small }
    print(all.forceTouchCapability.rawValue, all[UITraitLegibilityWeight.self].rawValue, all.toolbarItemPresentationSize.rawValue, all.changedTraits(from: none).map { "\($0)" }.sorted())
    let back = all.modifyingTraits { $0.legibilityWeight = .unspecified }
    print("back", back.legibilityWeight.rawValue, back.changedTraits(from: all).map { "\($0)" }, back.changedTraits(from: none).map { "\($0)" }.sorted())
    let zero = none.modifyingTraits { $0.legibilityWeight = .unspecified }
    print("same", zero.changedTraits(from: none).map { "\($0)" }, zero == none, UITraitCollection(legibilityWeight: .unspecified).changedTraits(from: none).count)
    print("merged", UITraitCollection(traitsFrom: [all, UITraitCollection(legibilityWeight: .unspecified)]).legibilityWeight.rawValue)
}
print("PASS")
