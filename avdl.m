#import <AVFoundation/AVFoundation.h>
#include <stdio.h>
#define P(...) printf("AVD %s\n", [[[NSString stringWithFormat:__VA_ARGS__] stringByReplacingOccurrencesOfString:@"\n" withString:@" "] UTF8String])
@interface Del : NSObject <AVAssetDownloadDelegate> @end
@implementation Del
- (void)URLSession:(NSURLSession *)s task:(NSURLSessionTask *)t didCompleteWithError:(NSError *)e { P(@"complete %@ error %@ %ld state %ld main %d", [t class], e.domain, (long)e.code, (long)t.state, [NSThread isMainThread]); }
- (void)URLSession:(NSURLSession *)s didBecomeInvalidWithError:(NSError *)e { P(@"invalid error %@", e); }
- (void)URLSession:(NSURLSession *)s assetDownloadTask:(AVAssetDownloadTask *)t willDownloadToURL:(NSURL *)u { P(@"will download to a file URL %d", u.isFileURL); }
@end
static id coded(id o) { NSData *d = [NSKeyedArchiver archivedDataWithRootObject:o requiringSecureCoding:YES error:NULL]; return d ? [NSKeyedUnarchiver unarchivedObjectOfClass:[o class] fromData:d error:NULL] : nil; }
static void config(void)
{
	AVAssetDownloadContentConfiguration *c = [AVAssetDownloadContentConfiguration new], *e = [AVAssetDownloadContentConfiguration new];
	P(@"content qualifiers %@ selections %@", c.variantQualifiers, c.mediaSelections);
	P(@"content equal twin %d hash %d", [c isEqual:e], c.hash == e.hash);
	NSPredicate *p = [NSPredicate predicateWithFormat:@"peakBitRate > 5"], *p2 = [NSPredicate predicateWithFormat:@"peakBitRate > 5"];
	AVAssetVariantQualifier *q = [AVAssetVariantQualifier assetVariantQualifierWithPredicate:p], *q2 = [AVAssetVariantQualifier assetVariantQualifierWithPredicate:p2];
	P(@"qualifier equal twin %d hash %d, copy same %d equal %d", [q isEqual:q2], q.hash == q2.hash, [q copy] == q, [[q copy] isEqual:q]);
	c.variantQualifiers = @[q]; AVAssetDownloadContentConfiguration *k = [c copy];
	P(@"copy same %d equal %d qualifiers %lu same qualifier %d", k == c, [k isEqual:c], (unsigned long)k.variantQualifiers.count, k.variantQualifiers.firstObject == q);
	@try { id x = coded(q); P(@"qualifier decoded %@ equal %d", [x class], [x isEqual:q]); } @catch (NSException *x) { P(@"qualifier coding raised %@: %@", x.name, x.reason); }
	@try { AVAssetDownloadContentConfiguration *x = coded(c); P(@"content decoded %@ qualifiers %lu", [x class], (unsigned long)x.variantQualifiers.count); } @catch (NSException *x) { P(@"content coding raised %@: %@", x.name, x.reason); }
	NSArray *formats = @[@"peakBitRate > 5", @"averageBitRate > 5", @"videoAttributes.videoRange == 'PQ'", @"audioAttributes.formatIDs CONTAINS 1", @"nonsense == 1", @"TRUEPREDICATE", @"peakBitRate > 5 AND averageBitRate < 9", @"SELF != nil"];
	for (NSString *f in formats) @try { P(@"predicate %@ gives %@", f, [[AVAssetVariantQualifier assetVariantQualifierWithPredicate:[NSPredicate predicateWithFormat:f]] class]); } @catch (NSException *x) { P(@"predicate %@ raised %@: %@", f, x.name, x.reason); }
	@try { P(@"block predicate gives %@", [[AVAssetVariantQualifier assetVariantQualifierWithPredicate:[NSPredicate predicateWithBlock:^BOOL(id o, NSDictionary *b) { return YES; }]] class]); } @catch (NSException *x) { P(@"block predicate raised %@: %@", x.name, x.reason); }
	NSPredicate *n = nil; @try { P(@"nil predicate gives %@", [[AVAssetVariantQualifier assetVariantQualifierWithPredicate:n] class]); } @catch (NSException *x) { P(@"nil predicate raised %@: %@", x.name, x.reason); }
	P(@"size predicate %@", [AVAssetVariantQualifier predicateForPresentationWidth:640 operatorType:NSGreaterThanPredicateOperatorType]);
	P(@"height predicate %@", [AVAssetVariantQualifier predicateForPresentationHeight:480 operatorType:NSLessThanPredicateOperatorType]);
}
static void session(void)
{
	Del *d = [Del new]; NSURLSessionConfiguration *c = [NSURLSessionConfiguration defaultSessionConfiguration];
	@try { AVAssetDownloadURLSession *s = [AVAssetDownloadURLSession sessionWithConfiguration:c assetDownloadDelegate:d delegateQueue:[NSOperationQueue mainQueue]]; P(@"default configuration gives %@", [s class]); } @catch (NSException *x) { P(@"default configuration raised %@: %@", x.name, x.reason); }
	c = [NSURLSessionConfiguration backgroundSessionConfigurationWithIdentifier:@"org.darlinghq.probe"];
	AVAssetDownloadURLSession *s = [AVAssetDownloadURLSession sessionWithConfiguration:c assetDownloadDelegate:d delegateQueue:[NSOperationQueue mainQueue]];
	P(@"background gives %@, is a session %d, delegate same %d, id %@", [s class], [s isKindOfClass:[NSURLSession class]], s.delegate == (id)d, s.configuration.identifier);
	AVURLAsset *a = [AVURLAsset URLAssetWithURL:[NSURL URLWithString:@"https://localhost:1/a.m3u8"] options:nil];
	AVAssetDownloadTask *t = [s assetDownloadTaskWithURLAsset:a assetTitle:@"t" assetArtworkData:nil options:nil];
	P(@"task %@ is a %@, asset same %d, state %ld, options %@, ranges %@", [t class], [[t class] superclass], t.URLAsset == a, (long)t.state, t.options, t.loadedTimeRanges);
	if (t) { P(@"request %d description %@", ((NSURLSessionTask *)t).originalRequest != nil, t.taskDescription); [t resume]; P(@"resumed state %ld", (long)t.state); }
	[[NSRunLoop currentRunLoop] runUntilDate:[NSDate dateWithTimeIntervalSinceNow:15]];
	P(@"later state %ld error %@ %ld", (long)t.state, t.error.domain, (long)t.error.code);
	[t cancel]; [[NSRunLoop currentRunLoop] runUntilDate:[NSDate dateWithTimeIntervalSinceNow:3]]; P(@"cancelled state %ld", (long)t.state);
	@try { NSURLSessionTask *u = [(NSURLSession *)s dataTaskWithURL:[NSURL URLWithString:@"https://localhost:1/"]]; P(@"data task %@", [u class]); } @catch (NSException *x) { P(@"data task raised %@: %@", x.name, x.reason); }
	[s invalidateAndCancel]; [[NSRunLoop currentRunLoop] runUntilDate:[NSDate dateWithTimeIntervalSinceNow:3]];
}
static void variants(void)
{
	NSString *dir = NSTemporaryDirectory(), *m = [dir stringByAppendingPathComponent:@"m.m3u8"];
	[@"#EXTM3U\n" writeToFile:m atomically:YES encoding:NSUTF8StringEncoding error:NULL];
	__block BOOL done = NO; AVURLAsset *a = [AVURLAsset URLAssetWithURL:[NSURL fileURLWithPath:m] options:nil];
	[a loadValuesAsynchronouslyForKeys:@[@"variants"] completionHandler:^{ done = YES; }];
	for (int i = 0; i < 50 && !done; i++) [[NSRunLoop currentRunLoop] runUntilDate:[NSDate dateWithTimeIntervalSinceNow:0.1]];
	NSError *e = nil; P(@"variants status %ld value %@ error %@ %ld", (long)[a statusOfValueForKey:@"variants" error:&e], a.variants, e.domain, (long)e.code);
	@try { AVAssetVariant *v = [NSClassFromString(@"AVAssetVariant") new]; P(@"new variant %@", [v class]); if (v) P(@"peak %g average %g video %@ audio %@", v.peakBitRate, v.averageBitRate, v.videoAttributes, v.audioAttributes); } @catch (NSException *x) { P(@"new variant raised %@: %@", x.name, x.reason); }
}
int main(int argc, char **argv)
{
	setvbuf(stdout, NULL, _IONBF, 0);
	@autoreleasepool { @try { switch (argc > 1 ? argv[1][0] : '0') { case '0': config(); break; case '1': session(); break; case '2': variants(); break; } } @catch (NSException *x) { P(@"raised %@: %@", x.name, x.reason); } P(@"end"); }
	return 0;
}
