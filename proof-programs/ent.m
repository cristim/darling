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
int main(int argc, char **argv) { @autoreleasepool {
	char w = argc > 1 ? argv[1][0] : 'a'; NSError *err = nil;
	if (w == 'a') { all(@"no model", @[], [Foo class]);
		NSManagedObjectContext *c = context([[NSManagedObjectModel new] autorelease], nil, &err); T("no model initWithContext", ([[[Foo alloc] initWithContext: c] autorelease] ? @"object" : @"nil")); T("no model execute", ([c executeFetchRequest: [Foo fetchRequest] error: &err] ?: (id) err)); }
	if (w == 'b') { NSManagedObjectModel *m = model(@"Foo"); all(@"one unused model", @[m], [Foo class]); all(@"one unused model subclass", @[m], [SubFoo class]); context(m, nil, &err); all(@"one used model", @[m], [Foo class]); all(@"one used model subclass", @[m], [SubFoo class]); all(@"plain NSManagedObject", @[m], [NSManagedObject class]); }
	if (w == 'c') { NSManagedObjectModel *m = model(@"Foo"), *n = model(@"Foo"); NSArray *ms = @[m, n]; all(@"two unused", ms, [Foo class]); NSManagedObjectContext *d = context(n, nil, &err); all(@"two, second used", ms, [Foo class]); NSManagedObjectContext *c = context(m, nil, &err); all(@"two, both used", ms, [Foo class]);
		T("two initWithContext first", which([[[[Foo alloc] initWithContext: c] autorelease] entity], ms)); T("two initWithContext second", which([[[[Foo alloc] initWithContext: d] autorelease] entity], ms));
		T("two execute first", ([[c executeFetchRequest: [Foo fetchRequest] error: &err] valueForKey: @"title"])); T("two execute second", ([[d executeFetchRequest: [Foo fetchRequest] error: &err] valueForKey: @"title"])); }
	if (w == 'd') { NSManagedObjectModel *m = model(@"Foo"), *n = model(@"Bar"); NSArray *ms = @[m, n]; all(@"two names unused", ms, [Foo class]); context(m, nil, &err); context(n, nil, &err); all(@"two names used", ms, [Foo class]); }
	if (w == 'e') { @autoreleasepool { NSManagedObjectModel *m = model(@"Foo"); T("before release", which([Foo entity], @[m])); [m release]; } all(@"model released", @[], [Foo class]); NSManagedObjectModel *n = model(@"Foo"); all(@"new model after release", @[n], [Foo class]); }
	if (w == 'f') { NSString *dir = [NSTemporaryDirectory() stringByAppendingPathComponent: [[NSUUID UUID] UUIDString]]; NSURL *u = [NSURL fileURLWithPath: [dir stringByAppendingPathComponent: @"New.sqlite"]];
		NSManagedObjectModel *m = model(@"Foo"); NSManagedObjectContext *c = context(m, u, &err); NSLog(@"VAL new store, folder missing => %@ %ld", c ? @"opened" : err.domain, (long) (c ? 0 : err.code)); [[NSFileManager defaultManager] createDirectoryAtPath: dir withIntermediateDirectories: YES attributes: nil error: NULL]; if (!c) c = context(m, u, &err);
		T("new store fetch empty", @([c executeFetchRequest: [Foo fetchRequest] error: &err].count)); Foo *f = [[[Foo alloc] initWithContext: c] autorelease]; [f setValue: @"x" forKey: @"title"]; T("new store save", @([c save: &err]));
		NSManagedObjectModel *n = model(@"Foo"); NSManagedObjectContext *d = context(n, u, &err); NSFetchRequest *r = [NSFetchRequest fetchRequestWithEntityName: @"Foo"]; T("new store read by a second model", [[d executeFetchRequest: r error: &err] valueForKey: @"title"]); all(@"new store, two models", @[m, n], [Foo class]); T("new store class fetch in second", [[d executeFetchRequest: [Foo fetchRequest] error: &err] valueForKey: @"title"]); }
	} return 0; }
