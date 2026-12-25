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
    run("\(place) bounce", window: w, image: star) { v in v.addSymbolEffect(.bounce, completion: done("bounce", v)) }
    run("\(place) bounce not animated", window: w, image: star) { v in v.addSymbolEffect(.bounce, animated: false, completion: done("bounce", v)) }
    run("\(place) pulse once", window: w, image: star) { v in v.addSymbolEffect(.pulse, options: .nonRepeating, completion: done("pulse", v)) }
    run("\(place) pulse, removed", window: w, image: star) { v in v.addSymbolEffect(.pulse, completion: done("pulse", v)); v.removeSymbolEffect(ofType: .pulse, completion: done("remove", v)) }
    run("\(place) pulse twice", window: w, image: star) { v in v.addSymbolEffect(.pulse, completion: done("first", v)); v.addSymbolEffect(.pulse, completion: done("second", v)) }
    run("\(place) scale, remove all", window: w, image: star) { v in v.addSymbolEffect(.scale.up, completion: done("scale", v)); v.removeAllSymbolEffects() }
    run("\(place) disappear not animated", window: w, image: star) { v in v.addSymbolEffect(.disappear, animated: false, completion: done("disappear", v)) }
    run("\(place) remove without effect", window: w, image: star) { v in v.removeSymbolEffect(ofType: .scale, completion: done("remove", v)) }
    run("\(place) replace", window: w, image: star) { v in v.setSymbolImage(other, contentTransition: .replace, completion: done("replace", v)); print("  image at once: \(v.image === other)") }
    run("\(place) bounce without symbol", window: w, image: plain) { v in v.addSymbolEffect(.bounce, completion: done("bounce", v)) }
    run("\(place) bounce without image", window: w, image: nil) { v in v.addSymbolEffect(.bounce, completion: done("bounce", v)) }
    run("window bounce repeat 2", window: w, image: star, seconds: 5) { v in v.addSymbolEffect(.bounce, options: .repeat(2), completion: done("bounce", v)) }
    run("window scale animated", window: w, image: star) { v in v.addSymbolEffect(.scale.up, completion: done("scale", v)) }
    run("window appear after disappear", window: w, image: star) { v in v.addSymbolEffect(.disappear, animated: false); v.addSymbolEffect(.appear, completion: done("appear", v)) }
    run("window view removed", window: w, image: star) { v in v.addSymbolEffect(.pulse, completion: done("pulse", v)); v.removeFromSuperview() }
    run("window image replaced", window: w, image: star) { v in v.addSymbolEffect(.pulse, completion: done("pulse", v)); v.image = other }
        print("PASS"); exit(0)
    }
}
DispatchQueue.global().asyncAfter(deadline: .now() + 90) { print("TIMEOUT"); exit(3) }
_ = UIApplicationMain(CommandLine.argc, CommandLine.unsafeArgv, nil, NSStringFromClass(App.self))
