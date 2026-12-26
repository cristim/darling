// Which width does text wrap at when a size is taken from constraints? Public API only; prints.
// Build: clang -fobjc-arc -framework AppKit probe.m
#import <AppKit/AppKit.h>
#include <stdio.h>

static NSString *const kText = @"a longer text here, long enough to need many lines at a width of thirty points, and then "
                                "some more words so that three hundred points are not enough for it either";

static void spin(double seconds)
{
    NSDate *end = [NSDate dateWithTimeIntervalSinceNow:seconds];
    while ([end timeIntervalSinceNow] > 0) {
        NSEvent *event = [NSApp nextEventMatchingMask:NSEventMaskAny untilDate:end inMode:NSDefaultRunLoopMode dequeue:YES];
        if (event != nil)
            [NSApp sendEvent:event];
    }
}

static NSTextField *makeLabel(NSView *host, BOOL editable, float compression)
{
    NSTextField *label = [[NSTextField alloc] initWithFrame:NSZeroRect];
    [label setEditable:editable];
    [label setBezeled:editable];
    [label setDrawsBackground:editable];
    [label setStringValue:kText];
    [label setTranslatesAutoresizingMaskIntoConstraints:NO];
    if (compression > 0)
        [label setContentCompressionResistancePriority:compression forOrientation:NSLayoutConstraintOrientationHorizontal];
    [host addSubview:label];
    [[[label leadingAnchor] constraintEqualToAnchor:[host leadingAnchor] constant:10] setActive:YES];
    [[[label topAnchor] constraintEqualToAnchor:[host topAnchor] constant:10] setActive:YES];
    [[[label bottomAnchor] constraintLessThanOrEqualToAnchor:[host bottomAnchor] constant:-10] setActive:YES];
    return label;
}

static void report(const char *name, NSView *host, NSTextField *label)
{
    NSSize fitting = [host fittingSize];
    printf("%s: host {%g, %g} label {%g, %g} intrinsic {%g, %g} fitting {%g, %g}\n", name, host.frame.size.width,
           host.frame.size.height, label.frame.size.width, label.frame.size.height, [label intrinsicContentSize].width,
           [label intrinsicContentSize].height, fitting.width, fitting.height);
}

// A view in no window.
static void detached(const char *name, CGFloat width, BOOL editable, BOOL trailing, float compression)
{
    NSView *host = [[NSView alloc] initWithFrame:NSMakeRect(0, 0, width, width > 0 ? 100 : 0)];
    NSTextField *label = makeLabel(host, editable, compression);
    if (trailing)
        [[[label trailingAnchor] constraintLessThanOrEqualToAnchor:[host trailingAnchor] constant:-10] setActive:YES];
    report([[NSString stringWithFormat:@"%s before", name] UTF8String], host, label);
    [host layoutSubtreeIfNeeded];
    report([[NSString stringWithFormat:@"%s after", name] UTF8String], host, label);
}

// A square icon as tall as the label beside it: every line the label gains narrows it again.
static void icon(void)
{
    NSWindow *window = [[NSWindow alloc] initWithContentRect:NSMakeRect(100, 100, 300, 100)
                                                   styleMask:NSWindowStyleMaskTitled backing:NSBackingStoreBuffered defer:NO];
    [window setReleasedWhenClosed:NO];
    NSView *content = [window contentView];
    NSTextField *label = [NSTextField wrappingLabelWithString:kText];
    NSView *square = [[NSView alloc] initWithFrame:NSZeroRect];
    for (NSView *view in @[square, label]) {
        [view setTranslatesAutoresizingMaskIntoConstraints:NO];
        [content addSubview:view];
    }
    [label setContentCompressionResistancePriority:250 forOrientation:NSLayoutConstraintOrientationHorizontal];
    NSDictionary *views = @{@"s": square, @"l": label};
    [content addConstraints:[NSLayoutConstraint constraintsWithVisualFormat:@"H:|-10-[s]-10-[l]-10-|" options:0 metrics:nil views:views]];
    [content addConstraints:[NSLayoutConstraint constraintsWithVisualFormat:@"V:|-10-[l]-(>=10)-|" options:0 metrics:nil views:views]];
    [content addConstraints:[NSLayoutConstraint constraintsWithVisualFormat:@"V:|-10-[s]" options:0 metrics:nil views:views]];
    [[[square heightAnchor] constraintEqualToAnchor:[label heightAnchor]] setActive:YES];
    [[[square widthAnchor] constraintEqualToAnchor:[square heightAnchor]] setActive:YES];
    NSSize before = [content fittingSize];
    [window makeKeyAndOrderFront:nil];
    spin(0.6);
    printf("icon: fitting before {%g, %g} content {%g, %g} icon %g label {%g, %g} fitting {%g, %g}\n", before.width,
           before.height, content.frame.size.width, content.frame.size.height, square.frame.size.width,
           label.frame.size.width, label.frame.size.height, [content fittingSize].width, [content fittingSize].height);
    [window close];
}

int main(void)
{
    @autoreleasepool {
        [NSApplication sharedApplication];
        [NSApp setActivationPolicy:NSApplicationActivationPolicyRegular];
        [NSApp finishLaunching];
        for (int i = 0; i < 2; i++) {
            CGFloat width = i == 0 ? 0 : 300;
            detached(i == 0 ? "zero free" : "300 free", width, NO, NO, 0);
            detached(i == 0 ? "zero bounded" : "300 bounded", width, NO, YES, 0);
            detached(i == 0 ? "zero bounded-low" : "300 bounded-low", width, NO, YES, 250);
            detached(i == 0 ? "zero editable" : "300 editable", width, YES, YES, 0);
            detached(i == 0 ? "zero editable-low" : "300 editable-low", width, YES, YES, 250);
        }
        icon();
    }
    return 0;
}
