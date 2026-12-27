#import <AppKit/AppKit.h>
#import <objc/runtime.h>
#import <objc/message.h>
#include <stdio.h>
static void state(const char *tag, NSSplitViewItem *i) {
    printf("%s behavior %ld canCollapse %d collapsed %d holding %g min %g max %g autoMax %g fullHeight %d titlebarSep %ld spring %d", tag,
        (long)i.behavior, i.canCollapse, i.isCollapsed, i.holdingPriority, i.minimumThickness, i.maximumThickness,
        i.automaticMaximumThickness, i.allowsFullHeightLayout, (long)i.titlebarSeparatorStyle, i.isSpringLoaded);
    for (NSString *n in @[@"_hasBaseVibrancyEffect", @"hasBaseVibrancyEffect"]) {
        SEL s = NSSelectorFromString(n);
        if ([i respondsToSelector: s]) printf(" %s %d", n.UTF8String, ((BOOL (*)(id, SEL))objc_msgSend)(i, s));
    }
    printf("\n");
}
int main(void) {
    @autoreleasepool {
        [NSApplication sharedApplication];
        Class c = [NSSplitViewItem class];
        for (NSString *n in @[@"_setHasBaseVibrancyEffect:", @"_hasBaseVibrancyEffect", @"hasBaseVibrancyEffect"]) {
            Method m = class_getInstanceMethod(c, NSSelectorFromString(n));
            printf("enc %s: %s\n", n.UTF8String, m ? method_getTypeEncoding(m) : "absent");
        }
        SEL set = NSSelectorFromString(@"_setHasBaseVibrancyEffect:");
        for (int kind = 0; kind < 3; kind++) @try {
            NSViewController *vc = [NSViewController new];
            vc.view = [[NSView alloc] initWithFrame: NSMakeRect(0, 0, 100, 100)];
            NSSplitViewItem *i = kind == 0 ? [NSSplitViewItem splitViewItemWithViewController: vc] : kind == 1 ? [NSSplitViewItem sidebarWithViewController: vc] : [NSSplitViewItem contentListWithViewController: vc];
            state("default", i);
            for (int v = 0; v < 2; v++) { ((void (*)(id, SEL, BOOL))objc_msgSend)(i, set, v); state(v ? "set1" : "set0", i); }
        } @catch (NSException *e) { printf("kind %d exception\n", kind); }
    }
    return 0;
}
