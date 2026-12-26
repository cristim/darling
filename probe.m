#import <CoreData/CoreData.h>
#import <objc/runtime.h>
#import <objc/message.h>
typedef struct { int x, y; } Spot;
@interface A : NSManagedObject
@property (nonatomic, readonly) NSArray *recent;
@property (nonatomic, readonly) NSManagedObject *one;
@property (nonatomic, readonly) NSSet *many;
@property (nonatomic, readonly) Spot spot;
@property (nonatomic) Spot place;
@property (nonatomic, retain, getter=right, setter=setRight:) NSString *left;
@property (nonatomic, retain, getter=left, setter=setLeft:) NSString *right;
@end
@implementation A @dynamic recent, one, many, spot, place, left, right; @end
@interface W : NSManagedObject
@property (nonatomic, retain) NSArray *recent;
@end
@implementation W @dynamic recent; @end
#define P(...) printf("P %s\n", [[NSString stringWithFormat:__VA_ARGS__] UTF8String])
#define TRY(LABEL, ...) @try { __VA_ARGS__; P(@"%s ok", LABEL); } @catch (NSException *e) { P(@"%s THROWS %@", LABEL, e.name); }
static void sendTo(id o, const char *s, id v) { ((void (*)(id, SEL, id))objc_msgSend)(o, sel_registerName(s), v); }
static NSAttributeDescription *attribute(NSString *n, NSAttributeType t) { NSAttributeDescription *a = [NSAttributeDescription new]; a.name = n; a.attributeType = t; a.optional = YES; return a; }
static NSRelationshipDescription *makeRelation(NSString *n, NSEntityDescription *to, NSUInteger max) { NSRelationshipDescription *r = [NSRelationshipDescription new]; r.name = n; r.destinationEntity = to; r.maxCount = max; r.optional = YES; r.deleteRule = NSNullifyDeleteRule; return r; }
static NSFetchedPropertyDescription *fetched(NSEntityDescription *to) { NSFetchedPropertyDescription *f = [NSFetchedPropertyDescription new]; f.name = @"recent"; NSFetchRequest *q = [NSFetchRequest new]; q.entity = to; f.fetchRequest = q; return f; }
int main(void) { @autoreleasepool { setvbuf(stdout, NULL, _IONBF, 0);
	NSEntityDescription *a = [NSEntityDescription new], *b = [NSEntityDescription new], *w = [NSEntityDescription new];
	a.name = a.managedObjectClassName = @"A"; b.name = @"B"; b.managedObjectClassName = @"NSManagedObject"; w.name = w.managedObjectClassName = @"W";
	NSRelationshipDescription *one = makeRelation(@"one", b, 1), *many = makeRelation(@"many", b, 0), *backOne = makeRelation(@"backOne", a, 1), *backMany = makeRelation(@"backMany", a, 1);
	one.inverseRelationship = backOne; backOne.inverseRelationship = one; many.inverseRelationship = backMany; backMany.inverseRelationship = many;
	a.properties = @[one, many, fetched(b), attribute(@"spot", NSTransformableAttributeType), attribute(@"place", NSTransformableAttributeType), attribute(@"left", NSStringAttributeType), attribute(@"right", NSStringAttributeType)];
	b.properties = @[backOne, backMany, attribute(@"name", NSStringAttributeType)]; w.properties = @[fetched(b)];
	NSManagedObjectModel *m = [NSManagedObjectModel new]; m.entities = @[a, b, w];
	NSPersistentStoreCoordinator *c = [[NSPersistentStoreCoordinator alloc] initWithManagedObjectModel:m]; [c addPersistentStoreWithType:NSInMemoryStoreType configuration:nil URL:nil options:nil error:NULL];
	NSManagedObjectContext *x = [[NSManagedObjectContext alloc] initWithConcurrencyType:NSMainQueueConcurrencyType]; x.persistentStoreCoordinator = c;
	id o = [NSEntityDescription insertNewObjectForEntityForName:@"A" inManagedObjectContext:x], t = [NSEntityDescription insertNewObjectForEntityForName:@"B" inManagedObjectContext:x], v = [NSEntityDescription insertNewObjectForEntityForName:@"W" inManagedObjectContext:x], n = [NSEntityDescription insertNewObjectForEntityForName:@"B" inManagedObjectContext:x];
	for (NSString *s in @[@"setRecent:", @"setOne:", @"setMany:", @"setSpot:", @"setPlace:", @"spot", @"place", @"setLeft:", @"setRight:"]) P(@"A responds %@ %d", s, [o respondsToSelector:NSSelectorFromString(s)]);
	P(@"W responds setRecent: %d", [v respondsToSelector:@selector(setRecent:)]);
	TRY("to-one direct", sendTo(o, "setOne:", t); P(@"  one is t %d inverse is o %d", [o valueForKey:@"one"] == t, [t valueForKey:@"backOne"] == o));
	TRY("to-many direct", sendTo(o, "setMany:", [NSSet setWithObject:n]); P(@"  many %lu inverse is o %d", (unsigned long)[[o valueForKey:@"many"] count], [n valueForKey:@"backMany"] == o));
	TRY("crossed", sendTo(o, "setLeft:", @"L"); sendTo(o, "setRight:", @"R"); P(@"  left=%@ right=%@", [o primitiveValueForKey:@"left"], [o primitiveValueForKey:@"right"]));
	[x processPendingChanges];
	TRY("fetched readonly kvc", [o setValue:@[] forKey:@"recent"]);
	TRY("fetched readonly read after kvc", P(@"  count %lu", (unsigned long)[[o valueForKey:@"recent"] count]));
	TRY("fetched readonly direct", sendTo(o, "setRecent:", @[]));
	TRY("fetched writable kvc", [v setValue:@[] forKey:@"recent"]);
	TRY("fetched writable direct", sendTo(v, "setRecent:", @[]));
	TRY("fetched writable read", P(@"  count %lu", (unsigned long)[[v valueForKey:@"recent"] count]));
} return 0; }
