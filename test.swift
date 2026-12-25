import UIKit

func show(_ what: String, _ value: Any?) { print("\(what): \(value.map { "\($0)" } ?? "nil")") }

final class Marker {}
let view = UIImageView(image: UIImage(systemName: "star"))
let window = UIWindow(frame: CGRect(x: 0, y: 0, width: 100, height: 100))
func done(_ name: String) -> UISymbolEffectCompletion {
    return { c in show(name, "finished \(c.isFinished) sender \(c.sender === view) effect \(c.effect.map { "\(type(of: $0))" } ?? "nil") type \(String(describing: c.contentTransition))") }
}
print("before discrete"); view.addSymbolEffect(.bounce, options: .default, animated: true, completion: done("discrete outside a window")); print("after discrete")
view.addSymbolEffect(.pulse, options: .default, animated: false, completion: done("both, not animated")); print("after both")
view.addSymbolEffect(.pulse, options: .nonRepeating, animated: true, completion: done("both, once")); print("after once")
view.addSymbolEffect(.scale.up, options: .default, animated: true, completion: done("indefinite")); print("after indefinite")
view.removeSymbolEffect(ofType: .scale, options: .default, animated: true, completion: done("remove")); print("after remove")
view.setSymbolImage(UIImage(systemName: "circle")!, contentTransition: .replace, options: .default, completion: done("replace")); print("after replace")
RunLoop.main.run(until: Date(timeIntervalSinceNow: 2))

let shapes: [(String, UIShape)] = [("rect", .rect), ("capsule", .capsule), ("circle", .circle), ("rounded", .rect(cornerRadius: 5)), ("inset", UIShape.rect.inset(by: 3))]
for (n, s) in shapes { show(n, s) }
let style = UIHoverStyle(); show("default style shape", style.shape); show("default style effect", style.effect)
let lift = UIHoverStyle(effect: .lift, shape: .circle); show("lift", lift.effect); show("lift shape", lift.shape); show("enabled", lift.isEnabled)
let shaped = UIHoverStyle(shape: .capsule); show("shape only effect", shaped.effect)
show("copy equal", (lift.copy() as? UIHoverStyle) == lift)
print("PASS")
