#import <AppKit/AppKit.h>
#include <math.h>
static NSMenu *make(void) {
    NSMenu *m = [[NSMenu alloc] initWithTitle: @"t"];
    [m addItemWithTitle: @"Item" action: NULL keyEquivalent: @""];
    return m;
}
static void show(const char *what, NSMenu *m) { NSSize s = m.size; printf("%s: min=%g size=%g x %g\n", what, m.minimumWidth, s.width, s.height); }
@interface Obs : NSObject @end
@implementation Obs
- (void) observeValueForKeyPath: (NSString *) k ofObject: (id) o change: (NSDictionary *) c context: (void *) x { printf("KVO %s\n", k.UTF8String); }
@end
int main(void) {
    setvbuf(stdout, NULL, _IONBF, 0);
    @autoreleasepool {
        [NSApplication sharedApplication];
        show("default", make());
        double v[] = { 300, 300.5, 10, 0, -5, 100000, INFINITY, NAN };
        for (int i = 0; i < 8; i++) {
            NSMenu *m = make(); m.minimumWidth = v[i];
            char b[64]; snprintf(b, sizeof b, "set %g", v[i]);
            printf("%s: min=%g\n", b, m.minimumWidth);
            if (i < 6) show(b, m);
        }
        NSMenu *m = make(); m.minimumWidth = 300; show("300 first", m); m.minimumWidth = 0; show("back to 0", m);
        m.minimumWidth = 250; NSMenu *c = [m copy]; show("copy of 250", c);
        NSMenu *e = [[NSMenu alloc] initWithTitle: @""]; show("empty", e); e.minimumWidth = 200; show("empty 200", e);
        NSMenu *k = make(); [k addItemWithTitle: @"Copy" action: NULL keyEquivalent: @"c"]; show("with key", k); k.minimumWidth = 200; show("with key 200", k);
        NSMenu *p = make(), *s = make(); [p itemAtIndex: 0].submenu = s; p.minimumWidth = 200; show("parent 200", p); show("submenu", s);
        NSData *d = [NSKeyedArchiver archivedDataWithRootObject: m requiringSecureCoding: NO error: NULL];
        printf("archived %d\n", d != nil);
        NSKeyedUnarchiver *u = [[NSKeyedUnarchiver alloc] initForReadingFromData: d error: NULL]; u.requiresSecureCoding = NO;
        NSMenu *r = [u decodeObjectForKey: NSKeyedArchiveRootObjectKey]; if (r) show("unarchived 250", r);
        NSDictionary *pl = [NSPropertyListSerialization propertyListWithData: d options: 0 format: NULL error: NULL];
        for (id o in pl[@"$objects"]) if ([o isKindOfClass: [NSDictionary class]] && o[@"NSMenuItems"]) {
            for (NSString *key in [[o allKeys] sortedArrayUsingSelector: @selector(compare:)]) printf("key %s\n", key.UTF8String);
            printf("NSMinimumWidth-like values: %s\n", [[[o description] stringByReplacingOccurrencesOfString: @"\n" withString: @" "] UTF8String]);
        }
        Obs *ob = [Obs new]; NSMenu *o = make(); [o addObserver: ob forKeyPath: @"minimumWidth" options: 0 context: NULL]; o.minimumWidth = 80; o.minimumWidth = 80; [o removeObserver: ob forKeyPath: @"minimumWidth"];
        NSPopUpButton *b = [[NSPopUpButton alloc] initWithFrame: NSMakeRect(0, 0, 100, 25) pullsDown: NO]; [b addItemWithTitle: @"A"]; printf("popup menu min=%g\n", b.menu.minimumWidth);
        printf("DONE\n");
    }
    return 0;
}
