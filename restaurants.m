#import "common.h"
int main(void)
{
	setvbuf(stdout, NULL, _IONBF, 0);
	@autoreleasepool {
		CLLocation *here = [[CLLocation alloc] initWithLatitude:1 longitude:2];
		NSDate *day = [NSDate dateWithTimeIntervalSince1970:86400];
		NSDateComponents *when = [NSDateComponents new]; when.hour = 19;
		NSPersonNameComponents *name = [NSPersonNameComponents new]; name.givenName = @"Ann"; name.familyName = @"Lee";
#define REST(n) [[INRestaurant alloc] initWithLocation:here name:n vendorIdentifier:@"v" restaurantIdentifier:@"r"]
#define GUEST(p) [[INRestaurantGuest alloc] initWithNameComponents:name phoneNumber:p emailAddress:@"a@example.com"]
		INRestaurant *r = REST(@"n"); INRestaurantGuest *g = GUEST(@"1");
		ALL(REST(@"n"), @"location name vendorIdentifier restaurantIdentifier");
		printf("restaurant other name equal %d\n", [r isEqual:REST(@"m")]);
		ALL(GUEST(@"1"), @"phoneNumber emailAddress nameComponents displayName personHandle image contactIdentifier customIdentifier");
		printf("guest other phone equal %d\n", [g isEqual:GUEST(@"2")]);
		NSString *prefs = @"nameFieldFirstNameOptional nameFieldLastNameOptional nameFieldShouldBeDisplayed emailAddressFieldShouldBeDisplayed phoneNumberFieldShouldBeDisplayed nameEditable emailAddressEditable phoneNumberEditable";
		ALL([INRestaurantGuestDisplayPreferences new], prefs);
		ALL([INRestaurantOffer new], @"offerTitleText offerDetailText offerIdentifier");
		INRestaurantOffer *o = [INRestaurantOffer new]; o.offerTitleText = @"t"; o.offerDetailText = @"d"; o.offerIdentifier = @"i";
		INRestaurantOffer *o2 = [o copy]; o2.offerDetailText = @"other";
		show("offer", coded(o), @"offerTitleText offerDetailText offerIdentifier"); printf("offer changed copy equal %d\n", [o isEqual:o2]);
		NSString *booking = @"restaurant bookingDescription bookingDate partySize bookingIdentifier bookingAvailable offers requiresManualRequest requiresEmailAddress requiresName requiresPhoneNumber";
		ALL([[INRestaurantReservationBooking alloc] initWithRestaurant:r bookingDate:day partySize:2 bookingIdentifier:@"b"], booking);
		NSString *user = [booking stringByAppendingString:@" guest advisementText selectedOffer guestProvidedSpecialRequestText status dateStatusModified"];
		ALL([[INRestaurantReservationUserBooking alloc] initWithRestaurant:r bookingDate:day partySize:2 bookingIdentifier:@"b" guest:g status:INRestaurantReservationUserBookingStatusConfirmed dateStatusModified:day], user);
		INRestaurantReservationUserBooking *u = [[INRestaurantReservationUserBooking alloc] initWithRestaurant:r bookingDate:day partySize:2 bookingIdentifier:@"b" guest:g status:INRestaurantReservationUserBookingStatusConfirmed dateStatusModified:day];
		u.advisementText = @"adv"; u.selectedOffer = o; u.guestProvidedSpecialRequestText = @"req"; u.offers = @[o]; u.bookingDescription = @"desc"; u.requiresName = YES; u.bookingAvailable = NO;
		show("full user booking copy", [u copy], user); show("full user booking coded", coded(u), user);
		ALL(([[INBookRestaurantReservationIntent alloc] initWithRestaurant:r bookingDateComponents:when partySize:3 bookingIdentifier:@"b" guest:g selectedOffer:o guestProvidedSpecialRequestText:@"s"]), @"restaurant bookingDateComponents partySize bookingIdentifier guest selectedOffer guestProvidedSpecialRequestText");
		ALL([INBookRestaurantReservationIntent new], @"restaurant bookingDateComponents partySize bookingIdentifier guest selectedOffer guestProvidedSpecialRequestText");
		ALL(([[INGetAvailableRestaurantReservationBookingsIntent alloc] initWithRestaurant:r partySize:4 preferredBookingDateComponents:when maximumNumberOfResults:@5 earliestBookingDateForResults:day latestBookingDateForResults:day]), @"restaurant partySize preferredBookingDateComponents maximumNumberOfResults earliestBookingDateForResults latestBookingDateForResults");
		ALL([[INGetAvailableRestaurantReservationBookingDefaultsIntent alloc] initWithRestaurant:r], @"restaurant");
		ALL(([[INGetUserCurrentRestaurantReservationBookingsIntent alloc] initWithRestaurant:r reservationIdentifier:@"b" maximumNumberOfResults:@6 earliestBookingDateForResults:day]), @"restaurant reservationIdentifier maximumNumberOfResults earliestBookingDateForResults");
		ALL([INGetRestaurantGuestIntent new], @"identifier");
		INBookRestaurantReservationIntentResponse *br = [[INBookRestaurantReservationIntentResponse alloc] initWithCode:INBookRestaurantReservationIntentCodeSuccess userActivity:nil]; br.userBooking = u;
		all("book response", br, br, @"code userBooking");
		all("available response", [[INGetAvailableRestaurantReservationBookingsIntentResponse alloc] initWithAvailableBookings:@[u] code:INGetAvailableRestaurantReservationBookingsIntentCodeSuccess userActivity:nil], nil, @"code availableBookings localizedRestaurantDescriptionText localizedBookingAdvisementText termsAndConditions");
		all("defaults response", [[INGetAvailableRestaurantReservationBookingDefaultsIntentResponse alloc] initWithDefaultPartySize:2 defaultBookingDate:day code:INGetAvailableRestaurantReservationBookingDefaultsIntentResponseCodeSuccess userActivity:nil], nil, @"code defaultPartySize defaultBookingDate maximumPartySize minimumPartySize providerImage");
		all("current response", [[INGetUserCurrentRestaurantReservationBookingsIntentResponse alloc] initWithUserBookings:@[u] code:INGetUserCurrentRestaurantReservationBookingsIntentResponseCodeSuccess userActivity:nil], nil, @"code userBookings");
		INGetRestaurantGuestIntentResponse *gr = [[INGetRestaurantGuestIntentResponse alloc] initWithCode:INGetRestaurantGuestIntentResponseCodeSuccess userActivity:nil]; gr.guest = g; gr.guestDisplayPreferences = [INRestaurantGuestDisplayPreferences new];
		all("guest response", gr, gr, @"code guest guestDisplayPreferences");
		INDefaultCardTemplate *card = [[INDefaultCardTemplate alloc] initWithTitle:@"t"]; all("card", card, [[INDefaultCardTemplate alloc] initWithTitle:@"t"], @"title subtitle image");
		card.subtitle = @"s"; card.image = [INImage imageNamed:@"x"]; show("card coded", coded(card), @"title subtitle image");
		VALUE(INRestaurantReservationUserBookingStatusPending); VALUE(INRestaurantReservationUserBookingStatusConfirmed); VALUE(INRestaurantReservationUserBookingStatusDenied);
		VALUE(INBookRestaurantReservationIntentCodeSuccess); VALUE(INBookRestaurantReservationIntentCodeDenied); VALUE(INBookRestaurantReservationIntentCodeFailure); VALUE(INBookRestaurantReservationIntentCodeFailureRequiringAppLaunch); VALUE(INBookRestaurantReservationIntentCodeFailureRequiringAppLaunchMustVerifyCredentials); VALUE(INBookRestaurantReservationIntentCodeFailureRequiringAppLaunchServiceTemporarilyUnavailable);
		VALUE(INGetAvailableRestaurantReservationBookingsIntentCodeSuccess); VALUE(INGetAvailableRestaurantReservationBookingsIntentCodeFailure); VALUE(INGetAvailableRestaurantReservationBookingsIntentCodeFailureRequestUnsatisfiable); VALUE(INGetAvailableRestaurantReservationBookingsIntentCodeFailureRequestUnspecified);
		VALUE(INGetAvailableRestaurantReservationBookingDefaultsIntentResponseCodeSuccess); VALUE(INGetAvailableRestaurantReservationBookingDefaultsIntentResponseCodeFailure); VALUE(INGetAvailableRestaurantReservationBookingDefaultsIntentResponseCodeUnspecified);
		VALUE(INGetUserCurrentRestaurantReservationBookingsIntentResponseCodeSuccess); VALUE(INGetUserCurrentRestaurantReservationBookingsIntentResponseCodeFailure); VALUE(INGetUserCurrentRestaurantReservationBookingsIntentResponseCodeFailureRequestUnsatisfiable); VALUE(INGetUserCurrentRestaurantReservationBookingsIntentResponseCodeUnspecified);
		VALUE(INGetRestaurantGuestIntentResponseCodeSuccess); VALUE(INGetRestaurantGuestIntentResponseCodeFailure);
	}
	return 0;
}
