import Foundation
import SwiftData
import ObjectiveC

func layout<T>(_ type: T.Type) { print("P layout \(type) size \(MemoryLayout<T>.size) stride \(MemoryLayout<T>.stride) alignment \(MemoryLayout<T>.alignment)") }
layout(Schema.PropertyMetadata.self); layout(Schema.Attribute.Option.self); layout(Schema.Relationship.Option.self); layout(Schema.Relationship.DeleteRule.self); layout(Schema.Version.self); layout(PersistentIdentifier.self); layout(ModelConfiguration.self); layout((any SchemaProperty).self); layout(FetchDescriptor<Item>.self); layout(Schema.Index<Item>.Types<Item>.self)
for c in [Schema.self, Schema.Attribute.self, Schema.Relationship.self, Schema.Entity.self, Schema.Unique<Item>.self, Schema.Index<Item>.self, ModelContext.self, ModelContainer.self] as [AnyClass] { print("P class \(c) instance size \(class_getInstanceSize(c)) superclass \(class_getSuperclass(c).map { "\($0)" } ?? "none")") }
@Model final class Item { @Attribute(.unique) var name: String; var count: Int; init(name: String, count: Int) { self.name = name; self.count = count } }
for m in Item.schemaMetadata { print("P mirror \(Mirror(reflecting: m).children.map { "\($0.label ?? "?"): \(type(of: $0.value))" })") }
print("P array of \(Item.schemaMetadata.count): \(malloc_size(Unmanaged.passUnretained(Item.schemaMetadata as AnyObject).toOpaque()))")
