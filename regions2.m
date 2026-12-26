#import <Foundation/Foundation.h>
#import <CoreLocation/CoreLocation.h>
#include <stdio.h>
#pragma clang diagnostic ignored "-Wdeprecated-declarations"
#define P(...) printf("REGION %s\n", [[NSString stringWithFormat:__VA_ARGS__] UTF8String])
#define TRY(what, ...) @try { __VA_ARGS__; } @catch (NSException *e) { P(@"%s raised %@: %@", what, e.name, e.reason); }
static void show(const char *what, CLRegion *r)
{
	TRY(what, P(@"%s: %@ class %@ identifier %@ entry %d exit %d hash %lu", what, r, [r class], r.identifier, r.notifyOnEntry, r.notifyOnExit, (unsigned long)r.hash));
	TRY(what, CLRegion *c = [r copy]; P(@"%s copy: %@ class %@ identifier %@ same object %d equal %d", what, c, [c class], c.identifier, c == r, [r isEqual:c]));
	TRY(what, P(@"%s center %f,%f radius %f contains 0,0 %d", what, r.center.latitude, r.center.longitude, r.radius, [r containsCoordinate:CLLocationCoordinate2DMake(0, 0)]));
	TRY(what, NSError *e = nil; NSData *d = [NSKeyedArchiver archivedDataWithRootObject:r requiringSecureCoding:YES error:&e]; id o = d ? [NSKeyedUnarchiver unarchivedObjectOfClass:[r class] fromData:d error:&e] : nil; P(@"%s archived %d decoded %@ error %@", what, d != nil, o, e.localizedDescription));
}
int main(void)
{
	@autoreleasepool {
		setvbuf(stdout, NULL, _IONBF, 0);
		for (NSString *s in @[@"center", @"radius", @"containsCoordinate:", @"initWithCoder:"])
			P(@"CLRegion instances respond to %@: %d", s, [CLRegion instancesRespondToSelector:NSSelectorFromString(s)]);
		show("old circular", [[CLRegion alloc] initCircularRegionWithCenter:CLLocationCoordinate2DMake(1, 2) radius:7 identifier:@"r"]);
		TRY("old circular nil", P(@"old circular with nil identifier: %@", [[CLRegion alloc] initCircularRegionWithCenter:CLLocationCoordinate2DMake(1, 2) radius:7 identifier:nil]));
		show("circular init", [[CLCircularRegion alloc] init]);
		show("circular init again", [[CLCircularRegion alloc] init]);
		TRY("two inits", P(@"two circular inits equal %d", [[[CLCircularRegion alloc] init] isEqual:[[CLCircularRegion alloc] init]]));
		show("plain init", [[CLRegion alloc] init]);
		P(@"end");
	}
	return 0;
}
