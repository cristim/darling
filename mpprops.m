#import <Foundation/Foundation.h>
#import <MediaPlayer/MediaPlayer.h>
#include <stdio.h>
#pragma clang diagnostic ignored "-Wdeprecated-declarations"
#define P(...) printf("MPP %s\n", [[[NSString stringWithFormat:__VA_ARGS__] stringByReplacingOccurrencesOfString:@"\n" withString:@" "] UTF8String])
#define TRY(what, ...) @try { __VA_ARGS__; } @catch (NSException *e) { P(@"%s raised %@: %@", what, e.name, e.reason); }
static int accepts(NSString *p) { @try { return [MPMediaPropertyPredicate predicateWithValue:@1 forProperty:p] != nil; } @catch (NSException *e) { return 0; } }
int main(void)
{
	setvbuf(stdout, NULL, _IONBF, 0);
	@autoreleasepool {
		struct { const char *n; __unsafe_unretained NSString *v; } all[] = {
		{ "MPMediaEntityPropertyPersistentID", MPMediaEntityPropertyPersistentID },
		{ "MPMediaItemPropertyAlbumArtist", MPMediaItemPropertyAlbumArtist },
		{ "MPMediaItemPropertyAlbumArtistPersistentID", MPMediaItemPropertyAlbumArtistPersistentID },
		{ "MPMediaItemPropertyAlbumPersistentID", MPMediaItemPropertyAlbumPersistentID },
		{ "MPMediaItemPropertyAlbumTitle", MPMediaItemPropertyAlbumTitle },
		{ "MPMediaItemPropertyAlbumTrackCount", MPMediaItemPropertyAlbumTrackCount },
		{ "MPMediaItemPropertyAlbumTrackNumber", MPMediaItemPropertyAlbumTrackNumber },
		{ "MPMediaItemPropertyArtist", MPMediaItemPropertyArtist },
		{ "MPMediaItemPropertyArtistPersistentID", MPMediaItemPropertyArtistPersistentID },
		{ "MPMediaItemPropertyArtwork", MPMediaItemPropertyArtwork },
		{ "MPMediaItemPropertyAssetURL", MPMediaItemPropertyAssetURL },
		{ "MPMediaItemPropertyBeatsPerMinute", MPMediaItemPropertyBeatsPerMinute },
		{ "MPMediaItemPropertyBookmarkTime", MPMediaItemPropertyBookmarkTime },
		{ "MPMediaItemPropertyComments", MPMediaItemPropertyComments },
		{ "MPMediaItemPropertyComposer", MPMediaItemPropertyComposer },
		{ "MPMediaItemPropertyComposerPersistentID", MPMediaItemPropertyComposerPersistentID },
		{ "MPMediaItemPropertyDateAdded", MPMediaItemPropertyDateAdded },
		{ "MPMediaItemPropertyDiscCount", MPMediaItemPropertyDiscCount },
		{ "MPMediaItemPropertyDiscNumber", MPMediaItemPropertyDiscNumber },
		{ "MPMediaItemPropertyGenre", MPMediaItemPropertyGenre },
		{ "MPMediaItemPropertyGenrePersistentID", MPMediaItemPropertyGenrePersistentID },
		{ "MPMediaItemPropertyHasProtectedAsset", MPMediaItemPropertyHasProtectedAsset },
		{ "MPMediaItemPropertyIsCloudItem", MPMediaItemPropertyIsCloudItem },
		{ "MPMediaItemPropertyIsCompilation", MPMediaItemPropertyIsCompilation },
		{ "MPMediaItemPropertyIsExplicit", MPMediaItemPropertyIsExplicit },
		{ "MPMediaItemPropertyIsPreorder", MPMediaItemPropertyIsPreorder },
		{ "MPMediaItemPropertyLastPlayedDate", MPMediaItemPropertyLastPlayedDate },
		{ "MPMediaItemPropertyLyrics", MPMediaItemPropertyLyrics },
		{ "MPMediaItemPropertyMediaType", MPMediaItemPropertyMediaType },
		{ "MPMediaItemPropertyPersistentID", MPMediaItemPropertyPersistentID },
		{ "MPMediaItemPropertyPlayCount", MPMediaItemPropertyPlayCount },
		{ "MPMediaItemPropertyPlaybackDuration", MPMediaItemPropertyPlaybackDuration },
		{ "MPMediaItemPropertyPlaybackStoreID", MPMediaItemPropertyPlaybackStoreID },
		{ "MPMediaItemPropertyPodcastPersistentID", MPMediaItemPropertyPodcastPersistentID },
		{ "MPMediaItemPropertyPodcastTitle", MPMediaItemPropertyPodcastTitle },
		{ "MPMediaItemPropertyRating", MPMediaItemPropertyRating },
		{ "MPMediaItemPropertyReleaseDate", MPMediaItemPropertyReleaseDate },
		{ "MPMediaItemPropertySkipCount", MPMediaItemPropertySkipCount },
		{ "MPMediaItemPropertyTitle", MPMediaItemPropertyTitle },
		{ "MPMediaItemPropertyUserGrouping", MPMediaItemPropertyUserGrouping },
		};
		for (size_t i = 0; i < sizeof(all) / sizeof(all[0]); i++) { int c = -1; @try { c = [MPMediaItem canFilterByProperty:all[i].v]; } @catch (NSException *e) {} P(@"property %s = %@ filter accepts %d item can filter %d entity %d", all[i].n, all[i].v, accepts(all[i].v), c, [MPMediaEntity canFilterByProperty:all[i].v]); }
		for (NSString *s in @[@"nonsense", @"playlistPersistentID", @"name", @"playlistAttributes", @"seedItems"]) P(@"other %@ accepts %d", s, accepts(s));
		TRY("nil property", P(@"nil property %@", [MPMediaPropertyPredicate predicateWithValue:@1 forProperty:(id)nil]));
		MPMediaQuery *q = [MPMediaQuery new]; P(@"new query predicates %@", q.filterPredicates); MPMediaPropertyPredicate *a = [MPMediaPropertyPredicate predicateWithValue:@"x" forProperty:MPMediaItemPropertyTitle];
		[q removeFilterPredicate:a]; [q addFilterPredicate:a]; [q removeFilterPredicate:a]; P(@"after add and remove %@ count %lu", [q.filterPredicates class], (unsigned long)q.filterPredicates.count);
		P(@"queries equal %d; other grouping equal %d", [[MPMediaQuery songsQuery] isEqual:[MPMediaQuery songsQuery]], [[MPMediaQuery songsQuery] isEqual:[MPMediaQuery albumsQuery]]);
		MPMusicPlayerStoreQueueDescriptor *d = [[MPMusicPlayerStoreQueueDescriptor alloc] initWithStoreIDs:@[@"1", @"2"]], *t = [[MPMusicPlayerStoreQueueDescriptor alloc] initWithStoreIDs:@[@"1", @"2"]];
		P(@"descriptors hash equal %d other ids equal %d", d.hash == t.hash, [d isEqual:[[MPMusicPlayerStoreQueueDescriptor alloc] initWithStoreIDs:@[@"3"]]]);
		t.startItemID = @"2"; P(@"descriptors other start equal %d", [d isEqual:t]); t.startItemID = nil; [t setStartTime:1 forItemWithStoreID:@"1"]; P(@"descriptors other time equal %d", [d isEqual:t]);
		TRY("nil ids", P(@"nil ids %@", [[[MPMusicPlayerStoreQueueDescriptor alloc] initWithStoreIDs:(id)nil] storeIDs]));
		MPMusicPlayerController *p = MPMusicPlayerController.applicationMusicPlayer;
		TRY("volume", P(@"volume %f", p.volume)); TRY("time", p.currentPlaybackTime = 5; P(@"time set %f", p.currentPlaybackTime)); TRY("rate", p.currentPlaybackRate = 1; P(@"rate set %f", p.currentPlaybackRate));
		TRY("item nil", p.nowPlayingItem = nil; P(@"item nil accepted")); TRY("queue", [p setQueueWithDescriptor:d]; [p setQueueWithStoreIDs:@[@"1"]]; [p setQueueWithQuery:q]; P(@"queues accepted, item %@ prepared %d", p.nowPlayingItem, p.isPreparedToPlay));
		TRY("seek", [p beginSeekingForward]; P(@"seeking state %ld", (long)p.playbackState); [p endSeeking]; P(@"seek end state %ld", (long)p.playbackState)); TRY("notes", [p beginGeneratingPlaybackNotifications]; [p endGeneratingPlaybackNotifications]; P(@"notifications ok"));
		TRY("superclasses", for (Class c in @[[MPMediaLibrary class], [MPMediaQuery class], [MPMusicPlayerController class], [p class], [MPMusicPlayerController.systemMusicPlayer class], [MPMusicPlayerStoreQueueDescriptor class]]) P(@"%@ is a %@", c, [c superclass]));
		P(@"end");
	}
	return 0;
}
