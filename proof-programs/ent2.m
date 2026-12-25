#import <CoreData/CoreData.h>
#include <unistd.h>
@interface Foo : NSManagedObject @end
@implementation Foo @end
@interface SubFoo : Foo @end
@implementation SubFoo @end
static NSManagedObjectModel *model(NSString *entityName) {
	NSEntityDescription *e = [[NSEntityDescription new] autorelease]; e.name = entityName; e.managedObjectClassName = @"Foo";
	NSAttributeDescription *a = [[NSAttributeDescription new] autorelease]; a.name = @"title"; a.attributeType = NSStringAttributeType; a.optional = YES; e.properties = @[a];
	NSManagedObjectModel *m = [NSManagedObjectModel new]; m.entities = @[e]; return m;
}
static NSString *which(NSEntityDescription *e, NSArray *ms) {
	if (!e) return @"nil"; for (NSUInteger i = 0; i < ms.count; i++) if ([[ms[i] entities] containsObject: e]) for (id x in [ms[i] entities]) if (x == e) return [NSString stringWithFormat: @"%@ of model %lu", e.name, (unsigned long) i + 1]; return [e.name stringByAppendingString: @" of no model"];
}
#define T(label, expr) do { @try { NSLog(@"VAL %s => %@", label, (expr)); } @catch (NSException *x) { NSLog(@"VAL %s => EXC %@: %@", label, x.name, x.reason); } } while (0)
static void all(NSString *l, NSArray *ms, Class c) {
	T([[l stringByAppendingString: @" entity"] UTF8String], which([c entity], ms));
	T([[l stringByAppendingString: @" fetchRequest"] UTF8String], ([NSString stringWithFormat: @"%@", ({ NSFetchRequest *r = [c fetchRequest]; r ? (r.entityName ?: @"name nil") : @"nil"; })]));
}
static NSManagedObjectContext *context(NSManagedObjectModel *m, NSURL *url, NSError **error) {
	NSPersistentStoreCoordinator *p = [[NSPersistentStoreCoordinator alloc] initWithManagedObjectModel: m];
	NSPersistentStore *s = [p addPersistentStoreWithType: url ? NSSQLiteStoreType : NSInMemoryStoreType configuration: nil URL: url options: nil error: error];
	if (!s) return nil; NSManagedObjectContext *c = [[NSManagedObjectContext alloc] initWithConcurrencyType: NSMainQueueConcurrencyType]; c.persistentStoreCoordinator = p; return c;
}
static NSEntityDescription *ent(NSString *name, NSString *cls) { NSEntityDescription *e = [[NSEntityDescription new] autorelease]; e.name = name; e.managedObjectClassName = cls; return e; }
int main(int argc, char **argv) { @autoreleasepool {
	char w = argc > 1 ? argv[1][0] : 'a'; NSError *err = nil; NSManagedObjectModel *m = model(@"Foo"); NSManagedObjectContext *c = context(m, nil, &err);
	if (w == 'a') { T("initWithEntity nil, context", ([[[NSManagedObject alloc] initWithEntity: nil insertIntoManagedObjectContext: c] autorelease] ? @"object" : @"nil")); T("Foo initWithEntity nil, context", ([[[Foo alloc] initWithEntity: nil insertIntoManagedObjectContext: c] autorelease] ? @"object" : @"nil")); T("Foo initWithEntity nil, no context", ([[[Foo alloc] initWithEntity: nil insertIntoManagedObjectContext: nil] autorelease] ? @"object" : @"nil")); T("inserted after", @(c.insertedObjects.count)); }
	if (w == 'b') { NSManagedObjectModel *n = [NSManagedObjectModel new]; n.entities = @[ent(@"A", @"SubFoo"), ent(@"B", @"SubFoo")]; NSManagedObjectContext *d = context(n, nil, &err); all(@"two entities in one model", @[n], [SubFoo class]); T("two in one initWithContext", which([[[[SubFoo alloc] initWithContext: d] autorelease] entity], @[n])); }
	if (w == 'c') { NSManagedObjectModel *n = [NSManagedObjectModel new]; n.entities = @[ent(@"A", @"SubFoo")]; @autoreleasepool { NSPersistentStoreCoordinator *p = [[NSPersistentStoreCoordinator alloc] initWithManagedObjectModel: n]; all(@"coordinator alive", @[n], [SubFoo class]); [p release]; } all(@"coordinator gone, model alive", @[n], [SubFoo class]); }
	if (w == 'd') { NSManagedObjectModel *n = model(@"Foo"); NSManagedObjectContext *d = context(n, nil, &err); NSManagedObject *o = [NSEntityDescription insertNewObjectForEntityForName: @"Foo" inManagedObjectContext: d]; [o setValue: @"q" forKey: @"title"]; [d save: &err]; T("class request in second", [[d executeFetchRequest: [Foo fetchRequest] error: &err] valueForKey: @"title"]); T("class request in first", [[c executeFetchRequest: [Foo fetchRequest] error: &err] valueForKey: @"title"]); T("class request count in second", @([d countForFetchRequest: [Foo fetchRequest] error: &err])); }
	if (w == 'e') { T("count without entity", @([c countForFetchRequest: [SubFoo fetchRequest] error: &err])); T("execute without entity", [[c executeFetchRequest: [SubFoo fetchRequest] error: &err] description]); }
	if (w == 'f') { T("insertNewObject unknown name", ([NSEntityDescription insertNewObjectForEntityForName: @"Nope" inManagedObjectContext: c] ? @"object" : @"nil")); }
	} return 0; }
