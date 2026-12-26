import CoreData
import Combine
import Foundation

setbuf(stdout, nil)
var events: [String] = []
func log(_ s: String) { events.append(s) }

@objc(Item) class Item: NSManagedObject {
    @NSManaged var name: String?
    @NSManaged var children: NSSet?
    @NSManaged var parent: Item?
    var stored = 0
    @objc dynamic var dyn = 0
    @Published var published = 0
    var tag = "?"
    override func willChangeValue(forKey key: String) { log("\(tag).will(\(key))["); super.willChangeValue(forKey: key); log("]") }
    override func didChangeValue(forKey key: String) { log("\(tag).did(\(key))["); super.didChangeValue(forKey: key); log("]") }
    override func willChangeValue(forKey key: String, withSetMutation m: NSKeyValueSetMutationKind, using o: Set<AnyHashable>) {
        log("\(tag).willSet(\(key))["); super.willChangeValue(forKey: key, withSetMutation: m, using: o); log("]") }
    override func didChangeValue(forKey key: String, withSetMutation m: NSKeyValueSetMutationKind, using o: Set<AnyHashable>) {
        log("\(tag).didSet(\(key))["); super.didChangeValue(forKey: key, withSetMutation: m, using: o); log("]") }
}

func makeModel() -> NSManagedObjectModel {
    let e = NSEntityDescription()
    e.name = "Item"
    e.managedObjectClassName = "Item"
    let name = NSAttributeDescription()
    name.name = "name"; name.attributeType = .stringAttributeType; name.isOptional = true
    let children = NSRelationshipDescription()
    let parent = NSRelationshipDescription()
    children.name = "children"; children.destinationEntity = e; children.isOptional = true
    children.minCount = 0; children.maxCount = 0; children.deleteRule = .nullifyDeleteRule
    parent.name = "parent"; parent.destinationEntity = e; parent.isOptional = true
    parent.minCount = 0; parent.maxCount = 1; parent.deleteRule = .nullifyDeleteRule
    children.inverseRelationship = parent; parent.inverseRelationship = children
    e.properties = [name, children, parent]
    let m = NSManagedObjectModel()
    m.entities = [e]
    return m
}

let model = makeModel()
let entity = model.entitiesByName["Item"]!
let psc = NSPersistentStoreCoordinator(managedObjectModel: model)
let url = URL(fileURLWithPath: NSTemporaryDirectory()).appendingPathComponent("probe-\(UUID().uuidString).sqlite")
try! psc.addPersistentStore(ofType: NSSQLiteStoreType, configurationName: nil, at: url)
func newContext() -> NSManagedObjectContext {
    let c = NSManagedObjectContext(concurrencyType: .mainQueueConcurrencyType)
    c.persistentStoreCoordinator = psc
    return c
}

var bag: [AnyCancellable] = []
func watch(_ o: Item, _ tag: String) {
    o.tag = tag
    o.objectWillChange.sink { [unowned o] _ in
        let v = o.isFault ? "fault" : (o.primitiveValue(forKey: "name") as? String ?? "nil")
        log("FIRE-\(tag)(name=\(v),deleted=\(o.isDeleted))")
    }.store(in: &bag)
}
func fires(_ tag: String) -> Int { events.filter { $0.hasPrefix("FIRE-\(tag)(") }.count }
func step(_ label: String, _ body: () -> Void) {
    events = []
    body()
    print("\(label): A=\(fires("A")) B=\(fires("B")) :: \(events.joined(separator: " "))")
}
func fresh(_ ctx: NSManagedObjectContext, _ tag: String) -> Item {
    let o = Item(entity: entity, insertInto: ctx)
    o.name = "old"
    try! ctx.save()
    watch(o, tag)
    return o
}
func pp(_ c: NSManagedObjectContext) { log("|pp|"); c.processPendingChanges() }

do {
    let ctx = newContext()
    let a = Item(entity: entity, insertInto: ctx)
    let b = Item(entity: entity, insertInto: ctx)
    let plain = NSManagedObject(entity: entity, insertInto: ctx)
    print("type:", type(of: a.objectWillChange))
    print("plain type:", type(of: plain.objectWillChange))
    print("same on every access:", a.objectWillChange === a.objectWillChange, "plain:", plain.objectWillChange === plain.objectWillChange)
    print("distinct between objects:", a.objectWillChange !== b.objectWillChange)
    let p1 = a.objectWillChange
    try! ctx.save()
    ctx.refresh(a, mergeChanges: false)
    print("same after save and turn into fault:", p1 === a.objectWillChange)
    var n = 0
    let pc = plain.objectWillChange.sink { _ in n += 1 }
    plain.setValue("x", forKey: "name")
    print("plain NSManagedObject setValue fires:", n)
    pc.cancel()
}
do {
    let c = newContext(); let a = fresh(c, "A")
    step("setValue:forKey:") { a.setValue("new", forKey: "name"); pp(c) }
    step("same value again") { a.setValue("new", forKey: "name"); pp(c) }
    step("dynamic property set") { a.name = "newer"; pp(c) }
    step("second set before save") { a.name = "newest"; pp(c) }
    step("save of changed object") { try! c.save() }
    step("save with no changes") { try! c.save() }
    step("primitive set, no willChange") { a.setPrimitiveValue("p1", forKey: "name"); pp(c) }
    step("willChange") { a.willChangeValue(forKey: "name") }
    step("primitive set") { a.setPrimitiveValue("p2", forKey: "name") }
    step("didChange") { a.didChangeValue(forKey: "name"); pp(c) }
    step("access will/did") { a.willAccessValue(forKey: "name"); a.didAccessValue(forKey: "name"); pp(c) }
    step("stored swift var") { a.stored = 1; pp(c) }
    step("objc dynamic non-modelled var") { a.dyn = 1; pp(c) }
    step("willChange non-modelled key") { a.willChangeValue(forKey: "dyn"); a.didChangeValue(forKey: "dyn"); pp(c) }
    step("@Published set") { a.published = 1; pp(c) }
}
do {
    let c = newContext(); let a = fresh(c, "A"); let b = fresh(c, "B")
    step("to-many mutableSet add") { a.mutableSetValue(forKey: "children").add(b); pp(c) }
    step("to-many mutableSet remove") { a.mutableSetValue(forKey: "children").remove(b); pp(c) }
    step("to-many assign set") { a.children = NSSet(object: b); pp(c) }
    step("to-one set to nil (inverse)") { b.parent = nil; pp(c) }
    step("to-one set (inverse)") { b.parent = a; pp(c) }
    step("save relationship") { try! c.save() }
    step("delete child") { c.delete(b); pp(c) }
    step("save after delete") { try! c.save() }
}
do {
    let c = newContext(); let a = fresh(c, "A")
    step("delete") { c.delete(a); log("|deleted|"); pp(c) }
    step("rollback of delete") { c.rollback() }
}
do {
    let c = newContext(); let a = fresh(c, "A")
    a.name = "dirty"; c.processPendingChanges()
    step("rollback of change") { c.rollback(); pp(c) }
    step("rollback with nothing") { c.rollback(); pp(c) }
    c.undoManager = UndoManager()
    a.name = "u"; c.processPendingChanges()
    step("undo") { c.undo(); pp(c) }
}
do {
    let c = newContext(); let a = fresh(c, "A")
    step("refresh merge=true clean") { c.refresh(a, mergeChanges: true); pp(c) }
    a.name = "dirty"; c.processPendingChanges()
    step("refresh merge=true dirty") { c.refresh(a, mergeChanges: true); pp(c) }
    step("refresh merge=false") { c.refresh(a, mergeChanges: false); pp(c) }
    step("fire fault") { _ = a.name; pp(c) }
    step("refreshAllObjects") { c.refreshAllObjects(); pp(c) }
    step("reset") { c.reset() }
}
do {
    let c = newContext(); let a = fresh(c, "A")
    let id = a.objectID
    let other = newContext()
    var token: NSObjectProtocol?
    token = NotificationCenter.default.addObserver(forName: .NSManagedObjectContextDidSave, object: other, queue: nil) { n in
        log("|merge|"); c.mergeChanges(fromContextDidSave: n) }
    step("merge from another context") { (other.object(with: id) as! Item).name = "other"; try! other.save(); pp(c) }
    NotificationCenter.default.removeObserver(token!)
}
do {
    let c = newContext()
    var made: Item?
    step("insert then first set") { let a = Item(entity: entity, insertInto: c); watch(a, "A"); made = a; a.name = "i"; pp(c) }
    step("obtainPermanentIDs") { try! c.obtainPermanentIDs(for: [made!]) }
    step("first save of inserted") { try! c.save() }
}
do {
    let o = Item(entity: entity, insertInto: nil); watch(o, "A")
    step("no context setValue") { o.setValue("n", forKey: "name") }
    step("no context dynamic set") { o.name = "m" }
}
for subscribed in [false, true] {
    weak var w: NSManagedObject?
    var p: ObservableObjectPublisher?
    var s: AnyCancellable?
    autoreleasepool {
        let o = NSManagedObject(entity: entity, insertInto: nil)
        w = o
        p = o.objectWillChange
        if subscribed { s = p!.sink { _ in } }
    }
    print("publisher keeps object alive (subscribed=\(subscribed)):", w != nil)
    _ = (p, s)
}
print("done")
