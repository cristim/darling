import SwiftUI
import WidgetKit

let env = EnvironmentValues()
let m = env.widgetContentMargins
print("SY renderingMode default \(env.widgetRenderingMode)")
print("SY margins default \(m.top) \(m.leading) \(m.bottom) \(m.trailing)")
