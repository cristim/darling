// What the public Intents value classes answer where the documentation is silent. Public API only.
#import <Foundation/Foundation.h>
#import <Intents/Intents.h>
#include <objc/runtime.h>
#include <stdio.h>
#pragma clang diagnostic ignored "-Wdeprecated-declarations"
#pragma clang diagnostic ignored "-Wnonnull"

#define SHOW(e) do { @try { printf("%s = %s\n", #e, [[NSString stringWithFormat:@"%@", (e)] UTF8String]); } @catch (NSException *x) { printf("%s threw %s: %s\n", #e, x.name.UTF8String, x.reason.UTF8String); } } while (0)
#define NUM(e) do { @try { printf("%s = %ld\n", #e, (long)(e)); } @catch (NSException *x) { printf("%s threw %s: %s\n", #e, x.name.UTF8String, x.reason.UTF8String); } } while (0)

static id coded(id object)
{
	NSError *error = nil;
	NSData *data = [NSKeyedArchiver archivedDataWithRootObject:object requiringSecureCoding:YES error:&error];
	id back = data ? [NSKeyedUnarchiver unarchivedObjectOfClass:[object class] fromData:data error:&error] : nil;
	if (!back)
		printf("coding %s failed: %s\n", class_getName([object class]), error.description.UTF8String);
	return back;
}

static void equality(const char *name, id a, id same, id other)
{
	printf("%s: equal=%d hash=%d other=%d copy=%d copySame=%d coded=%d\n", name, [a isEqual:same], [a hash] == [same hash],
		[a isEqual:other], [a isEqual:[a copy]], [a copy] == a, [a isEqual:coded(a)]);
}

int main(void)
{
	setvbuf(stdout, NULL, _IONBF, 0);
	@autoreleasepool {
		NSDecimalNumber *one = [NSDecimalNumber decimalNumberWithString:@"1.50"], *nine = [NSDecimalNumber decimalNumberWithString:@"9"];
		INCurrencyAmount *amount = [[INCurrencyAmount alloc] initWithAmount:one currencyCode:@"EUR"];
		equality("INCurrencyAmount", amount, [[INCurrencyAmount alloc] initWithAmount:one currencyCode:@"EUR"], [[INCurrencyAmount alloc] initWithAmount:one currencyCode:@"USD"]);
		SHOW(amount.amount); SHOW(amount.currencyCode);
		SHOW([[INCurrencyAmount alloc] initWithAmount:nil currencyCode:nil].amount);
		SHOW([[INCurrencyAmount alloc] initWithAmount:one currencyCode:@"eur"].currencyCode);

		INPriceRange *range = [[INPriceRange alloc] initWithRangeBetweenPrice:nine andPrice:one currencyCode:@"EUR"];
		SHOW(range.minimumPrice); SHOW(range.maximumPrice); SHOW(range.currencyCode);
		INPriceRange *max = [[INPriceRange alloc] initWithMaximumPrice:nine currencyCode:@"EUR"], *min = [[INPriceRange alloc] initWithMinimumPrice:one currencyCode:@"EUR"], *single = [[INPriceRange alloc] initWithPrice:one currencyCode:@"EUR"];
		SHOW(max.minimumPrice); SHOW(max.maximumPrice); SHOW(min.minimumPrice); SHOW(min.maximumPrice); SHOW(single.minimumPrice); SHOW(single.maximumPrice);
		equality("INPriceRange", range, [[INPriceRange alloc] initWithRangeBetweenPrice:one andPrice:nine currencyCode:@"EUR"], max);

		INImage *image = [INImage imageNamed:@"cover"];
		INMediaItem *item = [[INMediaItem alloc] initWithIdentifier:@"id" title:@"title" type:INMediaItemTypeSong artwork:image artist:@"artist"];
		equality("INMediaItem", item, [[INMediaItem alloc] initWithIdentifier:@"id" title:@"title" type:INMediaItemTypeSong artwork:image artist:@"artist"], [[INMediaItem alloc] initWithIdentifier:@"id" title:@"title" type:INMediaItemTypeSong artwork:image]);
		SHOW(item.identifier); SHOW(item.title); NUM(item.type); SHOW(item.artist); NUM(item.artwork == image);
		SHOW([[INMediaItem alloc] initWithIdentifier:nil title:nil type:INMediaItemTypeUnknown artwork:nil].artist);

		INPlayMediaIntent *play = [[INPlayMediaIntent alloc] initWithMediaItems:@[item] mediaContainer:item playShuffled:@YES playbackRepeatMode:INPlaybackRepeatModeAll resumePlayback:@NO playbackQueueLocation:INPlaybackQueueLocationNext playbackSpeed:@1.5 mediaSearch:nil];
		INPlayMediaIntent *bare = [[INPlayMediaIntent alloc] initWithMediaItems:nil mediaContainer:nil playShuffled:nil playbackRepeatMode:INPlaybackRepeatModeUnknown resumePlayback:nil playbackQueueLocation:INPlaybackQueueLocationUnknown playbackSpeed:nil mediaSearch:nil];
		SHOW(play.mediaItems.firstObject.title); SHOW(play.mediaContainer.title); SHOW(play.playShuffled); NUM(play.playbackRepeatMode); SHOW(play.resumePlayback); NUM(play.playbackQueueLocation); SHOW(play.playbackSpeed); SHOW(play.mediaSearch);
		SHOW(bare.mediaItems); SHOW(bare.mediaContainer); SHOW(bare.playShuffled); SHOW(bare.resumePlayback); SHOW(bare.playbackSpeed);
		INPlayMediaIntent *decoded = coded(play), *copied = [play copy];
		SHOW(decoded.mediaItems.firstObject.identifier); SHOW(decoded.playShuffled); SHOW(decoded.playbackSpeed); NUM(decoded.playbackRepeatMode); NUM(decoded.playbackQueueLocation);
		SHOW(copied.mediaItems.firstObject.identifier); NUM([copied.identifier isEqualToString:play.identifier]);
		NUM(play.keyImage != nil); NUM(bare.keyImage != nil);

		NSUserActivity *activity = [[NSUserActivity alloc] initWithActivityType:@"org.example.play"];
		INPlayMediaIntentResponse *response = [[INPlayMediaIntentResponse alloc] initWithCode:INPlayMediaIntentResponseCodeSuccess userActivity:activity];
		NUM(response.code); NUM(response.userActivity == activity); SHOW(response.nowPlayingInfo);
		response.nowPlayingInfo = @{ @"title": @"x" }; SHOW(response.nowPlayingInfo);
		INPlayMediaIntentResponse *again = [response copy]; NUM(again.code); SHOW(again.nowPlayingInfo);
		static const INPlayMediaIntentResponseCode codes[] = { INPlayMediaIntentResponseCodeUnspecified, INPlayMediaIntentResponseCodeReady, INPlayMediaIntentResponseCodeContinueInApp, INPlayMediaIntentResponseCodeInProgress, INPlayMediaIntentResponseCodeSuccess, INPlayMediaIntentResponseCodeHandleInApp, INPlayMediaIntentResponseCodeFailure, INPlayMediaIntentResponseCodeFailureRequiringAppLaunch, INPlayMediaIntentResponseCodeFailureUnknownMediaType, INPlayMediaIntentResponseCodeFailureNoUnplayedContent, INPlayMediaIntentResponseCodeFailureRestrictedContent };
		for (size_t i = 0; i < sizeof(codes) / sizeof(codes[0]); i++) printf("response code %zu = %ld\n", i, (long)codes[i]);
		static const NSInteger types[] = { INMediaItemTypeUnknown, INMediaItemTypeSong, INMediaItemTypeAlbum, INMediaItemTypeArtist, INMediaItemTypeGenre, INMediaItemTypePlaylist, INMediaItemTypePodcastShow, INMediaItemTypePodcastEpisode, INMediaItemTypePodcastPlaylist, INMediaItemTypeMusicStation, INMediaItemTypeAudioBook, INMediaItemTypeMovie, INMediaItemTypeTVShow, INMediaItemTypeTVShowEpisode, INMediaItemTypeMusicVideo, INMediaItemTypePodcastStation, INMediaItemTypeRadioStation, INMediaItemTypeStation, INMediaItemTypeMusic, INMediaItemTypeAlgorithmicRadioStation, INMediaItemTypeNews };
		for (size_t i = 0; i < sizeof(types) / sizeof(types[0]); i++) printf("item type %zu = %ld\n", i, (long)types[i]);
		NUM(INPlaybackRepeatModeNone); NUM(INPlaybackRepeatModeAll); NUM(INPlaybackRepeatModeOne); NUM(INPlaybackQueueLocationNow); NUM(INPlaybackQueueLocationNext); NUM(INPlaybackQueueLocationLater);

		NUM([INPreferences siriAuthorizationStatus]); SHOW([INPreferences siriLanguageCode]);
		NUM(INSiriAuthorizationStatusNotDetermined); NUM(INSiriAuthorizationStatusRestricted); NUM(INSiriAuthorizationStatusDenied); NUM(INSiriAuthorizationStatusAuthorized);
		INUpcomingMediaManager *manager = [INUpcomingMediaManager sharedManager]; NUM(manager == [INUpcomingMediaManager sharedManager]);
		[manager setSuggestedMediaIntents:[NSOrderedSet orderedSetWithObject:play]]; [manager setPredictionMode:INUpcomingMediaPredictionModeOnlyPredictSuggestedIntents forType:INMediaItemTypeSong];
		NUM(INUpcomingMediaPredictionModeDefault); NUM(INUpcomingMediaPredictionModeOnlyPredictSuggestedIntents);
	}
	return 0;
}
