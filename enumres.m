#import "common.h"
#import <Contacts/Contacts.h>
#import <objc/runtime.h>
#define P(...) printf("LAST %s\n", [[NSString stringWithFormat:__VA_ARGS__] UTF8String])
#define TRY(what, ...) @try { __VA_ARGS__; } @catch (NSException *e) { P(@"%s raised %@: %@", what, e.name, e.reason); }
int main(void)
{
	setvbuf(stdout, NULL, _IONBF, 0);
	@autoreleasepool {
		TRY("success", id a = [INEnumResolutionResult successWithResolvedValue:3]; id b = [INEnumResolutionResult successWithResolvedValue:3]; P(@"success class %@ equal twin %d distinct objects %d", [a class], [a isEqual:b], a != b));
		TRY("confirm", id c = [INEnumResolutionResult confirmationRequiredWithValueToConfirm:3]; P(@"confirm class %@", [c class]));
		TRY("inherited", P(@"needsValue %@ notRequired %@ unsupported %@", [[INEnumResolutionResult needsValue] class], [[INEnumResolutionResult notRequired] class], [[INEnumResolutionResult unsupported] class]));
		CNMutablePostalAddress *address = [CNMutablePostalAddress new]; address.city = @"City";
		CLPlacemark *place = [CLPlacemark placemarkWithLocation:[[CLLocation alloc] initWithLatitude:1 longitude:2] name:@"Home" postalAddress:address];
		INListRideOptionsIntent *list = [[INListRideOptionsIntent alloc] initWithPickupLocation:place dropOffLocation:place];
		TRY("region", INListRideOptionsIntent *d = coded(list); for (INListRideOptionsIntent *i in @[list, [list copy], d]) P(@"ride placemark name %@ city %@ accuracy %.1f region %@", i.pickupLocation.name, i.pickupLocation.locality, i.pickupLocation.location.horizontalAccuracy, i.pickupLocation.region));
		P(@"end");
	}
	return 0;
}
