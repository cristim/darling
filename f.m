// CFLAGS: -framework Foundation
// -[NSFileManager replaceItemAtURL:withItemAtURL:backupItemName:options:resultingItemURL:error:]: the original's
// path is never empty while a file replaces it, a failure leaves the original alone, and the original's metadata
// is kept unless only the new item's is asked for, as Apple's public page describes. The choices the page leaves
// open (symbolic links, bad backup names) are ours: they must not lose data.
#import <Foundation/Foundation.h>
#include <pthread.h>
#include <stdio.h>
#include <stdlib.h>
#include <sys/stat.h>
#include <sys/time.h>
#include <sys/xattr.h>
#include <unistd.h>

static int failures;
#define EXPECT(cond, what) do { if (!(cond)) { fprintf(stderr, "FAIL: %s\n", what); failures++; } } while (0)

static NSFileManager* fm;
static NSString* root;

static NSString* in_root(NSString* name) { return [root stringByAppendingPathComponent:name]; }

static NSString* write_file(NSString* path, NSString* text, mode_t mode) {
    [text writeToFile:path atomically:NO encoding:NSUTF8StringEncoding error:NULL];
    chmod(path.fileSystemRepresentation, mode);
    return path;
}

static NSString* make_package(NSString* path, NSString* child) {
    [fm createDirectoryAtPath:path withIntermediateDirectories:NO attributes:nil error:NULL];
    write_file([path stringByAppendingPathComponent:child], child, 0644);
    return path;
}

static NSString* text_of(NSString* path) {
    return [NSString stringWithContentsOfFile:path encoding:NSUTF8StringEncoding error:NULL];
}

static int exists(NSString* path) {
    struct stat st;
    return lstat(path.fileSystemRepresentation, &st) == 0;
}

static struct stat info(NSString* path) {
    struct stat st = {0};
    lstat(path.fileSystemRepresentation, &st);
    return st;
}

static BOOL replace(NSString* original, NSString* item, NSString* backup, NSFileManagerItemReplacementOptions options,
                    NSError** error) {
    NSURL* result = nil;
    NSError* local = nil;
    BOOL ok = [fm replaceItemAtURL:[NSURL fileURLWithPath:original] withItemAtURL:[NSURL fileURLWithPath:item]
                    backupItemName:backup options:options resultingItemURL:&result error:&local];
    EXPECT(ok ? [result.path isEqualToString:original] : result == nil, "resulting URL");
    EXPECT(ok || local != nil, "a failure has an error");
    if (error) *error = local;
    return ok;
}

static void set_old_time(NSString* path, time_t seconds) {
    struct timeval times[2] = { { seconds, 0 }, { seconds, 0 } };
    utimes(path.fileSystemRepresentation, times);
}

static void test_file_and_metadata(NSFileManagerItemReplacementOptions options) {
    BOOL newOnly = (options & NSFileManagerItemReplacementUsingNewMetadataOnly) != 0;
    NSString* original = write_file(in_root(@"doc"), @"old", 0600);
    NSString* item = write_file(in_root(@"doc.new"), @"new", 0644);
    const char* o = original.fileSystemRepresentation;
    const char* n = item.fileSystemRepresentation;
    EXPECT(setxattr(o, "org.darling.test.kept", "old", 3, 0, 0) == 0, "set attribute");
    EXPECT(setxattr(o, "org.darling.test.both", "old", 3, 0, 0) == 0, "set attribute");
    EXPECT(setxattr(n, "org.darling.test.both", "new", 3, 0, 0) == 0, "set attribute");
    set_old_time(original, 1000000000);
    set_old_time(item, 1200000000);

    EXPECT(replace(original, item, nil, options, NULL), "replace a file");
    EXPECT([text_of(original) isEqualToString:@"new"], "content");
    EXPECT(!exists(item), "new item is gone");
    EXPECT((info(original).st_mode & 07777) == (newOnly ? 0644 : 0600), "permissions");
    EXPECT(info(original).st_mtime == 1200000000, "modification time is the new item's");
    char value[8];
    EXPECT(getxattr(o, "org.darling.test.kept", value, sizeof(value), 0, 0) == (newOnly ? -1 : 3), "original's attribute");
    EXPECT(getxattr(o, "org.darling.test.both", value, sizeof(value), 0, 0) == 3 && memcmp(value, "new", 3) == 0,
           "the writer's attribute stays");
    EXPECT([fm contentsOfDirectoryAtPath:root error:NULL].count == 1, "nothing left behind");
    [fm removeItemAtPath:original error:NULL];
}

static void test_backup(void) {
    NSString* original = write_file(in_root(@"doc"), @"one", 0600);
    NSString* backup = in_root(@"doc.bak");
    EXPECT(replace(original, write_file(in_root(@"doc.new"), @"two", 0644), @"doc.bak",
                   NSFileManagerItemReplacementWithoutDeletingBackupItem, NULL), "replace with kept backup");
    EXPECT([text_of(original) isEqualToString:@"two"] && [text_of(backup) isEqualToString:@"one"], "backup content");
    EXPECT((info(backup).st_mode & 07777) == 0600, "backup permissions");

    // A stale backup is replaced, and without the option the backup is removed afterwards.
    EXPECT(replace(original, write_file(in_root(@"doc.new"), @"three", 0644), @"doc.bak", 0, NULL), "replace, backup");
    EXPECT([text_of(original) isEqualToString:@"three"] && !exists(backup), "backup removed");

    NSString* item = write_file(in_root(@"doc.new"), @"four", 0644);
    for (NSString* name in @[ @"", @".", @"..", @"a/b", @"doc", @"doc.new" ]) {
        EXPECT(!replace(original, item, name, 0, NULL), "a backup name that would lose data is refused");
        EXPECT([text_of(original) isEqualToString:@"three"] && [text_of(item) isEqualToString:@"four"], "both left alone");
    }
    [fm removeItemAtPath:original error:NULL];
    [fm removeItemAtPath:item error:NULL];
}

static void test_directories_and_links(void) {
    NSString* package = make_package(in_root(@"doc.pkg"), @"old-child");
    NSString* item = make_package(in_root(@"doc.new"), @"new-child");
    chmod(package.fileSystemRepresentation, 0700);
    EXPECT(replace(package, item, @"doc.bak", NSFileManagerItemReplacementWithoutDeletingBackupItem, NULL), "package");
    EXPECT(exists([package stringByAppendingPathComponent:@"new-child"]), "new package content");
    EXPECT(!exists([package stringByAppendingPathComponent:@"old-child"]), "old child is gone");
    EXPECT(exists([in_root(@"doc.bak") stringByAppendingPathComponent:@"old-child"]), "package backup");
    EXPECT((info(package).st_mode & 07777) == 0700, "package permissions");
    EXPECT(!exists(item), "new package moved");
    EXPECT(!replace(package, package, nil, 0, NULL) && exists(package), "a package cannot replace itself");

    // File to package and back.
    NSString* file = write_file(in_root(@"doc.rtf"), @"plain", 0600);
    EXPECT(replace(file, make_package(in_root(@"doc.new"), @"child"), nil, 0, NULL), "file to directory");
    EXPECT(S_ISDIR(info(file).st_mode) && (info(file).st_mode & 07777) == 0700, "directory for a private file");
    EXPECT(replace(file, write_file(in_root(@"doc.new"), @"again", 0644), nil, 0, NULL), "directory to file");
    EXPECT([text_of(file) isEqualToString:@"again"] && (info(file).st_mode & 07777) == 0600, "file again");
    EXPECT(!exists(in_root(@"doc.new")), "old directory removed");

    // A symbolic link is replaced itself; what it points at stays.
    NSString* target = write_file(in_root(@"target"), @"linked", 0600);
    NSString* link = in_root(@"link");
    symlink("target", link.fileSystemRepresentation);
    EXPECT(replace(link, write_file(in_root(@"doc.new"), @"over", 0644), @"link.bak",
                   NSFileManagerItemReplacementWithoutDeletingBackupItem, NULL), "replace a link");
    EXPECT(S_ISREG(info(link).st_mode) && [text_of(link) isEqualToString:@"over"], "link replaced");
    EXPECT([text_of(target) isEqualToString:@"linked"], "destination untouched");
    EXPECT(S_ISLNK(info(in_root(@"link.bak")).st_mode), "the backup is the link");
    EXPECT((info(link).st_mode & 07777) == 0644, "a link's permissions are not copied");

    // A new item that is a link moves as a link; permissions must not travel through it to its destination.
    symlink("target", in_root(@"doc.new").fileSystemRepresentation);
    EXPECT(replace(write_file(in_root(@"plain"), @"old", 0644), in_root(@"doc.new"), nil, 0, NULL), "replace by a link");
    EXPECT(S_ISLNK(info(in_root(@"plain")).st_mode), "now a link");
    EXPECT((info(target).st_mode & 07777) == 0600, "destination permissions untouched");
}

static void test_failures(void) {
    NSString* locked = in_root(@"locked");
    [fm createDirectoryAtPath:locked withIntermediateDirectories:NO attributes:nil error:NULL];
    NSString* original = write_file([locked stringByAppendingPathComponent:@"doc"], @"old", 0644);
    NSString* item = write_file(in_root(@"locked.new"), @"new", 0644);
    chmod(locked.fileSystemRepresentation, 0500);
    if (access(locked.fileSystemRepresentation, W_OK) != 0) {
        EXPECT(!replace(original, item, nil, 0, NULL), "unwritable folder");
        EXPECT(!replace(original, item, @"doc.bak", 0, NULL), "unwritable folder with backup");
        EXPECT([text_of(original) isEqualToString:@"old"] && [text_of(item) isEqualToString:@"new"], "both left alone");
    } else {
        printf("unwritable folder not tested: the user may write it\n");
    }
    chmod(locked.fileSystemRepresentation, 0755);

    NSError* error = nil;
    EXPECT(!replace(original, in_root(@"missing"), nil, 0, &error), "missing new item");
    EXPECT([text_of(original) isEqualToString:@"old"], "original left alone");
    EXPECT([error.domain isEqualToString:NSCocoaErrorDomain], "error domain");

    NSString* fresh = in_root(@"fresh");
    EXPECT(replace(fresh, item, nil, 0, NULL) && [text_of(fresh) isEqualToString:@"new"], "no original");
}

static volatile int watching;
static int looks, misses;

static void* watch(void* path) {
    struct stat st;
    while (watching) {
        if (lstat(path, &st) != 0) misses++;
        looks++;
    }
    return NULL;
}

static void test_never_missing(NSString* backup) {
    NSString* original = write_file(in_root(@"watched"), @"0", 0644);
    NSString* item = in_root(@"watched.new");
    pthread_t thread;
    looks = misses = 0;
    watching = 1;
    pthread_create(&thread, NULL, watch, (void*)original.fileSystemRepresentation);
    for (int i = 0; i < 500; i++) {
        @autoreleasepool {
            write_file(item, @"1", 0644);
            if (!replace(original, item, backup, 0, NULL)) {
                EXPECT(0, "repeated replacement");
                break;
            }
        }
    }
    watching = 0;
    pthread_join(thread, NULL);
    printf("looked %d times, missing %d times\n", looks, misses);
    EXPECT(looks > 0 && misses == 0, "the original's path is never empty");
}

int main(void) {
    @autoreleasepool {
        fm = [NSFileManager defaultManager];
        char name[] = "/private/tmp/replace-item.XXXXXX";
        if (mkdtemp(name) == NULL) {
            perror("mkdtemp");
            return 1;
        }
        root = [NSString stringWithUTF8String:name];
        // Mac run only: two folders deeper, so that a backup name of "." or ".." stays inside our own folder.
        for (NSString* part in @[ @"a", @"b" ]) {
            root = [root stringByAppendingPathComponent:part];
            mkdir(root.fileSystemRepresentation, 0755);
        }
        umask(022);

        test_file_and_metadata(0);
        test_file_and_metadata(NSFileManagerItemReplacementUsingNewMetadataOnly);
        test_backup();
        test_directories_and_links();
        test_failures();
        test_never_missing(nil);
        test_never_missing(@"watched.bak");

        [fm removeItemAtPath:root error:NULL];
        printf(failures ? "FAIL\n" : "PASS\n");
        return failures ? 1 : 0;
    }
}
