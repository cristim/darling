#import <CloudKit/CloudKit.h>
#import <CoreLocation/CoreLocation.h>
#include <dlfcn.h>
static void *f(const char *n) { void *p = dlsym(RTLD_DEFAULT, n); printf("P %s %s\n", n, p ? "found" : "missing"); return p; }
static void list(const char *n) { id (*g)(void) = f(n); if (!g) return; id r = g(); printf("P %s gives %s, same object again %d\n", n, object_getClassName(r), g() == r); for (id c in r) printf("P %s has %s\n", n, [[c description] UTF8String]); }
@interface MyString : NSString @end
@implementation MyString - (NSUInteger)length { return 1; } - (unichar)characterAtIndex:(NSUInteger)i { return 'x'; } @end
@interface Odd : NSObject @end
@implementation Odd @end
int main(int c, char **v) { @autoreleasepool { setvbuf(stdout, NULL, _IONBF, 0); int part = atoi(v[1]);
	if (part == 0) { list("CKAcceptableValueClasses"); return 0; }
	if (part == 1) { list("CKAcceptablePredicateValueClasses"); return 0; }
	if (part == 2) { unsigned long (*g)(void) = f("CKShouldUseNewPredicateValidation"); printf("P CKShouldUseNewPredicateValidation gives %#lx\n", g()); return 0; }
	NSURL *file = [NSURL fileURLWithPath:@"/etc/hosts"]; CKRecordID *rid = [[CKRecordID alloc] initWithRecordName:@"r"]; CKRecordZoneID *zone = [[CKRecordZoneID alloc] initWithZoneName:@"z" ownerName:CKCurrentUserDefaultName];
	CKRecord *record = [[CKRecord alloc] initWithRecordType:@"T" recordID:rid];
	struct { const char *n; id o; } values[] = { { "nil", nil }, { "string", @"s" }, { "mutable string", [NSMutableString string] }, { "own string class", [MyString new] }, { "number", @300 }, { "double", @1.5 }, { "bool", @YES }, { "decimal", [NSDecimalNumber one] }, { "range value", [NSValue valueWithRange:NSMakeRange(1, 2)] },
		{ "date", [NSDate date] }, { "data", [NSData data] }, { "mutable data", [NSMutableData data] }, { "location", [[CLLocation alloc] initWithLatitude:1 longitude:2] }, { "reference", [[CKReference alloc] initWithRecordID:rid action:CKReferenceActionNone] },
		{ "asset", [[CKAsset alloc] initWithFileURL:file] }, { "record ID", rid }, { "zone ID", zone }, { "record", record }, { "url", file }, { "null", [NSNull null] }, { "uuid", [NSUUID UUID] }, { "odd", [Odd new] },
		{ "empty array", @[] }, { "array of strings", @[ @"a", @"b" ] }, { "array of numbers", @[ @1, @2 ] }, { "mixed array", @[ @1, @"a" ] }, { "array of odd", @[ [Odd new] ] }, { "array of arrays", @[ @[ @1 ] ] }, { "array of references", @[ [[CKReference alloc] initWithRecordID:rid action:CKReferenceActionNone] ] }, { "array of record IDs", @[ rid ] },
		{ "set", [NSSet setWithObject:@"a"] }, { "ordered set", [NSOrderedSet orderedSetWithObject:@"a"] }, { "dictionary", @{ @"a" : @1 } }, { "locale", [NSLocale currentLocale] }, { "class NSString", [NSString class] }, { "class NSNumber", [NSNumber class] }, { "class NSArray", [NSArray class] }, { "class Odd", [Odd class] } };
	const char *names[] = { "CKValueIsAcceptableClass", "CKValueIsAcceptablePredicateClass" };
	if (part == 3 || part == 4) { unsigned long (*g)(id, void *, void *, void *) = f(names[part - 3]); if (!g) return 0; for (size_t i = 0; i < sizeof values / sizeof *values; i++) printf("P %s %s: %#lx\n", names[part - 3], values[i].n, g(values[i].o, NULL, NULL, NULL)); return 0; }
	if (part == 5) { NSArray *ps = @[ [NSPredicate predicateWithFormat:@"priority == 300"], [NSPredicate predicateWithFormat:@"a == %@", rid], [NSPredicate predicateWithFormat:@"a == %@", [NSUUID UUID]], [NSPredicate predicateWithFormat:@"a == %@", [Odd new]], [NSPredicate predicateWithFormat:@"a IN %@", @[ @1, @"x" ]], [NSPredicate predicateWithFormat:@"a == %@", [NSNull null]], [NSPredicate predicateWithFormat:@"a == nil"] ];
		for (NSPredicate *p in ps) @try { CKQuery *q = [[CKQuery alloc] initWithRecordType:@"T" predicate:p]; printf("P query %s: %s\n", [[p predicateFormat] UTF8String], q ? "accepted" : "nil"); } @catch (NSException *e) { printf("P query %s raises %s: %s\n", [[p predicateFormat] UTF8String], [[e name] UTF8String], [[e reason] UTF8String]); } return 0; }
	for (size_t i = 1; i < sizeof values / sizeof *values; i++) @try { [record setObject:values[i].o forKey:@"k"]; printf("P record %s accepted\n", values[i].n); } @catch (NSException *e) { printf("P record %s raises %s: %s\n", values[i].n, [[e name] UTF8String], [[e reason] UTF8String]); }
	} return 0; }
