// CFLAGS: -fobjc-arc -framework Foundation -framework CoreLocation -framework Intents
// Copyright (C) 2026 Darling Developers
// The restaurant, reservation and card classes of Intents, as on macOS 26.7.3 (the test passes there in a Mac Catalyst process).
#import <Foundation/Foundation.h>
#import <CoreLocation/CoreLocation.h>
#import <Intents/Intents.h>
#include <stdio.h>
#pragma clang diagnostic ignored "-Wdeprecated-declarations"

static int failures;
#define CHECK(...) do { if (!(__VA_ARGS__)) { printf("FAIL line %d: %s\n", __LINE__, #__VA_ARGS__); failures++; } } while (0)

static id coded(id object)
{
	NSData *data = [NSKeyedArchiver archivedDataWithRootObject:object requiringSecureCoding:YES error:NULL];
	return data ? [NSKeyedUnarchiver unarchivedObjectOfClass:[object class] fromData:data error:NULL] : nil;
}

// A copy and an archive keep the state in another object.
static BOOL kept(id object)
{
	id copy = [object copy], decoded = coded(object);
	return copy != object && [object isEqual:copy] && [copy isEqual:object] && [object isEqual:decoded] && [decoded isEqual:object];
}

static INRestaurant *restaurantAt(double latitude, NSString *name)
{
	return [[INRestaurant alloc] initWithLocation:[[CLLocation alloc] initWithLatitude:latitude longitude:2] name:name vendorIdentifier:@"vendor" restaurantIdentifier:@"id"];
}

static INRestaurantGuest *guestWith(NSString *phone, NSString *email)
{
	NSPersonNameComponents *name = [NSPersonNameComponents new];
	name.givenName = @"Ann";
	name.familyName = @"Lee";
	return [[INRestaurantGuest alloc] initWithNameComponents:name phoneNumber:phone emailAddress:email];
}

static INRestaurantOffer *offerWith(NSString *title)
{
	INRestaurantOffer *offer = [INRestaurantOffer new];
	offer.offerTitleText = title;
	offer.offerDetailText = @"detail";
	offer.offerIdentifier = @"offer";
	return offer;
}

static void models(void)
{
	INRestaurant *restaurant = restaurantAt(1, @"name");
	CHECK(restaurant.location.coordinate.latitude == 1 && [restaurant.name isEqual:@"name"] && [restaurant.vendorIdentifier isEqual:@"vendor"] && [restaurant.restaurantIdentifier isEqual:@"id"]);
	CHECK(kept(restaurant) && [restaurant isEqual:restaurantAt(1, @"name")]);
	CHECK(![restaurant isEqual:restaurantAt(3, @"name")] && ![restaurant isEqual:restaurantAt(1, @"other")] && ![restaurant isEqual:@"name"]);

	INRestaurantGuest *guest = guestWith(@"1", @"a@example.com");
	CHECK([guest.phoneNumber isEqual:@"1"] && [guest.emailAddress isEqual:@"a@example.com"] && [guest.nameComponents.givenName isEqual:@"Ann"]);
	CHECK([guest.displayName isEqual:@"Ann Lee"] && [guest.personHandle.value isEqual:@""] && guest.personHandle.type == INPersonHandleTypeUnknown);
	CHECK([guest isEqual:[guest copy]] && [guest isEqual:coded(guest)] && [guest isEqual:guestWith(@"1", @"a@example.com")]);
	CHECK(![guest isEqual:guestWith(@"2", @"a@example.com")] && ![guest isEqual:guestWith(@"1", nil)]);
	INRestaurantGuest *unnamed = [[INRestaurantGuest alloc] initWithNameComponents:nil phoneNumber:@"1" emailAddress:nil];
	CHECK([unnamed.displayName isEqual:@""]);

	INRestaurantGuestDisplayPreferences *preferences = [INRestaurantGuestDisplayPreferences new];
	CHECK(!preferences.nameFieldFirstNameOptional && !preferences.nameFieldLastNameOptional && preferences.nameFieldShouldBeDisplayed && preferences.emailAddressFieldShouldBeDisplayed);
	CHECK(preferences.phoneNumberFieldShouldBeDisplayed && preferences.nameEditable && preferences.emailAddressEditable && preferences.phoneNumberEditable);
	INRestaurantGuestDisplayPreferences *changed = [preferences copy];
	changed.nameEditable = NO;
	changed.nameFieldLastNameOptional = YES;
	CHECK(kept(preferences) && kept(changed) && ![preferences isEqual:changed] && ![coded(changed) nameEditable] && [coded(changed) nameFieldLastNameOptional]);

	CHECK([INRestaurantOffer new].offerTitleText == nil && kept(offerWith(@"title")) && ![offerWith(@"title") isEqual:offerWith(@"other")]);

	INDefaultCardTemplate *card = [[INDefaultCardTemplate alloc] initWithTitle:@"title"];
	CHECK([card.title isEqual:@"title"] && card.subtitle == nil && card.image == nil && [card isEqual:[[INDefaultCardTemplate alloc] initWithTitle:@"title"]]);
	INDefaultCardTemplate *full = [card copy];
	full.subtitle = @"subtitle";
	full.image = [INImage imageNamed:@"image"];
	CHECK(kept(card) && kept(full) && ![card isEqual:full] && [[coded(full) subtitle] isEqual:@"subtitle"] && [[coded(full) image] isEqual:full.image]);

	INRelevantShortcut *relevant = [[INRelevantShortcut alloc] initWithShortcut:[[INShortcut alloc] initWithUserActivity:[[NSUserActivity alloc] initWithActivityType:@"type"]]];
	CHECK(relevant.watchTemplate == nil);
	relevant.watchTemplate = full;
	CHECK([relevant.watchTemplate isEqual:full] && [[[relevant copy] watchTemplate] isEqual:full]);
}

static INRestaurantReservationUserBooking *userBooking(NSDate *day)
{
	return [[INRestaurantReservationUserBooking alloc] initWithRestaurant:restaurantAt(1, @"name") bookingDate:day partySize:2 bookingIdentifier:@"booking"
		guest:guestWith(@"1", nil) status:INRestaurantReservationUserBookingStatusConfirmed dateStatusModified:day];
}

static void bookings(NSDate *day)
{
	INRestaurantReservationBooking *booking = [[INRestaurantReservationBooking alloc] initWithRestaurant:restaurantAt(1, @"name") bookingDate:day partySize:2 bookingIdentifier:@"booking"];
	CHECK([booking.restaurant isEqual:restaurantAt(1, @"name")] && [booking.bookingDate isEqual:day] && booking.partySize == 2 && [booking.bookingIdentifier isEqual:@"booking"]);
	CHECK(booking.bookingAvailable && !booking.requiresManualRequest && !booking.requiresEmailAddress && !booking.requiresName && !booking.requiresPhoneNumber && booking.offers == nil && booking.bookingDescription == nil);
	INRestaurantReservationBooking *other = [booking copy];
	other.bookingAvailable = NO;
	other.requiresName = YES;
	other.offers = @[offerWith(@"title")];
	CHECK(kept(booking) && kept(other) && ![booking isEqual:other] && ![coded(other) isBookingAvailable] && [[coded(other) offers] isEqual:other.offers]);

	INRestaurantReservationUserBooking *user = userBooking(day);
	CHECK([user.guest isEqual:guestWith(@"1", nil)] && user.status == 1 && [user.dateStatusModified isEqual:day] && user.partySize == 2 && user.bookingAvailable);
	INRestaurantReservationUserBooking *full = [user copy];
	full.advisementText = @"advice";
	full.selectedOffer = offerWith(@"title");
	full.guestProvidedSpecialRequestText = @"request";
	full.bookingDescription = @"description";
	CHECK(kept(user) && kept(full) && ![user isEqual:full] && [user isEqual:userBooking(day)]);
	INRestaurantReservationUserBooking *decoded = coded(full);
	CHECK([decoded.advisementText isEqual:@"advice"] && [decoded.selectedOffer isEqual:offerWith(@"title")] && [decoded.guestProvidedSpecialRequestText isEqual:@"request"] && [decoded.bookingDescription isEqual:@"description"]);
}

static void intents(NSDate *day)
{
	NSDateComponents *evening = [NSDateComponents new];
	evening.hour = 19;
	INRestaurant *restaurant = restaurantAt(1, @"name");
#define BOOK(size) [[INBookRestaurantReservationIntent alloc] initWithRestaurant:restaurant bookingDateComponents:evening partySize:size \
	bookingIdentifier:@"booking" guest:guestWith(@"1", nil) selectedOffer:offerWith(@"title") guestProvidedSpecialRequestText:@"request"]
	INBookRestaurantReservationIntent *book = BOOK(3);
	CHECK([book.restaurant isEqual:restaurant] && book.bookingDateComponents.hour == 19 && book.partySize == 3 && [book.bookingIdentifier isEqual:@"booking"]);
	CHECK([book.guest isEqual:guestWith(@"1", nil)] && [book.selectedOffer isEqual:offerWith(@"title")] && [book.guestProvidedSpecialRequestText isEqual:@"request"]);
	CHECK(kept(book) && [book isEqual:BOOK(3)] && ![book isEqual:BOOK(4)]);

	INGetAvailableRestaurantReservationBookingsIntent *available = [[INGetAvailableRestaurantReservationBookingsIntent alloc] initWithRestaurant:restaurant partySize:4
		preferredBookingDateComponents:evening maximumNumberOfResults:@5 earliestBookingDateForResults:day latestBookingDateForResults:[day dateByAddingTimeInterval:60]];
	CHECK(available.partySize == 4 && available.preferredBookingDateComponents.hour == 19 && [available.maximumNumberOfResults isEqual:@5] && kept(available));
	CHECK([available.earliestBookingDateForResults isEqual:day] && [available.latestBookingDateForResults timeIntervalSinceDate:day] == 60);

	// A copy of this one has no restaurant on macOS.
	INGetAvailableRestaurantReservationBookingDefaultsIntent *defaults = [[INGetAvailableRestaurantReservationBookingDefaultsIntent alloc] initWithRestaurant:restaurant];
	CHECK([defaults.restaurant isEqual:restaurant] && [defaults isEqual:coded(defaults)]);

	INGetUserCurrentRestaurantReservationBookingsIntent *current = [[INGetUserCurrentRestaurantReservationBookingsIntent alloc] initWithRestaurant:restaurant
		reservationIdentifier:@"booking" maximumNumberOfResults:@6 earliestBookingDateForResults:day];
	CHECK([current.reservationIdentifier isEqual:@"booking"] && [current.maximumNumberOfResults isEqual:@6] && [current.earliestBookingDateForResults isEqual:day] && kept(current));

	CHECK(kept([INGetRestaurantGuestIntent new]) && ![[INGetRestaurantGuestIntent new] isEqual:[INGetRestaurantGuestIntent new]]);
}

static void responses(NSDate *day)
{
	INBookRestaurantReservationIntentResponse *book = [[INBookRestaurantReservationIntentResponse alloc] initWithCode:INBookRestaurantReservationIntentCodeFailureRequiringAppLaunchServiceTemporarilyUnavailable userActivity:nil];
	CHECK(book.code == 5 && book.userBooking == nil);
	book.userBooking = userBooking(day);
	CHECK(kept(book) && [[coded(book) userBooking] isEqual:userBooking(day)]);

	INGetAvailableRestaurantReservationBookingsIntentResponse *available = [[INGetAvailableRestaurantReservationBookingsIntentResponse alloc] initWithAvailableBookings:@[userBooking(day)]
		code:INGetAvailableRestaurantReservationBookingsIntentCodeFailureRequestUnspecified userActivity:nil];
	available.localizedRestaurantDescriptionText = @"restaurant";
	available.localizedBookingAdvisementText = @"advice";
	CHECK(available.code == 3 && [available.availableBookings isEqual:@[userBooking(day)]] && available.termsAndConditions == nil && kept(available));
	CHECK([[coded(available) localizedRestaurantDescriptionText] isEqual:@"restaurant"] && [[coded(available) localizedBookingAdvisementText] isEqual:@"advice"]);

	INGetAvailableRestaurantReservationBookingDefaultsIntentResponse *defaults = [[INGetAvailableRestaurantReservationBookingDefaultsIntentResponse alloc] initWithDefaultPartySize:2
		defaultBookingDate:day code:INGetAvailableRestaurantReservationBookingDefaultsIntentResponseCodeUnspecified userActivity:nil];
	CHECK(defaults.code == 2 && defaults.defaultPartySize == 2 && [defaults.defaultBookingDate isEqual:day] && defaults.maximumPartySize == nil && defaults.minimumPartySize == nil);
	defaults.maximumPartySize = @8;
	defaults.minimumPartySize = @1;
	CHECK(kept(defaults) && [[coded(defaults) maximumPartySize] isEqual:@8] && [[coded(defaults) minimumPartySize] isEqual:@1]);

	INGetUserCurrentRestaurantReservationBookingsIntentResponse *current = [[INGetUserCurrentRestaurantReservationBookingsIntentResponse alloc] initWithUserCurrentBookings:@[userBooking(day)]
		code:INGetUserCurrentRestaurantReservationBookingsIntentResponseCodeUnspecified userActivity:nil];
	CHECK(current.code == 3 && [current.userCurrentBookings isEqual:@[userBooking(day)]] && kept(current));

	INGetRestaurantGuestIntentResponse *guest = [[INGetRestaurantGuestIntentResponse alloc] initWithCode:INGetRestaurantGuestIntentResponseCodeFailure userActivity:nil];
	guest.guest = guestWith(@"1", nil);
	guest.guestDisplayPreferences = [INRestaurantGuestDisplayPreferences new];
	CHECK(guest.code == 1 && kept(guest) && [[coded(guest) guest] isEqual:guestWith(@"1", nil)] && [coded(guest) guestDisplayPreferences].nameEditable);
}

#define MAKE(r, w, n, b, g, o, s) [[INBookRestaurantReservationIntent alloc] initWithRestaurant:r bookingDateComponents:w partySize:n bookingIdentifier:b guest:g selectedOffer:o guestProvidedSpecialRequestText:s]
#define SAY(what, x) printf("MEASURED %s: %d\n", what, (int)[base isEqual:x])
int main(void)
{
	@autoreleasepool {
		NSDateComponents *w = [NSDateComponents new], *w2 = [NSDateComponents new], *w3 = [NSDateComponents new]; w.hour = 19; w2.hour = 19; w3.hour = 20;
		INRestaurant *r = restaurantAt(1, @"name"); INRestaurantGuest *g = guestWith(@"1", nil); INRestaurantOffer *o = offerWith(@"title");
		INBookRestaurantReservationIntent *base = MAKE(r, w, 3, @"b", g, o, @"s");
		SAY("copy", [base copy]); SAY("coded", coded(base)); SAY("same parts", MAKE(r, w, 3, @"b", g, o, @"s"));
		SAY("equal restaurant", MAKE(restaurantAt(1, @"name"), w, 3, @"b", g, o, @"s")); SAY("other restaurant", MAKE(restaurantAt(1, @"x"), w, 3, @"b", g, o, @"s"));
		SAY("equal date", MAKE(r, w2, 3, @"b", g, o, @"s")); SAY("other date", MAKE(r, w3, 3, @"b", g, o, @"s"));
		SAY("other size", MAKE(r, w, 4, @"b", g, o, @"s")); SAY("other booking", MAKE(r, w, 3, @"c", g, o, @"s"));
		SAY("equal guest", MAKE(r, w, 3, @"b", guestWith(@"1", nil), o, @"s")); SAY("other guest", MAKE(r, w, 3, @"b", guestWith(@"2", nil), o, @"s"));
		SAY("equal offer", MAKE(r, w, 3, @"b", g, offerWith(@"title"), @"s")); SAY("other offer", MAKE(r, w, 3, @"b", g, offerWith(@"x"), @"s")); SAY("other request", MAKE(r, w, 3, @"b", g, o, @"x"));
		base = MAKE(r, w, 3, @"b", nil, nil, nil); SAY("without the optional parts", MAKE(r, w, 3, @"b", nil, nil, nil));
		{
			NSDate *day = [NSDate dateWithTimeIntervalSince1970:0];
#define FIND(n) [[INGetAvailableRestaurantReservationBookingsIntent alloc] initWithRestaurant:r partySize:n preferredBookingDateComponents:w maximumNumberOfResults:@5 earliestBookingDateForResults:day latestBookingDateForResults:day]
			INGetAvailableRestaurantReservationBookingsIntent *base = FIND(3); SAY("available, same", FIND(3)); SAY("available, other size", FIND(4));
			INRestaurantReservationUserBooking *b2 = userBooking(day); { INRestaurantReservationUserBooking *base = userBooking(day); b2.partySize = 9; SAY("user booking, other size", b2); b2 = userBooking(day); b2.status = 2; SAY("user booking, other status", b2); }
		}
	}
	return 0;
}
