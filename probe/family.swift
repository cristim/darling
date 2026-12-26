import Darwin
import WidgetKit
// Which raw values does WidgetFamily accept, and how is each described?
for raw in -1...16 {
    if let family = WidgetFamily(rawValue: raw) { print("family \(raw) \(family) debug=\(family.debugDescription) raw=\(family.rawValue)") }
}
#if targetEnvironment(macCatalyst)
print("inline \(WidgetFamily.accessoryInline.rawValue) rectangular \(WidgetFamily.accessoryRectangular.rawValue) circular \(WidgetFamily.accessoryCircular.rawValue)")
#endif
