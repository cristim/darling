import Foundation
import UIKit
setvbuf(stdout, nil, _IONBF, 0)
var log: [String] = []
func show(_ what: String) { print(what, log.isEmpty ? "-" : log.joined(separator: " ")); log = [] }

struct Mark: UIViewInvalidating {
    let name: String
    func invalidate(view: UIView) { log.append(name + "(" + String((view as! Probe).marked) + ")") }
}

class Probe: UIView {
    @Invalidating(.display) var display = 0
    @Invalidating(.layout) var layout = 0
    @Invalidating(.constraints) var constraintsValue = 0
    @Invalidating(.intrinsicContentSize) var size = 0
    @Invalidating(.configuration) var configuration = 0
    @Invalidating(.display, .layout, .constraints, .intrinsicContentSize) var all = 0
    @Invalidating(Mark(name: "a"), Mark(name: "b"), Mark(name: "c")) var marked = 0
    override func setNeedsDisplay() { log.append("display"); super.setNeedsDisplay() }
    override func setNeedsDisplay(_ r: CGRect) { log.append("displayRect"); super.setNeedsDisplay(r) }
    override func setNeedsLayout() { log.append("layout"); super.setNeedsLayout() }
    override func setNeedsUpdateConstraints() { log.append("constraints"); super.setNeedsUpdateConstraints() }
    override func invalidateIntrinsicContentSize() { log.append("intrinsic"); super.invalidateIntrinsicContentSize() }
}
@available(iOS 26.0, *) class PropertiesProbe: UIView {
    @Invalidating(.properties) var value = 0
    override func setNeedsUpdateProperties() { log.append("properties"); super.setNeedsUpdateProperties() }
}
class Cell: UICollectionViewCell {
    @Invalidating(.configuration) var value = 0
    override func setNeedsUpdateConfiguration() { log.append("configuration"); super.setNeedsUpdateConfiguration() }
}
class Row: UITableViewCell {
    @Invalidating(.configuration) var value = 0
    override func setNeedsUpdateConfiguration() { log.append("configuration"); super.setNeedsUpdateConfiguration() }
}
class Header: UITableViewHeaderFooterView {
    @Invalidating(.configuration) var value = 0
    override func setNeedsUpdateConfiguration() { log.append("configuration"); super.setNeedsUpdateConfiguration() }
}
class Button: UIButton {
    @Invalidating(.configuration) var value = 0
    override func setNeedsUpdateConfiguration() { log.append("configuration"); super.setNeedsUpdateConfiguration() }
}
class Controller: UIViewController {
    @ViewLoading var label: UILabel
    @ViewLoading var number: Int = 7
    var fill = true
    override func loadView() { log.append("loadView"); view = UIView() }
    override func viewDidLoad() { log.append("didLoad"); super.viewDidLoad(); if fill { label = UILabel(); label.text = "set" } }
}
let step = CommandLine.arguments[1]
if step == "view" {
    let v = Probe(frame: CGRect(x: 0, y: 0, width: 10, height: 10)); log = []
    _ = v.display; show("read")
    v.display = 0; show("same value"); v.display = 1; show("display"); v.display += 1; show("display +=")
    v.layout = 1; show("layout"); v.constraintsValue = 1; show("constraints"); v.size = 1; show("size"); v.configuration = 1; show("configuration on UIView")
    v.all = 1; show("all"); v.marked = 5; show("marked"); v.marked = 5; show("marked same")
    if #available(iOS 26.0, *) { let p = PropertiesProbe(); log = []; p.value = 1; show("properties") }
} else if step == "config" {
    let c = Cell(frame: .zero); log = []; c.value = 1; show("cell")
    let r = Row(style: .default, reuseIdentifier: nil); log = []; r.value = 1; show("row")
    let h = Header(reuseIdentifier: nil); log = []; h.value = 1; show("header")
    let b = Button(frame: .zero); log = []; b.value = 1; show("button")
} else if step == "loading" {
    let a = Controller(); print(a.label.text ?? "nil"); show("read label"); _ = a.label; show("read again")
    let b = Controller(); b.label = UILabel(); print("loaded", b.isViewLoaded); show("write label"); print(b.label.text ?? "nil"); show("then read")
    let c = Controller(); print(c.number, c.isViewLoaded); show("read number")
    let d = Controller(); d.number = 9; print(d.isViewLoaded, d.number); show("write number")
} else if step == "unset" { let e = Controller(); e.fill = false; print(e.label)
} else {
    print("transition", UIViewController.Transition.crossDissolve)
    for (n, p) in [("top", UIPointerAccessory.Position.top), ("topRight", .topRight), ("right", .right), ("bottomRight", .bottomRight), ("bottom", .bottom), ("bottomLeft", .bottomLeft), ("left", .left), ("topLeft", .topLeft)] { print(n, p.offset, p.angle) }
    print("default", UIPointerAccessory.Position.defaultOffset)
    let c = UIImageReader.Configuration(); print("reader", c.prefersHighDynamicRange, c.preparesImagesForDisplay, c.preferredThumbnailSize, c.pixelsPerInch)
    let s = UICellConfigurationState(traitCollection: UITraitCollection()); print(s.description.prefix(200)); print(s.debugDescription.prefix(200))
}
