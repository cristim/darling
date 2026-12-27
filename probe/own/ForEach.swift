import MapKit
import SwiftUI
public struct Repeat<Content: MapContent>: MapContent, PrimitiveMapContent {
	public typealias Body = Never
	let count: Int, content: (Int) -> Content
	public init(_ count: Int, @MapContentBuilder content: @escaping (Int) -> Content) { self.count = count; self.content = content }
	func add(to list: inout MapContentList, _ traits: MapContentTraits) {
		for i in 0 ..< count { var t = traits; t.ids.append(AnyHashable(i)); t.setTag(i); list.add(content(i), t) }
	}
}
extension EnvironmentValues { func followAllValues() {} }
