import CoreGraphics
import Foundation
import PaperKit
import PencilKit
import UIKit
func stroke(_ x: CGFloat, _ y: CGFloat, _ length: CGFloat = 100) -> PKStroke {
	let points = [0, 1, 2, 3].map { (i: CGFloat) -> PKStrokePoint in
		PKStrokePoint(location: CGPoint(x: x + i * length / 3, y: y), timeOffset: Double(i) * 0.1, size: CGSize(width: 10, height: 10), opacity: 1, force: 1, azimuth: 0, altitude: 1)
	}
	return PKStroke(ink: PKInk(.pen, color: .red), path: PKStrokePath(controlPoints: points, creationDate: Date(timeIntervalSinceReferenceDate: 0)))
}
let drawing = PKDrawing(strokes: [stroke(50, 50)])
let box = CGRect(x: 0, y: 0, width: 300, height: 200)
@MainActor final class Watcher: NSObject, @MainActor PaperMarkupViewController.Delegate {
	func paperMarkupViewControllerDidChangeMarkup(_ c: PaperMarkupViewController) { print("  delegate: markup") }
	func paperMarkupViewControllerDidChangeSelection(_ c: PaperMarkupViewController) { print("  delegate: selection") }
	func paperMarkupViewControllerDidBeginDrawing(_ c: PaperMarkupViewController) { print("  delegate: begin drawing") }
	func paperMarkupViewControllerDidChangeContentVisibleFrame(_ c: PaperMarkupViewController) { print("  delegate: visible frame", c.contentVisibleFrame) }
}
@MainActor func test() async {
var a = PaperMarkup(bounds: box); a.append(contentsOf: drawing)
let watcher = Watcher()
print("init nil"); let n = PaperMarkupViewController(markup: nil, supportedFeatureSet: .latest); print("markup nil", n.markup == nil)
print("init"); let c = PaperMarkupViewController(markup: a, supportedFeatureSet: .latest)
print("loaded", c.isViewLoaded, "markup equal", c.markup == a, "editable", c.isEditable, "touch", c.directTouchMode, "zoom", c.zoomRange, "content", c.contentView as Any)
c.delegate = watcher
print("view", c.view.frame, type(of: c.view!).description().isEmpty)
c.view.frame = CGRect(x: 0, y: 0, width: 600, height: 400); c.view.layoutIfNeeded()
print("visible", c.contentVisibleFrame)
print("set markup"); c.markup = PaperMarkup(bounds: box); print("append"); c.markup?.append(contentsOf: drawing); print("equal", c.markup == a)
print("set editable"); c.isEditable = false; print("set zoom"); c.zoomRange = 0.5...4; print(c.zoomRange)
print("set touch"); c.directTouchMode = .drawing; print(c.directTouchMode); c.directTouchMode = .selection; print(c.directTouchMode)
print("set visible"); c.setContentVisibleFrame(CGRect(x: 0, y: 0, width: 150, height: 100), animated: false); print(c.contentVisibleFrame)
let v = UIView(frame: box); print("set content"); c.contentView = v; print(c.contentView === v, v.superview != nil, v.frame)
print("set markup nil"); c.markup = nil; print(c.markup == nil)
try? await Task.sleep(nanoseconds: 1_000_000_000); print("done")
}
