import UIKit
import Symbols
setvbuf(stdout, nil, _IONBF, 0)
var clock = Date()
@MainActor func done(_ name: String, _ view: UIImageView) -> UISymbolEffectCompletion {
    return { c in print("  \(name): after \(String(format: "%.1f", Date().timeIntervalSince(clock))) s finished \(c.isFinished) sender \((c.sender as AnyObject) === view) effect \(type(of: c.effect)) main \(Thread.isMainThread)") }
}
@MainActor func run(_ title: String, window: UIWindow?, image: UIImage?, seconds: Double = 2.5, _ body: (UIImageView) -> Void) {
    print("== \(title)")
    let view = UIImageView(image: image); view.frame = CGRect(x: 0, y: 0, width: 50, height: 50)
    window?.addSubview(view); clock = Date(); body(view); print("  returned")
    RunLoop.main.run(until: Date(timeIntervalSinceNow: seconds)); print("  image is new: \(view.image === other)"); view.removeFromSuperview()
}
nonisolated(unsafe) let star = UIImage(systemName: "star")
nonisolated(unsafe) let other = UIImage(systemName: "circle")!
print("== images")
let plain = UIGraphicsImageRenderer(size: CGSize(width: 5, height: 5)).image { _ in }

final class App: UIResponder, UIApplicationDelegate {
    func application(_ a: UIApplication, didFinishLaunchingWithOptions o: [UIApplication.LaunchOptionsKey: Any]?) -> Bool {
        print("== launched, scenes \(a.connectedScenes.count)")
        Timer.scheduledTimer(withTimeInterval: 2, repeats: false) { _ in MainActor.assumeIsolated { self.go() } }
        return true
    }
    func go() {
        let scene = UIApplication.shared.connectedScenes.first as? UIWindowScene
        print("== scene \(scene != nil) state \(scene?.activationState.rawValue ?? -9)")
        let window = scene.map { UIWindow(windowScene: $0) } ?? UIWindow(frame: CGRect(x: 0, y: 0, width: 300, height: 300))
        window.rootViewController = UIViewController(); window.makeKeyAndVisible(); let w: UIWindow? = window, place = "window"
        DispatchQueue.main.async { print("== main queue works") }
        RunLoop.main.run(until: Date(timeIntervalSinceNow: 1))
    run("variableColor default", window: w, image: star, seconds: 4) { v in v.addSymbolEffect(.variableColor, completion: done("variableColor", v)) }
    run("wiggle default", window: w, image: star, seconds: 4) { v in v.addSymbolEffect(.wiggle, completion: done("wiggle", v)) }
    run("rotate default", window: w, image: star, seconds: 4) { v in v.addSymbolEffect(.rotate, completion: done("rotate", v)) }
    run("breathe default", window: w, image: star, seconds: 4) { v in v.addSymbolEffect(.breathe, completion: done("breathe", v)) }
    run("drawOn default", window: w, image: star, seconds: 4) { v in v.addSymbolEffect(.drawOn, completion: done("drawOn", v)) }
    run("drawOff default", window: w, image: star, seconds: 4) { v in v.addSymbolEffect(.drawOff, completion: done("drawOff", v)) }
    run("appear default", window: w, image: star, seconds: 4) { v in v.addSymbolEffect(.appear, completion: done("appear", v)) }
    run("wiggle once", window: w, image: star, seconds: 4) { v in v.addSymbolEffect(.wiggle, options: .nonRepeating, completion: done("wiggle", v)) }
    run("bounce repeating", window: w, image: star, seconds: 4) { v in v.addSymbolEffect(.bounce, options: .repeating, completion: done("bounce", v)) }
    run("scale repeating", window: w, image: star, seconds: 4) { v in v.addSymbolEffect(.scale.up, options: .repeating, completion: done("scale", v)) }
    run("pulse not animated", window: w, image: star, seconds: 4) { v in v.addSymbolEffect(.pulse, animated: false, completion: done("pulse", v)) }
    run("pulse removed later", window: w, image: star, seconds: 5) { v in v.addSymbolEffect(.pulse, completion: done("pulse", v)); Timer.scheduledTimer(withTimeInterval: 1.5, repeats: false) { _ in MainActor.assumeIsolated { v.removeSymbolEffect(ofType: .pulse, completion: done("remove", v)) } } }
    run("pulse removed later not animated", window: w, image: star, seconds: 5) { v in v.addSymbolEffect(.pulse, completion: done("pulse", v)); Timer.scheduledTimer(withTimeInterval: 1.5, repeats: false) { _ in MainActor.assumeIsolated { v.removeSymbolEffect(ofType: .pulse, animated: false, completion: done("remove", v)) } } }
    run("pulse remove all later", window: w, image: star, seconds: 5) { v in v.addSymbolEffect(.pulse, completion: done("pulse", v)); Timer.scheduledTimer(withTimeInterval: 1.5, repeats: false) { _ in MainActor.assumeIsolated { v.removeAllSymbolEffects() } } }
    run("pulse again later", window: w, image: star, seconds: 6) { v in v.addSymbolEffect(.pulse, completion: done("first", v)); Timer.scheduledTimer(withTimeInterval: 1.5, repeats: false) { _ in MainActor.assumeIsolated { v.addSymbolEffect(.pulse.byLayer, options: .nonRepeating, completion: done("second", v)) } } }
    run("pulse image without symbol later", window: w, image: star, seconds: 5) { v in v.addSymbolEffect(.pulse, completion: done("pulse", v)); Timer.scheduledTimer(withTimeInterval: 1.5, repeats: false) { _ in MainActor.assumeIsolated { v.image = plain } } }
    run("scale removed later", window: w, image: star, seconds: 4) { v in v.addSymbolEffect(.scale.up, completion: done("scale", v)); Timer.scheduledTimer(withTimeInterval: 1.5, repeats: false) { _ in MainActor.assumeIsolated { v.removeSymbolEffect(ofType: .scale, completion: done("remove", v)) } } }
    run("bounce removed later", window: w, image: star, seconds: 4) { v in v.addSymbolEffect(.bounce, completion: done("bounce", v)); Timer.scheduledTimer(withTimeInterval: 1.5, repeats: false) { _ in MainActor.assumeIsolated { v.removeSymbolEffect(ofType: .bounce, completion: done("remove", v)) } } }
    run("two types", window: w, image: star, seconds: 4) { v in v.addSymbolEffect(.pulse, completion: done("pulse", v)); v.addSymbolEffect(.bounce, completion: done("bounce", v)) }
    print("== shown later"); let late = UIImageView(image: star); late.frame = CGRect(x: 0, y: 0, width: 50, height: 50); clock = Date(); late.addSymbolEffect(.bounce, completion: done("bounce", late)); RunLoop.main.run(until: Date(timeIntervalSinceNow: 1)); window.addSubview(late); RunLoop.main.run(until: Date(timeIntervalSinceNow: 3))
    run("replace without symbol", window: w, image: plain) { v in v.setSymbolImage(other, contentTransition: .replace, completion: done("replace", v)) }
    run("replace by plain", window: w, image: star) { v in v.setSymbolImage(plain, contentTransition: .replace, completion: done("replace", v)) }
        print("PASS"); exit(0)
    }
}
DispatchQueue.global().asyncAfter(deadline: .now() + 170) { print("TIMEOUT"); exit(3) }
_ = UIApplicationMain(CommandLine.argc, CommandLine.unsafeArgv, nil, NSStringFromClass(App.self))
