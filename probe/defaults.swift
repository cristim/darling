import CoreGraphics
import PaperKit
let options = RenderingOptions()
func f(_ m: PaperMarkup, _ c: CGContext) async { await m.draw(in: c, frame: .zero) }
