#import <Foundation/Foundation.h>
#import <MediaPlayer/MediaPlayer.h>
#include <stdio.h>
#define P(...) printf("MPQ %s\n", [[[NSString stringWithFormat:__VA_ARGS__] stringByReplacingOccurrencesOfString:@"\n" withString:@" "] UTF8String])
static void spin(double s) { [[NSRunLoop currentRunLoop] runUntilDate:[NSDate dateWithTimeIntervalSinceNow:s]]; }
int main(int argc, char **argv)
{
	setvbuf(stdout, NULL, _IONBF, 0);
	@autoreleasepool {
		MPMusicPlayerStoreQueueDescriptor *d = [[MPMusicPlayerStoreQueueDescriptor alloc] initWithStoreIDs:@[@"1"]];
		MPMusicPlayerApplicationController *q = MPMusicPlayerController.applicationQueuePlayer;
		@try {
			switch (argc > 1 ? argv[1][0] : '0') {
			case '0': {
				P(@"applicationMusicPlayer == applicationQueuePlayer %d, queue player singleton %d", (id)MPMusicPlayerController.applicationMusicPlayer == (id)q, q == MPMusicPlayerController.applicationQueuePlayer);
				q.repeatMode = MPMusicRepeatModeAll; P(@"repeat shared %ld", (long)MPMusicPlayerController.applicationMusicPlayer.repeatMode);
				P(@"item copy %d", [[MPMediaItem new] conformsToProtocol:@protocol(NSCopying)]);
				break; }
			case '1': {
				[q performQueueTransaction:^(MPMusicPlayerControllerMutableQueue *m) { P(@"transaction block queue %@ items %@ main %d", [m class], m.items, [NSThread isMainThread]); [m insertQueueDescriptor:d afterItem:nil]; }
					completionHandler:^(MPMusicPlayerControllerQueue *r, NSError *x) { P(@"transaction answer queue %@ items %@ error %@ %ld main %d", [r class], r.items, x.domain, (long)x.code, [NSThread isMainThread]); }];
				P(@"transaction call returned"); break; }
			case '2': {
				[(id<MPSystemMusicPlayerController>)MPMusicPlayerController.systemMusicPlayer openToPlayQueueDescriptor:d]; P(@"openToPlay returned"); break; }
			case '3': {
				P(@"system conforms %d, application conforms %d", [MPMusicPlayerController.systemMusicPlayer conformsToProtocol:@protocol(MPSystemMusicPlayerController)], [q conformsToProtocol:@protocol(MPSystemMusicPlayerController)]);
				P(@"application responds to openToPlay %d", [q respondsToSelector:@selector(openToPlayQueueDescriptor:)]);
				P(@"system responds to transaction %d", [MPMusicPlayerController.systemMusicPlayer respondsToSelector:@selector(performQueueTransaction:completionHandler:)]);
				break; }
			}
		} @catch (NSException *e) { P(@"raised %@: %@", e.name, e.reason); }
		spin(argc > 1 && (argv[1][0] == '1' || argv[1][0] == '2') ? 20 : 1);
		P(@"state %ld item %@ end", (long)MPMusicPlayerController.systemMusicPlayer.playbackState, q.nowPlayingItem);
	}
	return 0;
}
