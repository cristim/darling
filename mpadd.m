#import <Foundation/Foundation.h>
#import <MediaPlayer/MediaPlayer.h>
#include <stdio.h>
#define P(...) printf("MPA %s\n", [[[NSString stringWithFormat:__VA_ARGS__] stringByReplacingOccurrencesOfString:@"\n" withString:@" "] UTF8String])
static void spin(double s) { [[NSRunLoop currentRunLoop] runUntilDate:[NSDate dateWithTimeIntervalSinceNow:s]]; }
int main(int argc, char **argv)
{
	setvbuf(stdout, NULL, _IONBF, 0);
	@autoreleasepool {
		MPMediaLibrary *l = [MPMediaLibrary defaultMediaLibrary]; P(@"MPErrorDomain = %@", MPErrorDomain);
		P(@"codes unknown %ld denied %ld cloud %ld network %ld notfound %ld notsupported %ld", (long)MPErrorUnknown, (long)MPErrorPermissionDenied, (long)MPErrorCloudServiceCapabilityMissing, (long)MPErrorNetworkConnectionFailed, (long)MPErrorNotFound, (long)MPErrorNotSupported);
		@try {
			switch (argc > 1 ? argv[1][0] : '0') {
			case '0': [l addItemWithProductID:@"1" completionHandler:^(NSArray *e, NSError *x) { P(@"add answer entities %@ error %@ %ld main %d", e, x.domain, (long)x.code, [NSThread isMainThread]); }]; break;
			case '1': [l getPlaylistWithUUID:[NSUUID UUID] creationMetadata:nil completionHandler:^(MPMediaPlaylist *p, NSError *x) { P(@"playlist answer %@ error %@ %ld main %d", p, x.domain, (long)x.code, [NSThread isMainThread]); }]; break;
			case '2': [l getPlaylistWithUUID:[NSUUID UUID] creationMetadata:[[MPMediaPlaylistCreationMetadata alloc] initWithName:@"n"] completionHandler:^(MPMediaPlaylist *p, NSError *x) { P(@"new playlist answer %@ error %@ %ld main %d", p, x.domain, (long)x.code, [NSThread isMainThread]); }]; break;
			}
		} @catch (NSException *e) { P(@"raised %@: %@", e.name, e.reason); }
		spin(20); P(@"end");
	}
	return 0;
}
