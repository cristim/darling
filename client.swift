import Accessibility
// Which entry point does a client bind when it delegates to, or inherits, these initialisers?
extension AXDataPoint { convenience init(half x: Double) { self.init(x: x / 2, label: "h") } }
extension AXChartDescriptor { convenience init(only x: AXDataAxisDescriptor) { self.init(title: "o", xAxis: x, series: []) } }
class Point: AXDataPoint {}
print(AXDataPoint(half: 3), AXChartDescriptor(only: AXCategoricalDataAxisDescriptor(title: "c", categoryOrder: [])), Point(x: 1))
