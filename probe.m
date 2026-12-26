// Does a window grow to the wrapped height of a label, and which width does it wrap at? Public API only.
// Build: clang -fobjc-arc -framework AppKit probe.m
#import <AppKit/AppKit.h>
#include <stdio.h>

static void spin(double seconds)
{
    NSDate *end = [NSDate dateWithTimeIntervalSinceNow:seconds];
    while ([end timeIntervalSinceNow] > 0) {
        NSEvent *event = [NSApp nextEventMatchingMask:NSEventMaskAny untilDate:end inMode:NSDefaultRunLoopMode dequeue:YES];
        if (event != nil)
            [NSApp sendEvent:event];
    }
}

static void report(const char *name, const char *when, NSWindow *window, NSTextField *label)
{
    NSSize content = [[window contentView] bounds].size, intrinsic = [label intrinsicContentSize];
    printf("%s %s: content {%g, %g} frame {%g, %g} intrinsic {%g, %g} fitting {%g, %g}\n", name, when, content.width,
           content.height, label.frame.size.width, label.frame.size.height, intrinsic.width, intrinsic.height,
           [[window contentView] fittingSize].width, [[window contentView] fittingSize].height);
}

// width 0: none; trailing: the label must end inside the content view; compression 0: the default.
static void run(const char *name, CGFloat width, BOOL trailing, float compression)
{
    NSWindow *window = [[NSWindow alloc] initWithContentRect:NSMakeRect(100, 100, 300, 100)
                                                   styleMask:NSWindowStyleMaskTitled | NSWindowStyleMaskResizable
                                                     backing:NSBackingStoreBuffered defer:NO];
    [window setReleasedWhenClosed:NO];
    NSTextField *label = [[NSTextField alloc] initWithFrame:NSZeroRect];
    [label setEditable:NO];
    [label setBezeled:NO];
    [label setDrawsBackground:NO];
    [label setTranslatesAutoresizingMaskIntoConstraints:NO];
    if (compression > 0)
        [label setContentCompressionResistancePriority:compression forOrientation:NSLayoutConstraintOrientationHorizontal];
    NSView *content = [window contentView];
    [content addSubview:label];
    [[[label leadingAnchor] constraintEqualToAnchor:[content leadingAnchor] constant:10] setActive:YES];
    [[[label topAnchor] constraintEqualToAnchor:[content topAnchor] constant:10] setActive:YES];
    [[[label bottomAnchor] constraintLessThanOrEqualToAnchor:[content bottomAnchor] constant:-10] setActive:YES];
    if (trailing)
        [[[label trailingAnchor] constraintLessThanOrEqualToAnchor:[content trailingAnchor] constant:-10] setActive:YES];
    if (width > 0)
        [[[label widthAnchor] constraintEqualToConstant:width] setActive:YES];
    [window makeKeyAndOrderFront:nil];
    spin(0.3);
    report(name, "empty", window, label);
    [label setStringValue:@"a longer text here, long enough to need many lines at a width of thirty points"];
    printf("%s set: fitting {%g, %g}\n", name, [content fittingSize].width, [content fittingSize].height);
    spin(0.5);
    report(name, "text", window, label);
    [window close];
}

int main(void)
{
    @autoreleasepool {
        [NSApplication sharedApplication];
        [NSApp setActivationPolicy:NSApplicationActivationPolicyRegular];
        [NSApp finishLaunching];
        run("free", 0, NO, 0);
        run("width30", 30, NO, 0);
        run("bounded", 0, YES, 0);
        run("bounded-low", 0, YES, 250);
    }
    return 0;
}
