// Prints defaults, copies, archives and equality through public API and the public property names.
#import <Foundation/Foundation.h>
#import <CoreLocation/CoreLocation.h>
#import <Intents/Intents.h>
#include <stdio.h>
#pragma clang diagnostic ignored "-Wdeprecated-declarations"
static const char *text(id v)
{
	if (!v) return "nil";
	if ([v isKindOfClass:[NSString class]]) return [[NSString stringWithFormat:@"\"%@\"", v] UTF8String];
	if ([v isKindOfClass:[NSNumber class]]) return [[v description] UTF8String];
	if ([v isKindOfClass:[NSArray class]]) return [[NSString stringWithFormat:@"array(%lu)", (unsigned long)[v count]] UTF8String];
	return [[NSString stringWithFormat:@"<%@>", [v class]] UTF8String];
}
static void show(const char *what, id o, NSString *keys)
{
	printf("%s:", what);
	if (!o) { printf(" nil object\n"); return; }
	for (NSString *k in [keys componentsSeparatedByString:@" "]) {
		@try { printf(" %s=%s", k.UTF8String, text([o valueForKey:k])); } @catch (NSException *e) { printf(" %s=<%s>", k.UTF8String, e.name.UTF8String); }
	}
	printf("\n");
}
static id coded(id o)
{
	NSError *e = nil;
	NSData *d = [NSKeyedArchiver archivedDataWithRootObject:o requiringSecureCoding:YES error:&e];
	id r = d ? [NSKeyedUnarchiver unarchivedObjectOfClass:[o class] fromData:d error:&e] : nil;
	if (!r) printf("  coding error: %s\n", e.localizedDescription.UTF8String);
	return r;
}
static void all(const char *what, id o, id twin, NSString *keys)
{
	id c = [o copy], a = coded(o);
	show(what, o, keys); show("  copy", c, keys); show("  coded", a, keys);
	printf("  same object from copy %d; equal: twin %d copy %d coded %d; hash twin %d\n", c == o, [o isEqual:twin], [o isEqual:c], [o isEqual:a], [o hash] == [twin hash]);
}
#define ALL(expr, keys) @try { all(#expr, expr, expr, keys); } @catch (NSException *e) { printf("%s raised %s: %s\n", #expr, e.name.UTF8String, e.reason.UTF8String); }
#define VALUE(x) printf("VALUE %s=%ld\n", #x, (long)(x))
