#!/bin/bash
sw_vers
cat > p.m <<'END_M'
#import <AppKit/AppKit.h>
#include <stdio.h>
static NSMutableString *Log;
static NSString *al(NSString *s) {
    if (!s) return @"nil";
    if ([s isEqualToString:NSToolbarSpaceItemIdentifier]) return @"SP";
    if ([s isEqualToString:NSToolbarFlexibleSpaceItemIdentifier]) return @"FX";
    if ([s isEqualToString:NSToolbarSidebarTrackingSeparatorItemIdentifier]) return @"SB";
    return s;
}
static NSString *join(NSArray *a) { if (!a) return @"nil"; NSMutableArray *r = [NSMutableArray array]; for (NSString *s in a) [r addObject:al(s)]; return [NSString stringWithFormat:@"[%@]", [r componentsJoinedByString:@","]]; }
@interface Multi : NSToolbarItem @end
@implementation Multi - (BOOL)allowsDuplicatesInToolbar { return YES; } @end
@interface D : NSObject <NSToolbarDelegate> @end
@implementation D
- (NSArray *)toolbarDefaultItemIdentifiers:(NSToolbar *)t { [Log appendString:@"default "]; return @[@"a", @"b", @"c"]; }
- (NSArray *)toolbarAllowedItemIdentifiers:(NSToolbar *)t { [Log appendString:@"allowed "]; return @[@"a", @"b", @"c", @"d", @"e", @"m", NSToolbarSpaceItemIdentifier, NSToolbarFlexibleSpaceItemIdentifier]; }
- (NSToolbarItem *)toolbar:(NSToolbar *)t itemForItemIdentifier:(NSString *)i willBeInsertedIntoToolbar:(BOOL)f {
    [Log appendFormat:@"ask(%@,%d,n=%lu) ", al(i), f, (unsigned long)t.items.count];
    if ([i isEqualToString:@"zz"]) return nil;
    NSToolbarItem *it = [[([i isEqualToString:@"m"] ? [Multi class] : [NSToolbarItem class]) alloc] initWithItemIdentifier:i];
    it.label = i; return it;
}
@end
@interface K : NSObject @end
@implementation K
- (void)observeValueForKeyPath:(NSString *)k ofObject:(NSToolbar *)t change:(NSDictionary *)c context:(void *)x {
    [Log appendFormat:@"kvo(%@,kind=%@,prior=%d,n=%lu) ", k, c[NSKeyValueChangeKindKey], [c[NSKeyValueChangeNotificationIsPriorKey] boolValue], (unsigned long)t.items.count];
}
@end
static D *del; static int seq;
static void state(NSToolbar *t, NSArray *old) {
    NSArray *now = [t.items copy];
    NSMutableArray *k = [NSMutableArray array];
    for (id it in now) { NSUInteger i = old ? [old indexOfObjectIdenticalTo:it] : NSNotFound; [k addObject:i == NSNotFound ? @"new" : [NSString stringWithFormat:@"%lu", (unsigned long)i]]; }
    NSMutableArray *ids = [NSMutableArray array]; for (NSToolbarItem *i in now) [ids addObject:i.itemIdentifier];
    printf("ids=%s items=%s from=%s", join([t valueForKey:@"itemIdentifiers"]).UTF8String, join(ids).UTF8String, [k componentsJoinedByString:@","].UTF8String);
    int distinct = 1; for (NSUInteger i = 0; i < now.count; i++) if ([now indexOfObjectIdenticalTo:now[i]] != i) distinct = 0;
    printf(" distinct=%d", distinct);
}
static NSToolbar *mk(NSWindow **w, BOOL win) {
    NSToolbar *t = [[NSToolbar alloc] initWithIdentifier:[NSString stringWithFormat:@"probe-%d-%d", getpid(), seq++]];
    t.delegate = del;
    for (NSString *n in @[NSToolbarWillAddItemNotification, NSToolbarDidRemoveItemNotification])
        [NSNotificationCenter.defaultCenter addObserverForName:n object:t queue:nil usingBlock:^(NSNotification *x) {
            NSToolbarItem *it = x.userInfo[NSToolbarItemKey];
            [Log appendFormat:@"%s(%@,idx=%@,keys=%lu,n=%lu) ", [x.name isEqualToString:NSToolbarWillAddItemNotification] ? "will" : "did", al(it.itemIdentifier), x.userInfo[NSToolbarNewIndexKey] ?: @"-", (unsigned long)x.userInfo.count, (unsigned long)[x.object items].count];
        }];
    if (win) { *w = [[NSWindow alloc] initWithContentRect:NSMakeRect(0,0,900,300) styleMask:NSWindowStyleMaskTitled backing:NSBackingStoreBuffered defer:NO]; (*w).releasedWhenClosed = NO; (*w).toolbar = t; }
    return t;
}
static void set(NSString *tag, NSToolbar *t, NSArray *ids) {
    NSArray *old = [t.items copy]; [Log setString:@""];
    printf("R %s set=%s ", tag.UTF8String, join(ids).UTF8String);
    @try { [t setValue:ids forKey:@"itemIdentifiers"]; } @catch (NSException *e) { printf("RAISED %s ", e.name.UTF8String); }
    state(t, old); printf(" calls: %s\n", Log.UTF8String); fflush(stdout);
}
int main(void) { @autoreleasepool {
    [NSApplication sharedApplication]; del = [D new]; Log = [NSMutableString new];
    NSString *SP = NSToolbarSpaceItemIdentifier, *FX = NSToolbarFlexibleSpaceItemIdentifier, *SB = NSToolbarSidebarTrackingSeparatorItemIdentifier;
    NSArray *cases = @[ @[@"same", @[@"a",@"b",@"c"]], @[@"move", @[@"c",@"a",@"b"]], @[@"reverse", @[@"c",@"b",@"a"]], @[@"add", @[@"a",@"d",@"b",@"c"]], @[@"remove", @[@"a",@"c"]],
        @[@"mixed", @[@"c",@"d",@"a"]], @[@"replace", @[@"d",@"e"]], @[@"unknown", @[@"a",@"zz",@"d"]], @[@"notallowed", @[@"a",@"x",@"b"]], @[@"dup", @[@"a",@"a",@"b"]], @[@"dupnew", @[@"d",@"d"]],
        @[@"multi", @[@"m",@"a",@"m"]], @[@"std", @[SP,@"a",FX,SP,SB,@"b"]], @[@"empty", @[]], @[@"nil", NSNull.null] ];
    for (int win = 0; win < 2; win++) {
        for (NSArray *c in cases) { @autoreleasepool {
            NSWindow *w = nil; NSToolbar *t = mk(&w, win);
            if (!win) set([NSString stringWithFormat:@"w%d.%@.init", win, c[0]], t, @[@"a",@"b",@"c"]);
            else { printf("R w1.%s.init ", [c[0] UTF8String]); state(t, nil); printf(" calls: %s\n", Log.UTF8String); }
            NSArray *v = c[1] == NSNull.null ? nil : c[1];
            set([NSString stringWithFormat:@"w%d.%@", win, c[0]], t, v);
            if ([c[0] isEqual:@"multi"]) { set(@"multi2", t, @[@"a",@"m",@"m",@"m"]); set(@"multi3", t, @[@"m",@"a"]); }
            if ([c[0] isEqual:@"std"]) { set(@"std.same", t, v); set(@"std.move", t, @[@"a",SB,SP,FX,@"b"]); }
            if ([c[0] isEqual:@"remove"]) set(@"readd", t, @[@"a",@"b",@"c"]);
            w.toolbar = nil;
        } }
    }
    for (NSArray *v in @[ @[@"b",@"d"], @[], @[@"a",@"b",@"c"] ]) { @autoreleasepool {
        NSWindow *w = nil; NSToolbar *t = mk(&w, NO);
        [Log setString:@""]; printf("R late.before "); state(t, nil); printf(" calls: %s\n", Log.UTF8String);
        set(@"late.set", t, v);
        NSArray *old = [t.items copy]; [Log setString:@""];
        w = [[NSWindow alloc] initWithContentRect:NSMakeRect(0,0,900,300) styleMask:NSWindowStyleMaskTitled backing:NSBackingStoreBuffered defer:NO]; w.toolbar = t;
        printf("R late.attach "); state(t, old); printf(" calls: %s\n", Log.UTF8String);
    } }
    for (int win = 0; win < 2; win++) { @autoreleasepool {
        NSWindow *w = nil; NSToolbar *t = mk(&w, win); if (!win) set(@"kvo.init", t, @[@"a",@"b",@"c"]);
        K *k = [K new];
        for (NSString *key in @[@"items", @"itemIdentifiers"]) [t addObserver:k forKeyPath:key options:NSKeyValueObservingOptionPrior context:NULL];
        set(@"kvo.mixed", t, @[@"c",@"d",@"a"]); set(@"kvo.same", t, @[@"c",@"d",@"a"]); set(@"kvo.empty", t, @[]);
        [Log setString:@""]; [t insertItemWithItemIdentifier:@"a" atIndex:0]; printf("R kvo.insert calls: %s\n", Log.UTF8String);
        [Log setString:@""]; [t removeItemAtIndex:0]; printf("R kvo.removeAt calls: %s\n", Log.UTF8String);
        for (NSString *key in @[@"items", @"itemIdentifiers"]) [t removeObserver:k forKeyPath:key];
    } }
    for (int auc = 0; auc < 2; auc++) for (int as = 0; as < 2; as++) { @autoreleasepool {
        NSWindow *w = nil; NSToolbar *t = mk(&w, YES); t.allowsUserCustomization = auc; t.autosavesConfiguration = as;
        NSUserDefaults *u = NSUserDefaults.standardUserDefaults;
        NSString *app = NSProcessInfo.processInfo.processName;
        NSUInteger before = [u persistentDomainForName:app].count;
        set([NSString stringWithFormat:@"auto.c%d.s%d", auc, as], t, @[@"c",@"a"]);
        NSDictionary *dom = [u persistentDomainForName:app];
        int saved = 0; for (NSString *key in dom) if ([key containsString:t.identifier]) { id ids = [dom[key] isKindOfClass:NSDictionary.class] ? dom[key][@"TB Item Identifiers"] : nil; saved = 1; printf("R auto.saved ids=%s\n", join(ids).UTF8String); }
        printf("R auto.c%d.s%d newkeys=%ld saved=%d\n", auc, as, (long)dom.count - (long)before, saved);
    } }
    printf("R done\n");
} return 0; }
END_M
clang -fobjc-arc -framework AppKit p.m -o p 2> err || { echo NOCOMPILE; grep -E '^p\.m:[0-9]+:[0-9]+: error:' err | cut -c1-200; exit 0; }
./p > out 2>/dev/null; echo "RC $?"; grep '^R ' out
