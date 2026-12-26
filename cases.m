// clang -fno-objc-arc
#import <AppKit/AppKit.h>
#include <stdio.h>
@interface C : NSTabViewController { @public int refuse; } @end
@implementation C
- (BOOL) tabView: (NSTabView *) tv shouldSelectTabViewItem: (NSTabViewItem *) i { return refuse ? NO : [super tabView: tv shouldSelectTabViewItem: i]; }
@end
@interface O : NSObject { @public id who; } @end
@implementation O
- (void) observeValueForKeyPath: (NSString *) k ofObject: (id) o change: (NSDictionary *) ch context: (void *) x {
    printf("  kvo %s: index %ld items %lu tabs %lu title %s\n", [k UTF8String], (long) [o selectedTabViewItemIndex], (unsigned long) [[o tabViewItems] count], (unsigned long) [[o tabView] numberOfTabViewItems], [[o title] UTF8String]);
}
@end
static NSViewController *child(NSString *t) { NSViewController *v = [[NSViewController alloc] init]; [v setTitle: t]; [v setView: [[NSView alloc] initWithFrame: NSMakeRect(0, 0, 100, 50)]]; return v; }
static void add(NSTabViewController *c, NSString *t) { [c addTabViewItem: [NSTabViewItem tabViewItemWithViewController: child(t)]]; }
static void show(const char *w, NSTabViewController *c) {
    printf("%s: index %ld items %lu tabs %lu children %lu selected %s superview %s frame %s\n", w, (long) [c selectedTabViewItemIndex], (unsigned long) [[c tabViewItems] count], (unsigned long) [[c tabView] numberOfTabViewItems], (unsigned long) [[c childViewControllers] count], [[[[c tabView] selectedTabViewItem] label] UTF8String],
        [c isViewLoaded] ? ([c tabView] == [c view] ? "is the view" : [[c tabView] superview] == [c view] ? "the view" : [[c tabView] isDescendantOf: [c view]] ? "nested" : "outside") : "unloaded", [NSStringFromRect([[c tabView] frame]) UTF8String]);
}
#define TRY(label_, ...) do { printf("## %s\n", label_); @autoreleasepool { @try { __VA_ARGS__ } @catch (NSException *e) { printf("raised %s: %s\n", [[e name] UTF8String], [[e reason] UTF8String]); } } } while (0)
int main(int argc, char **argv) {
    setvbuf(stdout, NULL, _IONBF, 0);
    int only = argc > 1 ? atoi(argv[1]) : 0;
    [NSApplication sharedApplication];
    switch (only) {
    case 1: TRY("the view is the tab view", C *c = [[C alloc] init]; [c setView: [c tabView]]; show("set", c); add(c, @"A"); add(c, @"B"); [[c view] layoutSubtreeIfNeeded]; show("added", c); printf("subviews %lu\n", (unsigned long) [[[c view] subviews] count]); [c setTabStyle: NSTabViewControllerTabStyleSegmentedControlOnBottom]; [c setSelectedTabViewItemIndex: 1]; show("style and selection", c);); break;
    case 2: TRY("the tab view is nested", C *c = [[C alloc] init]; NSView *v = [[NSView alloc] initWithFrame: NSMakeRect(0, 0, 400, 300)]; NSView *in = [[NSView alloc] initWithFrame: NSMakeRect(10, 10, 200, 200)]; [v addSubview: in]; [[c tabView] setFrame: NSMakeRect(5, 5, 100, 100)]; [in addSubview: [c tabView]]; [c setView: v]; show("set", c); add(c, @"A"); add(c, @"B"); [v layoutSubtreeIfNeeded]; show("added", c); printf("view subviews %s\n", [[[v subviews] description] UTF8String]);); break;
    case 3: TRY("refuse, remove the selected tab", C *c = [[C alloc] init]; [c view]; add(c, @"A"); add(c, @"B"); add(c, @"D"); show("start", c); O *o = [[O alloc] init]; [c addObserver: o forKeyPath: @"selectedTabViewItemIndex" options: 0 context: NULL]; c->refuse = 1; [c removeTabViewItem: [[c tabViewItems] objectAtIndex: 0]]; show("removed", c); [c setTabStyle: NSTabViewControllerTabStyleSegmentedControlOnBottom]; show("style", c); c->refuse = 0; [c setSelectedTabViewItemIndex: 1]; show("selected 1", c);); break;
    case 4: TRY("observe removals", C *c = [[C alloc] init]; [c view]; add(c, @"A"); add(c, @"B"); add(c, @"D"); O *o = [[O alloc] init]; [c addObserver: o forKeyPath: @"selectedTabViewItemIndex" options: 0 context: NULL]; [c addObserver: o forKeyPath: @"title" options: 0 context: NULL]; printf("remove first, selected\n"); [c removeTabViewItem: [[c tabViewItems] objectAtIndex: 0]]; show("now", c); [c setSelectedTabViewItemIndex: 1]; printf("remove first, not selected\n"); [c removeTabViewItem: [[c tabViewItems] objectAtIndex: 0]]; show("now", c); printf("insert before\n"); [c insertTabViewItem: [NSTabViewItem tabViewItemWithViewController: child(@"E")] atIndex: 0]; show("now", c); printf("remove all\n"); [c removeTabViewItem: [[c tabViewItems] objectAtIndex: 1]]; [c removeTabViewItem: [[c tabViewItems] objectAtIndex: 0]]; show("now", c);); break;
    case 5: TRY("change an item's view controller", C *c = [[C alloc] init]; [c view]; add(c, @"A"); add(c, @"B"); NSTabViewItem *i = [[c tabViewItems] objectAtIndex: 0]; [i setViewController: child(@"X")]; show("changed", c); printf("child 0 %s\n", [[[[c childViewControllers] objectAtIndex: 0] title] UTF8String]); [c removeTabViewItem: i]; show("removed", c);); break;
    case 6: TRY("archive", C *c = [[C alloc] init]; [c setTabStyle: NSTabViewControllerTabStyleSegmentedControlOnBottom]; NSError *e = nil; NSData *d = [NSKeyedArchiver archivedDataWithRootObject: c requiringSecureCoding: NO error: &e]; printf("data %d %s\n", d != nil, [[e localizedDescription] UTF8String]); NSKeyedUnarchiver *u = [[NSKeyedUnarchiver alloc] initForReadingFromData: d error: &e]; [u setRequiresSecureCoding: NO]; C *r = [u decodeObjectForKey: NSKeyedArchiveRootObjectKey]; printf("style %ld options %lu\n", (long) [r tabStyle], (unsigned long) [r transitionOptions]); show("decoded", r); add(r, @"A"); add(r, @"B"); show("added", r); [r view]; [r setSelectedTabViewItemIndex: 1]; [r removeTabViewItem: [[r tabViewItems] objectAtIndex: 0]]; show("removed", r);); break;
    }
    return 0;
}
