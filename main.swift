import Foundation
import SwiftData
@Model final class Item { var name = ""; init() {} }
func show(_ label: String, _ c: ModelConfiguration) {
	var flags: [String] = []
	for child in Mirror(reflecting: c).children { if let b = child.value as? Bool { flags.append("\(b)") } else if let s = child.value as? Schema? { flags.append(s == nil ? "nil" : "schema") } }
	let home = NSHomeDirectory()
	print("P \(label): name='\(c.name)' url=\(c.url.path.replacingOccurrences(of: home, with: "HOME")) flags=\(flags) group=\(c.groupAppContainerIdentifier ?? "nil") cloud=\(c.cloudKitContainerIdentifier ?? "nil")")
}
let schema = Schema([Item.self]), url = FileManager.default.temporaryDirectory.appendingPathComponent("some.thing.store")
show("default", ModelConfiguration())
show("memory", ModelConfiguration(isStoredInMemoryOnly: true))
show("for type", ModelConfiguration(for: Item.self))
show("named", ModelConfiguration("Named"))
show("named memory", ModelConfiguration("Named", isStoredInMemoryOnly: true))
show("schema", ModelConfiguration(schema: schema))
show("url", ModelConfiguration(url: url))
show("url named", ModelConfiguration("N", url: url))
show("group none", ModelConfiguration(groupContainer: .none))
show("group id", ModelConfiguration(groupContainer: .identifier("group.example")))
show("cloud private", ModelConfiguration(cloudKitDatabase: .private("iCloud.example")))
let a = ModelConfiguration("N", url: url)
print("P equal same \(a == ModelConfiguration("N", url: url)) name \(a == ModelConfiguration("M", url: url)) schema \(a == ModelConfiguration("N", schema: schema, url: url)) save \(a == ModelConfiguration("N", url: url, allowsSave: false)) cloud \(a == ModelConfiguration("N", url: url, cloudKitDatabase: .none)) url \(a == ModelConfiguration("N", url: url.appendingPathExtension("x")))")
if let c = try? ModelContainer(for: schema, configurations: [ModelConfiguration(schema: schema, isStoredInMemoryOnly: true)]) { for k in c.configurations { show("from container", k) } } else { print("P container failed") }
