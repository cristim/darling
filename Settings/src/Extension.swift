// SPDX-License-Identifier: GPL-3.0-only
// Copyright (C) 2026 Darling Developers

import Foundation
import SettingsShims

public class SettingsExtension: CustomStringConvertible {
    public enum SettingsAttributes: String {
        case urlSchemes
        case hasPersonalities
        case searchTermsFileName
        case providesSidebarItems
        case providesAvailabilityCheck
        case allowsXAppleSystemPreferencesURLScheme
    }

    public static var UIExtensionPointIdentifier: String { "com.apple.Settings.extension.ui" }

    // The members of _EXExtensionRepresenting are not known, so nothing can be read from the representation.
    public final let id: String = ""
    public final let name: String = ""
    public final let bundle: Bundle? = nil
    public final let icon: ISIcon = ISIcon()

    public init(_ representation: _EXExtensionRepresenting) {}

    public final func attribute<A>(forKey key: SettingsAttributes) -> A? { attribute(forKey: key.rawValue) }

    public final func attribute<A>(forKey key: String) -> A? {
        let attributes = bundle?.object(forInfoDictionaryKey: "EXAppExtensionAttributes") as? [String: Any]
        return attributes?[key] as? A
    }

    public var description: String { "\(name) (\(id))" }
}
