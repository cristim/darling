// Mac build of coredata_store_type.swift for this proof: Apple's properties where Darling's headers declare methods.
import CoreData
import Foundation

var failures = 0
func check(_ condition: Bool, _ label: String) {
    print(condition ? "ok:" : "FAIL:", label)
    if !condition { failures += 1 }
}

let entity = NSEntityDescription()
entity.name = "Item"
entity.managedObjectClassName = "NSManagedObject"
let model = NSManagedObjectModel()
model.entities = [entity]
let coordinator = NSPersistentStoreCoordinator(managedObjectModel: model)
do {
    let url = URL(fileURLWithPath: "/dev/null")
    let store = try coordinator.addPersistentStore(type: .inMemory, at: url)
    check(store.type == NSInMemoryStoreType && coordinator.persistentStores.count == 1, "an in-memory store is added")
} catch {
    check(false, "addPersistentStore threw")
}
check(NSCoreDataCoreSpotlightDelegate.indexDidUpdateNotification.rawValue == "NSCoreDataCoreSpotlightDelegateIndexDidUpdateNotification", "indexDidUpdateNotification")

print(failures == 0 ? "ALL PASSED" : "\(failures) FAILED")
if failures != 0 { exit(1) }
