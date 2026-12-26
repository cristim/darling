import Foundation
import WidgetKit
if #available(macOS 26.0, macCatalyst 26.0, *) {
    let center = ControlCenter.shared
    print("one object \(ControlCenter.shared === center)")
    center.reloadControls(ofKind: "com.example.control")
    center.reloadControls(ofKind: "")
    center.reloadAllControls()
    print("reloads returned")
    do { print("controls \(try await center.currentControls())") } catch { let e = error as NSError; print("controls error \(e.domain) \(e.code)") }
}
