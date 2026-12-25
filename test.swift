import UIKit
setvbuf(stdout, nil, _IONBF, 0)
struct CustomEffect: UIHoverEffect {
    let n: Int
    func _resolve(in context: _UIHoverEffectResolutionContext) -> _UIResolvedHoverEffect { print("  resolve"); return UIHoverLiftEffect()._resolve(in: context) }
    func _makeBridgedEffect() -> any __UIHoverEffect { print("  bridge \(n)"); return UIHoverLiftEffect()._makeBridgedEffect() }
}
MainActor.assumeIsolated {
    func show(_ s: String, _ e: any UIHoverEffect) { print(s, type(of: e), e) }
    print("make"); let a = UIHoverStyle(effect: CustomEffect(n: 1), shape: .rect); print("made"); show("custom", a.effect)
    let o = (a.value(forKey: "effect") as! NSObject); print("object", NSStringFromClass(type(of: o)))
    let c = a.copy() as! UIHoverStyle; show("copy", c.effect); print("equal", a == c)
    let b = UIHoverStyle(effect: CustomEffect(n: 1), shape: .rect), d = UIHoverStyle(effect: CustomEffect(n: 2), shape: .rect); print("same", a == b, "other", a == d, "lift", a == UIHoverStyle(effect: .lift, shape: .rect))
    a.effect = .lift; show("set lift", a.effect); a.effect = CustomEffect(n: 3); show("set custom", a.effect)
    let v = UIView(); v.hoverStyle = d; show("view", v.hoverStyle!.effect)
    let direct = UIHoverStyle(); direct.setValue(UIHoverLiftEffect()._makeBridgedEffect(), forKey: "effect"); show("objc lift", direct.effect)
    print("bridged", NSStringFromClass(type(of: UIHoverLiftEffect()._makeBridgedEffect() as! NSObject)))
    print("curves", UIShape.rect(cornerRadius: 0) == .rect, "nested insets", UIShape.rect.inset(by: 3).inset(by: 3) == UIShape.rect.inset(by: 6))
    let off = UIHoverStyle(); off.isEnabled = false; print("disabled equal", off == UIHoverStyle(), "copy", (off.copy() as! UIHoverStyle).isEnabled)
}
print("PASS")
