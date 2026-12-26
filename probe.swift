import Accessibility
import Foundation
// What the Swift chart API leaves in the Objective-C objects, read with key-value coding. Public API only.
setvbuf(stdout, nil, _IONBF, 0)
func raw(_ o: NSObject, _ k: String) -> String { let v = o.value(forKey: k); return v.map { "\(type(of: $0)) \($0)".replacingOccurrences(of: "\n", with: "") } ?? "nil" }
func axis(_ grid: [Double] = []) -> AXNumericDataAxisDescriptor { AXNumericDataAxisDescriptor(title: "n", range: 0...10, gridlinePositions: grid) { "v\($0)" } }
let a = axis()
let cat = AXCategoricalDataAxisDescriptor(title: "c", categoryOrder: ["a", "b"])
switch CommandLine.arguments.dropFirst().first {
case "inverted": a.setValue(20, forKey: "lowerBound"); print("inverted range", a.range)
case "nilgrid": a.setValue(nil, forKey: "gridlinePositions"); print("raw", raw(a, "gridlinePositions")); print("grid", a.gridlinePositions)
case "nanrange": a.setValue(Double.nan, forKey: "upperBound"); print("nan range", a.range)
default:
    let p = AXDataPoint(x: 1)
    print("point: x", raw(p, "xValue"), "y", raw(p, "yValue"), "additional", raw(p, "additionalValues"), "label", raw(p, "label"), "attributed", raw(p, "attributedLabel"))
    let q = AXDataPoint(x: "k", y: 2.5, additionalValues: [.number(3), .category("z")], label: "l")
    for (n, v) in [("p.x", p.xValue), ("q.x", q.xValue), ("q.y", q.yValue!)] { print(n, "number", raw(v, "number"), "category '\(raw(v, "category"))'") }
    for v in q.value(forKey: "additionalValues") as! [NSObject] { print("additional", raw(v, "number"), "category '\(raw(v, "category"))'") }
    print("grid", a.gridlinePositions, "raw", raw(a, "gridlinePositions"), "range", a.range, "scale", a.scaleType.rawValue)
    a.gridlinePositions.append(4.5); a.range = -1...2.5
    print("changed", a.gridlinePositions, a.range, raw(a, "lowerBound"), raw(a, "upperBound"), "provider", a.valueDescriptionProvider(1.5))
    let c = AXChartDescriptor(title: nil, xAxis: cat, series: [])
    print("chart: title", raw(c, "title"), "attributed", raw(c, "attributedTitle"), "summary", raw(c, "summary"), "y", raw(c, "yAxis"), "additional", raw(c, "additionalAxes"), c.additionalAxes.count)
    print("same x axis", c.xAxis === cat, "direction", c.contentDirection.rawValue, "frame", c.contentFrame)
    c.setValue(nil, forKey: "additionalAxes"); print("nil additional", raw(c, "additionalAxes"), c.additionalAxes.count)
    c.additionalAxes.append(a); print("appended", c.additionalAxes.count, c.additionalAxes[0] === a); c.xAxis = a; print("x set", c.xAxis === a)
    let t = AXChartDescriptor(attributedTitle: NSAttributedString(string: "t"), summary: "s", xAxis: cat, yAxis: a, additionalAxes: [a], series: [AXDataSeriesDescriptor(name: "s", isContinuous: true, dataPoints: [q])])
    print("t", raw(t, "title"), raw(t, "attributedTitle"), raw(t, "summary"), t.yAxis === a, t.series.count)
    let n = AXNumericDataAxisDescriptor(attributedTitle: NSAttributedString(string: "at"), range: 1...1, gridlinePositions: [1, 2]) { _ in "" }
    print("n", n.title, n.attributedTitle.string, n.range, n.gridlinePositions)
}
