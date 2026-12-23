#import <Foundation/Foundation.h>
#import <iTunesLibrary/iTunesLibrary.h>
#include <stdio.h>
#include <signal.h>
#include <unistd.h>
#define T "K-ituneslibrary"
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

static void on_alarm(int sig)
{
    static const char msg[] = "K-ituneslibrary: alarm = fired, the last printed call did not return\n";
    write(STDOUT_FILENO, msg, sizeof(msg) - 1);
    _exit(3);
}

static void library(const char *q, ITLibInitOptions options)
{
    alarm(15);
    STEP(q, {
        NSError *error = nil;
        printf("K-ituneslibrary: %s: calling libraryWithAPIVersion:options:error: = now\n", q);
        ITLibrary *l = [ITLibrary libraryWithAPIVersion:@"1.0" options:options error:&error];
        printf("K-ituneslibrary: %s: returned nil, error = %d %s\n", q, l == nil, Err(error));
        if (l != nil) {
            printf("K-ituneslibrary: %s: calling allMediaItems = now\n", q);
            printf("K-ituneslibrary: %s: allMediaItems count = %lu\n", q, (unsigned long)[[l allMediaItems] count]);
            printf("K-ituneslibrary: %s: calling allPlaylists = now\n", q);
            printf("K-ituneslibrary: %s: allPlaylists count = %lu\n", q, (unsigned long)[[l allPlaylists] count]);
            printf("K-ituneslibrary: %s: mediaFolderLocation is nil = %d\n", q, [l mediaFolderLocation] == nil);
            printf("K-ituneslibrary: %s: calling reloadData = now\n", q);
            printf("K-ituneslibrary: %s: reloadData = %d\n", q, [l reloadData]);
        }
    });
    alarm(0);
}

int main(void)
{
    setvbuf(stdout, NULL, _IONBF, 0);
    signal(SIGALRM, on_alarm);
    NSAutoreleasePool *pool = [[NSAutoreleasePool alloc] init];
    STEP("item", {
        printf("K-ituneslibrary: calling ITLibMediaItem alloc init = now\n");
        ITLibMediaItem *item = [[[ITLibMediaItem alloc] init] autorelease];
        printf("K-ituneslibrary: bare item is nil = %d\n", item == nil);
        printf("K-ituneslibrary: bare item valueForProperty unknown = %s\n",
            Str([item valueForProperty:@"no such property"]));
    });
    library("lazy", ITLibInitOptionLazyLoadData);
    library("no options", ITLibInitOptionNone);
    [pool drain];
    return 0;
}
