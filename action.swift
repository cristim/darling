import AppIntents
protocol MaybeEmpty { var empty: Bool { get } }
extension Optional: MaybeEmpty { var empty: Bool { if case .none = self { return true }; return false } }
func emptyOptional(_ a: Any) -> Bool { (a as? MaybeEmpty)?.empty ?? false }
let intent = open()
print("p: controls nil=\(emptyOptional(Int?.none as Any)) number=\(emptyOptional(1 as Any))")
let action: Any = intent.lnAction
print("p: emptyOptional=\(emptyOptional(action))")
