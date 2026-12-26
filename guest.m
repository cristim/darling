#import "common.h"
static INRestaurantGuest *guest(id n, id p, id e) { return [[INRestaurantGuest alloc] initWithNameComponents:n phoneNumber:p emailAddress:e]; }
static void line(const char *what, INRestaurantGuest *g)
{
	printf("%s: display %s; handle %s type %ld label %s; phone %s email %s\n", what, text(g.displayName), text(g.personHandle.value), (long)g.personHandle.type, text(g.personHandle.label), text(g.phoneNumber), text(g.emailAddress));
}
int main(void)
{
	setvbuf(stdout, NULL, _IONBF, 0);
	@autoreleasepool {
		NSPersonNameComponents *n = [NSPersonNameComponents new]; n.givenName = @"Ann"; n.familyName = @"Lee";
		line("all", guest(n, @"1", @"a@example.com")); line("phone", guest(n, @"1", nil)); line("email", guest(n, nil, @"a@example.com")); line("name only", guest(n, nil, nil));
		line("no name", guest(nil, @"1", @"a@example.com")); line("no name, email", guest(nil, nil, @"a@example.com")); line("nothing", guest(nil, nil, nil));
		INRestaurantGuest *g = guest(n, @"1", @"a@example.com"), *c = [g copy]; g.phoneNumber = @"2"; g.emailAddress = nil; line("changed", g); line("its copy", c);
		printf("guest: email differs equal %d, name differs equal %d, person equal %d\n", [guest(n, @"1", @"a") isEqual:guest(n, @"1", @"b")], [guest(n, @"1", @"a") isEqual:guest(nil, @"1", @"a")], [guest(n, @"1", nil) isEqual:[[INPerson alloc] initWithPersonHandle:guest(n, @"1", nil).personHandle nameComponents:n displayName:nil image:nil contactIdentifier:nil customIdentifier:nil]]);
		INDefaultCardTemplate *a = [[INDefaultCardTemplate alloc] initWithTitle:@"t"], *b = [a copy]; b.subtitle = @"s"; printf("card: other subtitle equal %d", [a isEqual:b]); b = [a copy]; b.image = [INImage imageNamed:@"x"]; printf(", other image equal %d\n", [a isEqual:b]);
		INRestaurantGuestDisplayPreferences *p = [INRestaurantGuestDisplayPreferences new], *q = [p copy]; q.nameEditable = NO; printf("preferences: changed equal %d\n", [p isEqual:q]);
		INRestaurant *r = [[INRestaurant alloc] initWithLocation:[[CLLocation alloc] initWithLatitude:1 longitude:2] name:@"n" vendorIdentifier:@"v" restaurantIdentifier:@"r"], *s = [[INRestaurant alloc] initWithLocation:[[CLLocation alloc] initWithLatitude:3 longitude:4] name:@"n" vendorIdentifier:@"v" restaurantIdentifier:@"r"];
		printf("restaurant: other location equal %d; two locations with the same coordinates equal %d\n", [r isEqual:s], [[[CLLocation alloc] initWithLatitude:1 longitude:2] isEqual:[[CLLocation alloc] initWithLatitude:1 longitude:2]]);
		INGetUserCurrentRestaurantReservationBookingsIntentResponse *u = [[INGetUserCurrentRestaurantReservationBookingsIntentResponse alloc] initWithUserCurrentBookings:@[] code:INGetUserCurrentRestaurantReservationBookingsIntentResponseCodeSuccess userActivity:nil];
		all("current response", u, [[INGetUserCurrentRestaurantReservationBookingsIntentResponse alloc] initWithUserCurrentBookings:@[] code:INGetUserCurrentRestaurantReservationBookingsIntentResponseCodeSuccess userActivity:nil], @"code userCurrentBookings");
		all("guest response", [[INGetRestaurantGuestIntentResponse alloc] initWithCode:INGetRestaurantGuestIntentResponseCodeFailure userActivity:nil], [[INGetRestaurantGuestIntentResponse alloc] initWithCode:INGetRestaurantGuestIntentResponseCodeFailure userActivity:nil], @"code guest");
	}
	return 0;
}
