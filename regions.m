#import "common.h"
#import <Contacts/Contacts.h>
#import <MapKit/MapKit.h>
static NSString *keys = @"identifier notifyOnEntry notifyOnExit radius";
static CLCircularRegion *circle(double lat, double lon, double radius, NSString *name) { return [[CLCircularRegion alloc] initWithCenter:CLLocationCoordinate2DMake(lat, lon) radius:radius identifier:name]; }
int main(void)
{
	setvbuf(stdout, NULL, _IONBF, 0);
	@autoreleasepool {
		ALL(circle(1, 2, 100, @"r"), keys);
		CLCircularRegion *r = circle(1, 2, 100, @"r"), *d = coded(r);
		printf("center %f %f decoded %f %f; description %s\n", r.center.latitude, r.center.longitude, d.center.latitude, d.center.longitude, r.description.UTF8String);
		printf("equal: other center %d, other radius %d, other identifier %d, plain region class %s\n", [r isEqual:circle(5, 2, 100, @"r")], [r isEqual:circle(1, 2, 200, @"r")], [r isEqual:circle(1, 2, 100, @"x")], object_getClassName([r superclass]));
		CLCircularRegion *q = [r copy]; q.notifyOnEntry = NO; printf("other notify equal %d; copy notify %d original %d\n", [r isEqual:q], q.notifyOnEntry, r.notifyOnEntry);
		printf("contains: center %d, 50 m %d, 99 m %d, 101 m %d, far %d\n", [r containsCoordinate:r.center], [r containsCoordinate:CLLocationCoordinate2DMake(1.00045, 2)], [r containsCoordinate:CLLocationCoordinate2DMake(1.00089, 2)], [r containsCoordinate:CLLocationCoordinate2DMake(1.00092, 2)], [r containsCoordinate:CLLocationCoordinate2DMake(9, 9)]);
		show("negative radius", circle(1, 2, -5, @"n"), keys); show("huge radius", circle(1, 2, 1e9, @"h"), keys);
		@try { show("nil identifier", circle(1, 2, 3, nil), keys); } @catch (NSException *e) { printf("nil identifier raised %s: %s\n", e.name.UTF8String, e.reason.UTF8String); }
		@try { show("bad center", circle(200, 2, 3, @"b"), keys); } @catch (NSException *e) { printf("bad center raised %s: %s\n", e.name.UTF8String, e.reason.UTF8String); }
		CLRegion *old = [[CLRegion alloc] initCircularRegionWithCenter:CLLocationCoordinate2DMake(1, 2) radius:100 identifier:@"r"]; show("old initializer", old, keys); printf("class %s\n", object_getClassName(old));
		CLLocation *l = [[CLLocation alloc] initWithCoordinate:CLLocationCoordinate2DMake(1, 2) altitude:7 horizontalAccuracy:33 verticalAccuracy:4 timestamp:[NSDate dateWithTimeIntervalSince1970:86400]];
		CLPlacemark *p = [CLPlacemark placemarkWithLocation:l name:@"Home" postalAddress:nil];
		printf("placemark location: accuracy %f altitude %f vertical %f time %f same object %d; region radius %f\n", p.location.horizontalAccuracy, p.location.altitude, p.location.verticalAccuracy, p.location.timestamp.timeIntervalSince1970, p.location == l, ((CLCircularRegion *)p.region).radius);
		show("placemark region", p.region, keys);
		CLPlacemark *blank = [[CLPlacemark alloc] initWithPlacemark:[CLPlacemark placemarkWithLocation:l name:nil postalAddress:nil]]; show("copied placemark", blank, @"name location region postalAddress");
		MKPlacemark *m = [[MKPlacemark alloc] initWithCoordinate:CLLocationCoordinate2DMake(1, 2) addressDictionary:@{ @"FormattedAddressLines": @[@"Line 1", @"Line 2"], @"Name": @"N" }];
		show("lines only", m, @"title subtitle name thoroughfare countryCode"); printf("coordinate %f %f\n", m.coordinate.latitude, m.coordinate.longitude);
		m = [[MKPlacemark alloc] initWithCoordinate:CLLocationCoordinate2DMake(1, 2) addressDictionary:@{ @"Name": @"N" }]; show("name only", m, @"title subtitle name");
		m = [[MKPlacemark alloc] initWithCoordinate:CLLocationCoordinate2DMake(1, 2)]; show("nothing", m, @"title subtitle name");
		printf("title with address: %s\n", text([[[MKPlacemark alloc] initWithCoordinate:CLLocationCoordinate2DMake(1, 2) addressDictionary:@{ @"Name": @"N", @"Street": @"1 Main St", @"City": @"City" }] title]));
	}
	return 0;
}
