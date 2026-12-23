// What two documented CoreText functions answer: CTFontManagerGetScopeForURL and CTFontManagerEnableFontDescriptors.
// Works on a copy of an installed font, which it registers and unregisters; prints numbers and names only.
#import <CoreText/CoreText.h>
#import <Foundation/Foundation.h>
#include <sys/wait.h>
#include <spawn.h>
extern char **environ;

static void scope(const char *what, NSURL *u) { printf("scope %-44s %u\n", what, (unsigned)CTFontManagerGetScopeForURL((CFURLRef)u)); }
static NSURL *copyFont(NSString *dir, NSString *name) {
    [[NSFileManager defaultManager] createDirectoryAtPath:dir withIntermediateDirectories:YES attributes:nil error:NULL];
    NSString *to = [dir stringByAppendingPathComponent:name]; NSError *e = nil;
    [[NSFileManager defaultManager] removeItemAtPath:to error:NULL];
    if (![[NSFileManager defaultManager] copyItemAtPath:@"/System/Library/Fonts/Supplemental/Andale Mono.ttf" toPath:to error:&e]) printf("copy failed\n");
    return [NSURL fileURLWithPath:to];
}
static void reg(const char *what, NSURL *u, CTFontManagerScope s) {
    CFErrorRef e = NULL; bool ok = CTFontManagerRegisterFontsForURL((CFURLRef)u, s, &e);
    printf("register %s: %d error %ld\n", what, ok, e ? (long)CFErrorGetCode(e) : 0L); scope("  after register", u);
    e = NULL; ok = CTFontManagerUnregisterFontsForURL((CFURLRef)u, s, &e);
    printf("unregister %s: %d error %ld\n", what, ok, e ? (long)CFErrorGetCode(e) : 0L); scope("  after unregister", u);
}
static void groupScope(void) {
    NSString *tmp = [NSTemporaryDirectory() stringByAppendingPathComponent:@"scope-probe"];
    scope("system font", [NSURL fileURLWithPath:@"/System/Library/Fonts/Helvetica.ttc"]);
    scope("supplemental font", [NSURL fileURLWithPath:@"/System/Library/Fonts/Supplemental/Andale Mono.ttf"]);
    scope("missing file", [NSURL fileURLWithPath:@"/nonexistent/x.ttf"]);
    scope("not a font", [NSURL fileURLWithPath:@"/etc/hosts"]);
    scope("http URL", [NSURL URLWithString:@"http://example.com/x.ttf"]);
    NSURL *u = copyFont(tmp, @"probe.ttf");
    scope("font file that is not registered", u);
    reg("process", u, kCTFontManagerScopeProcess);
    reg("session", u, kCTFontManagerScopeSession);
    reg("scope none", u, kCTFontManagerScopeNone);
    CTFontManagerRegisterFontsForURL((CFURLRef)u, kCTFontManagerScopeProcess, NULL);
    scope("registered, URL with a fragment", [NSURL URLWithString:[[u absoluteString] stringByAppendingString:@"#postscript-name=AndaleMono"]]);
    scope("registered, path with /./", [NSURL URLWithString:[[u absoluteString] stringByReplacingOccurrencesOfString:@"/probe.ttf" withString:@"/./probe.ttf"]]);
    [[NSFileManager defaultManager] removeItemAtPath:[u path] error:NULL];
    scope("registered, file deleted since", u);
    NSURL *home = copyFont([NSHomeDirectory() stringByAppendingPathComponent:@"Library/Fonts"], @"probe-home.ttf");
    sleep(3); scope("file in the user's Fonts folder", home);
    [[NSFileManager defaultManager] removeItemAtPath:[home path] error:NULL];
}
static void groupNull(void) { scope("NULL", nil); }
static void state(const char *what, NSURL *u) {
    NSArray *ds = [(id)CTFontManagerCreateFontDescriptorsFromURL((CFURLRef)u) autorelease];
    id e = [(id)CTFontDescriptorCopyAttribute((CTFontDescriptorRef)ds[0], kCTFontEnabledAttribute) autorelease];
    CTFontDescriptorRef byName = CTFontDescriptorCreateWithNameAndSize(CFSTR("AndaleMono"), 12);
    id n = [(id)CTFontDescriptorCopyAttribute(byName, kCTFontEnabledAttribute) autorelease];
    id p = [(id)CTFontDescriptorCopyAttribute(byName, kCTFontRegistrationScopeAttribute) autorelease];
    CTFontRef f = CTFontCreateWithName(CFSTR("AndaleMono"), 12, NULL); NSString *got = [(id)CTFontCopyPostScriptName(f) autorelease];
    BOOL listed = [[(id)CTFontManagerCopyAvailablePostScriptNames() autorelease] containsObject:@"AndaleMono"];
    printf("%-28s enabled(file)=%s enabled(name)=%s scope(name)=%s created=%s listed=%d\n", what, [[e description] UTF8String], [[n description] UTF8String], [[p description] UTF8String], got.UTF8String, listed);
}
static void groupEnable(void) {
    // CTFontManagerEnableFontDescriptors: an installed font, then one registered for the process.
    NSURL *sys = [NSURL fileURLWithPath:@"/System/Library/Fonts/Supplemental/Andale Mono.ttf"];
    NSArray *ds = [(id)CTFontManagerCreateFontDescriptorsFromURL((CFURLRef)sys) autorelease];
    state("installed", sys);
    CTFontManagerEnableFontDescriptors((CFArrayRef)ds, false); sleep(2); state("installed, disabled", sys);
    CTFontManagerEnableFontDescriptors((CFArrayRef)ds, true); sleep(2); state("installed, enabled again", sys);
    NSURL *u = copyFont([NSTemporaryDirectory() stringByAppendingPathComponent:@"scope-probe2"], @"probe.ttf");
    CTFontManagerRegisterFontsForURL((CFURLRef)u, kCTFontManagerScopeProcess, NULL); state("process font", u);
    ds = [(id)CTFontManagerCreateFontDescriptorsFromURL((CFURLRef)u) autorelease];
    CTFontManagerEnableFontDescriptors((CFArrayRef)ds, false); sleep(2); state("process font, disabled", u); scope("  disabled process font", u);
    CTFontManagerEnableFontDescriptors((CFArrayRef)ds, true); sleep(2); state("process font, enabled again", u);
    CTFontManagerEnableFontDescriptors((CFArrayRef)@[], false); printf("empty array: returned\n");
}
static void groupEnableNull(void) { CTFontManagerEnableFontDescriptors(NULL, false); printf("NULL array: returned\n"); }

int main(int argc, char **argv) {
    @autoreleasepool {
        void (*groups[])(void) = {groupScope, groupNull, groupEnable, groupEnableNull};
        const char *names[] = {"scope", "null", "enable", "enable-null"};
        if (argc > 1) { setvbuf(stdout, NULL, _IOLBF, 0); groups[atoi(argv[1])](); return 0; }
        printf("macOS %s\n", [[[NSProcessInfo processInfo] operatingSystemVersionString] UTF8String]);
        for (int i = 0; i < 4; i++) {
            char n[4]; snprintf(n, sizeof n, "%d", i); char *a[] = {argv[0], n, NULL}; pid_t p; int st = 0;
            printf("== %s\n", names[i]); fflush(stdout);
            if (posix_spawn(&p, argv[0], NULL, NULL, a, environ)) return 1;
            waitpid(p, &st, 0); printf("== %s status %#x\n", names[i], st);
        }
        printf("PROBE DONE\n");
    }
    return 0;
}
