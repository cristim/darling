#import <Foundation/Foundation.h>
#include <stdio.h>
#include <sys/stat.h>
#include <unistd.h>
#include <stdlib.h>
#include <limits.h>
#define T "U"
static const char *Str(id o)
{
    if (o == nil)
        return "nil";
    return [[[o description] stringByReplacingOccurrencesOfString:@"\n" withString:@" "] UTF8String];
}

#define STEP(q, ...) \
    do { \
        @try { __VA_ARGS__; } \
        @catch (NSException *x_) { printf("%s: %s: exception = %s: %s\n", T, q, Str([x_ name]), Str([x_ reason])); } \
        @catch (id x_) { printf("%s: %s: exception = %s\n", T, q, Str(x_)); } \
    } while (0)
static const char *Err(NSError *e)
{
    if (e == nil)
        return "nil";
    return [[NSString stringWithFormat:@"%@ %ld", [e domain], (long)[e code]] UTF8String];
}

static NSString *base;

static NSURL *script(NSString *name, NSString *body)
{
    NSString *path = [base stringByAppendingPathComponent:name];
    [body writeToFile:path atomically:NO encoding:NSUTF8StringEncoding error:NULL];
    chmod([path fileSystemRepresentation], 0755);
    return [NSURL fileURLWithPath:path];
}

static NSUserUnixTask *unixTask(const char *q, NSURL *url)
{
    NSError *error = nil;
    NSUserUnixTask *task = [[[NSUserUnixTask alloc] initWithURL:url error:&error] autorelease];
    printf("U: %s: init result nil, error = %d %s\n", q, task == nil, Err(error));
    return task;
}

static void run(const char *q, NSUserUnixTask *task)
{
    __block int calls = 0;
    __block BOOL returned = NO;
    STEP(q, {
        printf("U: %s: calling execute = now\n", q);
        [task executeWithArguments:nil completionHandler:^(NSError *e) {
            calls++;
            printf("U: %s: handler on main thread, before execute returned = %d %d\n", q, [NSThread isMainThread],
                !returned);
            printf("U: %s: error domain code = %s\n", q, Err(e));
            if (e != nil) {
                printf("U: %s: userInfo keys = %s\n", q,
                    Str([[[e userInfo] allKeys] sortedArrayUsingSelector:@selector(compare:)]));
                printf("U: %s: failure reason = %s\n", q, Str([e localizedFailureReason]));
            }
        }];
        returned = YES;
    });
    NSDate *limit = [NSDate dateWithTimeIntervalSinceNow:4];
    while (calls == 0 && [limit timeIntervalSinceNow] > 0)
        CFRunLoopRunInMode(kCFRunLoopDefaultMode, 0.05, false);
    CFRunLoopRunInMode(kCFRunLoopDefaultMode, 0.2, false);
    printf("U: %s: handler calls = %d\n", q, calls);
}

static void dollarZero(const char *q, NSURL *url)
{
    STEP(q, {
        NSUserUnixTask *task = unixTask(q, url);
        NSPipe *pipe = [NSPipe pipe];
        [task setStandardOutput:[pipe fileHandleForWriting]];
        run(q, task);
        [[pipe fileHandleForWriting] closeFile];
        NSData *data = [[pipe fileHandleForReading] availableData];
        NSString *seen = [[[NSString alloc] initWithData:data encoding:NSUTF8StringEncoding] autorelease];
        char real[PATH_MAX];
        printf("U: %s: $0 = %s\n", q, Str(seen));
        printf("U: %s: path given = %s\n", q, Str([url path]));
        if (realpath([[url path] fileSystemRepresentation], real) != NULL)
            printf("U: %s: realpath of given = %s\n", q, real);
    });
}

int main(void)
{
    setvbuf(stdout, NULL, _IONBF, 0);
    alarm(40);
    NSAutoreleasePool *pool = [[NSAutoreleasePool alloc] init];
    NSFileManager *fm = [NSFileManager defaultManager];
    base = [NSTemporaryDirectory() stringByAppendingPathComponent:
        [NSString stringWithFormat:@"probe-u-%d", getpid()]];
    [fm createDirectoryAtPath:base withIntermediateDirectories:YES attributes:nil error:NULL];

    int statuses[] = { 0, 1, 2, 7, 126 };
    for (int i = 0; i < 5; i++) {
        char q[32];
        snprintf(q, sizeof q, "exit %d", statuses[i]);
        run(q, unixTask(q, script([NSString stringWithFormat:@"exit%d", statuses[i]],
            [NSString stringWithFormat:@"#!/bin/sh\nexit %d\n", statuses[i]])));
    }
    run("killed by TERM", unixTask("killed by TERM", script(@"term", @"#!/bin/sh\nkill -TERM $$\n")));

    NSURL *gone = script(@"gone", @"#!/bin/sh\nexit 0\n");
    NSUserUnixTask *task = unixTask("removed script", gone);
    [fm removeItemAtURL:gone error:NULL];
    run("removed script", task);

    NSURL *name = script(@"name", @"#!/bin/sh\nprintf '%s' \"$0\"\n");
    dollarZero("direct", name);
    [fm createSymbolicLinkAtPath:[base stringByAppendingPathComponent:@"named"] withDestinationPath:@"name"
        error:NULL];
    dollarZero("through link", [NSURL fileURLWithPath:[base stringByAppendingPathComponent:@"named"]]);

    NSUserUnixTask *twice = unixTask("twice", script(@"twice", @"#!/bin/sh\nexit 0\n"));
    run("first execution", twice);
    run("second execution", twice);

    [fm removeItemAtPath:base error:NULL];
    [pool drain];
    return 0;
}
