// What does hitTest answer for a hosting controller's view laid over a plain UIView? Public UIKit and SwiftUI only;
// prints our own words.
import SwiftUI
import UIKit

final class NilView: UIView {
    override func hitTest(_ point: CGPoint, with event: UIEvent?) -> UIView? { nil }
}
final class SelfView: UIView {
    override func hitTest(_ point: CGPoint, with event: UIEvent?) -> UIView? { self }
}
struct NilRepresentable: UIViewRepresentable {
    func makeUIView(context: Context) -> NilView { NilView() }
    func updateUIView(_ view: NilView, context: Context) {}
}
struct SelfRepresentable: UIViewRepresentable {
    func makeUIView(context: Context) -> SelfView { SelfView() }
    func updateUIView(_ view: SelfView, context: Context) {}
}

enum Overlay {
    case none
    case plain
    case hosted(() -> UIViewController)
}

func hosted<V: View>(_ view: V) -> Overlay { .hosted { UIHostingController(rootView: view) } }

let label = CommandLine.arguments.count > 1 ? CommandLine.arguments[1] : "run"

let cases: [(String, Overlay, Bool)] = [
    ("control-nothing-on-top", .none, false),
    ("control-plain-view-on-top", .plain, false),
    ("color-clear", hosted(Color.clear), false),
    ("emptyview", hosted(EmptyView()), false),
    ("text", hosted(Text("Text")), false),
    ("text-beside", hosted(Text("Text")), true),
    ("button", hosted(Button("Button") {}), false),
    ("button-beside", hosted(Button("Button") {}), true),
    ("color-red", hosted(Color.red), false),
    ("color-clear-contentshape", hosted(Color.clear.contentShape(Rectangle())), false),
    ("color-red-nohittesting", hosted(Color.red.allowsHitTesting(false)), false),
    ("representable-nil", hosted(NilRepresentable()), false),
    ("representable-self", hosted(SelfRepresentable()), false),
]

func run(_ index: Int, in root: UIViewController) {
    guard index < cases.count else {
        print("DONE")
        exit(0)
    }
    let (name, overlay, beside) = cases[index]
    let frame = CGRect(x: 100, y: 100, width: 200, height: 200)
    let below = UIView(frame: frame)
    root.view.addSubview(below)
    var top: UIView?
    var controller: UIViewController?
    switch overlay {
    case .none:
        break
    case .plain:
        top = UIView(frame: frame)
        root.view.addSubview(top!)
    case .hosted(let make):
        let host = make()
        root.addChild(host)
        host.view.frame = frame
        host.view.backgroundColor = .clear
        root.view.addSubview(host.view)
        host.didMove(toParent: root)
        controller = host
        top = host.view
    }
    root.view.layoutIfNeeded()
    DispatchQueue.main.asyncAfter(deadline: .now() + 0.7) {
        let point = beside ? CGPoint(x: frame.minX + 20, y: frame.minY + 20) : CGPoint(x: frame.midX, y: frame.midY)
        let hit = root.view.hitTest(point, with: nil)
        let answer: String
        if hit == nil {
            answer = "nil"
        } else if hit === below {
            answer = "below"
        } else if let top = top, hit === top {
            answer = "top"
        } else if hit is NilView || hit is SelfView {
            answer = "representable-view"
        } else if let top = top, hit!.isDescendant(of: top) {
            answer = "inside-top"
        } else if hit === root.view {
            answer = "container"
        } else {
            answer = "other"
        }
        print("CASE catalyst-\(label)-\(name) = \(answer)")
        controller?.willMove(toParent: nil)
        top?.removeFromSuperview()
        controller?.removeFromParent()
        below.removeFromSuperview()
        run(index + 1, in: root)
    }
}

final class SceneDelegate: UIResponder, UIWindowSceneDelegate {
    var window: UIWindow?
    func scene(_ scene: UIScene, willConnectTo session: UISceneSession, options: UIScene.ConnectionOptions) {
        guard let windowScene = scene as? UIWindowScene else { return }
        let window = UIWindow(windowScene: windowScene)
        let root = UIViewController()
        window.rootViewController = root
        window.makeKeyAndVisible()
        self.window = window
        DispatchQueue.main.asyncAfter(deadline: .now() + 1) { run(0, in: root) }
    }
}

final class AppDelegate: UIResponder, UIApplicationDelegate {
    func application(_ application: UIApplication, configurationForConnecting session: UISceneSession,
                     options: UIScene.ConnectionOptions) -> UISceneConfiguration {
        let configuration = UISceneConfiguration(name: nil, sessionRole: session.role)
        configuration.delegateClass = SceneDelegate.self
        return configuration
    }
}

setvbuf(stdout, nil, _IONBF, 0)
alarm(60)
_ = UIApplicationMain(CommandLine.argc, CommandLine.unsafeArgv, nil, NSStringFromClass(AppDelegate.self))
