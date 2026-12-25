import Foundation
import UIKit
MainActor.assumeIsolated {
    let action = UIAction(title: "Go", image: nil, identifier: UIAction.Identifier("a")) { _ in }
    let same = UIAction(title: "Go", image: nil, identifier: UIAction.Identifier("a")) { _ in }
    let other = UIAction(title: "Other", image: nil, identifier: UIAction.Identifier("a")) { _ in }
    let copy = action.copy() as! UIAction
    print("action: copy same object \(copy === action) equal \(copy == action) hash \(copy.hash == action.hash); same id and title \(same == action); same id other title \(other == action)")
    var c = UIContentUnavailableConfiguration.empty()
    c.buttonProperties.primaryAction = action
    c.background.cornerRadius = 9; c.background.strokeWidth = 3; c.background.strokeColor = .green; c.background.strokeOutset = 2; c.background.visualEffect = UIBlurEffect(style: .regular)
    c.button = .filled(); c.button.title = "Go"; c.button.cornerStyle = .capsule; c.button.buttonSize = .large; c.button.imagePadding = 4; c.button.background.backgroundColor = .red
    let view = UIContentUnavailableView(configuration: c)
    let back = view.configuration as! UIContentUnavailableConfiguration
    print("round trip equal \(back == c) action same object \(back.buttonProperties.primaryAction === action) background equal \(back.background == c.background) button equal \(back.button == c.button)")
    let e = UIContentUnavailableConfiguration.empty()
    print("empty background == clear \(e.background == .clear()) color \(String(describing: e.background.backgroundColor)) clear color \(String(describing: UIBackgroundConfiguration.clear().backgroundColor))")
    print("kinds: loading as empty equal \({ var l = UIContentUnavailableConfiguration.loading(); let e = UIContentUnavailableConfiguration.empty(); l.text = nil; l.textProperties = e.textProperties; l.imageProperties = e.imageProperties; l.imageToTextPadding = e.imageToTextPadding; return l == e }())")
    print("empty button == plain \(e.button == .plain()) == borderless \(e.button == .borderless()); secondary == plain \(e.secondaryButton == .plain()) == borderless \(e.secondaryButton == .borderless())")
    print("Reflectable \((c as Any) is CustomReflectable) describable \((c as Any) is CustomStringConvertible) debug \((c as Any) is CustomDebugStringConvertible); state \((UIContentUnavailableConfigurationState(traitCollection: UITraitCollection()) as Any) is CustomStringConvertible)")
}
