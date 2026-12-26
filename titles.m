#import <Foundation/Foundation.h>
#import <CoreLocation/CoreLocation.h>
#import <Contacts/Contacts.h>
#import <MapKit/MapKit.h>
#include <stdio.h>
#pragma clang diagnostic ignored "-Wdeprecated-declarations"
static void t(const char *what, NSDictionary *a)
{
	MKPlacemark *p = [[MKPlacemark alloc] initWithCoordinate:CLLocationCoordinate2DMake(1, 2) addressDictionary:a];
	NSString *f = [CNPostalAddressFormatter stringFromPostalAddress:p.postalAddress style:CNPostalAddressFormatterStyleMailingAddress];
	printf("TITLE %s: %s | subtitle %s | formatter %s | dictionary kept %d\n", what, p.title ? [[p.title stringByReplacingOccurrencesOfString:@"\n" withString:@"\\n"] UTF8String] : "nil", p.subtitle.UTF8String ?: "nil", [[f stringByReplacingOccurrencesOfString:@"\n" withString:@"\\n"] UTF8String], (int)[p.addressDictionary isEqual:a]);
}
int main(void)
{
	@autoreleasepool {
		NSLocale *l = [NSLocale currentLocale]; printf("TITLE locale %s country %s\n", l.localeIdentifier.UTF8String, l.countryCode.UTF8String ?: "nil");
		t("full US", @{ @"Name": @"N", @"Street": @"1 Main St", @"Thoroughfare": @"Main St", @"SubThoroughfare": @"1", @"City": @"City", @"SubLocality": @"Sub", @"State": @"ST", @"SubAdministrativeArea": @"County", @"ZIP": @"12345", @"Country": @"Country", @"CountryCode": @"US" });
		t("no sub parts", @{ @"Street": @"1 Main St", @"City": @"City", @"State": @"ST", @"ZIP": @"12345", @"Country": @"Country", @"CountryCode": @"US" });
		t("no code", @{ @"Street": @"1 Main St", @"City": @"City", @"State": @"ST", @"ZIP": @"12345", @"Country": @"Country" });
		t("no country", @{ @"Street": @"1 Main St", @"City": @"City", @"State": @"ST", @"ZIP": @"12345", @"CountryCode": @"US" });
		t("street and city", @{ @"Street": @"1 Main St", @"City": @"City" });
		t("thoroughfare only", @{ @"Thoroughfare": @"Main St", @"City": @"City" });
		t("two line street", @{ @"Street": @"1 Main St\nApt 2", @"City": @"City", @"Country": @"Country" });
		t("Germany", @{ @"Street": @"Hauptstr. 1", @"City": @"Berlin", @"ZIP": @"10115", @"State": @"BE", @"Country": @"Germany", @"CountryCode": @"DE" });
		t("Japan", @{ @"Street": @"1-1", @"SubLocality": @"Sub", @"City": @"Minato", @"ZIP": @"105-0011", @"State": @"Tokyo", @"Country": @"Japan", @"CountryCode": @"JP" });
		t("name only", @{ @"Name": @"N" }); t("empty", @{}); t("lines", @{ @"FormattedAddressLines": @[@"Line 1", @"Line 2"], @"Street": @"x" });
	}
	return 0;
}
