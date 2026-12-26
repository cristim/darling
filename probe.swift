import Foundation
import SwiftData
import ObjectiveC

@Model final class Item { @Attribute(.unique) var name: String; var count: Int; init(name: String, count: Int) { self.name = name; self.count = count } }
for c in [Schema.self, Schema.Attribute.self, Schema.Relationship.self, Schema.Entity.self, Schema.Unique<Item>.self, Schema.Index<Item>.self] as [AnyClass] {
	print("P class \(c) size \(class_getInstanceSize(c))"); var n: UInt32 = 0
	if let list = class_copyIvarList(c, &n) { for i in 0..<Int(n) { print("P   \(ivar_getOffset(list[i])) \(ivar_getName(list[i]).map { String(cString: $0) } ?? "?")") } }
}
func bytes<T>(_ v: T) -> String { withUnsafeBytes(of: v) { $0.map { String(format: "%02x", $0) }.joined() } }
let options: [(String, Schema.Attribute.Option)] = [("unique", .unique), ("externalStorage", .externalStorage), ("allowsCloudEncryption", .allowsCloudEncryption), ("preserveValueOnDeletion", .preserveValueOnDeletion), ("ephemeral", .ephemeral), ("spotlight", .spotlight), ("transformable", .transformable(by: "Name"))]
for (n, o) in options { print("P option \(n) \(bytes(o)) mirror \(Mirror(reflecting: o).children.map { "\($0.label ?? "?"): \(type(of: $0.value)) = \($0.value)" })") }
print("P relationship option \(bytes(Schema.Relationship.Option.unique)) mirror \(Mirror(reflecting: Schema.Relationship.Option.unique).children.map { "\($0.label ?? "?"): \(type(of: $0.value))" })")
let a = Schema.Attribute(.unique, originalName: "o", hashModifier: "h"); print("P attribute mirror \(Mirror(reflecting: a).children.map { "\($0.label ?? "?"): \(type(of: $0.value))" })")
let r = Schema.Relationship(); print("P relationship mirror \(Mirror(reflecting: r).children.map { "\($0.label ?? "?"): \(type(of: $0.value))" })")
