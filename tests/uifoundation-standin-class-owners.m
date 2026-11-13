// Guest test: NSStringDrawingContext has exactly one defining image when AppKit and the UIFoundation stand-in are
// both loaded. Two images that define one class name leave the by-name winner undefined (objc prints "Class X is
// implemented in both"), so the stand-in must not carry a forwarder of a class AppKit implements. Also prints how many
// class names AppKit and the stand-in share (informational; the objc warning count of the dlopen is the same number).
#import <AppKit/AppKit.h>
#include <dlfcn.h>
#include <objc/runtime.h>
#include <stdio.h>
#include <stdlib.h>
#include <string.h>

static const char *kStandIn = "/System/Library/PrivateFrameworks/UIFoundation.framework/UIFoundation";

static BOOL imageDefines(const char *image, const char *name) {
    unsigned int count = 0;
    const char **names = objc_copyClassNamesForImage(image, &count);
    BOOL found = NO;
    for (unsigned int i = 0; i < count && !found; i++) found = strcmp(names[i], name) == 0;
    free(names);
    return found;
}

int main(void) {
    @autoreleasepool {
        [NSApplication class];
        if (!dlopen(kStandIn, RTLD_NOW)) { printf("FAIL: dlopen of the UIFoundation stand-in: %s\n", dlerror()); return 1; }
        unsigned int imageCount = 0, shared = 0, definers = 0;
        const char **images = objc_copyImageNames(&imageCount);
        for (unsigned int i = 0; i < imageCount; i++) {
            if (imageDefines(images[i], "NSStringDrawingContext")) { definers++; printf("NSStringDrawingContext defined in %s\n", images[i]); }
        }
        const char *appKit = NULL, *standIn = NULL;
        for (unsigned int i = 0; i < imageCount; i++) {
            const char *base = strrchr(images[i], '/') ? strrchr(images[i], '/') + 1 : images[i];
            if (strcmp(base, "AppKit") == 0) appKit = images[i];
            else if (strcmp(base, "UIFoundation") == 0) standIn = images[i];
        }
        if (!appKit || !standIn) { printf("FAIL: AppKit or the stand-in is not a registered image\n"); return 1; }
        unsigned int count = 0;
        const char **names = objc_copyClassNamesForImage(standIn, &count);
        for (unsigned int i = 0; i < count; i++) if (imageDefines(appKit, names[i])) shared++;
        free(names);
        printf("class names defined by both AppKit and the stand-in: %u\n", shared);
        if (definers != 1) { printf("FAIL: NSStringDrawingContext has %u defining images, not 1\n", definers); return 1; }
        free(images);
    }
    printf("PASS: NSStringDrawingContext has one owner\n");
    return 0;
}
