import Accessibility
import Foundation
// Run against Apple's framework and against our module on Apple's Objective-C classes.
setvbuf(stdout, nil, _IONBF, 0)
func raw(_ o: NSObject, _ k: String) -> String { (o.value(forKey: k) as? NSArray).map { "array of \($0.count)" } ?? "nil" }
let cat = AXCategoricalDataAxisDescriptor(title: "c", categoryOrder: ["a"])
let num = AXNumericDataAxisDescriptor(title: "n", range: 0...1, gridlinePositions: []) { _ in "" }
switch CommandLine.arguments.dropFirst().first {
case "inverted": num.setValue(20, forKey: "lowerBound"); print("inverted", num.range)
case "nan": num.setValue(Double.nan, forKey: "upperBound"); print("nan", num.range)
default:
    print("init default:", raw(AXChartDescriptor(title: "t", xAxis: cat, series: []), "additionalAxes"))
    print("init []:", raw(AXChartDescriptor(title: "t", xAxis: cat, additionalAxes: [], series: []), "additionalAxes"))
    print("init attributed []:", raw(AXChartDescriptor(attributedTitle: nil, xAxis: cat, additionalAxes: [], series: []), "additionalAxes"))
    let c = AXChartDescriptor(title: "t", xAxis: cat, additionalAxes: [num], series: []); print("init [n]:", raw(c, "additionalAxes"))
    c.additionalAxes = []; print("set []:", raw(c, "additionalAxes"))
    c.additionalAxes = [num]; c.additionalAxes.removeAll(); print("removeAll:", raw(c, "additionalAxes"))
    c.setValue([], forKey: "additionalAxes"); print("objc []:", raw(c, "additionalAxes"))
    print("point []:", raw(AXDataPoint(x: 1, additionalValues: []), "additionalValues"), raw(AXDataPoint(x: "a"), "additionalValues"))
    num.gridlinePositions = []; print("grid []:", raw(num, "gridlinePositions"))
    let h = dlopen("/System/Library/Frameworks/Accessibility.framework/Accessibility", RTLD_NOW)
    for n in try! String(contentsOfFile: "wanted.txt", encoding: .utf8).split(separator: "\n") where dlsym(h, String(n.dropFirst())) == nil { print("dlsym: not there:", n) }
    print("dlsym done")
}
