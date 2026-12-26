import Foundation
import SwiftData
import ObjectiveC

@Model final class Item { var name: String; init(name: String) { self.name = name } }
enum V1: VersionedSchema { static var versionIdentifier: Schema.Version { .init(1, 2, 3) }; static var models: [any PersistentModel.Type] { [Item.self] } }
enum Plan: SchemaMigrationPlan { static var schemas: [any VersionedSchema.Type] { [V1.self] }; static var stages: [MigrationStage] { [] } }

func layout<T>(_ type: T.Type) { print("P layout \(String(reflecting: type)) size \(MemoryLayout<T>.size) stride \(MemoryLayout<T>.stride) alignment \(MemoryLayout<T>.alignment)") }
func fields<T>(_ name: String, _ v: T) {
	print("P fields \(name) : \(String(reflecting: T.self))")
	for c in Mirror(reflecting: v).children { print("P   \(c.label ?? "?"): \(String(reflecting: type(of: c.value))) size \(_size(c.value))") }
}
func _size(_ v: Any) -> Int { func s<U>(_ u: U) -> Int { MemoryLayout<U>.size }; return _openExistential(v, do: s) }
func words<T>(_ name: String, _ v: T) {
	withUnsafeBytes(of: v) { b in
		for i in stride(from: 0, to: b.count, by: 8) { let e = min(i + 8, b.count); print("P   \(name)+\(i) \(b[i..<e].map { String(format: "%02x", $0) }.joined())") }
	}
}
func offset<V>(_ label: String, _ p: PartialKeyPath<ModelConfiguration>, _: V.Type) { print("P   offset \(label) \(MemoryLayout<ModelConfiguration>.offset(of: p).map(String.init) ?? "nil") size \(MemoryLayout<V>.size)") }

layout(ModelConfiguration.self); layout(ModelConfiguration.GroupContainer.self); layout(ModelConfiguration.CloudKitDatabase.self)
layout(MigrationStage.self); layout(Schema.Version.self); layout(FetchDescriptor<Item>.self); layout(SwiftDataError.self)
layout(ModelConfiguration?.self); layout(PersistentIdentifier.self)
offset("name", \.name, String.self); offset("url", \.url, URL.self); offset("schema", \.schema, Schema?.self)
offset("allowsSave", \.allowsSave, Bool.self); offset("isStoredInMemoryOnly", \.isStoredInMemoryOnly, Bool.self)
offset("groupContainer", \.groupContainer, ModelConfiguration.GroupContainer.self); offset("groupAppContainerIdentifier", \.groupAppContainerIdentifier, String?.self)
offset("cloudKitDatabase", \.cloudKitDatabase, ModelConfiguration.CloudKitDatabase.self); offset("cloudKitContainerIdentifier", \.cloudKitContainerIdentifier, String?.self)

let memory = ModelConfiguration("ConfigurationName", schema: Schema([Item.self]), isStoredInMemoryOnly: true, allowsSave: true, groupContainer: .none, cloudKitDatabase: .none)
let file = ModelConfiguration("ConfigurationName", schema: nil, url: URL(fileURLWithPath: "/tmp/probe.store"), allowsSave: false, cloudKitDatabase: .private("iCloud.example"))
fields("ModelConfiguration", memory); words("memory", memory); words("file", file)
for (n, g) in [("automatic", ModelConfiguration.GroupContainer.automatic), ("none", .none), ("identifier", .identifier("group.example.name.long"))] { fields("GroupContainer.\(n)", g); words(n, g) }
for (n, c) in [("automatic", ModelConfiguration.CloudKitDatabase.automatic), ("none", .none), ("private", .private("iCloud.example.name.long"))] { fields("CloudKitDatabase.\(n)", c); words(n, c) }
fields("FetchDescriptor", FetchDescriptor<Item>())
for (n, s) in [("lightweight", MigrationStage.lightweight(fromVersion: V1.self, toVersion: V1.self)), ("custom", .custom(fromVersion: V1.self, toVersion: V1.self, willMigrate: nil, didMigrate: nil))] { fields("MigrationStage.\(n)", s); words(n, s) }
for c in [Schema.self, Schema.Entity.self, Schema.Attribute.self, Schema.Relationship.self, Schema.CompositeAttribute.self, ModelContainer.self, ModelContext.self] as [AnyClass] {
	print("P class \(c) size \(class_getInstanceSize(c))"); var n: UInt32 = 0
	if let list = class_copyIvarList(c, &n) { for i in 0..<Int(n) { print("P   \(ivar_getOffset(list[i])) \(ivar_getName(list[i]).map { String(cString: $0) } ?? "?")") } }
}
let container = try! ModelContainer(for: Schema(versionedSchema: V1.self), migrationPlan: Plan.self, configurations: [memory])
fields("ModelContainer", container)
print("P configurations: \(String(reflecting: type(of: container.configurations))) count \(container.configurations.count)")
