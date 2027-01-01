// What macOS does where the public page of -replaceItemAtURL:withItemAtURL:backupItemName:options:... says nothing.
// Public API only; every case works in a folder of its own. Lines start with "q ".
#import <Foundation/Foundation.h>
#include <stdio.h>
#include <stdlib.h>
#include <sys/stat.h>
#include <sys/xattr.h>
#include <unistd.h>

static NSFileManager* fm;
static NSString* top;
static NSString* dir;
static int cases;

static NSString* at(NSString* name) { return [dir stringByAppendingPathComponent:name]; }

// top/caseN/inner: a name that climbs out of inner stays in top.
static void fresh(const char* what) {
    NSString* outer = [top stringByAppendingPathComponent:[NSString stringWithFormat:@"case%d", ++cases]];
    dir = [outer stringByAppendingPathComponent:@"inner"];
    [fm createDirectoryAtPath:dir withIntermediateDirectories:YES attributes:nil error:NULL];
    printf("q case: %s\n", what);
}

static void put(NSString* name, NSString* text, mode_t mode) {
    [text writeToFile:at(name) atomically:NO encoding:NSUTF8StringEncoding error:NULL];
    chmod(at(name).fileSystemRepresentation, mode);
}

static struct stat info(NSString* name) {
    struct stat st = {0};
    lstat(at(name).fileSystemRepresentation, &st);
    return st;
}

// Only our own words are printed.
static const char* holds(NSString* name) {
    struct stat st;
    if (lstat(at(name).fileSystemRepresentation, &st) != 0) return "nothing";
    if (S_ISDIR(st.st_mode)) return "a folder";
    NSString* text = [NSString stringWithContentsOfFile:at(name) encoding:NSUTF8StringEncoding error:NULL];
    for (NSString* known in @[ @"old", @"new", @"neighbour" ])
        if ([text isEqualToString:known]) return S_ISLNK(st.st_mode) ? [[@"a link to " stringByAppendingString:known] UTF8String] : known.UTF8String;
    return "other";
}

static void replace(NSString* original, NSString* item, NSString* backup, NSFileManagerItemReplacementOptions options) {
    NSError* error = nil;
    NSURL* result = nil;
    BOOL ok = [fm replaceItemAtURL:[NSURL fileURLWithPath:at(original)] withItemAtURL:[NSURL fileURLWithPath:at(item)]
                    backupItemName:backup options:options resultingItemURL:&result error:&error];
    NSError* under = error.userInfo[NSUnderlyingErrorKey];
    printf("q returned %d, error %s %ld, underlying %s %ld, result is the original path %d\n", ok,
           error ? error.domain.UTF8String : "none", (long)error.code, under ? under.domain.UTF8String : "none",
           (long)under.code, [result.path.lastPathComponent isEqualToString:original]);
}

static void attribute(NSString* name, const char* key) {
    char value[16] = {0};
    ssize_t n = getxattr(at(name).fileSystemRepresentation, key, value, sizeof(value) - 1, 0, XATTR_NOFOLLOW);
    printf("q attribute %s on %s: %s\n", key, name.UTF8String,
           n < 0 ? "none" : !strcmp(value, "old") ? "the original's" : !strcmp(value, "new") ? "the new item's" : "other");
}

static void bad_name(NSString* backup, NSFileManagerItemReplacementOptions options, const char* what) {
    fresh(what);
    put(@"doc", @"old", 0644);
    put(@"doc.new", @"new", 0644);
    put(@"neighbour", @"neighbour", 0644);
    replace(@"doc", @"doc.new", backup, options);
    BOOL isDir = NO;
    printf("q folder there %d, doc: %s, new item: %s, neighbour: %s, entries %lu\n",
           [fm fileExistsAtPath:dir isDirectory:&isDir] && isDir, holds(@"doc"), holds(@"doc.new"), holds(@"neighbour"),
           (unsigned long)[fm contentsOfDirectoryAtPath:dir error:NULL].count);
}

int main(void) {
    setvbuf(stdout, NULL, _IONBF, 0);
    @autoreleasepool {
        fm = [NSFileManager defaultManager];
        char name[] = "/private/tmp/replace-questions.XXXXXX";
        if (mkdtemp(name) == NULL) return 1;
        top = [NSString stringWithUTF8String:name];
        umask(022);
        NSFileManagerItemReplacementOptions keep = NSFileManagerItemReplacementWithoutDeletingBackupItem;

        bad_name(@"", 0, "empty backup name");
        bad_name(@"", keep, "empty backup name, kept");
        bad_name(@"doc", 0, "backup name equals the original's");
        bad_name(@"DOC", keep, "backup name differs from the original's in case");
        bad_name(@"doc.new", keep, "backup name equals the new item's");

        for (NSFileManagerItemReplacementOptions o = 0; o <= NSFileManagerItemReplacementUsingNewMetadataOnly; o++) {
            fresh(o ? "metadata, new metadata only" : "metadata, no options");
            put(@"doc", @"old", 0600);
            put(@"doc.new", @"new", 0644);
            setxattr(at(@"doc").fileSystemRepresentation, "org.darling.test.kept", "old", 3, 0, 0);
            setxattr(at(@"doc").fileSystemRepresentation, "org.darling.test.both", "old", 3, 0, 0);
            setxattr(at(@"doc.new").fileSystemRepresentation, "org.darling.test.both", "new", 3, 0, 0);
            [fm setAttributes:@{NSFileCreationDate : [NSDate dateWithTimeIntervalSince1970:900000000],
                                NSFileModificationDate : [NSDate dateWithTimeIntervalSince1970:1000000000]}
                 ofItemAtPath:at(@"doc") error:NULL];
            [fm setAttributes:@{NSFileCreationDate : [NSDate dateWithTimeIntervalSince1970:1100000000],
                                NSFileModificationDate : [NSDate dateWithTimeIntervalSince1970:1200000000]}
                 ofItemAtPath:at(@"doc.new") error:NULL];
            replace(@"doc", @"doc.new", nil, o);
            struct stat st = info(@"doc");
            printf("q mode %o, created %ld, modified %ld\n", st.st_mode & 07777, (long)st.st_birthtime, (long)st.st_mtime);
            attribute(@"doc", "org.darling.test.kept");
            attribute(@"doc", "org.darling.test.both");
        }

        fresh("the original is a symbolic link");
        put(@"target", @"old", 0600);
        symlink("target", at(@"link").fileSystemRepresentation);
        put(@"link.new", @"new", 0644);
        replace(@"link", @"link.new", nil, 0);
        printf("q link is a link %d, mode %o, reads: %s, target: %s, target mode %o\n", S_ISLNK(info(@"link").st_mode),
               info(@"link").st_mode & 07777, holds(@"link"), holds(@"target"), info(@"target").st_mode & 07777);

        fresh("kept backup: copy or the same file");
        put(@"doc", @"old", 0600);
        put(@"doc.new", @"new", 0644);
        ino_t original = info(@"doc").st_ino, item = info(@"doc.new").st_ino;
        replace(@"doc", @"doc.new", @"doc.bak", keep);
        printf("q backup: %s, backup is the original's inode %d, its links %d, original path has the new item's inode %d\n",
               holds(@"doc.bak"), info(@"doc.bak").st_ino == original, (int)info(@"doc.bak").st_nlink,
               info(@"doc").st_ino == item);

        [fm removeItemAtPath:top error:NULL];
        printf("q end\n");
    }
    return 0;
}
