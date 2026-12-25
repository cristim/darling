import UIKit
setvbuf(stdout, nil, _IONBF, 0)
typealias T = UISlider.TrackConfiguration
let ticks: [T.Tick] = [.init(position: 0, title: "low"), .init(position: 0.5), .init(position: 1)]
let bare = T(allowsTickValuesOnly: false, enabledRange: 0.2...0.8, numberOfTicks: 0), three = T(allowsTickValuesOnly: false, neutralValue: 0.3, enabledRange: 0.2...0.8, ticks: ticks), only = T(neutralValue: 0.3, enabledRange: 0.2...0.8, ticks: ticks)
func run(_ name: String, limits: Bool, clear: Bool, _ t: T, _ start: Float) {
    let s = UISlider(frame: CGRect(x: 0, y: 0, width: 200, height: 30))
    if limits { s.minimumValue = 0; s.maximumValue = 1 }
    if clear { s.trackConfiguration = nil }
    s.value = start; let a = s.value; s.trackConfiguration = t; let b = s.value; s.value = start; let c = s.value; s.trackConfiguration = only; let d = s.value; s.trackConfiguration = nil
    print("\(name): start \(a) configured \(b) set again \(c) other configuration \(d) cleared \(s.value)")
}
for start in [Float(0.9), 0.6, 0.1] { for (n, t) in [("bare", bare), ("three", three), ("only", only)] { for l in [false, true] { for c in [false, true] { run("\(n) \(start) limits \(l) clear \(c)", limits: l, clear: c, t, start) } } } }
let o = UIViewController.Transition.ZoomOptions()
typealias Context = UIViewController.Transition.ZoomOptions.AlignmentRectContext
let context = class_createInstance(Context.self, 0) as! Context
o.alignmentRectProvider = { _ in nil }; print("nil provider:", String(describing: o.alignmentRectProvider?(context)))
o.alignmentRectProvider = { _ in CGRect(x: 1, y: 2, width: 3, height: 4) }; print("rect provider:", String(describing: o.alignmentRectProvider?(context)))
o.alignmentRectProvider = nil; print("removed:", o.alignmentRectProvider == nil)
print("PASS")
