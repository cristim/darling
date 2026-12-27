// Copyright (C) 2026 Lubos Dolezel
//
// This file is part of Darling. Darling is free software under the GNU General Public License, version 3 or later.
//
// The parts of the text formatting controller's Swift API that applications link. No formatting interface exists, so
// no change value ever reaches an application.

import Foundation

extension UITextFormattingViewController {
    public struct FormattingDescriptor {
        public var strikethroughPresent = false
        public var _blockquote = UITextFormattingViewControllerFormattingDescriptorAttributeState(rawValue: 0)!

        public init(attributes: [NSAttributedString.Key: Any]) {
            strikethroughPresent = ((attributes[.strikethroughStyle] as? Int) ?? 0) != 0
        }

        public init(string: NSAttributedString, range: NSRange) {
            var found = false
            string.enumerateAttribute(.strikethroughStyle, in: range, options: []) { value, _, _ in
                if ((value as? Int) ?? 0) != 0 { found = true }
            }
            strikethroughPresent = found
        }

        public func _bridgeToObjectiveC() -> UITextFormattingViewControllerFormattingDescriptor {
            let object = UITextFormattingViewControllerFormattingDescriptor()
            object.strikethroughPresent = strikethroughPresent
            return object
        }
    }

    public enum ChangeValue {
        // Not linked by applications: what a bridged value becomes.
        case undefined
        case bold(Bool)
        case italic(Bool)
        case underline(Bool)
        case strikethrough(Bool)
        case toggleBlockquote(Bool)
        case textList(UITextFormattingViewControllerTextList?)
        case textColor(UIColor)

        public static func _unconditionallyBridgeFromObjectiveC(_ value: UITextFormattingViewControllerChangeValue?) -> ChangeValue {
            return .undefined
        }
    }
}
