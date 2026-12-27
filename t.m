#import <AppKit/AppKit.h>
#include <stdio.h>
static void show(const char *what, NSTextView *v) {
    NSSize c = [[v textContainer] containerSize], f = [v frame].size;
    NSRect u = [[v layoutManager] usedRectForTextContainer: [v textContainer]];
    printf("%s: container %g x %g view %g x %g used %g x %g tracks %d %d resizable %d %d\n", what, c.width, c.height, f.width, f.height, u.size.width, u.size.height,
        [[v textContainer] widthTracksTextView], [[v textContainer] heightTracksTextView], [v isHorizontallyResizable], [v isVerticallyResizable]);
}
int main(void) { @autoreleasepool {
    [NSApplication sharedApplication];
    NSString *text = @"WWWWWWWWWW WWWWWWWWWW WWWWWWWWWW WWWWWWWWWW WWWWWWWWWW\nW\nW\nW\nW\nW\nW\nW\nW\nW\nW";
    for (int bits = 0; bits < 16; bits++) {
        NSTextView *v = [[[NSTextView alloc] initWithFrame: NSMakeRect(0, 0, 200, 100)] autorelease];
        [v layoutManager];
        NSTextContainer *c = [v textContainer];
        [c setWidthTracksTextView: (bits & 1) != 0]; [c setHeightTracksTextView: (bits & 2) != 0];
        [v setHorizontallyResizable: (bits & 4) != 0]; [v setVerticallyResizable: (bits & 8) != 0];
        [v setMaxSize: NSMakeSize(1e6, 1e6)];
        show("start", v);
        [c setContainerSize: NSMakeSize(300, 150)]; show(" size set", v);
        [v setString: text]; [v sizeToFit]; show(" text", v);
        [v setFrameSize: NSMakeSize(250, 120)]; show(" resized", v);
        [v setTextContainerInset: NSMakeSize(10, 7)]; show(" inset", v);
        [v setFrame: NSMakeRect(0, 0, 260, 130)]; show(" frame", v);
    }
} return 0; }
