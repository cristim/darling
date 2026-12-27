import MapKit
import SwiftUI
// Stands in for ForEach, whose public initializers in Apple's SwiftUI do not take a MapContent.
public struct Repeat<Content: MapContent>: MapContent, PrimitiveMapContent {
	public typealias Body = Never
	let count: Int, content: (Int) -> Content
	public init(_ count: Int, @MapContentBuilder content: @escaping (Int) -> Content) { self.count = count; self.content = content }
	func add(to list: inout MapContentList, _ traits: MapContentTraits) { for i in 0 ..< count { list.add(content(i), traits) } }
}
