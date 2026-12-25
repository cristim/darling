import Foundation
import UIKit
MainActor.assumeIsolated {
    var state = UIContentUnavailableConfigurationState(traitCollection: UITraitCollection()); state.searchText = "zebra"
    func p(_ n: String, _ c: UIContentUnavailableConfiguration) {
        let i = c.imageProperties, t = i.tintColor
        print("\(n): text=\(c.text.map { "'\($0)'" } ?? "nil") secondary=\(c.secondaryText.map { "'\($0)'" } ?? "nil")")
        print("  tint nil \(t == nil) label \(t == .label) secondary \(t == .secondaryLabel) tertiary \(t == .tertiaryLabel) corner \(i.cornerRadius) max \(i.maximumSize) invert \(i.accessibilityIgnoresInvertColors)")
        print("  symbol equal pointSize48 \(i.preferredSymbolConfiguration == UIImage.SymbolConfiguration(pointSize: 48)) \(i.preferredSymbolConfiguration.map { String(describing: $0).prefix(170) } ?? "nil")")
        for x in [c.textProperties, c.secondaryTextProperties] { print("  fit \(x.adjustsFontSizeToFitWidth) scale \(x.minimumScaleFactor) tighten \(x.allowsDefaultTighteningForTruncation) break \(x.lineBreakMode.rawValue) lines \(x.numberOfLines)") }
    }
    p("empty", .empty()); p("loading", .loading()); p("search", .search())
    p("loading updated without text", UIContentUnavailableConfiguration.loading().updated(for: UIContentUnavailableConfigurationState(traitCollection: UITraitCollection())))
    p("loading updated", UIContentUnavailableConfiguration.loading().updated(for: state))
    print("equal after update: \(UIContentUnavailableConfiguration.loading() == UIContentUnavailableConfiguration.loading().updated(for: state)) \(UIContentUnavailableConfiguration.search() == UIContentUnavailableConfiguration.search().updated(for: state))")
}
