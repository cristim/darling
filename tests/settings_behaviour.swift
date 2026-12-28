// SPDX-License-Identifier: GPL-3.0-only
// Copyright (C) 2026 Darling Developers
//
// The values of the private Settings API keep what they are given. The same source runs on macOS.

import AppKit
import CoreServices
import Foundation
import Settings

var failures = 0
func check(_ condition: Bool, _ what: String) {
    print(condition ? "PASS" : "FAIL", what)
    if !condition { failures += 1 }
}
setbuf(stdout, nil)

let plain = SidebarItem(name: "n", subtext: "s", uuid: "u")
check(plain.name == "n" && plain.subtext == "s" && plain.uuid == "u", "item keeps name, subtext and uuid")
check(plain.iconUTTypeIdentifier == nil, "item without a type")
check(plain.image == nil, "item without an image")
check(plain.icon == nil, "item without an icon")
check(plain.badgeCount == nil, "no badge")
check(plain.tooltip == nil, "no tooltip")
check(!plain.flexibleWidth, "fixed width")

let typed = SidebarItem(name: "n", subtext: nil, uuid: "u", iconUTTypeIdentifier: "public.folder")
check(typed.iconUTTypeIdentifier == "public.folder" && typed.subtext == nil, "item keeps the type")
check(typed.image == nil, "a type gives no image")
check(typed.icon == nil, "a type gives no icon")

let picture = NSImage(size: NSSize(width: 4, height: 4))
let pictured = SidebarItem(name: "n", subtext: nil, uuid: "u", image: picture, withFlexibleWidth: true)
check(pictured.image === picture, "item keeps the image")
check(pictured.icon != nil, "an image gives an icon")
check(pictured.flexibleWidth, "flexible width")

let found = SettingsSearchItem(title: "t", localization: "en", searchAnchor: "a", keywords: ["k"])
check(found.title == ["en": "t"], "title by localization")
check(found.anchor == "a", "anchor")
check(found.keywords == [["en": "k"]], "keywords by localization")
found.setLocalized(title: "T", forLocalization: "de")
check(found.title == ["en": "t", "de": "T"], "a second title")
found.setLocalized(keyword: "K", atIndex: 0, forLocalization: "de")
check(found.keywords == [["en": "k", "de": "K"]], "a second keyword")
let bare = SettingsSearchItem(title: "t", localization: "en", searchAnchor: "a", keywords: nil)
check(bare.keywords == nil, "no keywords")
if CommandLine.arguments.contains("beyond") {
    found.setLocalized(keyword: "x", atIndex: 5, forLocalization: "de")
    print("beyond: count", found.keywords?.count ?? -1, "unchanged", found.keywords == [["en": "k", "de": "K"]],
          "appended", found.keywords?.last == ["de": "x"], "last count", found.keywords?.last?.count ?? -1)
    bare.setLocalized(keyword: "x", atIndex: 0, forLocalization: "de")
    print("bare: count", bare.keywords?.count ?? -1, "is the keyword", bare.keywords == [["de": "x"]])
    let next = SettingsSearchItem(title: "t", localization: "en", searchAnchor: "a", keywords: ["k"])
    next.setLocalized(keyword: "x", atIndex: 1, forLocalization: "de")
    print("beyond: at count: count", next.keywords?.count ?? -1, "appended", next.keywords?.last == ["de": "x"])
    exit(0)
}

var source = AEDesc()
var text = Array("settings".utf8)
check(AECreateDesc(DescType(0x54455854), &text, text.count, &source) == 0, "made a descriptor")
if let kept = AEDescCodable(&source) {
    let copy = kept.asDescPtr
    AEDisposeDesc(&source)
    var back = [UInt8](repeating: 0, count: 16)
    let size = AEGetDescDataSize(copy)
    let read = AEGetDescData(copy, &back, back.count)
    check(copy.pointee.descriptorType == DescType(0x54455854), "the copy has the type")
    check(read == 0 && size == text.count && Array(back.prefix(text.count)) == text, "the copy has the data")
    check(kept.asDescPtr == copy, "the pointer stays")
    let archived = try? NSKeyedArchiver.archivedData(withRootObject: kept, requiringSecureCoding: true)
    check(archived != nil, "archived")
    let again = archived.flatMap {
        try? NSKeyedUnarchiver.unarchivedObject(ofClasses: [AEDescCodable.self], from: $0) as? AEDescCodable
    }
    check(again != nil, "unarchived")
    if let again {
        var reread = [UInt8](repeating: 0, count: 16)
        check(again.asDescPtr.pointee.descriptorType == DescType(0x54455854)
              && AEGetDescData(again.asDescPtr, &reread, reread.count) == 0 && reread == back, "the archive keeps the data")
    }
} else {
    check(false, "copied the descriptor")
}

print("step parameters")
_ = InitializationParameters(itemIdentifier: "i", anchor: "a", navigationPath: nil, contentWidth: 100, role: "r")
print("step parameters nil")
_ = InitializationParameters(itemIdentifier: nil, anchor: nil, navigationPath: nil, contentWidth: nil, role: nil)
print("step log")
check(Log.shared === Log.shared, "one log")
print("step notice")
Log.shared.notice("behaviour test", function: #function, file: #file, line: #line)
check(SettingsExtension.UIExtensionPointIdentifier == "com.apple.Settings.extension.ui", "extension point identifier")
if !SettingsExtension.UIExtensionPointIdentifier.contains(" ") {
    print("identifier", SettingsExtension.UIExtensionPointIdentifier)
}

print("step host")
MainActor.assumeIsolated {
    let host = SettingsExtensionHostViewController.shared
    check(host === SettingsExtensionHostViewController.shared, "one host controller")
    _ = SettingsExtensionHostView(controller: host)
    _ = SettingsExtensionHostView()
}

print(failures == 0 ? "PASS all" : "FAIL \(failures)")
exit(failures == 0 ? 0 : 1)
