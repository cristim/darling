import AppKit
import AppStoreKit

let which = CommandLine.arguments.count > 1 ? CommandLine.arguments[1] : "plain"
switch which {
case "plain":
    let phase = BootstrapPhase.onboarding
    print("SY plain struct \(MemoryLayout<AdamId>.size > 0) enum \(MemoryLayout.size(ofValue: phase)) class \(NSStringFromClass(ArtworkView.self))")
case "static":
    _ = Artwork.URLTemplate.resourceScheme
case "init":
    _ = AdamId(value: "1")
case "classfunc":
    _ = ButtonView.makeRoundedButton()
case "witness":
    _ = Shelf.PresentationHints(rawValue: 1)
default:
    exit(2)
}
