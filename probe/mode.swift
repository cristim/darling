import SwiftUI
import WidgetKit
let modes: [(String, WidgetRenderingMode)] = [("fullColor", .fullColor), ("accented", .accented), ("vibrant", .vibrant)]
for (name, mode) in modes {
    print("mode \(name) described=\(mode) size=\(MemoryLayout<WidgetRenderingMode>.size) equal=\(modes.map { $0.1 == mode })")
}
print("default mode \(EnvironmentValues().widgetRenderingMode)")
