import MapKit
import SwiftUI
public struct Repeat<Content: MapContent>: MapContent, PrimitiveMapContent {
	public typealias Body = Never
	let count: Int, content: (Int) -> Content
	public init(_ count: Int, @MapContentBuilder content: @escaping (Int) -> Content) { self.count = count; self.content = content }
	func add(to list: inout MapContentList, _ traits: MapContentTraits) { for i in 0 ..< count { list.add(content(i), traits) } }
}
