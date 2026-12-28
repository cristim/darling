#import <AppKit/AppKit.h>
#include <stdio.h>
#define P(...) do { printf(__VA_ARGS__); printf("\n"); } while (0)
#define T(x) @try { x; } @catch (NSException *e) { P("exception line %d %s", __LINE__, e.name.UTF8String); }
static const char *cls(id o) { return o ? NSStringFromClass([o class]).UTF8String : "nil"; }
static void desc(const char *tag, NSPopoverTouchBarItem *i) {
    id v = i.collapsedRepresentation;
    P("%s bar=%d barids=%lu press=%d close=%d label=%ld image=%d custlabel=%ld", tag, i.popoverTouchBar != nil,
      (unsigned long)i.popoverTouchBar.itemIdentifiers.count, i.pressAndHoldTouchBar != nil, i.showsCloseButton,
      i.collapsedRepresentationLabel ? (long)i.collapsedRepresentationLabel.length : -1, i.collapsedRepresentationImage != nil,
      i.customizationLabel ? (long)i.customizationLabel.length : -1);
    P("%s view=%d rep=%d isButton=%d isView=%d", tag, i.view == v, v != nil, [v isKindOfClass:[NSButton class]], [v isKindOfClass:[NSView class]]);
    if ([v isKindOfClass:[NSButton class]]) {
        NSButton *b = v;
        P("%s button titlelen=%lu image=%d titleIsLabel=%d imageIsImage=%d targetItem=%d targetNil=%d actionShow=%d actionNull=%d imagepos=%ld", tag,
          (unsigned long)b.title.length, b.image != nil, [b.title isEqual:i.collapsedRepresentationLabel], b.image == i.collapsedRepresentationImage,
          b.target == i, b.target == nil, b.action == @selector(showPopover:), b.action == NULL, (long)b.imagePosition);
    }
}
int main(void) {
    @autoreleasepool {
        [NSApplication sharedApplication];
        NSImage *img = [[NSImage alloc] initWithSize:NSMakeSize(4, 4)];
        NSPopoverTouchBarItem *i = [[NSPopoverTouchBarItem alloc] initWithIdentifier:@"a"];
        P("classes item=%d respondsCoder=%d", [i isKindOfClass:[NSTouchBarItem class]], [i respondsToSelector:@selector(encodeWithCoder:)]);
        T(desc("fresh", i));
        id first = i.collapsedRepresentation;
        T(P("same rep twice=%d", first == i.collapsedRepresentation));
        T(i.collapsedRepresentationLabel = @"Label"); T(desc("label", i));
        T(i.collapsedRepresentationImage = img); T(desc("image", i));
        P("rep unchanged=%d", first == i.collapsedRepresentation);
        if ([first isKindOfClass:[NSButton class]]) {
            ((NSButton *)first).title = @"Direct!!"; P("label follows button title=%d", [i.collapsedRepresentationLabel isEqual:@"Direct!!"]);
            ((NSButton *)first).image = nil; P("image follows button=%d", i.collapsedRepresentationImage == nil);
        }
        T(i.collapsedRepresentationLabel = nil); T(desc("labelnil", i));
        T(i.collapsedRepresentationImage = nil); T(desc("imagenil", i));
        NSView *custom = [[NSView alloc] initWithFrame:NSZeroRect];
        i.collapsedRepresentationLabel = @"Keep"; i.collapsedRepresentationImage = img;
        T(i.collapsedRepresentation = custom);
        T(P("custom rep=%d view=%d labellen=%ld image=%d", i.collapsedRepresentation == custom, i.view == custom,
            i.collapsedRepresentationLabel ? (long)i.collapsedRepresentationLabel.length : -1, i.collapsedRepresentationImage != nil));
        T(i.collapsedRepresentationLabel = @"After"; P("custom label after set len=%ld", i.collapsedRepresentationLabel ? (long)i.collapsedRepresentationLabel.length : -1));
        T(i.collapsedRepresentationImage = img; P("custom image after set=%d", i.collapsedRepresentationImage == img));
        T(i.collapsedRepresentation = nil; desc("repnil", i));
        P("repnil isFirst=%d", i.collapsedRepresentation == first);
        T(i.customizationLabel = @"C"; P("cust=%d", [i.customizationLabel isEqual:@"C"]));
        T(i.customizationLabel = nil; P("custnil=%ld", i.customizationLabel ? (long)i.customizationLabel.length : -1));
        T(i.showsCloseButton = NO; P("close=%d", i.showsCloseButton));
        NSTouchBar *bar = [[NSTouchBar alloc] init];
        T(i.popoverTouchBar = bar; P("bar=%d", i.popoverTouchBar == bar));
        T(i.pressAndHoldTouchBar = bar; P("press=%d", i.pressAndHoldTouchBar == bar));
        T(i.pressAndHoldTouchBar = nil; P("pressnil=%d", i.pressAndHoldTouchBar == nil));
        T([i showPopover:nil]; [i dismissPopover:nil]; [i dismissPopover:nil]; P("show/dismiss ok"));
        NSPopoverTouchBarItem *j = [[NSPopoverTouchBarItem alloc] initWithIdentifier:@"b"];
        T({
            NSGestureRecognizer *g = [j makeStandardActivatePopoverGestureRecognizer];
            NSGestureRecognizer *h = [j makeStandardActivatePopoverGestureRecognizer];
            P("gesture nonnil=%d press=%d click=%d isPressClass=%d targetItem=%d targetNil=%d actionShow=%d actionNull=%d same=%d attached=%d attachedToRep=%d enabled=%d",
              g != nil, [g isKindOfClass:[NSPressGestureRecognizer class]], [g isKindOfClass:[NSClickGestureRecognizer class]],
              [g class] == [NSPressGestureRecognizer class], g.target == j, g.target == nil, g.action == @selector(showPopover:), g.action == NULL, g == h,
              g.view != nil, g.view == j.collapsedRepresentation, g.enabled);
        });
        T({
            NSPopoverTouchBarItem *k = [[NSPopoverTouchBarItem alloc] initWithIdentifier:@"c"];
            k.collapsedRepresentationLabel = @"Before"; desc("labelfirst", k);
        });
        for (Class c in @[NSTableCellView.class, NSTableRowView.class, NSView.class, NSCell.class, NSTextFieldCell.class, NSCollectionViewItem.class])
            for (NSString *s in @[@"reusableIdentifier", @"_calculateRowHeightUsingTextField:"])
                P("responds %s %s %d", class_getName(c), s.UTF8String, [c respondsToSelector:NSSelectorFromString(s)]);
    }
    return 0;
}
