// WindowGroup.init(id:title:lazyContent:), which apps built for macOS 14.5 or
// later call through an initializer inlined from SwiftUI's interface. Needs a
// window server.
//
// The initializer is internal, so this calls it by its symbol, as such an app
// does. Linking fails if the symbol is not exported. The window's title is not
// checked: this branch stores it but does not show it.
import AppKit
import SwiftUI

setvbuf(stdout, nil, _IONBF, 0)

// The arguments of an initializer are owned by the callee.
@_silgen_name("$s7SwiftUI11WindowGroupV2id5title11lazyContentACyxGSSSg_AA4TextVSgxyctcfC")
func makeLazyWindowGroup<Content: View>(
    _ id: __owned String?,
    _ title: __owned Text?,
    _ lazyContent: __owned @escaping () -> Content
) -> WindowGroup<Content>

var failures = 0
func check(_ condition: Bool, _ label: String) {
    print(condition ? "PASS:" : "FAIL:", label)
    if !condition { failures += 1 }
}

var contentCalls = 0
var appeared = false

struct ProbeContent: View {
    var body: some View {
        Color.blue
            .frame(width: 300, height: 200)
            .onAppear { appeared = true }
    }
}

struct LazyApp: App {
    var body: some Scene {
        makeLazyWindowGroup("lazy", Text(verbatim: "Probe")) { () -> ProbeContent in
            contentCalls += 1
            return ProbeContent()
        }
    }
}

DispatchQueue.global().asyncAfter(deadline: .now() + 30) {
    print("FAIL: watchdog")
    exit(1)
}

// The App body has not been evaluated yet, so nothing may have run.
check(contentCalls == 0, "the content closure has not run before launch")

DispatchQueue.main.asyncAfter(deadline: .now() + 3) {
    print("info: content calls \(contentCalls)")
    check(contentCalls >= 1, "the content closure ran for the window")
    check(appeared, "the content appeared")
    check(NSApp.windows.filter(\.isVisible).count == 1, "one window is shown")
    print(failures == 0 ? "PASS: swiftui_gui_lazy_group" : "FAIL: \(failures) check(s)")
    exit(failures == 0 ? 0 : 1)
}

LazyApp.main()
