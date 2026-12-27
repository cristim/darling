import SwiftUI
import WidgetKit

// Default of the public environment value widgetFamily, on macOS and in a Mac Catalyst process
let family = EnvironmentValues().widgetFamily
print("SY widgetFamily default \(family) raw \(family.rawValue)")
