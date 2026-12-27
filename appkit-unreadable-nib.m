// Link with candidate AppKit; no display is needed.
//
// A nib whose data cannot be read fails to instantiate without raising, and the reason is written to
// stderr: otherwise the only trace is a later "Unable to load nib" of a window controller.
#import <AppKit/AppKit.h>
#include <fcntl.h>
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include <sys/stat.h>
#include <unistd.h>

// Instantiates a nib made of data, prints the result and returns how many bytes went to stderr meanwhile.
static off_t loggedBytes(const char *what, NSData *data, int *failed) {
    char path[] = "/tmp/unreadable-nib.XXXXXX";
    int file = mkstemp(path), saved = dup(STDERR_FILENO);
    if (file < 0 || saved < 0) { perror("mkstemp"); exit(2); }
    unlink(path);
    dup2(file, STDERR_FILENO);
    BOOL made = YES, raised = NO;
    @try {
        NSNib *nib = [[[NSNib alloc] initWithNibData: data bundle: nil] autorelease];
        NSArray *objects = nil;
        made = [nib instantiateWithOwner: nil topLevelObjects: &objects];
    } @catch (NSException *exception) {
        raised = YES;
    }
    fflush(stderr);
    dup2(saved, STDERR_FILENO);
    close(saved);
    struct stat status;
    fstat(file, &status);
    close(file);
    printf("%s: made %d, raised %d, %lld bytes on stderr\n", what, made, raised, (long long) status.st_size);
    if (made || raised || status.st_size == 0) *failed = 1;
    return status.st_size;
}

int main(void) {
    @autoreleasepool {
        int failed = 0;
        // The header of the compact format that ibtool writes, then nothing.
        loggedBytes("NIBArchive header only", [NSData dataWithBytes: "NIBArchive" length: 10], &failed);
        NSMutableData *zeros = [NSMutableData dataWithBytes: "NIBArchive" length: 10];
        [zeros increaseLengthBy: 90];
        loggedBytes("NIBArchive with zeros", zeros, &failed);
        // A property list, but not a keyed archive.
        NSData *list = [NSPropertyListSerialization dataWithPropertyList: @{ @"a" : @1 }
                                                                  format: NSPropertyListBinaryFormat_v1_0
                                                                 options: 0
                                                                   error: NULL];
        loggedBytes("property list", list, &failed);
        printf(failed ? "FAIL\n" : "PASS\n");
        return failed;
    }
}
