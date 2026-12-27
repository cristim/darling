import UIKit
setvbuf(stdout, nil, _IONBF, 0)
final class Delegate: NSObject, UIApplicationDelegate {
	func application(_ a: UIApplication, didFinishLaunchingWithOptions o: [UIApplication.LaunchOptionsKey: Any]?) -> Bool {
		Task { @MainActor in await test(); print("end"); exit(0) }
		return true
	}
}
UIApplicationMain(CommandLine.argc, CommandLine.unsafeArgv, nil, NSStringFromClass(Delegate.self))
