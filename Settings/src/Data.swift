// SPDX-License-Identifier: GPL-3.0-only
// Copyright (C) 2026 Darling Developers
//
// The values of the private Settings API, from the names that applications import. No name creates a SidebarSection,
// NavigationToken, SettingsNavigationPath or TitlebarConfiguration: they come from the host of a settings pane, which
// Darling does not have, so nothing here creates one.

import AppKit
import CoreServices
import Foundation
import SwiftUI
import os

public class SidebarItem {
    public final let name: String?
    public final let subtext: String?
    public final let uuid: String
    public final let iconUTTypeIdentifier: String?
    public var image: NSImage? { storedImage }
    public var icon: SwiftUI.Image? { storedImage.map { SwiftUI.Image(nsImage: $0) } }
    public var badgeCount: Int? { nil }
    public var tooltip: String? { nil }
    public var flexibleWidth: Bool { storedFlexibleWidth }

    private final let storedImage: NSImage?
    private final let storedFlexibleWidth: Bool

    public init(name: String, subtext: String?, uuid: String, iconUTTypeIdentifier: String) {
        self.name = name
        self.subtext = subtext
        self.uuid = uuid
        self.iconUTTypeIdentifier = iconUTTypeIdentifier
        storedImage = nil
        storedFlexibleWidth = false
    }

    public init(name: String, subtext: String?, uuid: String) {
        self.name = name
        self.subtext = subtext
        self.uuid = uuid
        iconUTTypeIdentifier = nil
        storedImage = nil
        storedFlexibleWidth = false
    }

    public convenience init(name: String, subtext: String?, uuid: String, image: NSImage,
                            withFlexibleWidth: Bool) {
        self.init(name: name, subtext: subtext, uuid: uuid, image: image, flexible: withFlexibleWidth)
    }

    private init(name: String, subtext: String?, uuid: String, image: NSImage, flexible: Bool) {
        self.name = name
        self.subtext = subtext
        self.uuid = uuid
        iconUTTypeIdentifier = nil
        storedImage = image
        storedFlexibleWidth = flexible
    }
}

public class SidebarSection {
    public final let label: String? = nil
    public var content: [SidebarItem] { [] }
}

public final class SettingsNavigationPath {}

public class NavigationToken {
    public final let title: String? = nil
    public final let iconUTType: String? = nil
    public final let iconData: NSData? = nil
    public final let navigationPath: SettingsNavigationPath? = nil
    public final let isRoot: Bool = false
    public final let hasPushedContent: Bool = false

    // GUESS: tokens are equal only if they are the same token; what Apple compares is unknown.
    public func isEqualToTokenPath(_ other: NavigationToken) -> Bool { self === other }
}

public class TitlebarConfiguration {
    public var title: String? { nil }
    public var subtitle: String? { nil }
    public var imageLabels: [String]? { nil }
    public var imageSymbols: [String]? { nil }
}

public class SettingsSearchItem {
    public final private(set) var title: [String: String]
    public final let anchor: String?
    public final private(set) var keywords: [[String: String]]?

    public init(title: String, localization: String, searchAnchor: String, keywords: [String]?) {
        self.title = [localization: title]
        anchor = searchAnchor
        self.keywords = keywords?.map { [localization: $0] }
    }

    public final func setLocalized(title: String, forLocalization: String) {
        self.title[forLocalization] = title
    }

    // GUESS: an index without a keyword changes nothing.
    public final func setLocalized(keyword: String, atIndex: Int, forLocalization: String) {
        if keywords?.indices.contains(atIndex) == true { keywords?[atIndex][forLocalization] = keyword }
    }
}

// What a pane asks the host to open. No name reads the values back.
public class InitializationParameters {
    private let itemIdentifier: String?
    private let anchor: String?
    private let navigationPath: NavigationToken?
    private let contentWidth: CGFloat?
    private let role: String?

    public init(itemIdentifier: String?, anchor: String?, navigationPath: NavigationToken?, contentWidth: CGFloat?,
                role: String?) {
        self.itemIdentifier = itemIdentifier
        self.anchor = anchor
        self.navigationPath = navigationPath
        self.contentWidth = contentWidth
        self.role = role
    }
}

public class AEDescCodable {
    private let descriptor = UnsafeMutablePointer<AEDesc>.allocate(capacity: 1)

    public var asDescPtr: UnsafePointer<AEDesc> { UnsafePointer(descriptor) }

    public init?(_ source: UnsafePointer<AEDesc>) {
        descriptor.initialize(to: AEDesc())
        if AEDuplicateDesc(source, descriptor) != noErr { return nil }
    }

    deinit {
        AEDisposeDesc(descriptor)
        descriptor.deallocate()
    }
}

public enum AvailabilityType {
    case available
    case unavailable

    public var description: String {
        switch self {
        case .available: return "available"
        case .unavailable: return "unavailable"
        }
    }
}

public class Log {
    public static let shared = Log()

    public func notice(_ message: String, function: StaticString = #function, file: StaticString = #file,
                       line: Int = #line) {
        os_log("%{public}s:%ld %s", type: .default, "\(function)", line, message)
    }
}
