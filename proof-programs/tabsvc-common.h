#import "tabs-common.h"
static NSViewController *vc(NSString *t) {
    NSViewController *v = [[NSViewController alloc] init];
    if (t) [v setTitle:t];
    [v setView:[[NSView alloc] initWithFrame:NSMakeRect(0, 0, 200, 100)]];
    return v;
}
static NSTabViewItem *item(NSString *t) { return [NSTabViewItem tabViewItemWithViewController:vc(t)]; }
// Never touches -tabView or -view. With dvcLite set it does not even call -selectedTabViewItemIndex (which may make the tab view).
static BOOL dvcLite;
static void dvc(const char *tag, NSTabViewController *c) {
    NSMutableArray *it = [NSMutableArray array], *ch = [NSMutableArray array];
    for (NSTabViewItem *i in [c tabViewItems])
        [it addObject:[NSString stringWithFormat:@"{label='%@' identifier=%@ addrId=%d vcTitle=%@ vcParentIsC=%d}", [i label],
            [i identifier] ? [NSString stringWithFormat:@"%@(%@)", [i identifier], NSStringFromClass([[i identifier] class])] : @"nil",
            [[i identifier] isEqual:[NSString stringWithFormat:@"%p", i]], [[i viewController] title] ?: @"nil",
            [[i viewController] parentViewController] == c]];
    for (NSViewController *k in [c childViewControllers]) [ch addObject:[k title] ?: @"(untitled)"];
    OUT("%s style=%ld trans=%lu propagate=%d title=%s selIdx=%ld loaded=%d\n%s   items=%s\n%s   children=%s", tag, (long)[c tabStyle],
        (unsigned long)[c transitionOptions], [c canPropagateSelectedChildViewControllerTitle], S([c title]),
        dvcLite ? -99 : (long)[c selectedTabViewItemIndex], [c isViewLoaded], tag, S([it componentsJoinedByString:@" "]), tag, S([ch componentsJoinedByString:@","]));
}
#define ST(c, label, ...) do { OUT("step: %s", label); TRY(label, __VA_ARGS__); dvc("  ", c); } while (0)
static void tree(NSView *v, int d) {
    NSString *extra = @"";
    if ([v isKindOfClass:[NSSegmentedControl class]]) {
        NSSegmentedControl *s = (NSSegmentedControl *)v;
        NSMutableArray *l = [NSMutableArray array];
        for (NSInteger i = 0; i < [s segmentCount]; i++) [l addObject:[s labelForSegment:i] ?: @"nil"];
        extra = [NSString stringWithFormat:@" segments=%@ selectedSegment=%ld segmentStyle=%ld trackingMode=%ld controlSize=%ld target=%@ action=%s",
            l, (long)[s selectedSegment], (long)[s segmentStyle], (long)[(NSSegmentedCell *)[s cell] trackingMode], (long)[[s cell] controlSize],
            [[s target] class], [s action] ? sel_getName([s action]) : "nil"];
    } else if ([v isKindOfClass:[NSTabView class]]) {
        NSTabView *t = (NSTabView *)v;
        extra = [NSString stringWithFormat:@" tabViewType=%ld tabPosition=%ld borderType=%ld items=%ld selected=%@ delegateClass=%@ contentRect=%@", (long)[t tabViewType],
            (long)[t tabPosition], (long)[t tabViewBorderType], (long)[t numberOfTabViewItems], [[t selectedTabViewItem] label], [[t delegate] class], NSStringFromRect([t contentRect])];
    }
    OUT("%*s%s frame=%s hidden=%d autoresizing=%lu%s", d * 2, "", [NSStringFromClass([v class]) UTF8String],
        [NSStringFromRect([v frame]) UTF8String], [v isHidden], (unsigned long)[v autoresizingMask], [extra UTF8String]);
    for (NSView *s in [v subviews]) tree(s, d + 1);
}
