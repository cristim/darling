import SwiftUI
import AppIntents
#if canImport(UIKit)
import UIKit
#else
import AppKit
#endif
struct Q: EntityQuery { func entities(for identifiers: [String]) async throws -> [E] { [] } }
struct E: AppEntity {
    static var typeDisplayRepresentation: TypeDisplayRepresentation { "E" }
    static var defaultQuery: Q { Q() }
    let id: String
    var displayRepresentation: DisplayRepresentation { "E" }
}
struct Inner: View { @MainActor static var count = 0; var body: some View { Inner.count += 1; return Text("Some text").padding(7).background(Color.red) } }
@MainActor func png(_ v: some View) -> (CGSize, Data) {
    let r = ImageRenderer(content: v); r.scale = 1
    var size = CGSize.zero, data = Data()
    r.render { s, draw in
        size = s
        let c = CGContext(data: nil, width: Int(s.width), height: Int(s.height), bitsPerComponent: 8, bytesPerRow: 0, space: CGColorSpaceCreateDeviceRGB(), bitmapInfo: CGImageAlphaInfo.premultipliedLast.rawValue)!
        draw(c); data = c.makeImage()!.dataProvider!.data! as Data
    }
    return (size, data)
}
@main struct M { @MainActor static func main() {
    let plain = png(Inner()); print("plain \(plain.0) \(plain.1.count) body \(Inner.count)")
    let id = EntityIdentifier(for: E.self, identifier: "1")
    func same(_ n: String, _ v: some View) { let p = png(v); print("\(n): same size \(p.0 == plain.0) same picture \(p.1 == plain.1)") }
    same("identifier", Inner().appEntityIdentifier(id))
    same("nil", Inner().appEntityIdentifier(nil))
    same("nested", Inner().appEntityIdentifier(id).appEntityIdentifier(EntityIdentifier(for: E.self, identifier: "2")))
    same("selection", Inner().appEntityIdentifier(forSelectionType: String.self) { EntityIdentifier(for: E.self, identifier: $0) })
    let two = png(VStack(spacing: 3) { Text("a"); Text("bb") }), grouped = png(VStack(spacing: 3) { Group { Text("a"); Text("bb") }.appEntityIdentifier(id) })
    print("two children: same size \(two.0 == grouped.0) same picture \(two.1 == grouped.1)")
} }
