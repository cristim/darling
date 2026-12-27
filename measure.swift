import Darwin
import SwiftUI
import WidgetKit

func show<K: EnvironmentKey>(_: K.Type) {
    print("SY value type \(String(reflecting: K.Value.self))")
    print("SY default \(K.defaultValue)")
    if #available(macOS 14.0, *) {
        var env = EnvironmentValues()
        print("SY before equal \(String(describing: env[K.self]) == String(describing: env.showsWidgetContainerBackground))")
        if let other = (!env.showsWidgetContainerBackground) as? K.Value {
            env[K.self] = other
            print("SY after equal \(String(describing: env[K.self]) == String(describing: env.showsWidgetContainerBackground))")
        } else {
            print("SY not written")
        }
    }
}

// Loads Apple's WidgetKit.
_ = EnvironmentValues().widgetRenderingMode
if let symbol = dlsym(UnsafeMutableRawPointer(bitPattern: -2), "$s7SwiftUI17EnvironmentValuesV9WidgetKitE05ShowsE13BackgroundKeyVMa") {
    typealias Accessor = @convention(c) (Int) -> UnsafeRawPointer
    let type = unsafeBitCast(unsafeBitCast(symbol, to: Accessor.self)(0), to: Any.Type.self)
    if let key = type as? any EnvironmentKey.Type { show(key) } else { print("SY not an EnvironmentKey") }
} else {
    print("SY accessor not found")
}
