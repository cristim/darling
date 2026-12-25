import UIKit
setvbuf(stdout, nil, _IONBF, 0)
typealias T = UISlider.TrackConfiguration
final class Watch: UISlider { var calls: [String] = []; override func setValue(_ v: Float, animated: Bool) { calls.append("set \(v) \(animated)"); super.setValue(v, animated: animated) } }
func steps(_ name: String, _ min: Float, _ max: Float, _ start: Float, _ t: T?) {
    let s = Watch(frame: CGRect(x: 0, y: 0, width: 200, height: 30)); s.minimumValue = min; s.maximumValue = max; s.trackConfiguration = t; s.value = start
    var events = 0; s.addAction(UIAction { _ in events += 1 }, for: .valueChanged)
    var up: [Float] = [s.value], down: [Float] = []
    for _ in 0..<12 { s.accessibilityIncrement(); up.append(s.value) }
    let n = events
    for _ in 0..<12 { s.accessibilityDecrement(); down.append(s.value) }
    print("\(name): up \(up) down \(down) events \(n),\(events)"); s.calls = []; s.value = min; s.accessibilityIncrement(); print("  calls \(s.calls)")
}
steps("plain", 0, 1, 0, nil); steps("plain 0-10", 0, 10, 0, nil)
steps("5 ticks", 0, 1, 0, T(numberOfTicks: 5)); steps("3 ticks", 0, 1, 0, T(numberOfTicks: 3)); steps("21 ticks", 0, 1, 0, T(numberOfTicks: 21))
steps("free 0.2-0.8", 0, 1, 0.5, T(allowsTickValuesOnly: false, enabledRange: 0.2...0.8, numberOfTicks: 0))
steps("free with 5 ticks", 0, 1, 0, T(allowsTickValuesOnly: false, numberOfTicks: 5))
steps("5 ticks 0.3-0.7", 0, 1, 0.5, T(enabledRange: 0.3...0.7, numberOfTicks: 5))
let s = UISlider(); s.trackConfiguration = T(allowsTickValuesOnly: false, enabledRange: 0...0.8, numberOfTicks: 0); s.maximumValue = 10; s.value = 8; print("8 of 10:", s.value); s.maximumValue = 9; print("maximum 9:", s.value)
print("PASS")
