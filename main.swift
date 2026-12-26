import Foundation
import ObjectiveC
import SwiftData
@Model final class Owner { var name = ""; @Relationship(inverse: \Pet.owner) var pets: [Pet] = []; var friend: Friend?; init() {} }
@Model final class Pet { var owner: Owner?; init() {} }
@Model final class Friend { var title = ""; init() {} }
@Model final class Shop { #Index<Shop>([\.title], [\.title, \.size]); #Unique<Shop>([\.title]); var title = ""; var size = 0; init() {} }
struct Part: Codable { var x = 0.0; var y = 0.0 }
@Model final class WithPart { var part = Part(); init() {} }
@objc(ProbeUpper) final class Upper: ValueTransformer {}
@objc(ProbeLower) final class Lower: ValueTransformer {}
func bytes(_ object: AnyObject, _ offset: Int, _ count: Int) -> String {
	let base = Unmanaged.passUnretained(object).toOpaque()
	return (0..<count).map { String(format: "%02x", base.load(fromByteOffset: offset + $0, as: UInt8.self)) }.joined(separator: " ")
}
func json<T: Encodable>(_ v: T) -> String { let e = JSONEncoder(); e.outputFormatting = .sortedKeys; return (try? e.encode(v)).map { String(decoding: $0, as: UTF8.self) } ?? "encode failed" }
setvbuf(stdout, nil, _IONBF, 0)
let schema = Schema([Owner.self, Pet.self, Friend.self, Shop.self, WithPart.self])
for e in schema.entities.sorted(by: { $0.name < $1.name }) {
	print("P entity \(e.name) size \(class_getInstanceSize(type(of: e))) stored \(e.storedProperties.map { $0.name }) attributes \(e.attributes.map { $0.name }.sorted()) indices \(e.indices) unique \(e.uniquenessConstraints)")
	for r in e.relationships.sorted(by: { $0.name < $1.name }) { print("P relationship \(e.name).\(r.name) toOne \(r.isToOneRelationship) inverse \(r.inverseName ?? "nil") destination \(r.destination) tail \(bytes(r, 168, 8))") }
	for a in e.attributes.sorted(by: { $0.name < $1.name }) { print("P attribute \(e.name).\(a.name) class \(type(of: a) == Schema.Attribute.self ? "attribute" : "composite") size \(class_getInstanceSize(type(of: a))) word \(bytes(a, 120, 8))") }
}
let bare = Schema.Relationship(); print("P bare relationship tail \(bytes(bare, 168, 8))")
let one = Schema.Relationship(); one.valueType = Friend.self; print("P valueType to-one: \(one.isToOneRelationship) tail \(bytes(one, 168, 8))")
let many = Schema.Relationship(); many.valueType = [Pet].self; print("P valueType to-many: \(many.isToOneRelationship) tail \(bytes(many, 168, 8))")
print("P relationship option \(json(Schema.Relationship.Option.unique)) \(Schema.Relationship.Option.unique.debugDescription)")
let options: [(String, Schema.Attribute.Option)] = [("unique", .unique), ("externalStorage", .externalStorage), ("allowsCloudEncryption", .allowsCloudEncryption), ("preserveValueOnDeletion", .preserveValueOnDeletion), ("ephemeral", .ephemeral), ("spotlight", .spotlight), ("transformable name", .transformable(by: "ProbeUpper")), ("transformable type", .transformable(by: Upper.self))]
for (n, o) in options {
	let a = Schema.Attribute(o); let raw = withUnsafeBytes(of: o) { b in b.enumerated().filter { $0.element != 0 && ($0.offset == 0 || $0.offset >= 32) }.map { "\($0.offset)=\($0.element)" } }
	print("P option \(n) bytes \(raw) word \(bytes(a, 120, 8)) json \(json(o)) description \(o.debugDescription)")
	if let back = try? JSONDecoder().decode(Schema.Attribute.Option.self, from: Data(json(o).utf8)) { print("P   decoded equal \(back == o) json \(json(back))") } else { print("P   decode failed") }
}
print("P transformable equal: type-type \(Schema.Attribute.Option.transformable(by: Upper.self) == .transformable(by: Lower.self)) name-type \(Schema.Attribute.Option.transformable(by: "ProbeUpper") == .transformable(by: Upper.self))")
let index = Schema.Index<Shop>([\Shop.title]), rtree = Schema.Index<Shop>(.rtree([\Shop.size])), unique = Schema.Unique<Shop>([\Shop.title])
print("P index description \(index.debugDescription) rtree \(rtree.debugDescription) unique \(unique.debugDescription)")
let e = Schema.Entity("Kinds", properties: index, rtree, unique); print("P entity by hand indices \(e.indices) unique \(e.uniquenessConstraints)")
