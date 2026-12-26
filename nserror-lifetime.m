// CFLAGS: -fno-objc-arc -framework Foundation
// Copyright (C) 2026 Lubos Dolezel
//
// An NSError frees its user info when it goes away, and a copy has the class of the original.
// Passes on macOS 26.7.3.
#import <Foundation/Foundation.h>
#include <stdio.h>

static int failures, freed;
#define CHECK(...) do { int ok = !!(__VA_ARGS__); printf("%s %s\n", ok ? "PASS" : "FAIL", #__VA_ARGS__); failures += !ok; } while (0)

@interface Watched : NSObject
@end
@implementation Watched
- (void)dealloc
{
    freed++;
    [super dealloc];
}
@end

@interface SubError : NSError
@end
@implementation SubError
@end

static NSDictionary *info(void)
{
    return [NSDictionary dictionaryWithObject:[[Watched new] autorelease] forKey:@"watched"];
}

int main(void)
{
    @autoreleasepool
    {
        [NSError errorWithDomain:@"d" code:1 userInfo:info()];
    }
    CHECK(freed == 1);

    @autoreleasepool
    {
        NSError *error = [SubError errorWithDomain:@"d" code:2 userInfo:info()];
        NSError *copy = [[error copy] autorelease];
        CHECK([copy isMemberOfClass:[SubError class]] && [copy isEqual:error]);
    }
    CHECK(freed == 2);

    freed = 0;
    NSError *copy;
    @autoreleasepool
    {
        copy = [[NSError errorWithDomain:[NSString stringWithFormat:@"domain %d", 7] code:3 userInfo:info()] copy];
    }
    @autoreleasepool
    {
        // the original is gone, and the copy still has everything
        CHECK(freed == 0 && [copy.domain isEqual:@"domain 7"] && [copy.userInfo objectForKey:@"watched"] != nil);
    }
    [copy release];
    CHECK(freed == 1);
    printf("%d failures\n", failures);
    return failures != 0;
}
