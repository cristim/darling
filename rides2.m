#import "common.h"
#import <MapKit/MapKit.h>
#define P(...) printf("RIDE %s\n", [[NSString stringWithFormat:__VA_ARGS__] UTF8String])
#define TRY(what, ...) @try { __VA_ARGS__; } @catch (NSException *e) { P(@"%s raised %@: %@", what, e.name, e.reason); }
static NSString *place(CLPlacemark *p) { return p ? [NSString stringWithFormat:@"%@ %@ %.1f,%.1f", [p class], p.locality, p.location.coordinate.latitude, p.location.coordinate.longitude] : @"nil"; }
static id round_(id o, NSError **e) { NSData *d = [NSKeyedArchiver archivedDataWithRootObject:o requiringSecureCoding:YES error:e]; return d ? [NSKeyedUnarchiver unarchivedObjectOfClass:[o class] fromData:d error:e] : nil; }
static void look(const char *w, INIntent *a, INIntent *twin, NSArray *places)
{
	TRY(w,
		INIntent *c = [a copy]; NSError *e = nil; id d = round_(a, &e);
		P(@"%s: copy same object %d; equal copy %d coded %d twin %d; hash copy %d coded %d; coded %@ error %@", w, c == a, [a isEqual:c], [a isEqual:d], [a isEqual:twin], a.hash == c.hash, a.hash == [d hash], [d class], e.localizedDescription);
		P(@"%s identifier %@ copy %@ coded %@ twin %@", w, a.identifier, c.identifier, [d identifier], twin.identifier);
		for (NSString *k in places)
			P(@"%s %@: %@ | copy %@ same object %d | coded %@", w, k, place([a valueForKey:k]), place([c valueForKey:k]), [a valueForKey:k] == [c valueForKey:k], place([d valueForKey:k]));
	);
}
int main(void)
{
	setvbuf(stdout, NULL, _IONBF, 0);
	@autoreleasepool {
		MKPlacemark *from = [[MKPlacemark alloc] initWithCoordinate:CLLocationCoordinate2DMake(1, 2) addressDictionary:@{ @"City": @"From" }], *to = [[MKPlacemark alloc] initWithCoordinate:CLLocationCoordinate2DMake(3, 4) addressDictionary:@{ @"City": @"To" }];
		CLPlacemark *plain = [[CLPlacemark alloc] initWithPlacemark:from];
		INSpeakableString *opt = [[INSpeakableString alloc] initWithSpokenPhrase:@"opt"];
		INRequestRideIntent *(^request)(CLPlacemark *, NSNumber *) = ^(CLPlacemark *a, NSNumber *n) { return [[INRequestRideIntent alloc] initWithPickupLocation:a dropOffLocation:to rideOptionName:opt partySize:n paymentMethod:nil scheduledPickupTime:nil]; };
		NSArray *both = @[@"pickupLocation", @"dropOffLocation"];
		INRequestRideIntent *r = request(from, @2); P(@"kept the given placemark object %d", r.pickupLocation == from);
		look("request MKPlacemark", r, request(from, @2), both);
		look("request CLPlacemark", request(plain, nil), request(plain, nil), both);
		look("list", [[INListRideOptionsIntent alloc] initWithPickupLocation:from dropOffLocation:to], [[INListRideOptionsIntent alloc] initWithPickupLocation:from dropOffLocation:to], both);
		look("list empty", [[INListRideOptionsIntent alloc] initWithPickupLocation:(id)nil dropOffLocation:(id)nil], [[INListRideOptionsIntent alloc] initWithPickupLocation:(id)nil dropOffLocation:(id)nil], both);
		look("status", [INGetRideStatusIntent new], [INGetRideStatusIntent new], @[]);
		INCancelRideIntent *c = [[INCancelRideIntent alloc] initWithRideIdentifier:@"r"];
		look("cancel", c, [[INCancelRideIntent alloc] initWithRideIdentifier:@"r"], @[]);
		TRY("cancel nil", P(@"cancel nil identifier: %@", [[INCancelRideIntent alloc] initWithRideIdentifier:(id)nil]));
		TRY("feedback nil", P(@"feedback nil identifier: %@", [[INSendRideFeedbackIntent alloc] initWithRideIdentifier:(id)nil]));
		INSendRideFeedbackIntent *f = [[INSendRideFeedbackIntent alloc] initWithRideIdentifier:@"r"]; f.rating = @42; P(@"rating out of range kept: %@", f.rating);
		look("feedback", f, [[INSendRideFeedbackIntent alloc] initWithRideIdentifier:@"r"], @[]);
		P(@"superclasses request %@ response %@", [INRequestRideIntent superclass], [INGetRideStatusIntentResponse superclass]);
		P(@"end");
	}
	return 0;
}
