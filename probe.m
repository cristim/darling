#import <CoreData/CoreData.h>
#import <objc/runtime.h>
#import <objc/message.h>
@interface Plain : NSManagedObject @end
@implementation Plain @end
@interface ReadOnly : NSManagedObject
@property (nonatomic, readonly, retain) NSString *name;
@property (nonatomic, readonly) int count;
@property (nonatomic, readonly, getter=isOn) BOOL on;
@end
@implementation ReadOnly @dynamic name, count, on; @end
@interface Written : NSManagedObject { NSString *kept; } @property (nonatomic, readonly) NSString *name; @end
@implementation Written - (NSString *)name { return @"written"; } @end
@interface Custom : NSManagedObject @property (nonatomic, retain, setter=putName:) NSString *name; @end
@implementation Custom @dynamic name; @end
@interface Sub : ReadOnly @end
@implementation Sub @end
static NSAttributeDescription *attribute(NSString *n, NSAttributeType t) { NSAttributeDescription *a = [NSAttributeDescription new]; a.name = n; a.attributeType = t; a.optional = YES; return a; }
#define P(...) printf("P %s\n", [[NSString stringWithFormat:__VA_ARGS__] UTF8String])
static void call(id o, NSString *selector, id value) {
	SEL s = NSSelectorFromString(selector); BOOL before = class_getInstanceMethod([o class], s) != NULL, r = [o respondsToSelector:s];
	@try {
		BOOL typed = class_getProperty([o class], "count") != NULL;
		if (typed && [selector isEqual:@"setCount:"]) ((void (*)(id, SEL, int))objc_msgSend)(o, s, [value intValue]);
		else if (typed && [selector isEqual:@"setOn:"]) ((void (*)(id, SEL, BOOL))objc_msgSend)(o, s, [value boolValue]);
		else ((void (*)(id, SEL, id))objc_msgSend)(o, s, value);
		P(@"%@ -%@ method=%d responds=%d OK stored name=%@ count=%@ on=%@", NSStringFromClass([o class]), selector, before, r, [o primitiveValueForKey:@"name"], [o primitiveValueForKey:@"count"], [o primitiveValueForKey:@"on"]);
	} @catch (NSException *e) { P(@"%@ -%@ method=%d responds=%d THROWS %@", NSStringFromClass([o class]), selector, before, r, e.name); }
}
int main(void) { @autoreleasepool { setvbuf(stdout, NULL, _IONBF, 0);
	NSMutableArray *entities = [NSMutableArray array];
	for (NSString *c in @[@"Plain", @"ReadOnly", @"Written", @"Custom", @"Sub"]) { NSEntityDescription *e = [NSEntityDescription new]; e.name = c; e.managedObjectClassName = c; e.properties = @[attribute(@"name", NSStringAttributeType), attribute(@"count", NSInteger32AttributeType), attribute(@"on", NSBooleanAttributeType)]; [entities addObject:e]; }
	NSManagedObjectModel *m = [NSManagedObjectModel new]; m.entities = entities;
	NSPersistentStoreCoordinator *c = [[NSPersistentStoreCoordinator alloc] initWithManagedObjectModel:m]; [c addPersistentStoreWithType:NSInMemoryStoreType configuration:nil URL:nil options:nil error:NULL];
	NSManagedObjectContext *x = [[NSManagedObjectContext alloc] initWithConcurrencyType:NSMainQueueConcurrencyType]; x.persistentStoreCoordinator = c;
	for (NSEntityDescription *e in entities) {
		id o = [NSEntityDescription insertNewObjectForEntityForName:e.name inManagedObjectContext:x];
		call(o, @"setName:", @"a"); call(o, @"putName:", @"b"); call(o, @"setCount:", @7); call(o, @"setOn:", @YES);
		@try { [o setValue:@"kvc" forKey:@"name"]; P(@"%@ kvc OK %@", e.name, [o primitiveValueForKey:@"name"]); } @catch (NSException *z) { P(@"%@ kvc THROWS %@", e.name, z.name); }
	}
	@try { id o = [[Plain alloc] initWithEntity:(id)nil insertIntoManagedObjectContext:x]; P(@"nil entity gives %@", o); } @catch (NSException *z) { P(@"nil entity THROWS %@", z.name); }
	P(@"missing entity %@", [NSEntityDescription entityForName:@"Nope" inManagedObjectContext:x]);
	@try { P(@"nil context %@", [NSEntityDescription entityForName:@"Plain" inManagedObjectContext:(id)nil]); } @catch (NSException *z) { P(@"nil context THROWS %@", z.name); }
} return 0; }
