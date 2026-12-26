#import "common.h"
int main(void)
{
	setvbuf(stdout, NULL, _IONBF, 0);
	@autoreleasepool {
		CLPlacemark *none = nil; INSpeakableString *opt = [[INSpeakableString alloc] initWithSpokenPhrase:@"opt"];
		ALL(([[INRequestRideIntent alloc] initWithPickupLocation:none dropOffLocation:none rideOptionName:opt partySize:@2 paymentMethod:nil scheduledPickupTime:nil]), @"pickupLocation dropOffLocation rideOptionName partySize paymentMethod scheduledPickupTime");
		ALL(([[INListRideOptionsIntent alloc] initWithPickupLocation:none dropOffLocation:none]), @"pickupLocation dropOffLocation");
		ALL([INGetRideStatusIntent new], @"identifier");
		ALL([[INGetRideStatusIntentResponse alloc] initWithCode:INGetRideStatusIntentResponseCodeSuccess userActivity:nil], @"code rideStatus");
		ALL([[INCancelRideIntent alloc] initWithRideIdentifier:@"r"], @"rideIdentifier");
		ALL([[INSendRideFeedbackIntent alloc] initWithRideIdentifier:@"r"], @"rideIdentifier rideFeedback tip");
		INSendRideFeedbackIntent *f = [[INSendRideFeedbackIntent alloc] initWithRideIdentifier:@"r"]; f.tip = [[INCurrencyAmount alloc] initWithAmount:[NSDecimalNumber one] currencyCode:@"EUR"]; f.rideFeedback = INRideFeedbackTypeOptionThumbsUp;
		show("feedback copy", [f copy], @"rideIdentifier rideFeedback tip"); show("feedback coded", coded(f), @"rideIdentifier rideFeedback tip");
		VALUE(INGetRideStatusIntentResponseCodeUnspecified); VALUE(INGetRideStatusIntentResponseCodeReady); VALUE(INGetRideStatusIntentResponseCodeInProgress); VALUE(INGetRideStatusIntentResponseCodeSuccess); VALUE(INGetRideStatusIntentResponseCodeFailure); VALUE(INGetRideStatusIntentResponseCodeFailureRequiringAppLaunch); VALUE(INGetRideStatusIntentResponseCodeFailureRequiringAppLaunchMustVerifyCredentials); VALUE(INGetRideStatusIntentResponseCodeFailureRequiringAppLaunchServiceTemporarilyUnavailable);
		VALUE(INRideFeedbackTypeOptionThumbsUp); VALUE(INRideFeedbackTypeOptionThumbsDown);
	}
	return 0;
}
