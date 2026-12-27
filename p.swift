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
        samplesPerPixel: 4, hasAlpha: true, isPlanar: false, colorSpaceName: .init("NSDeviceRGBColorSpace"), bytesPerRow: numericCast(width * 4), bitsPerPixel: 32)!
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
    let p = picture(bare(Chart { c }.chartYScale(domain: 0...10).chartXScale(domain: 0...10)))
    print("m", n, box(p, isR), p.color(95, 110).g, p.color(150, 150).g, p.color(210, 150).g, p.color(30, 110).g)
}
func rect(_ a: Int, _ b: Int) -> RectangleMark { RectangleMark(xStart: .value("x", a), xEnd: .value("x", b), yStart: .value("y", 0), yEnd: .value("y", 5)) }
one("clip1", rect(0, 10).foregroundStyle(red).clipShape(Circle()))
one("clip2", ForEach([0, 5], id: \.self) { rect($0, $0 + 5).foregroundStyle(red).clipShape(Circle()) })
one("clipbar", BarMark(x: .value("x", 5), y: .value("y", 5), width: .fixed(100)).foregroundStyle(red).clipShape(Capsule(), style: FillStyle()))
one("eachopacity", ForEach([0, 3], id: \.self) { rect($0, $0 + 7).foregroundStyle(red).opacity(0.5) })
one("layer", ForEach([0, 3], id: \.self) { rect($0, $0 + 7).foregroundStyle(red) }.compositingLayer { $0.opacity(0.5) })
one("layershift", rect(0, 4).foregroundStyle(red).compositingLayer { $0.offset(x: 90) })
exit(0)
