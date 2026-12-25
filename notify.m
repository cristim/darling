// What macOS does when registered fonts change: which notifications arrive, when and with what, whether AppKit's
// family list follows, and what the font manager answers for disabled files, name-only descriptors, collections
// and scope none. Works on copies of installed fonts; prints names and numbers only.
#import <AppKit/AppKit.h>
#import <CoreText/CoreText.h>
#include <spawn.h>
#include <sys/wait.h>
extern char **environ;
static NSString *dir; static int local, distributed, sameThread, inCall; static const char *kind = "";
static void show(NSNotification *n, const char *center) {
    printf("    %s: name=%s object=%s userInfo=%s main=%d inCall=%d\n", center, n.name.UTF8String, n.object ? NSStringFromClass([n.object class]).UTF8String : "nil",
           n.userInfo ? [[[n.userInfo allKeys] sortedArrayUsingSelector:@selector(compare:)] componentsJoinedByString:@","].UTF8String : "nil", [NSThread isMainThread], inCall);
    for (id k in n.userInfo) { id v = n.userInfo[k]; printf("      key %s: %s count %d\n", [[k description] UTF8String], NSStringFromClass([v class]).UTF8String, [v respondsToSelector:@selector(count)] ? (int)[v count] : -1); }
}
static void spin(double s) { [[NSRunLoop currentRunLoop] runUntilDate:[NSDate dateWithTimeIntervalSinceNow:s]]; }
#define CALL(what, ...) do { printf("  %s\n", what); local = distributed = 0; inCall = 1; __VA_ARGS__; inCall = 0; int l0 = local, d0 = distributed; spin(1.0); \
    printf("    during the call: local %d distributed %d; after 1 s: local %d distributed %d\n", l0, d0, local, distributed); } while (0)
static NSURL *copyOf(NSString *from, NSString *name) {
    NSString *to = [dir stringByAppendingPathComponent:name]; [[NSFileManager defaultManager] removeItemAtPath:to error:NULL];
    if (![[NSFileManager defaultManager] copyItemAtPath:from toPath:to error:NULL]) printf("copy failed %s\n", name.UTF8String);
    return [NSURL fileURLWithPath:to];
}
static NSString *const andale = @"/System/Library/Fonts/Supplemental/Andale Mono.ttf";
static NSURL *renamed(NSString *name) { // family "Andale Mono" -> "Zndale Mono"
    NSURL *u = copyOf(andale, name); NSMutableData *d = [NSMutableData dataWithContentsOfURL:u];
    for (NSNumber *enc in @[@(NSASCIIStringEncoding), @(NSUTF16BigEndianStringEncoding)]) for (NSString *w in @[@"Andale"]) {
        NSData *o = [w dataUsingEncoding:enc.unsignedIntegerValue], *n = [@"Zndale" dataUsingEncoding:enc.unsignedIntegerValue]; NSRange r = {0, d.length}, f;
        while ((f = [d rangeOfData:o options:0 range:r]).location != NSNotFound) { [d replaceBytesInRange:f withBytes:n.bytes]; r = NSMakeRange(NSMaxRange(f), d.length - NSMaxRange(f)); } }
    [d writeToURL:u atomically:YES]; return u;
}
static bool reg(NSURL *u, CTFontManagerScope s) { CFErrorRef e = NULL; bool ok = CTFontManagerRegisterFontsForURL((CFURLRef)u, s, &e);
    printf("    register: %d error %s %ld\n", ok, e ? [(id)CFErrorGetDomain(e) UTF8String] : "-", e ? (long)CFErrorGetCode(e) : 0L); return ok; }
static bool unreg(NSURL *u, CTFontManagerScope s) { CFErrorRef e = NULL; bool ok = CTFontManagerUnregisterFontsForURL((CFURLRef)u, s, &e);
    printf("    unregister: %d error %s %ld\n", ok, e ? [(id)CFErrorGetDomain(e) UTF8String] : "-", e ? (long)CFErrorGetCode(e) : 0L); return ok; }
static void scope(const char *w, NSURL *u) { printf("    scope %s: %u\n", w, (unsigned)CTFontManagerGetScopeForURL((CFURLRef)u)); }
static NSArray *descs(NSURL *u) { return [(id)CTFontManagerCreateFontDescriptorsFromURL((CFURLRef)u) autorelease]; }
static void enable(NSArray *d, bool on) { CTFontManagerEnableFontDescriptors((CFArrayRef)d, on); }
static void families(const char *w) {
    NSArray *ct = [(id)CTFontManagerCopyAvailableFontFamilyNames() autorelease], *ak = [[NSFontManager sharedFontManager] availableFontFamilies];
    printf("    %s: CoreText lists it %d, NSFontManager lists it %d, members %d, NSFont by name %s\n", w, [ct containsObject:@"Zndale Mono"], [ak containsObject:@"Zndale Mono"],
           (int)[[[NSFontManager sharedFontManager] availableMembersOfFontFamily:@"Zndale Mono"] count], [[[NSFont fontWithName:@"ZndaleMono" size:12] fontName] UTF8String] ?: "nil");
}
static void observe(void) {
    [[NSNotificationCenter defaultCenter] addObserverForName:nil object:nil queue:nil usingBlock:^(NSNotification *n) { if ([n.name rangeOfString:@"ont"].location != NSNotFound) { local++; show(n, "local"); } }];
    [[NSDistributedNotificationCenter defaultCenter] addObserverForName:(id)kCTFontManagerRegisteredFontsChangedNotification object:nil queue:nil usingBlock:^(NSNotification *n) { distributed++; show(n, "distributed"); }];
    printf("  constant: %s\n", [(id)kCTFontManagerRegisteredFontsChangedNotification UTF8String]);
}
static void gNotify(void) {
    observe(); NSURL *a = copyOf(andale, @"a.ttf"), *b = copyOf(andale, @"b.ttf"), *c = copyOf(andale, @"c.ttf"); NSArray *two = @[b, c];
    CALL("register one, process", reg(a, 1)); CALL("register it again (fails)", reg(a, 1));
    CALL("disable it", enable(descs(a), false)); CALL("disable it again", enable(descs(a), false)); CALL("enable it", enable(descs(a), true)); CALL("enable it again", enable(descs(a), true));
    CALL("unregister it", unreg(a, 1)); CALL("unregister it again (fails)", unreg(a, 1));
    CALL("register two URLs in one call", CTFontManagerRegisterFontURLs((CFArrayRef)two, 1, true, ^bool(CFArrayRef e, bool d) { printf("    handler errors %ld done %d inCall %d\n", CFArrayGetCount(e), d, inCall); return true; }));
    CALL("unregister two URLs in one call", CTFontManagerUnregisterFontURLs((CFArrayRef)two, 1, ^bool(CFArrayRef e, bool d) { printf("    handler errors %ld done %d inCall %d\n", CFArrayGetCount(e), d, inCall); return true; }));
    CALL("register for the session", reg(a, 3)); CALL("unregister from the session", unreg(a, 3));
    CGDataProviderRef p = CGDataProviderCreateWithURL((CFURLRef)renamed(@"g.ttf")); CGFontRef g = CGFontCreateWithDataProvider(p);
    if (!g) { printf("  no graphics font\n"); return; }
    CALL("register a graphics font", { bool ok = CTFontManagerRegisterGraphicsFont(g, NULL); printf("    result %d\n", ok); });
    CALL("unregister the graphics font", { bool ok = CTFontManagerUnregisterGraphicsFont(g, NULL); printf("    result %d\n", ok); });
}
static void gFamilies(void) {
    NSURL *u = renamed(@"z.ttf"); families("before"); reg(u, 1); families("registered, at once"); spin(1); families("registered, after 1 s");
    NSFont *kept = [[NSFont fontWithName:@"ZndaleMono" size:12] retain]; enable(descs(u), false); families("disabled"); enable(descs(u), true); families("enabled");
    unreg(u, 1); families("unregistered, at once"); spin(1); families("unregistered, after 1 s"); [kept release];
}
static void gDisabled(void) {
    NSURL *u = renamed(@"d.ttf"); NSArray *d = descs(u); reg(u, 1); enable(d, false); scope("disabled", u);
    printf("  register while disabled\n"); reg(u, 1); scope("then", u); enable(d, true); scope("then enabled", u); unreg(u, 1); scope("then unregistered", u);
    printf("  unregister while disabled\n"); reg(u, 1); enable(d, false); unreg(u, 1); scope("then", u); enable(d, true); scope("then enabled", u); unreg(u, 1);
    printf("  file gone while disabled\n"); reg(u, 1); enable(d, false); [[NSFileManager defaultManager] removeItemAtURL:u error:NULL]; enable(d, true); scope("enabled, file gone", u);
}
static void gNameOnly(void) {
    NSURL *u = renamed(@"n.ttf"); reg(u, 1); CTFontDescriptorRef n = CTFontDescriptorCreateWithNameAndSize(CFSTR("ZndaleMono"), 12); NSArray *d = @[(id)n];
    enable(d, false); scope("disabled by a name-only descriptor", u); enable(d, true); scope("enabled by it", u); enable(descs(u), true); scope("enabled by its file", u);
    CTFontRef f = CTFontCreateWithName(CFSTR("ZndaleMono"), 12, NULL); CTFontDescriptorRef fd = CTFontCopyFontDescriptor(f); enable(@[(id)fd], false); scope("disabled by the descriptor of a font", u); enable(@[(id)fd], true); scope("enabled by it", u);
}
static void gCollection(void) {
    NSURL *u = copyOf(@"/System/Library/Fonts/Helvetica.ttc", @"h.ttc"); NSArray *d = descs(u); printf("    faces %d\n", (int)d.count); reg(u, 1); scope("registered", u);
    enable(@[d[0]], false); scope("one face disabled", u); enable(@[d[0]], true); scope("it enabled", u); enable(d, false); scope("all disabled", u); enable(@[d[0]], true); scope("one enabled", u);
}
static void gNone(void) {
    NSURL *u = copyOf(andale, @"0.ttf"); reg(u, 0); unreg(u, 0);
    CTFontManagerRegisterFontURLs((CFArrayRef)@[u], 0, true, ^bool(CFArrayRef e, bool d) { for (NSError *x in (NSArray *)e) printf("    URLs, scope none: %s %ld\n", x.domain.UTF8String, (long)x.code); printf("    errors %ld done %d\n", CFArrayGetCount(e), d); return true; }); spin(1); scope("URLs, scope none", u);
    CTFontManagerRegisterFontDescriptors((CFArrayRef)descs(u), 0, true, ^bool(CFArrayRef e, bool d) { for (NSError *x in (NSArray *)e) printf("    descriptors, scope none: %s %ld\n", x.domain.UTF8String, (long)x.code); printf("    errors %ld done %d\n", CFArrayGetCount(e), d); return true; }); spin(1); scope("descriptors, scope none", u);
}
static void gDirectory(void) {
    NSString *sub = [dir stringByAppendingPathComponent:@"folder"]; [[NSFileManager defaultManager] createDirectoryAtPath:sub withIntermediateDirectories:YES attributes:nil error:NULL];
    NSURL *in = copyOf(andale, @"folder/i.ttf"); NSURL *f = [NSURL fileURLWithPath:sub]; reg(f, 1); scope("the folder", f); scope("a font inside", in); unreg(f, 1);
}
int main(int argc, char **argv) { setvbuf(stdout, NULL, _IONBF, 0); @autoreleasepool {
    struct { const char *n; void (*f)(void); } g[] = {{"notify", gNotify}, {"families", gFamilies}, {"disabled", gDisabled}, {"name-only", gNameOnly}, {"collection", gCollection}, {"scope-none", gNone}, {"directory", gDirectory}};
    for (int i = 0; i < 7; i++) {
        if (argc > 1) { if (strcmp(argv[1], g[i].n) == 0) { dir = [[NSTemporaryDirectory() stringByAppendingPathComponent:[NSString stringWithFormat:@"notify-%d", getpid()]] retain];
            [[NSFileManager defaultManager] createDirectoryAtPath:dir withIntermediateDirectories:YES attributes:nil error:NULL]; g[i].f(); [[NSFileManager defaultManager] removeItemAtPath:dir error:NULL]; } continue; }
        printf("== %s\n", g[i].n); char *a[] = {argv[0], (char *)g[i].n, NULL}; pid_t p; int st = -1; if (posix_spawn(&p, argv[0], NULL, NULL, a, environ) == 0) waitpid(p, &st, 0); printf("== %s status %d\n", g[i].n, st); }
    if (argc == 1) printf("PROBE DONE\n"); } return 0; }
