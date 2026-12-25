// Copyright (C) 2026 Lubos Dolezel
//
// The Swift form of the content unavailable configuration, its state, its view and the view controller's property.
// Holds on macOS 26.7.3 (Mac Catalyst) too.
//
// Build (guest binary, against a configured build tree): swiftc with -F <SDK>/System/iOSSupport/System/Library/Frameworks
// -I <build>/swift-overlay-modules/<arch> and -I <build>/swift-overlay-modules/iOSSupport/<arch> (UIKit), linked with
// -framework UIKit.  Creates views, so it needs a display.

import Foundation
import UIKit

var failures = 0

func check(_ condition: Bool, _ what: String, _ line: Int = #line) {
    if !condition {
        print("FAIL line \(line): \(what)")
        failures += 1
    }
}

@MainActor func find<T: UIView>(_ type: T.Type, in view: UIView) -> [T] {
    return view.subviews.flatMap { ($0 as? T).map { [$0] } ?? find(type, in: $0) }
}

MainActor.assumeIsolated {
    var empty = UIContentUnavailableConfiguration.empty()
    check(empty == .empty() && empty.text == nil && empty.image == nil && empty.button.title == nil, "empty")
    check(empty.buttonProperties.isEnabled && empty.alignment == .center, "defaults")
    check(empty.directionalLayoutMargins.top == 16 && empty.directionalLayoutMargins.leading == 32, "margins")
    check([empty.imageToTextPadding, empty.textToSecondaryTextPadding, empty.textToButtonPadding,
           empty.buttonToSecondaryButtonPadding] == [15, 3, 20, 15], "paddings")
    check(empty.imageProperties.tintColor == .secondaryLabel && empty.textProperties.font.pointSize == 22, "tint and font")
    let loading = UIContentUnavailableConfiguration.loading()
    check(loading.text != nil && loading.imageToTextPadding == 8, "loading")
    let search = UIContentUnavailableConfiguration.search()
    check(search.image != nil && search.text != nil && search != empty, "search has an image and a text")

    // A value: changing a copy leaves the original alone.
    let original = empty
    empty.text = "Nothing here"
    empty.secondaryText = "Try again"
    empty.textProperties.numberOfLines = 2
    empty.imageProperties.maximumSize = CGSize(width: 30, height: 40)
    empty.imageToTextPadding = 33
    empty.directionalLayoutMargins.top = 7
    empty.button = .filled()
    empty.button.title = "Retry"
    empty.buttonProperties.role = .cancel
    empty.background.backgroundColor = .red
    check(original.text == nil && original.textProperties.numberOfLines != 2 && original != empty, "value semantics")

    // The search text of the state does not change the texts.
    var state = UIContentUnavailableConfigurationState(traitCollection: UITraitCollection(userInterfaceStyle: .dark))
    state.searchText = "zebra"
    state[UIConfigurationStateCustomKey("key")] = 5
    check(state.traitCollection.userInterfaceStyle == .dark && state[UIConfigurationStateCustomKey("key")] == AnyHashable(5), "state")
    check(search.updated(for: state) == search && empty.updated(for: state) == empty, "updated for a state")

    // Through the view, which keeps it in its Objective-C form.
    let view = UIContentUnavailableView(configuration: empty)
    let kept = view.configuration as? UIContentUnavailableConfiguration
    check(kept?.text == "Nothing here" && kept?.secondaryText == "Try again", "texts")
    check(kept?.textProperties.numberOfLines == 2 && kept?.imageToTextPadding == 33, "text properties and padding")
    check(kept?.imageProperties.maximumSize == CGSize(width: 30, height: 40), "image properties")
    check(kept?.directionalLayoutMargins.top == 7 && kept?.background.backgroundColor == .red, "margins and background")
    check(kept?.button.title == "Retry" && kept?.buttonProperties.role == .cancel, "button")
    check(empty.makeContentView() is UIContentUnavailableView, "content view")
    view.frame = CGRect(x: 0, y: 0, width: 400, height: 400)
    view.layoutIfNeeded()
    check(find(UIButton.self, in: view).contains { $0.titleLabel?.text == "Retry" }, "the button is shown")

    // Through the view controller, also for another kind of configuration.
    let controller = UIViewController()
    check(controller.contentUnavailableConfiguration == nil, "none at first")
    controller.contentUnavailableConfiguration = empty
    let set = controller.contentUnavailableConfiguration as? UIContentUnavailableConfiguration
    check(set?.text == "Nothing here" && set?.button.title == "Retry", "view controller")
    var list = UIListContentConfiguration.cell()
    list.text = "A list"
    controller.contentUnavailableConfiguration = list
    check((controller.contentUnavailableConfiguration as? UIListContentConfiguration)?.text == "A list", "list configuration")
    controller.contentUnavailableConfiguration = nil
    check(controller.contentUnavailableConfiguration == nil, "none again")
    check(controller.value(forKey: "contentUnavailableConfigurationState") != nil, "the view controller has a state")
}

print(failures == 0 ? "PASS" : "\(failures) checks failed")
exit(failures == 0 ? 0 : 1)
