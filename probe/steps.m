#import <AppKit/AppKit.h>
#import <PencilKit/PencilKit.h>
int main(void) { @autoreleasepool {
	setvbuf(stdout, NULL, _IONBF, 0);
	NSMutableArray *ps = [NSMutableArray array];
	for (int i = 0; i < 4; ++i)
		[ps addObject:[[PKStrokePoint alloc] initWithLocation:CGPointMake(i * 30, 0) timeOffset:i * 0.1 size:CGSizeMake(4, 4) opacity:1 force:1 azimuth:0 altitude:1]];
	PKStrokePath *path = [[PKStrokePath alloc] initWithControlPoints:ps creationDate:[NSDate date]];
	for (int k = 0; k < 2; ++k) {
		PKFloatRange *range = [[PKFloatRange alloc] initWithLowerBound:k * 0.5 upperBound:k ? 2 : 3];
		__block int n = 0;
		void (^show)(PKStrokePoint *, BOOL *) = ^(PKStrokePoint *p, BOOL *stop) { printf(" %.3f", p.location.x / 30); if (++n == 40) *stop = YES; };
		printf("objc range %d step .4:", k); [path enumerateInterpolatedPointsInRange:range strideByParametricStep:0.4 usingBlock:show];
		printf("\nobjc range %d time .07:", k); n = 0; [path enumerateInterpolatedPointsInRange:range strideByTime:0.07 usingBlock:show];
		printf("\nobjc range %d distance 20:", k); n = 0; [path enumerateInterpolatedPointsInRange:range strideByDistance:20 usingBlock:show];
		printf("\n");
	}
} return 0; }
