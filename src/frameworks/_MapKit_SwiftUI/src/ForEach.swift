// SPDX-License-Identifier: GPL-3.0-or-later

import MapKit
import SwiftUI

extension ForEach: MapContent where Content: MapContent {
	public typealias Body = Never
	public var body: Never { fatalError("This map content has no body") }
}

extension ForEach: PrimitiveMapContent where Content: MapContent {
	func add(to list: inout MapContentList, _ traits: MapContentTraits) {
		for element in data { list.add(content(element), traits) }
	}
}

extension ForEach where Content: MapContent {
	@MainActor public init(_ data: Data, id: KeyPath<Data.Element, ID>, @MapContentBuilder content: @escaping (Data.Element) -> Content) {
		self = .create(data, id: id, content: content)
	}
}

extension ForEach where ID == Data.Element.ID, Content: MapContent, Data.Element: Identifiable {
	@MainActor public init(_ data: Data, @MapContentBuilder content: @escaping (Data.Element) -> Content) {
		self = .create(data, id: \.id, content: content)
	}
}
