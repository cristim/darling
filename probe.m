#import <AppKit/AppKit.h>
#import <objc/runtime.h>
#include <dlfcn.h>
// By name only: does NSTextView answer the class setter, what does a getter say before and after, do subclasses share the value.
@interface NSObject (Probe)
+ (void) setEnableDrawingAttachmentViews: (BOOL) flag;
@end
@interface MyTextView : NSTextView
@end
@implementation MyTextView
@end
static NSArray *getters;
static void values(const char *when) {
    Class classes[] = { [NSTextView class], [MyTextView class] };
    for (int i = 0; i < 2; i++)
        for (NSString *name in getters) {
            SEL s = NSSelectorFromString(name);
            if ([classes[i] respondsToSelector: s])
                printf("%s: +[%s %s] = %d\n", when, class_getName(classes[i]), [name UTF8String], ((BOOL (*)(id, SEL)) [classes[i] methodForSelector: s])(classes[i], s));
        }
}
int main(int argc, char **argv) {
    @autoreleasepool {
        for (int i = 1; i < argc; i++) printf("load %s: %s\n", argv[i], dlopen(argv[i], RTLD_NOW) ? "ok" : "failed");
        [NSApplication sharedApplication];
        const char *others[] = { "/System/Library/Frameworks/PencilKit.framework/PencilKit", "/System/Library/Frameworks/PaperKit.framework/PaperKit",
            "/System/Library/PrivateFrameworks/DocumentCamera.framework/DocumentCamera" };
        for (int i = 0; i < 3; i++) printf("in the process: %s %d\n", strrchr(others[i], '/') + 1, dlopen(others[i], RTLD_NOW | RTLD_NOLOAD) != NULL);
        SEL set = @selector(setEnableDrawingAttachmentViews:);
        getters = [@[ @"enableDrawingAttachmentViews", @"isEnableDrawingAttachmentViews", @"drawingAttachmentViewsEnabled", @"isDrawingAttachmentViewsEnabled", @"enablesDrawingAttachmentViews" ] retain];
        Class classes[] = { [NSTextView class], [NSText class], [NSView class], [NSTextField class], [NSTextContainer class], [NSLayoutManager class] };
        for (int i = 0; i < 6; i++) printf("%s class=%d instances=%d\n", class_getName(classes[i]), [classes[i] respondsToSelector: set], [classes[i] instancesRespondToSelector: set]);
        for (NSString *name in getters) printf("getter %s: class=%d instances=%d\n", [name UTF8String], [NSTextView respondsToSelector: NSSelectorFromString(name)], [NSTextView instancesRespondToSelector: NSSelectorFromString(name)]);
        if (![NSTextView respondsToSelector: set]) return 0;
        NSMethodSignature *signature = [NSTextView methodSignatureForSelector: set];
        printf("argument type=%s return type=%s\n", [signature getArgumentTypeAtIndex: 2], [signature methodReturnType]);
        values("default");
        BOOL flags[] = { YES, NO, YES };
        for (int i = 0; i < 3; i++) {
            @try { [NSTextView setEnableDrawingAttachmentViews: flags[i]]; printf("NSTextView set %d: fine\n", flags[i]); }
            @catch (NSException *e) { printf("NSTextView set %d: EXCEPTION %s\n", flags[i], [[e name] UTF8String]); }
            values("after");
        }
        [MyTextView setEnableDrawingAttachmentViews: NO]; printf("subclass set 0: fine\n"); values("after subclass");
        NSTextView *view = [[MyTextView alloc] initWithFrame: NSMakeRect(0, 0, 100, 100)];
        [NSTextView setEnableDrawingAttachmentViews: YES]; printf("set 1 with a view alive: fine, needsDisplay=%d\n", [view needsDisplay]); values("after view");
    }
    printf("DONE\n");
    return 0;
}
