#import <AVFoundation/AVFoundation.h>
#include <stdio.h>
#define P(...) printf("AVI %s\n", [[[NSString stringWithFormat:__VA_ARGS__] stringByReplacingOccurrencesOfString:@"\n" withString:@" "] UTF8String])
@interface Del : NSObject <AVAssetDownloadDelegate> @end
@implementation Del
- (void)URLSession:(NSURLSession *)s task:(NSURLSessionTask *)t didCompleteWithError:(NSError *)e { P(@"complete error %@ %ld", e.domain, (long)e.code); }
- (void)URLSession:(NSURLSession *)s didBecomeInvalidWithError:(NSError *)e { P(@"invalid"); }
@end
static void spin(double s) { [[NSRunLoop currentRunLoop] runUntilDate:[NSDate dateWithTimeIntervalSinceNow:s]]; }
int main(void)
{
	setvbuf(stdout, NULL, _IONBF, 0);
	@autoreleasepool {
		AVAssetDownloadURLSession *s = [AVAssetDownloadURLSession sessionWithConfiguration:[NSURLSessionConfiguration backgroundSessionConfigurationWithIdentifier:@"org.darlinghq.inv"] assetDownloadDelegate:[Del new] delegateQueue:[NSOperationQueue mainQueue]];
		AVURLAsset *a = [AVURLAsset URLAssetWithURL:[NSURL URLWithString:@"https://localhost:1/a.m3u8"] options:nil];
		[s invalidateAndCancel];
		for (int i = 0; i < 2; i++) {
			@try { AVAssetDownloadTask *t = [s assetDownloadTaskWithURLAsset:a assetTitle:@"t" assetArtworkData:nil options:nil]; P(@"%d: task after invalidation %d state %ld", i, t != nil, (long)t.state); [t resume]; } @catch (NSException *x) { P(@"%d: raised %@: %@", i, x.name, x.reason); }
			@try { AVAssetDownloadTask *t = [s assetDownloadTaskWithConfiguration:[AVAssetDownloadConfiguration downloadConfigurationWithAsset:a title:@"t"]]; P(@"%d: configured task %d", i, t != nil); } @catch (NSException *x) { P(@"%d: configured raised %@: %@", i, x.name, x.reason); }
			spin(4);
		}
		NSExpression *k = [NSExpression expressionForKeyPath:@"a"], *v = [NSExpression expressionForVariable:@"v"], *c = [NSExpression expressionForConstantValue:@"s"], *n = [NSExpression expressionForConstantValue:@2];
		for (NSArray *l in @[@[], @[v], @[c], @[v, n], @[c, k, n]]) P(@"function with %lu: %@", (unsigned long)l.count, [NSExpression expressionForFunction:k selectorName:@"f:" arguments:l]);
		P(@"constant target: %@", [NSExpression expressionForFunction:c selectorName:@"g" arguments:@[]]);
		P(@"function target: %@", [NSExpression expressionForFunction:[NSExpression expressionForFunction:k selectorName:@"f" arguments:@[]] selectorName:@"g:" arguments:@[n]]);
		P(@"built in: %@", [NSExpression expressionForFunction:@"add:to:" arguments:@[n, k]]);
		P(@"end");
	}
	return 0;
}
