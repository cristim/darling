#import "common.h"
#import <Contacts/Contacts.h>
#import <MapKit/MapKit.h>
static NSString *keys = @"name thoroughfare subThoroughfare locality subLocality administrativeArea subAdministrativeArea postalCode ISOcountryCode country inlandWater ocean areasOfInterest location region timeZone postalAddress";
static void more(const char *what, CLPlacemark *p)
{
	printf("  %s class %s, location %f %f accuracy %f, dictionary %s, description %s\n", what, object_getClassName(p), p.location.coordinate.latitude, p.location.coordinate.longitude, p.location.horizontalAccuracy, [[[p.addressDictionary description] stringByReplacingOccurrencesOfString:@"\n" withString:@" "] UTF8String], [[[p description] stringByReplacingOccurrencesOfString:@"\n" withString:@" "] UTF8String]);
	if (p.region) printf("  region %s\n", p.region.description.UTF8String);
	CNPostalAddress *a = p.postalAddress; if (a) printf("  address street=%s sub=%s city=%s subadmin=%s state=%s zip=%s country=%s iso=%s\n", text(a.street), text(a.subLocality), text(a.city), text(a.subAdministrativeArea), text(a.state), text(a.postalCode), text(a.country), text(a.ISOCountryCode));
}
#define P(what, expr) @try { CLPlacemark *p = expr, *q = expr; all(what, p, q, keys); more("it", p); more("copy", [p copy]); } @catch (NSException *e) { printf("%s raised %s: %s\n", what, e.name.UTF8String, e.reason.UTF8String); }
int main(void)
{
	setvbuf(stdout, NULL, _IONBF, 0);
	@autoreleasepool {
		CLLocation *here = [[CLLocation alloc] initWithLatitude:1 longitude:2];
		CNMutablePostalAddress *a = [CNMutablePostalAddress new]; a.street = @"1 Main St"; a.subLocality = @"Sub"; a.city = @"City"; a.subAdministrativeArea = @"County"; a.state = @"ST"; a.postalCode = @"12345"; a.country = @"Country"; a.ISOCountryCode = @"US";
		CNMutablePostalAddress *plain = [CNMutablePostalAddress new]; plain.street = @"Main St"; plain.city = @"City";
		P("location only", [CLPlacemark placemarkWithLocation:here name:nil postalAddress:nil]);
		P("location, name", [CLPlacemark placemarkWithLocation:here name:@"Home" postalAddress:nil]);
		P("all", [CLPlacemark placemarkWithLocation:here name:@"Home" postalAddress:a]);
		P("no name", [CLPlacemark placemarkWithLocation:here name:nil postalAddress:a]);
		P("small address", [CLPlacemark placemarkWithLocation:here name:@"Home" postalAddress:plain]);
		CLPlacemark *base = [CLPlacemark placemarkWithLocation:here name:@"Home" postalAddress:a];
		printf("equal: other name %d, other address %d, other location %d\n", [base isEqual:[CLPlacemark placemarkWithLocation:here name:@"x" postalAddress:a]], [base isEqual:[CLPlacemark placemarkWithLocation:here name:@"Home" postalAddress:plain]], [base isEqual:[CLPlacemark placemarkWithLocation:[[CLLocation alloc] initWithLatitude:5 longitude:2] name:@"Home" postalAddress:a]]);
		P("from placemark", [[CLPlacemark alloc] initWithPlacemark:base]);
		CLLocationCoordinate2D c = CLLocationCoordinate2DMake(1, 2);
		P("MK coordinate", [[MKPlacemark alloc] initWithCoordinate:c]);
		P("MK address", ([[MKPlacemark alloc] initWithCoordinate:c postalAddress:a]));
		P("MK dictionary", ([[MKPlacemark alloc] initWithCoordinate:c addressDictionary:@{ @"Name": @"N", @"Street": @"1 Main St", @"Thoroughfare": @"Main St", @"SubThoroughfare": @"1", @"City": @"City", @"SubLocality": @"Sub", @"State": @"ST", @"SubAdministrativeArea": @"County", @"ZIP": @"12345", @"Country": @"Country", @"CountryCode": @"US", @"InlandWater": @"Lake", @"Ocean": @"Sea" }]));
		P("MK from placemark", [[MKPlacemark alloc] initWithPlacemark:base]);
		MKPlacemark *m = [[MKPlacemark alloc] initWithCoordinate:c postalAddress:a]; show("MK extras", m, @"title subtitle countryCode");
		P("request ride", ({ INRequestRideIntent *i = [[INRequestRideIntent alloc] initWithPickupLocation:base dropOffLocation:base rideOptionName:nil partySize:nil paymentMethod:nil scheduledPickupTime:nil]; [coded(i) pickupLocation]; }));
	}
	return 0;
}
