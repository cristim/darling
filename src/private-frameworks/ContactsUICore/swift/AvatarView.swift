// SPDX-License-Identifier: GPL-3.0-only
// Copyright (C) 2026 Darling Developers

import AppKit
import Contacts
import SwiftUI

/// Hears when the picture of a contact is there.
// GUESS: bound to classes, like a delegate. The symbols do not show it.
public protocol AvatarViewRenderingEventListener: AnyObject {
    func avatarViewDidFinishRendering()
}

/// The round picture of a contact: its photo, else its initials, else a symbol.
public struct AvatarView: View {
    private let picture: Picture
    private weak var listener: (any AvatarViewRenderingEventListener)?

    public init(contact: CNContact, listener: (any AvatarViewRenderingEventListener)?) {
        picture = Picture(contact)
        self.listener = listener
    }

    public var body: some View {
        GeometryReader { geometry in
            let side = min(geometry.size.width, geometry.size.height)
            ZStack {
                Circle().fill(Color.gray)
                switch picture {
                case .photo(let image):
                    Image(nsImage: image).resizable().scaledToFill().frame(width: side, height: side)
                case .initials(let text):
                    Text(verbatim: text).font(.system(size: side * 0.4)).foregroundColor(.white)
                case .symbol(let name):
                    Image(systemName: name).resizable().scaledToFit().foregroundColor(.white)
                        .frame(width: side * 0.5, height: side * 0.5)
                }
            }
            .frame(width: side, height: side)
            .clipShape(Circle())
            .frame(width: geometry.size.width, height: geometry.size.height)
        }
        .onAppear { [weak listener] in listener?.avatarViewDidFinishRendering() }
    }
}

/// What there is to show of a contact. Only fetched properties are read, because reading another one raises an exception.
enum Picture {
    case photo(NSImage)
    case initials(String)
    case symbol(String)

    init(_ contact: CNContact) {
        func text(_ key: String, _ value: KeyPath<CNContact, String>) -> String {
            contact.isKeyAvailable(key) ? contact[keyPath: value] : ""
        }
        func image(_ key: String, _ value: KeyPath<CNContact, Data?>) -> NSImage? {
            contact.isKeyAvailable(key) ? contact[keyPath: value].flatMap(NSImage.init(data:)) : nil
        }
        if let photo = image(CNContactThumbnailImageDataKey, \.thumbnailImageData)
            ?? image(CNContactImageDataKey, \.imageData) {
            self = .photo(photo)
            return
        }
        let organization = contact.isKeyAvailable(CNContactTypeKey) && contact.contactType == .organization
        let names = [text(CNContactGivenNameKey, \.givenName), text(CNContactFamilyNameKey, \.familyName)]
        let initials = organization ? "" : String(names.compactMap(\.first)).uppercased()
        self = initials.isEmpty ? .symbol(organization ? "building.2.fill" : "person.fill") : .initials(initials)
    }
}
