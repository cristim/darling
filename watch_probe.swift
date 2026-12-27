import WidgetKit
let f = WidgetFamily.accessoryCorner
print("SY corner raw \(f.rawValue) desc \(f) debug \(f.debugDescription)")
for raw in -1...16 { if let g = WidgetFamily(rawValue: raw) { print("SY watch family \(raw) \(g)") } }
