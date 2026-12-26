import CoreData
import Combine
import Foundation

setbuf(stdout, nil)

let textAttribute = NSAttributeDescription()
textAttribute.name = "name"
textAttribute.attributeType = .stringAttributeType
textAttribute.isOptional = true
let itemEntity = NSEntityDescription()
itemEntity.name = "Item"
itemEntity.properties = [textAttribute]
let itemModel = NSManagedObjectModel()
itemModel.entities = [itemEntity]
let coordinator = NSPersistentStoreCoordinator(managedObjectModel: itemModel)
try! coordinator.addPersistentStore(ofType: NSInMemoryStoreType, configurationName: nil, at: nil)

var sends = 0
var subscriptions: [AnyCancellable] = []

func newContext() -> NSManagedObjectContext {
    let context = NSManagedObjectContext(concurrencyType: .mainQueueConcurrencyType)
    context.persistentStoreCoordinator = coordinator
    let manager = UndoManager()
    manager.groupsByEvent = false
    context.undoManager = manager
    return context
}
func watched(_ context: NSManagedObjectContext) -> NSManagedObject {
    let item = NSManagedObject(entity: itemEntity, insertInto: context)
    item.objectWillChange.sink { sends += 1 }.store(in: &subscriptions)
    return item
}
func grouped(_ context: NSManagedObjectContext, _ body: () -> Void) {
    context.undoManager!.beginUndoGrouping()
    body()
    context.processPendingChanges()
    context.undoManager!.endUndoGrouping()
}
func step(_ label: String, _ context: NSManagedObjectContext, _ body: () -> Void) {
    sends = 0
    body()
    let during = sends
    context.processPendingChanges()
    print("\(label): during the call=\(during) after processPendingChanges=\(sends - during)")
}

do {
    let context = newContext()
    let item = watched(context)
    item.setValue("a", forKey: "name")
    context.processPendingChanges()
    step("rollback of a processed unsaved insertion", context) { context.rollback() }
}
do {
    let context = newContext()
    var made: NSManagedObject?
    step("rollback of an unprocessed unsaved insertion", context) {
        made = watched(context)
        context.rollback()
    }
    _ = made
}
do {
    let context = newContext()
    var made: NSManagedObject?
    step("grouped insertion", context) { grouped(context) { made = watched(context) } }
    step("undo of an unsaved insertion", context) { context.undo() }
    print("inserted after undo:", context.insertedObjects.contains(made!))
    step("redo of an unsaved insertion", context) { context.redo() }
}
do {
    let context = newContext()
    let item = watched(context)
    item.setValue("saved", forKey: "name")
    context.processPendingChanges()
    try! context.save()
    grouped(context) { item.setValue("changed", forKey: "name") }
    step("undo of a change", context) { context.undo() }
    step("redo of a change", context) { context.redo() }
    print("value after redo:", item.value(forKey: "name") ?? "nil")
}
print("done")
