#import <Foundation/Foundation.h>
#import <MediaPlayer/MediaPlayer.h>
#include <stdio.h>
#include <stdlib.h>
#pragma clang diagnostic ignored "-Wdeprecated-declarations"
#define P(...) printf("MPL %s\n", [[[NSString stringWithFormat:__VA_ARGS__] stringByReplacingOccurrencesOfString:@"\n" withString:@" "] UTF8String])
#define TRY(what, ...) @try { __VA_ARGS__; } @catch (NSException *e) { P(@"%s raised %@: %@", what, e.name, e.reason); }
static id coded(id o) { NSError *e = nil; NSData *d = [NSKeyedArchiver archivedDataWithRootObject:o requiringSecureCoding:YES error:&e]; id r = d ? [NSKeyedUnarchiver unarchivedObjectOfClass:[o class] fromData:d error:&e] : nil; if (!r) P(@"coding error %@", e.localizedDescription); return r; }
static NSString *list(NSArray *a) { return a ? [NSString stringWithFormat:@"array(%lu)", (unsigned long)a.count] : @"nil"; }
static void spin(double s) { [[NSRunLoop currentRunLoop] runUntilDate:[NSDate dateWithTimeIntervalSinceNow:s]]; }
static void predicates(void)
{
	MPMediaPropertyPredicate *a = [MPMediaPropertyPredicate predicateWithValue:@"x" forProperty:MPMediaItemPropertyTitle], *b = [MPMediaPropertyPredicate predicateWithValue:@"x" forProperty:MPMediaItemPropertyTitle], *c = [MPMediaPropertyPredicate predicateWithValue:@"x" forProperty:MPMediaItemPropertyTitle comparisonType:MPMediaPredicateComparisonContains];
	P(@"predicate value %@ property %@ comparison %ld/%ld equal twin %d other comparison %d hash twin %d", a.value, a.property, (long)a.comparisonType, (long)c.comparisonType, [a isEqual:b], [a isEqual:c], a.hash == b.hash);
	TRY("predicate coding", MPMediaPropertyPredicate *d = coded(c); P(@"predicate coded %@ %@ %ld equal %d", d.value, d.property, (long)d.comparisonType, [c isEqual:d]));
	TRY("nil value", P(@"predicate nil value %@", [[MPMediaPropertyPredicate predicateWithValue:nil forProperty:MPMediaItemPropertyTitle] value]));
	TRY("unfilterable", P(@"predicate on unfilterable property %@", [MPMediaPropertyPredicate predicateWithValue:@"x" forProperty:MPMediaItemPropertyLyrics]));
}
static void query(void)
{
	MPMediaPropertyPredicate *a = [MPMediaPropertyPredicate predicateWithValue:@"x" forProperty:MPMediaItemPropertyTitle];
	MPMediaQuery *q = [[MPMediaQuery alloc] initWithFilterPredicates:nil];
	P(@"query default predicates %@ grouping %ld", q.filterPredicates, (long)q.groupingType);
	[q addFilterPredicate:a]; [q addFilterPredicate:[MPMediaPropertyPredicate predicateWithValue:@"x" forProperty:MPMediaItemPropertyTitle]]; P(@"query after two equal adds %lu", (unsigned long)q.filterPredicates.count);
	TRY("two on one property", [q addFilterPredicate:[MPMediaPropertyPredicate predicateWithValue:@"y" forProperty:MPMediaItemPropertyTitle]]; P(@"query after another value %lu", (unsigned long)q.filterPredicates.count));
	q.groupingType = MPMediaGroupingAlbum; MPMediaQuery *c = [q copy]; P(@"query copy same object %d equal %d hash %d predicates %lu grouping %ld", c == q, [q isEqual:c], q.hash == c.hash, (unsigned long)c.filterPredicates.count, (long)c.groupingType);
	TRY("query coding", MPMediaQuery *d = coded(q); P(@"query coded equal %d predicates %lu grouping %ld", [q isEqual:d], (unsigned long)d.filterPredicates.count, (long)d.groupingType));
	[q removeFilterPredicate:a]; P(@"query after remove %lu", (unsigned long)q.filterPredicates.count);
	for (NSString *n in @[@"albumsQuery", @"artistsQuery", @"songsQuery", @"playlistsQuery", @"podcastsQuery", @"audiobooksQuery", @"compilationsQuery", @"composersQuery", @"genresQuery"]) {
		MPMediaQuery *k = [MPMediaQuery valueForKey:n]; NSMutableArray *f = [NSMutableArray new]; for (MPMediaPropertyPredicate *m in k.filterPredicates) [f addObject:[NSString stringWithFormat:@"%@ %ld %@", m.property, (long)m.comparisonType, m.value]];
		P(@"%@ grouping %ld predicates %@", n, (long)k.groupingType, f);
	}
	for (int g = 0; g < 8; g++) P(@"grouping %d id %@ title %@", g, [MPMediaItem persistentIDPropertyForGroupingType:g], [MPMediaItem titlePropertyForGroupingType:g]);
}
static void items(void)
{
	MPMediaQuery *q = [MPMediaQuery songsQuery]; P(@"asking for items"); P(@"songs items %@", list(q.items)); P(@"songs collections %@", list(q.collections)); P(@"item sections %@ collection sections %@", list(q.itemSections), list(q.collectionSections));
}
static void library(void)
{
	P(@"authorization %ld", (long)[MPMediaLibrary authorizationStatus]); MPMediaLibrary *l = [MPMediaLibrary defaultMediaLibrary];
	P(@"library %@ same object %d", [l class], l == [MPMediaLibrary defaultMediaLibrary]); P(@"last modified %@", l.lastModifiedDate);
	[l beginGeneratingLibraryChangeNotifications]; [l endGeneratingLibraryChangeNotifications]; P(@"notifications begun and ended");
	TRY("library coding", P(@"library coded same object %d", coded(l) == l));
}
static void authorize(void)
{
	[MPMediaLibrary requestAuthorization:^(MPMediaLibraryAuthorizationStatus s) { P(@"authorization answer %ld on main thread %d", (long)s, [NSThread isMainThread]); }]; spin(8); P(@"authorization afterwards %ld", (long)[MPMediaLibrary authorizationStatus]);
}
static void item(void)
{
	MPMediaItem *i = [MPMediaItem new]; P(@"item %@ title %@ id %llu type %lu duration %f", [i class], i.title, i.persistentID, (unsigned long)i.mediaType, i.playbackDuration);
	P(@"item value %@ url %@ artwork %@ playback store id %@ added %@", [i valueForProperty:MPMediaItemPropertyTitle], i.assetURL, i.artwork, i.playbackStoreID, i.dateAdded);
	for (NSString *k in @[MPMediaItemPropertyTitle, MPMediaItemPropertyLyrics, MPMediaItemPropertyPersistentID, MPMediaItemPropertyPlaybackDuration, @"nonsense"]) P(@"can filter by %@ %d", k, [MPMediaItem canFilterByProperty:k]);
	MPMediaItemCollection *c = [MPMediaItemCollection collectionWithItems:@[i]]; P(@"collection count %lu representative same %d types %lu", (unsigned long)c.count, c.representativeItem == i, (unsigned long)c.mediaTypes);
	c = [MPMediaItemCollection collectionWithItems:@[]]; P(@"empty collection count %lu representative %@ types %lu", (unsigned long)c.count, c.representativeItem, (unsigned long)c.mediaTypes);
}
static void descriptor(void)
{
	MPMusicPlayerStoreQueueDescriptor *d = [[MPMusicPlayerStoreQueueDescriptor alloc] initWithStoreIDs:@[@"1", @"2"]], *t = [[MPMusicPlayerStoreQueueDescriptor alloc] initWithStoreIDs:@[@"1", @"2"]];
	P(@"descriptor ids %@ start %@ equal twin %d copying %d coding %d", d.storeIDs, d.startItemID, [d isEqual:t], [d conformsToProtocol:@protocol(NSCopying)], [d conformsToProtocol:@protocol(NSSecureCoding)]);
	d.startItemID = @"2"; [d setStartTime:1 forItemWithStoreID:@"1"]; [d setEndTime:2 forItemWithStoreID:@"1"]; TRY("descriptor coding", MPMusicPlayerStoreQueueDescriptor *c = coded(d); P(@"descriptor coded ids %@ start %@", c.storeIDs, c.startItemID));
}
static void player(void)
{
	MPMusicPlayerController *a = MPMusicPlayerController.applicationMusicPlayer, *s = MPMusicPlayerController.systemMusicPlayer, *q = (id)MPMusicPlayerController.applicationQueuePlayer;
	P(@"players %@ %@ %@ same each time %d %d; ipod is system %d", [a class], [s class], [q class], a == MPMusicPlayerController.applicationMusicPlayer, s == MPMusicPlayerController.systemMusicPlayer, MPMusicPlayerController.iPodMusicPlayer == s);
	for (MPMusicPlayerController *p in @[a, s]) TRY("player", P(@"state %ld", (long)p.playbackState); P(@"repeat %ld shuffle %ld item %@ index %lu", (long)p.repeatMode, (long)p.shuffleMode, p.nowPlayingItem, (unsigned long)p.indexOfNowPlayingItem); P(@"time %f rate %f prepared %d", p.currentPlaybackTime, p.currentPlaybackRate, p.isPreparedToPlay));
	a.repeatMode = MPMusicRepeatModeAll; a.shuffleMode = MPMusicShuffleModeSongs; P(@"after setting repeat %ld shuffle %ld", (long)a.repeatMode, (long)a.shuffleMode);
	[a prepareToPlayWithCompletionHandler:^(NSError *e) { P(@"prepare answer %@ %ld on main thread %d", e.domain, (long)e.code, [NSThread isMainThread]); }]; spin(8);
	[a play]; spin(1); P(@"state after play %ld", (long)a.playbackState); [a pause]; [a stop]; [a skipToNextItem]; P(@"state after stop %ld", (long)a.playbackState);
}
int main(int argc, char **argv)
{
	setvbuf(stdout, NULL, _IONBF, 0);
	@autoreleasepool {
		void (*parts[])(void) = { predicates, query, items, library, authorize, item, descriptor, player }; int n = argc > 1 ? atoi(argv[1]) : 0;
		TRY("part", parts[n]()); P(@"part %d end", n);
	}
	return 0;
}
