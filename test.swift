import Foundation
import UIKit
func show(_ n: String, _ c: UIContentUnavailableConfiguration) {
    print("\(n): text=\(c.text ?? "nil") | attributed=\(c.attributedText?.string ?? "nil") | secondary=\(c.secondaryText ?? "nil") | secondaryAttributed=\(c.secondaryAttributedText?.string ?? "nil") image=\(c.image != nil)")
}
MainActor.assumeIsolated {
    let search = UIContentUnavailableConfiguration.search()
    show("search", search)
    for text in [nil, "", "zebra", " a b "] as [String?] {
        var state = UIContentUnavailableConfigurationState(traitCollection: UITraitCollection())
        state.searchText = text
        show("updated \(text ?? "nil")", search.updated(for: state))
        var own = search; own.text = "Own"; show("  own text", own.updated(for: state))
        own = search; own.secondaryText = "Own"; show("  own secondary", own.updated(for: state))
        show("  loading", UIContentUnavailableConfiguration.loading().updated(for: state))
        let view = UIContentUnavailableView(configuration: search.updated(for: state))
        view.frame = CGRect(x: 0, y: 0, width: 400, height: 400); view.layoutIfNeeded()
        func labels(_ v: UIView) -> [String] { return v.subviews.flatMap { (($0 as? UILabel)?.text).map { [$0] } ?? labels($0) } }
        print("  shown: \(labels(view))")
    }
    for (n, c) in [("empty", UIContentUnavailableConfiguration.empty()), ("loading", .loading()), ("search", search)] {
        print("\(n): font \(c.textProperties.font.pointSize) \(c.textProperties.font.fontName) secondary \(c.secondaryTextProperties.font.pointSize) color \(c.textProperties.color == .label) \(c.textProperties.color == .secondaryLabel) \(c.secondaryTextProperties.color == .secondaryLabel) margins \(c.directionalLayoutMargins) paddings \(c.imageToTextPadding) \(c.textToSecondaryTextPadding) \(c.textToButtonPadding) \(c.buttonToSecondaryButtonPadding) axes \(c.axesPreservingSuperviewLayoutMargins.rawValue) lines \(c.textProperties.numberOfLines) \(c.secondaryTextProperties.numberOfLines) break \(c.textProperties.lineBreakMode.rawValue) tint \(String(describing: c.imageProperties.tintColor)) symbol \(String(describing: c.imageProperties.preferredSymbolConfiguration))")
    }
}
