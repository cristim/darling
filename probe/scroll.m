#import <AppKit/AppKit.h>
#import <objc/runtime.h>
@interface DS : NSObject <NSTableViewDataSource> { @public NSInteger rows; } @end
@implementation DS
- (NSInteger) numberOfRowsInTableView: (NSTableView *) t { return rows; }
- (id) tableView: (NSTableView *) t objectValueForTableColumn: (NSTableColumn *) c row: (NSInteger) r { return @"x"; }
@end
@interface FV : NSView { @public BOOL flip; } @end
@implementation FV - (BOOL) isFlipped { return flip; } @end
#define R(x) printf("%s %g %g %g %g\n", #x, (x).origin.x, (x).origin.y, (x).size.width, (x).size.height)
static void run(NSResponder *r, BOOL end) {
    SEL s = end ? @selector(scrollToEndOfDocument:) : @selector(scrollToBeginningOfDocument:);
    @try { if ([r respondsToSelector: s]) [r performSelector: s withObject: nil]; else printf("no response\n"); }
    @catch (NSException *e) { printf("raised\n"); }
}
static void table(NSWindow *w, BOOL header, int rows, int width, BOOL insets) {
    printf("-- header %d rows %d width %d insets %d\n", header, rows, width, insets);
    NSScrollView *sv = [[NSScrollView alloc] initWithFrame: NSMakeRect(0, 0, 200, 150)];
    sv.hasVerticalScroller = YES; sv.hasHorizontalScroller = YES; sv.scrollerStyle = NSScrollerStyleOverlay;
    if (insets) { sv.automaticallyAdjustsContentInsets = NO; sv.contentInsets = NSEdgeInsetsMake(10, 0, 20, 0); }
    NSTableView *t = [[NSTableView alloc] initWithFrame: NSMakeRect(0, 0, 200, 150)];
    if (@available(macOS 11, *)) t.style = NSTableViewStylePlain;
    t.columnAutoresizingStyle = NSTableViewNoColumnAutoresizing;
    NSTableColumn *c = [[NSTableColumn alloc] initWithIdentifier: @"c"]; c.width = width; [t addTableColumn: c];
    if (!header) t.headerView = nil;
    DS *d = [DS new]; d->rows = rows; t.dataSource = d;
    sv.documentView = t; [w.contentView addSubview: sv]; [t reloadData]; [sv layoutSubtreeIfNeeded];
    if (rows > 6) [t selectRowIndexes: [NSIndexSet indexSetWithIndex: 5] byExtendingSelection: NO];
    R(t.frame); R(sv.contentView.bounds);
    [sv.contentView scrollToPoint: NSMakePoint(width > 200 ? 100 : 0, 300)]; [sv reflectScrolledClipView: sv.contentView];
    R(sv.contentView.bounds);
    printf("table begin\n"); run(t, NO); R(sv.contentView.bounds); printf("sel %ld count %lu\n", (long) t.selectedRow, (unsigned long) t.selectedRowIndexes.count);
    printf("table end\n"); run(t, YES); R(sv.contentView.bounds); printf("sel %ld count %lu\n", (long) t.selectedRow, (unsigned long) t.selectedRowIndexes.count);
    [sv.contentView scrollToPoint: NSMakePoint(width > 200 ? 100 : 0, 300)];
    printf("scrollview begin\n"); run(sv, NO); R(sv.contentView.bounds);
    printf("scrollview end\n"); run(sv, YES); R(sv.contentView.bounds);
    [sv removeFromSuperview];
}
static void plain(NSWindow *w, BOOL flip) {
    printf("-- plain document flipped %d\n", flip);
    NSScrollView *sv = [[NSScrollView alloc] initWithFrame: NSMakeRect(0, 0, 200, 150)];
    FV *v = [[FV alloc] initWithFrame: NSMakeRect(0, 0, 500, 600)]; v->flip = flip;
    sv.documentView = v; [w.contentView addSubview: sv];
    [sv.contentView scrollToPoint: NSMakePoint(100, 200)]; R(sv.contentView.bounds);
    printf("sv begin\n"); run(sv, NO); R(sv.contentView.bounds);
    printf("sv end\n"); run(sv, YES); R(sv.contentView.bounds);
    [sv removeFromSuperview];
}
int main(void) { @autoreleasepool {
    [NSApplication sharedApplication];
    NSWindow *w = [[NSWindow alloc] initWithContentRect: NSMakeRect(0, 0, 320, 240) styleMask: NSWindowStyleMaskTitled backing: NSBackingStoreBuffered defer: NO];
    Class cs[] = {[NSResponder class], [NSView class], [NSControl class], [NSClipView class], [NSScrollView class], [NSTableView class], [NSOutlineView class], [NSTextView class], [NSCollectionView class], [NSWindow class]};
    for (int i = 0; i < 10; i++)
        for (int e = 0; e < 2; e++) {
            SEL s = e ? @selector(scrollToEndOfDocument:) : @selector(scrollToBeginningOfDocument:);
            Class c = cs[i], sup = class_getSuperclass(c);
            printf("%s %s responds %d own %d\n", class_getName(c), e ? "end" : "begin", [c instancesRespondToSelector: s],
                   [c instancesRespondToSelector: s] && !([sup instancesRespondToSelector: s] && class_getMethodImplementation(sup, s) == class_getMethodImplementation(c, s)));
        }
    table(w, NO, 100, 100, NO); table(w, YES, 100, 400, NO); table(w, YES, 2, 100, NO); table(w, NO, 100, 100, YES);
    printf("-- detached table\n"); NSTableView *t = [[NSTableView alloc] initWithFrame: NSMakeRect(0, 0, 100, 100)]; run(t, NO); run(t, YES); R(t.frame);
    plain(w, YES); plain(w, NO);
} return 0; }
