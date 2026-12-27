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
    var bytes = [UInt8](repeating: 0, count: width * height * 4)
    bytes.withUnsafeMutableBytes { buffer in
        let context = CGContext(data: buffer.baseAddress, width: width, height: height, bitsPerComponent: 8, bytesPerRow: width * 4,
                                space: CGColorSpaceCreateDeviceRGB(), bitmapInfo: CGImageAlphaInfo.premultipliedLast.rawValue)!
        hosting.layer!.render(in: context)
    }
    let picture = Picture(bytes: bytes)
    window.close()
    return picture
}

let red = Color(.sRGB, red: 1, green: 0, blue: 0)
let green = Color(.sRGB, red: 0, green: 1, blue: 0)
let blue = Color(.sRGB, red: 0, green: 0, blue: 1)

// Which way up the rendering is: a red square in the top left corner.
let marker = render(VStack(spacing: 0) { HStack(spacing: 0) { red.frame(width: 40, height: 40); Spacer() }; Spacer() })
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
let isR: (Int, Int, Int) -> Bool = { $0 > 180 && $1 < 100 && $2 < 100 }
func bare<V: View>(_ chart: V) -> some View { chart.chartXAxis(.hidden).chartYAxis(.hidden).chartLegend(.hidden) }
func one<C: ChartContent>(_ n: String, _ c: C) {
    let p = picture(bare(Chart { c }.chartYScale(domain: -10...10).chartXScale(domain: ["A"])))
    print("o", n, box(p, isR))
}
func o<C: ChartContent>(_ n: String, _ c: C) { one(n, c.foregroundStyle(red).offset(x: 0, yStart: -20, yEnd: 30)) }
o("value", BarMark(x: .value("n", "A"), y: .value("y", 5)))
o("negative", BarMark(x: .value("n", "A"), y: .value("y", -5)))
o("range", BarMark(x: .value("n", "A"), yStart: .value("y", 0), yEnd: .value("y", 5)))
o("reversed", BarMark(x: .value("n", "A"), yStart: .value("y", 5), yEnd: .value("y", 0)))
o("rect", RectangleMark(x: .value("n", "A"), yStart: .value("y", 0), yEnd: .value("y", 5)))
o("fixed", BarMark(x: .value("n", "A"), yStart: 40, yEnd: 160))
o("rule", RuleMark(x: .value("n", "A"), yStart: .value("y", 0), yEnd: .value("y", 5)))
o("rulefull", RuleMark(x: .value("n", "A")))
exit(0)
