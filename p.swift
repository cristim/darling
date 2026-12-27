import AppKit
import Charts
import SwiftUI

var failures = 0
func check(_ condition: Bool, _ label: String) {
    print(condition ? "ok:" : "FAIL:", label)
    if !condition { failures += 1 }
}
setvbuf(stdout, nil, _IONBF, 0)
let app = NSApplication.shared
app.setActivationPolicy(.regular)

func spin(_ seconds: Double) { RunLoop.main.run(until: Date(timeIntervalSinceNow: seconds)) }

let width = 300, height = 200

/// A rendering of a view, in coordinates whose origin is the top left corner.
struct Picture {
    var bytes: [UInt8]
    var flipped = false

    func color(_ x: Int, _ y: Int) -> (r: Int, g: Int, b: Int) {
        let row = flipped ? height - 1 - y : y
        let o = row * width * 4 + x * 4
        return (Int(bytes[o]), Int(bytes[o + 1]), Int(bytes[o + 2]))
    }
}

func render<V: View>(_ view: V) -> Picture {
    let hosting = NSHostingView(rootView: view.frame(width: CGFloat(width), height: CGFloat(height)).background(Color.white))
    let window = NSWindow(contentRect: NSRect(x: 100, y: 100, width: width, height: height), styleMask: [.titled], backing: .buffered, defer: false)
    window.isReleasedWhenClosed = false
    window.contentView = hosting
    window.makeKeyAndOrderFront(nil)
    spin(0.6)
    hosting.layoutSubtreeIfNeeded()
    let image = NSBitmapImageRep(bitmapDataPlanes: nil, pixelsWide: numericCast(width), pixelsHigh: numericCast(height), bitsPerSample: 8,
        samplesPerPixel: 4, hasAlpha: true, isPlanar: false, colorSpaceName: "NSDeviceRGBColorSpace", bytesPerRow: numericCast(width * 4), bitsPerPixel: 32)!
    hosting.layer!.render(in: NSGraphicsContext(bitmapImageRep: image)!.cgContext)
    let data = image.bitmapData()!
    let picture = Picture(bytes: Array(UnsafeBufferPointer(start: data, count: width * height * 4)))
    window.close()
    return picture
}

let red = Color(.sRGB, red: 1, green: 0, blue: 0)
let green = Color(.sRGB, red: 0, green: 1, blue: 0)
let blue = Color(.sRGB, red: 0, green: 0, blue: 1)

// Which way up the rendering is: a red square in the top left corner.
var flip = false
if marker.color(10, 10).g > 100 { flip = true }

func picture<V: View>(_ view: V) -> Picture {
    var p = render(view)
    p.flipped = flip
    return p
}

func box(_ p: Picture, _ t: (Int, Int, Int) -> Bool) -> [Int] {
    var a = [width, height, -1, -1]
    for y in 0..<height { for x in 0..<width { let c = p.color(x, y); if t(c.r, c.g, c.b) { a = [min(a[0], x), min(a[1], y), max(a[2], x), max(a[3], y)] } } }
    return a
}
let red = Color(.sRGB, red: 1, green: 0, blue: 0)
let blue = Color(.sRGB, red: 0, green: 0, blue: 1)
let isR: (Int, Int, Int) -> Bool = { $0 > 180 && $1 < 100 && $2 < 100 }
let isB: (Int, Int, Int) -> Bool = { $2 > 180 && $0 < 100 && $1 < 100 }
let ink: (Int, Int, Int) -> Bool = { $0 < 240 || $1 < 240 || $2 < 240 }
func bare<V: View>(_ chart: V) -> some View { chart.chartXAxis(.hidden).chartYAxis(.hidden).chartLegend(.hidden) }
func small<V: View>(_ v: V) -> some View { v.frame(width: 200, height: 100) }
func note() -> some View { blue.frame(width: 80, height: 30) }
func annot(_ r: AnnotationOverflowResolution?) -> Picture {
    let c = Chart {
        if let r { BarMark(x: .value("n", "A"), y: .value("y", 10)).foregroundStyle(red).annotation(position: .top, overflowResolution: r) { note() }
        } else { BarMark(x: .value("n", "A"), y: .value("y", 10)).foregroundStyle(red).annotation(position: .top) { note() } }
        BarMark(x: .value("n", "B"), y: .value("y", 1)).foregroundStyle(red)
        BarMark(x: .value("n", "C"), y: .value("y", 1)).foregroundStyle(red)
        BarMark(x: .value("n", "D"), y: .value("y", 1)).foregroundStyle(red)
        BarMark(x: .value("n", "E"), y: .value("y", 1)).foregroundStyle(red)
    }.chartYScale(domain: 0...10)
    return picture(small(bare(c)))
}
for (n, r) in [("none", AnnotationOverflowResolution?.none), ("auto", .automatic), ("disabled", .init(x: .disabled, y: .disabled)),
               ("fitplot", .init(x: .fit(to: .plot), y: .fit(to: .plot))), ("fitchart", .init(x: .fit(to: .chart), y: .fit(to: .chart))),
               ("fitauto", .init(x: .fit, y: .fit))] {
    let p = annot(r)
    print("annot", n, "blue", box(p, isB), "red", box(p, isR))
}
let grad = LinearGradient(colors: [red, blue], startPoint: .top, endPoint: .bottom)
func g<C: ChartContent>(_ n: String, _ content: C) {
    let p = picture(bare(Chart { content }.chartYScale(domain: 0...10).chartXScale(domain: 0...10)))
    let c = p.color(150, 110), d = p.color(150, 190)
    print("grad", n, c.r, c.b, d.r, d.b)
}
var half: RectangleMark { RectangleMark(xStart: .value("x", 0), xEnd: .value("x", 10), yStart: .value("y", 0), yEnd: .value("y", 5)) }
g("default", half.foregroundStyle(grad))
g("aligned", half.foregroundStyle(grad).alignsMarkStylesWithPlotArea())
g("false", half.foregroundStyle(grad).alignsMarkStylesWithPlotArea(false))
func pts() -> some ChartContent {
    ForEach([1, 4, 7, 9], id: \.self) { x in PointMark(x: .value("x", x), y: .value("y", 5)).symbolSize(100).foregroundStyle(x < 5 ? red : blue) }
}
func scroll<V: View>(_ n: String, _ v: V) {
    let p = picture(v)
    print("scroll", n, "red", box(p, isR), "blue", box(p, isB))
}
let base = bare(Chart { pts() }.chartXScale(domain: 0...10).chartYScale(domain: 0...10))
scroll("visibleonly", base.chartXVisibleDomain(length: 5))
scroll("axesonly", base.chartScrollableAxes(.horizontal))
scroll("both", base.chartScrollableAxes(.horizontal).chartXVisibleDomain(length: 5))
scroll("pos5", base.chartScrollableAxes(.horizontal).chartXVisibleDomain(length: 5).chartScrollPosition(x: .constant(5)))
scroll("pos3", base.chartScrollableAxes(.horizontal).chartXVisibleDomain(length: 5).chartScrollPosition(x: .constant(3)))
scroll("pos9", base.chartScrollableAxes(.horizontal).chartXVisibleDomain(length: 5).chartScrollPosition(x: .constant(9)))
func dom<V: View>(_ n: String, _ v: V, _ f: @escaping (ChartProxy) -> String) {
    var s = ""
    _ = picture(v.chartOverlay { proxy in Color.clear.onAppear { s = f(proxy) } })
    print("domain", n, s)
}
dom("number", Chart { BarMark(x: .value("x", "a"), y: .value("y", 7)) }) { "\($0.yDomain(dataType: Double.self))" }
dom("set", Chart { BarMark(x: .value("x", "a"), y: .value("y", 7)) }.chartYScale(domain: 2...20)) { "\($0.yDomain(dataType: Int.self))" }
dom("cat", Chart { BarMark(x: .value("x", 3), y: .value("y", "k")); BarMark(x: .value("x", 3), y: .value("y", "m")) }) { "\($0.yDomain(dataType: String.self).count)" }
var bar: BarMark { BarMark(x: .value("n", "A"), y: .value("y", 5)) }
func one<C: ChartContent>(_ n: String, _ c: C) {
    let p = picture(bare(Chart { c }.chartYScale(domain: 0...10).chartXScale(domain: ["A"])))
    print("mark", n, "red", box(p, isR), "ink", box(p, ink), "mid", p.color(150, 150))
}
one("plain", bar.foregroundStyle(red))
one("offset", bar.foregroundStyle(red).offset(x: 10, yStart: -20, yEnd: 30))
one("mask", bar.foregroundStyle(red).mask { RectangleMark(xStart: .value("n", "A"), xEnd: .value("n", "A"), yStart: .value("y", 0), yEnd: .value("y", 2)) })
one("maskrule", bar.foregroundStyle(red).mask { RectangleMark(yStart: .value("y", 0), yEnd: .value("y", 2)) })
one("shadow", bar.foregroundStyle(red).shadow(color: .black, radius: 0, x: 20, y: 0))
one("blend", bar.foregroundStyle(red).blendMode(.difference))
func frames<V: View>(_ n: String, _ v: V) {
    var f = CGRect.zero
    let p = picture(v.chartOverlay { proxy in
        GeometryReader { g -> Color in if let a = proxy.plotFrame { f = g[a] }; return Color.clear } })
    print("axis", n, Int(f.minX), Int(f.minY), Int(f.width), Int(f.height), "ink", box(p, ink))
}
let ax = Chart { BarMark(x: .value("n", "A"), y: .value("y", 5)).foregroundStyle(red) }
frames("plain", ax)
frames("xclear", ax.chartXAxisStyle { $0.opacity(0) })
frames("xtall", ax.chartXAxisStyle { $0.frame(height: 50) })
frames("yclear", ax.chartYAxisStyle { $0.opacity(0) })
frames("ywide", ax.chartYAxisStyle { $0.frame(width: 80) })
exit(0)
