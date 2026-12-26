import CoreGraphics
import Foundation
import PaperKit
import PencilKit
import UIKit
setvbuf(stdout, nil, _IONBF, 0)
func stroke(_ x: CGFloat, _ y: CGFloat, _ length: CGFloat = 100) -> PKStroke {
	let points = [0, 1, 2, 3].map { (i: CGFloat) -> PKStrokePoint in
		PKStrokePoint(location: CGPoint(x: x + i * length / 3, y: y), timeOffset: Double(i) * 0.1, size: CGSize(width: 10, height: 10), opacity: 1, force: 1, azimuth: 0, altitude: 1)
	}
	return PKStroke(ink: PKInk(.pen, color: .red), path: PKStrokePath(controlPoints: points, creationDate: Date(timeIntervalSinceReferenceDate: 0)))
}
let drawing = PKDrawing(strokes: [stroke(50, 50)])
let box = CGRect(x: 0, y: 0, width: 300, height: 200)
let c = PaperMarkupViewController(markup: PaperMarkup(bounds: box), supportedFeatureSet: .latest)
let t = MarkupToolbarViewController(supportedFeatureSet: .latest)
print("loaded", t.isViewLoaded, "touch", t.selectedIndirectPointerTouchMode, "delegate nil", t.delegate == nil)
t.delegate = c; print("delegate set", t.delegate === c)
print("set touch"); t.selectedIndirectPointerTouchMode = .drawing; print(t.selectedIndirectPointerTouchMode)
print("view", t.view.frame, "preferred", t.preferredContentSize)
print("latest equal", FeatureSet.latest == FeatureSet.latest)
