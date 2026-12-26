// How artwork counts for the equality of INMediaItem and where the key image of INPlayMediaIntent comes from. Public API only.
#import <Foundation/Foundation.h>
#import <Intents/Intents.h>
#include <stdio.h>
#pragma clang diagnostic ignored "-Wdeprecated-declarations"
#define ITEM(k, w) [[INMediaItem alloc] initWithIdentifier:@"i" title:@"t" type:k artwork:w artist:nil]
#define PLAY(items, container) [[INPlayMediaIntent alloc] initWithMediaItems:items mediaContainer:container playShuffled:nil playbackRepeatMode:0 resumePlayback:nil playbackQueueLocation:0 playbackSpeed:nil mediaSearch:nil]
static NSData *a, *b;
static const char *which(INImage *image, NSDictionary<NSString *, INImage *> *known)
{
	if (!image) return "nil";
	for (NSString *name in known) if (image == known[name]) return [[name stringByAppendingString:@" (same object)"] UTF8String];
	for (NSString *name in known) if ([image isEqual:known[name]]) return [[name stringByAppendingString:@" (equal)"] UTF8String];
	return [[image description] UTF8String];
}
int main(void)
{
	setvbuf(stdout, NULL, _IONBF, 0);
	@autoreleasepool {
		a = [@"a" dataUsingEncoding:NSUTF8StringEncoding]; b = [@"b" dataUsingEncoding:NSUTF8StringEncoding];
		INImage *n1 = [INImage imageNamed:@"one"], *n1b = [INImage imageNamed:@"one"], *n2 = [INImage imageNamed:@"two"];
		INImage *d1 = [INImage imageWithImageData:a], *d1b = [INImage imageWithImageData:a], *d2 = [INImage imageWithImageData:b];
		INImage *u1 = [INImage imageWithURL:[NSURL URLWithString:@"https://example.com/1"]], *u2 = [INImage imageWithURL:[NSURL URLWithString:@"https://example.com/2"]];
		printf("image equal: named same %d other %d copy %d; data same %d other %d copy %d; url other %d copy %d; named/data %d\n", [n1 isEqual:n1b], [n1 isEqual:n2], [n1 isEqual:[n1 copy]],
			[d1 isEqual:d1b], [d1 isEqual:d2], [d1 isEqual:[d1 copy]], [u1 isEqual:u2], [u1 isEqual:[u1 copy]], [n1 isEqual:d1]);
		printf("item equal: named same %d other %d nil %d; data same %d other %d nil %d; url other %d nil %d\n", [ITEM(1, n1) isEqual:ITEM(1, n1b)], [ITEM(1, n1) isEqual:ITEM(1, n2)], [ITEM(1, n1) isEqual:ITEM(1, nil)],
			[ITEM(1, d1) isEqual:ITEM(1, d1b)], [ITEM(1, d1) isEqual:ITEM(1, d2)], [ITEM(1, d1) isEqual:ITEM(1, nil)], [ITEM(1, u1) isEqual:ITEM(1, u2)], [ITEM(1, u1) isEqual:ITEM(1, nil)]);
		printf("item hash: named/nil %d data/nil %d data/other %d\n", [ITEM(1, n1) hash] == [ITEM(1, nil) hash], [ITEM(1, d1) hash] == [ITEM(1, nil) hash], [ITEM(1, d1) hash] == [ITEM(1, d2) hash]);
		INMediaItem *i1 = ITEM(1, d1), *i2 = ITEM(1, d2), *none = ITEM(1, nil), *c = ITEM(2, u1);
		printf("artwork read back: %s; class %s\n", which(i1.artwork, @{ @"d1": d1 }), object_getClassName(i1.artwork));
		NSDictionary *known = @{ @"item1": i1.artwork, @"item2": i2.artwork, @"container": c.artwork };
#define KEY(what, items, container) printf("key image, %s: %s\n", what, which([PLAY(items, container) keyImage], known))
		KEY("item1 + container", @[i1], c); KEY("item1", @[i1], nil); KEY("container", nil, c); KEY("nothing", nil, nil);
		KEY("item1 item2", (@[i1, i2]), nil); KEY("none item2", (@[none, i2]), nil); KEY("none", @[none], nil); KEY("item1 + plain container", @[i1], none);
		KEY("none + container", @[none], c); KEY("item1 item2 + container", (@[i1, i2]), c); KEY("empty list + container", @[], c); KEY("item1 item2 + plain container", (@[i1, i2]), none);
	}
	return 0;
}
