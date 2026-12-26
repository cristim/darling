// What NSTabViewController does with the toolbar of its window in the toolbar style. Public API only.
#import <AppKit/AppKit.h>
#include <stdio.h>
#include <stdlib.h>
static const char *S(id o) { return o ? [[o description] UTF8String] : "nil"; }
static int selectable; static double t0;
@interface C : NSTabViewController @end
@implementation C
- (NSArray *) toolbarDefaultItemIdentifiers: (NSToolbar *) t { NSArray *a = [super toolbarDefaultItemIdentifiers: t]; printf("  [default ids: %lu]\n", (unsigned long) [a count]); return a; }
- (NSArray *) toolbarAllowedItemIdentifiers: (NSToolbar *) t { NSArray *a = [super toolbarAllowedItemIdentifiers: t]; printf("  [allowed ids: %lu]\n", (unsigned long) [a count]); return a; }
- (NSArray *) toolbarSelectableItemIdentifiers: (NSToolbar *) t { NSArray *a = [super toolbarSelectableItemIdentifiers: t]; selectable++; return a; }
- (NSToolbarItem *) toolbar: (NSToolbar *) t itemForItemIdentifier: (NSString *) i willBeInsertedIntoToolbar: (BOOL) f { NSToolbarItem *r = [super toolbar: t itemForItemIdentifier: i willBeInsertedIntoToolbar: f]; printf("  [item for %s insert %d: %s]\n", S(i), f, r ? "item" : "nil"); return r; }
@end
static NSViewController *child(NSString *t, CGFloat w, CGFloat h) { NSViewController *v = [[NSViewController alloc] init]; [v setTitle: t]; [v setView: [[NSView alloc] initWithFrame: NSMakeRect(0, 0, w, h)]]; [v setPreferredContentSize: NSMakeSize(w, h)]; return v; }
static NSImage *picture(void) { NSBitmapImageRep *b = [[NSBitmapImageRep alloc] initWithBitmapDataPlanes: NULL pixelsWide: 16 pixelsHigh: 16 bitsPerSample: 8 samplesPerPixel: 4 hasAlpha: YES isPlanar: NO colorSpaceName: NSDeviceRGBColorSpace bytesPerRow: 0 bitsPerPixel: 0]; NSImage *i = [[NSImage alloc] initWithSize: NSMakeSize(16, 16)]; [i addRepresentation: b]; return i; }
static NSTabViewItem *add(NSTabViewController *c, NSString *t, NSString *ident) { NSTabViewItem *i = [NSTabViewItem tabViewItemWithViewController: child(t, 300, 200)]; if (ident) [i setIdentifier: ident]; [i setImage: picture()]; [i setToolTip: [@"tip " stringByAppendingString: t]]; [c addTabViewItem: i]; return i; }
static NSWindow *win(void) { return [[NSWindow alloc] initWithContentRect: NSMakeRect(100, 100, 400, 300) styleMask: NSWindowStyleMaskTitled | NSWindowStyleMaskResizable backing: NSBackingStoreBuffered defer: YES]; }
static void spin(void) { [[NSRunLoop currentRunLoop] runUntilDate: [NSDate dateWithTimeIntervalSinceNow: 0.2]]; }
static void show(const char *l, NSWindow *w, NSTabViewController *c) {
    printf("[%.1f s, selectable asked %s] ", [NSDate timeIntervalSinceReferenceDate] - t0, selectable ? "yes" : "no"); selectable = 0;
    NSToolbar *t = [w toolbar];
    printf("%s: window title '%s' content %s index %ld", l, S([w title]), [NSStringFromSize([[w contentView] frame].size) UTF8String], c ? (long) [c selectedTabViewItemIndex] : -9L);
    if (!t) { printf(" toolbar nil\n"); return; }
    NSString *id_ = [t identifier]; id d = [t delegate];
    printf(" toolbar delegate %s visible %d mode %ld custom %d autosave %d selected '%s' items %lu ident-class-prefix %s\n", !d ? "nil" : d == (id) c ? "controller" : "other object", [t isVisible], (long) [t displayMode], [t allowsUserCustomization], [t autosavesConfiguration], S([t selectedItemIdentifier]), (unsigned long) [[t items] count], [id_ length] > 24 ? "long" : S(id_));
    for (NSToolbarItem *i in [t items]) {
        NSString *owner = @"other"; for (NSTabViewItem *v in [c tabViewItems]) if ([[v identifier] isEqual: [i itemIdentifier]]) owner = [@"identifier of tab " stringByAppendingString: [v label]];
        printf("   item '%s' id is %s, label '%s' palette '%s' tip '%s' image %s target %s action %s enabled %d tag %ld\n", [owner hasPrefix: @"id"] && [[i itemIdentifier] length] < 12 ? S([i itemIdentifier]) : "(long)", S(owner), S([i label]), S([i paletteLabel]), S([i toolTip]), [i image] ? "yes" : "no", ![i target] ? "nil" : [i target] == (id) c ? "controller" : "other object", [i action] ? "set" : "none", [i isEnabled], (long) [i tag]);
    }
}
static void click(NSWindow *w, NSUInteger n) { NSToolbarItem *i = [[[w toolbar] items] objectAtIndex: n]; if ([i action]) [NSApp sendAction: [i action] to: [i target] from: i]; }
static C *make(void) { C *c = [[C alloc] init]; [c setTabStyle: NSTabViewControllerTabStyleToolbar]; return c; }
#define TRY(label_, ...) do { printf("## %s\n", label_); fflush(stdout); @try { __VA_ARGS__ } @catch (NSException *e) { printf("raised %s: %s\n", S([e name]), S([e reason])); } } while (0)
int main(int argc, char **argv) { @autoreleasepool {
    setvbuf(stdout, NULL, _IOLBF, 0); t0 = [NSDate timeIntervalSinceReferenceDate]; [NSApplication sharedApplication]; [NSApp setActivationPolicy: NSApplicationActivationPolicyAccessory];
    switch (atoi(argv[1])) {
    case 1: TRY("content view controller, clicks, selection", { C *c = make(); add(c, @"A", @"a"); add(c, @"B", @"b"); add(c, @"D", nil); NSWindow *w = win(); [w setTitle: @"T"]; show("before", w, c); [w setContentViewController: c]; show("set", w, c); [w orderFront: nil]; spin(); show("shown", w, c); click(w, 1); spin(); show("clicked 1", w, c); [c setSelectedTabViewItemIndex: 0]; spin(); show("selected 0", w, c); [[w toolbar] setSelectedItemIdentifier: @"b"]; spin(); show("toolbar selected b", w, c); }); break;
    case 2: TRY("changes while shown", { C *c = make(); NSTabViewItem *a = add(c, @"A", @"a"); add(c, @"B", @"b"); NSWindow *w = win(); [w setContentViewController: c]; [w orderFront: nil]; spin(); show("start", w, c); NSToolbar *tb0 = [w toolbar]; add(c, @"E", @"e"); spin(); show("added", w, c); [a setLabel: @"A2"]; [a setImage: nil]; [a setToolTip: @"new"]; spin(); show("label, image, tip changed", w, c); [c removeTabViewItem: a]; spin(); show("removed selected", w, c); printf("same toolbar %d\n", tb0 == [w toolbar]); [c setTabStyle: NSTabViewControllerTabStyleSegmentedControlOnTop]; spin(); show("segmented", w, c); [c setTabStyle: NSTabViewControllerTabStyleToolbar]; spin(); show("toolbar again", w, c); }); break;
    case 3: TRY("own toolbar, style changes, leaving the window", { C *c = make(); add(c, @"A", @"a"); NSWindow *w = win(); NSToolbar *mine = [[NSToolbar alloc] initWithIdentifier: @"mine"]; [w setToolbar: mine]; [w setContentViewController: c]; [w orderFront: nil]; spin(); show("shown", w, c); printf("mine %d\n", [w toolbar] == mine); [c setTabStyle: NSTabViewControllerTabStyleUnspecified]; spin(); show("unspecified", w, c); printf("mine %d\n", [w toolbar] == mine); [c setTabStyle: NSTabViewControllerTabStyleToolbar]; spin(); show("toolbar", w, c); [w setContentViewController: child(@"X", 100, 100)]; spin(); show("content replaced", w, c); [w setToolbar: mine]; [w setContentViewController: c]; [w setToolbar: nil]; spin(); show("program took it away", w, c); add(c, @"B", @"b"); spin(); show("then a tab added", w, c); }); break;
    case 4: TRY("view in a window without content view controller", { C *c = make(); add(c, @"A", @"a"); add(c, @"B", @"b"); NSWindow *w = win(); [w setContentView: [c view]]; show("content view set", w, c); [w orderFront: nil]; spin(); show("shown", w, c); NSWindow *w2 = win(); [[w2 contentView] addSubview: [c view]]; [w2 orderFront: nil]; spin(); show("old window", w, c); show("subview of another", w2, c); [w2 orderOut: nil]; spin(); show("ordered out", w2, c); [[c view] removeFromSuperview]; spin(); show("removed", w2, c); }); break;
    case 5: TRY("child of a plain controller, and no tabs", { C *c = make(); NSViewController *p = child(@"P", 400, 300); [p addChildViewController: c]; [[p view] addSubview: [c view]]; NSWindow *w = win(); [w setContentViewController: p]; [w orderFront: nil]; spin(); show("no tabs", w, c); add(c, @"A", @"a"); spin(); show("one tab", w, c); }); break;
    case 6: TRY("delegate methods without a window; same identifiers", { C *c = make(); add(c, @"A", @"x"); add(c, @"B", @"x"); NSToolbar *t = [[NSToolbar alloc] initWithIdentifier: @"free"]; printf("default %s\n", S([c toolbarDefaultItemIdentifiers: t])); printf("allowed %s\n", S([c toolbarAllowedItemIdentifiers: t])); printf("selectable %s\n", S([c toolbarSelectableItemIdentifiers: t])); NSToolbarItem *i = [c toolbar: t itemForItemIdentifier: @"x" willBeInsertedIntoToolbar: YES]; printf("item %d\n", i != nil); NSWindow *w = win(); [w setContentViewController: c]; [w orderFront: nil]; spin(); show("shown", w, c); }); break;
    case 7: TRY("window size and refused click", { C *c = make(); [c addTabViewItem: [NSTabViewItem tabViewItemWithViewController: child(@"small", 200, 100)]]; [c addTabViewItem: [NSTabViewItem tabViewItemWithViewController: child(@"large", 600, 500)]]; NSWindow *w = [NSWindow windowWithContentViewController: c]; show("made", w, c); [w orderFront: nil]; spin(); show("shown", w, c); click(w, 1); spin(); [[NSRunLoop currentRunLoop] runUntilDate: [NSDate dateWithTimeIntervalSinceNow: 1]]; show("clicked large", w, c); }); break;
    }
} return 0; }
