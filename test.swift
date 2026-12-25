import UIKit

func show(_ what: String, _ value: Any?) { print("\(what): \(value.map { "\($0)" } ?? "nil")") }

let slider = UISlider(frame: CGRect(x: 0, y: 0, width: 200, height: 30))
show("default configuration", slider.trackConfiguration)
var c = UISlider.TrackConfiguration()
show("empty init", c)
show("equal", c == UISlider.TrackConfiguration())
c = UISlider.TrackConfiguration(numberOfTicks: 5)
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
slider.trackConfiguration = nil; show("cleared", slider.trackConfiguration)
let o = UIViewController.Transition.ZoomOptions()
show("provider default", o.alignmentRectProvider == nil)
o.alignmentRectProvider = { _ in nil }; show("provider set", o.alignmentRectProvider != nil)
let v = UIImageView(image: UIImage(systemName: "star"))
v.addSymbolEffect(.pulse, options: .default, animated: false) { context in show("completion finished", context.isFinished) }
RunLoop.main.run(until: Date(timeIntervalSinceNow: 1))
print("PASS")
