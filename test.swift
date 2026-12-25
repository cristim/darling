import UIKit
setvbuf(stdout, nil, _IONBF, 0)

func show(_ what: String, _ value: Any?) { print("\(what): \(value.map { "\($0)" } ?? "nil")") }

let slider = UISlider(frame: CGRect(x: 0, y: 0, width: 200, height: 30))
show("default configuration", slider.trackConfiguration)
let c = UISlider.TrackConfiguration(numberOfTicks: 5)
show("equal", c == UISlider.TrackConfiguration(numberOfTicks: 5))
show("5 ticks", c)
show("tick positions", c.ticks.map { $0.position })
for n in [0, 1, 2, 3] { show("\(n) ticks", UISlider.TrackConfiguration(numberOfTicks: n).ticks.map { $0.position }) }
let r = UISlider.TrackConfiguration(allowsTickValuesOnly: true, neutralValue: 0.3, enabledRange: 0.2...0.8, numberOfTicks: 3)
show("full", r)
slider.trackConfiguration = r
show("round trip equal", slider.trackConfiguration == r)
slider.value = 0.6; show("value 0.6 with ticks only", slider.value)
slider.value = 0.95; show("value 0.95 outside range", slider.value)
slider.value = 0.05; show("value 0.05 outside range", slider.value)
var free = r; free.allowsTickValuesOnly = false; slider.trackConfiguration = free
slider.value = 0.61; show("value 0.61 free", slider.value)
slider.value = 0.95; show("value 0.95 free", slider.value)
slider.minimumValue = 0; slider.maximumValue = 10
slider.trackConfiguration = UISlider.TrackConfiguration(numberOfTicks: 5)
slider.value = 6; show("value 6 of 10, 5 ticks", slider.value)
show("ticks only by default", UISlider.TrackConfiguration(numberOfTicks: 5).allowsTickValuesOnly)
func values(_ name: String, _ min: Float, _ max: Float, _ c: UISlider.TrackConfiguration, _ list: [Float]) {
    let s = UISlider(frame: CGRect(x: 0, y: 0, width: 200, height: 30))
    s.minimumValue = min; s.maximumValue = max; s.trackConfiguration = c
    show(name, list.map { v -> String in s.value = v; let a = s.value; s.setValue(v, animated: false); return "\(v)->\(a)/\(s.value)" })
}
typealias T = UISlider.TrackConfiguration
values("0-10 free, enabled 0.2-0.8", 0, 10, T(allowsTickValuesOnly: false, enabledRange: 0.2...0.8, numberOfTicks: 0), [0, 0.5, 1, 2, 5, 8, 9, 10])
values("0-10, 5 ticks", 0, 10, T(numberOfTicks: 5), [0, 1.2, 1.25, 1.3, 3.75, 6, 9, 10])
values("0-1, 5 ticks, enabled 0.3-0.7", 0, 1, T(enabledRange: 0.3...0.7, numberOfTicks: 5), [0, 0.3, 0.5, 0.7, 1])
values("0-1, ticks only without ticks", 0, 1, T(numberOfTicks: 0), [0, 0.3, 1])
values("0-1, uneven ticks", 0, 1, T(ticks: [.init(position: 0.9), .init(position: 0.1), .init(position: 0.4)]), [0, 0.2, 0.25, 0.3, 0.7, 1])
values("0-1 free, enabled 0.5-1", 0, 1, T(allowsTickValuesOnly: false, enabledRange: 0.5...1, numberOfTicks: 0), [0, 0.2, 0.49, 0.6, 1])
values("0-1 ticks, enabled 0.5-1", 0, 1, T(enabledRange: 0.5...1, numberOfTicks: 5), [0, 0.2, 0.49, 0.6, 1])
values("0-1 free, enabled 0-0", 0, 1, T(allowsTickValuesOnly: false, enabledRange: 0...0, numberOfTicks: 0), [0, 0.5, 1])
values("0-1 free, neutral 0.5, enabled 0.2-0.8", 0, 1, T(allowsTickValuesOnly: false, neutralValue: 0.5, enabledRange: 0.2...0.8, numberOfTicks: 0), [0, 0.1, 0.9])
values("10-20 free, enabled 0.2-0.8", 10, 20, T(allowsTickValuesOnly: false, enabledRange: 0.2...0.8, numberOfTicks: 0), [10, 11, 15, 19])
values("one tick", 0, 1, T(numberOfTicks: 1), [0, 0.3, 1])
do {
    let s = UISlider(frame: CGRect(x: 0, y: 0, width: 200, height: 30)); s.value = 0.9
    s.trackConfiguration = T(allowsTickValuesOnly: false, enabledRange: 0.2...0.8, numberOfTicks: 0); show("0.9 before a range up to 0.8", s.value)
    s.value = 0.1; show("then 0.1", s.value); s.maximumValue = 10; show("then maximum 10", s.value); s.value = 9; show("then 9", s.value); s.maximumValue = 5; show("then maximum 5", s.value)
}
let before = UISlider(frame: CGRect(x: 0, y: 0, width: 200, height: 30))
before.value = 0.6; before.trackConfiguration = c; show("value set before the configuration", before.value)
before.trackConfiguration = nil; show("and after clearing it", before.value)
show("tick equality", T.Tick(position: 0.5, title: "a") == T.Tick(position: 0.5, title: "b"))
slider.trackConfiguration = nil; show("cleared", slider.trackConfiguration)
let o = UIViewController.Transition.ZoomOptions()
show("provider default", o.alignmentRectProvider == nil)
o.alignmentRectProvider = { _ in nil }; show("provider set", o.alignmentRectProvider != nil)
print("PASS")
