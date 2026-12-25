import UIKit
setvbuf(stdout, nil, _IONBF, 0)
MainActor.assumeIsolated {
let r = CGRect(x: 10, y: 20, width: 100, height: 60)
struct Probe: UIShapeProvider {
    let body: (UIShape.ResolutionContext) -> UIShape.Resolved
    func resolve(in context: UIShape.ResolutionContext) -> UIShape.Resolved { body(context) }
}
let insets = UIEdgeInsets(top: 1, left: 2, bottom: 3, right: 4)
let shapes: [(String, UIShape)] = [("rect", .rect), ("capsule", .capsule), ("circle", .circle), ("rounded", .rect(cornerRadius: 5)), ("rounded circular", .rect(cornerRadius: 5, cornerCurve: .circular)), ("rounded some", .rect(cornerRadius: 5, maskedCorners: [.topLeft])), ("fixed", .fixedRect(r)), ("fixed rounded", .fixedRect(r, cornerRadius: 7)), ("path", .path(UIBezierPath(ovalIn: r))), ("inset", UIShape.rect.inset(by: 3)), ("insets", UIShape.capsule.inset(by: insets))]
print("== equality")
for (n, s) in shapes { print(n, shapes.filter { $0.1 == s }.map(\.0), "description \(s)") }
print("again", UIShape.rect == .rect, UIShape.rect(cornerRadius: 5) == .rect(cornerRadius: 5), UIShape.rect(cornerRadius: 5) == .rect(cornerRadius: 6), UIShape.rect.inset(by: 3) == UIShape.rect.inset(by: 3), UIShape.rect.inset(by: 3) == UIShape.rect.inset(by: UIEdgeInsets(top: 3, left: 3, bottom: 3, right: 3)), UIShape.rect.inset(by: 0) == .rect, UIShape(UIShape.circle) == .circle)
let path = UIBezierPath(ovalIn: r); print("paths", UIShape.path(path) == .path(path), UIShape.path(path) == .path(UIBezierPath(ovalIn: r)))
print("== paths")
// The kept shape resolves when a pointer or hover style is used; reach it through the Objective-C class.
func call(_ o: NSObject, _ s: String, _ a: Any? = nil) -> NSObject? { let q = NSSelectorFromString(s); return o.responds(to: q) ? o.perform(q, with: a)?.takeUnretainedValue() as? NSObject : nil }
let kept = UIHoverStyle(effect: .lift, shape: .capsule)
print("objc shape class", call(kept, "shape").map { NSStringFromClass(type(of: $0)) } ?? "nil", "effect class", call(kept, "effect").map { NSStringFromClass(type(of: $0)) } ?? "nil")
struct Same: UIShapeProvider { let n: Int; func resolve(in context: Context) -> Resolved { UIShape.rect.resolve(in: context) } }
print("providers", UIShape(Same(n: 1)) == UIShape(Same(n: 1)), UIShape(Same(n: 1)) == UIShape(Same(n: 2)), "\(UIShape(Same(n: 1)))")
print("debug", String(reflecting: UIShape.rect(cornerRadius: 5)), UICornerCurve.automatic, UICornerCurve.circular, UICornerCurve.continuous)
print("== style")
let style = UIHoverStyle(); print("default", String(describing: style.shape), style.effect, style.isEnabled)
for (n, e) in [("highlight", .highlight as any UIHoverEffect), ("lift", UIHoverLiftEffect() as any UIHoverEffect), ("automatic", UIHoverAutomaticEffect() as any UIHoverEffect)] {
    let s = UIHoverStyle(effect: e, shape: .circle); print(n, s.effect, type(of: s.effect), s.shape == .circle, s.isEnabled)
}
let shaped = UIHoverStyle(shape: .capsule); print("shape only", shaped.effect, shaped.shape == .capsule)
shaped.shape = nil; print("shape removed", shaped.shape == nil); shaped.shape = .rect; print("shape set", shaped.shape == .rect)
shaped.effect = .lift; print("effect set", shaped.effect)
print("copy equal", (shaped.copy() as? UIHoverStyle) == shaped, UIHoverStyle() == UIHoverStyle(), UIHoverStyle(effect: .lift, shape: .rect) == UIHoverStyle(effect: .lift, shape: .rect))
let v = UIView(); print("view style", v.hoverStyle == nil); v.hoverStyle = shaped; print("view style kept", v.hoverStyle == shaped, v.hoverStyle === shaped)
let pointer = UIHoverStyle(effect: UIPointerEffect.lift(UITargetedPreviewStub.make()), shape: nil); print("pointer", type(of: pointer.effect))
print("PASS")
}
enum UITargetedPreviewStub { @MainActor static func make() -> UITargetedPreview { let v = UIView(frame: CGRect(x: 0, y: 0, width: 5, height: 5)); return UITargetedPreview(view: v, parameters: UIPreviewParameters(), target: UIPreviewTarget(container: UIView(), center: .zero)) } }
