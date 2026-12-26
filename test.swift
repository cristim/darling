#import <UIKit/UIKit.h>
#include <dlfcn.h>
#include <stdio.h>
#include <string.h>
#include <objc/message.h>
#include <objc/runtime.h>
int main(int argc, char **argv) { @autoreleasepool {
    setvbuf(stdout, NULL, _IONBF, 0);
    dlopen("/System/iOSSupport/System/Library/PrivateFrameworks/ShareSheet.framework/ShareSheet", RTLD_NOW);
    if (!strcmp(argv[1], "strings")) {
        const char *n[] = {"UIActivityTypeSaveToNotes", "UIActivityTypeCreateReminder", "UIActivityTypeCloudSharing", "UIActivityTypeSaveToFiles", "UIActivityTypeUserDefaults",
            "UIAccessibilityTokenLowPitch", "UIAccessibilityTokenAnnouncementPriority", "UIFlowLayoutCommonRowHorizontalAlignmentKey", "UIFlowLayoutLastRowHorizontalAlignmentKey", "UIFlowLayoutRowVerticalAlignmentKey"};
        for (int i = 0; i < 10; i++) { void **p = dlsym(RTLD_DEFAULT, n[i]); id o = p ? (__bridge id)*p : nil; printf("%s %s\n", n[i], !p ? "absent" : o ? [o description].UTF8String : "nil"); }
    } else if (!strcmp(argv[1], "numbers")) {
        const char *n[] = {"UICollectionLayoutSectionOrthogonalScrollingDecelerationRateAutomatic", "UICollectionLayoutSectionOrthogonalScrollingDecelerationRateNormal", "UICollectionLayoutSectionOrthogonalScrollingDecelerationRateFast"};
        for (int i = 0; i < 3; i++) { double *p = dlsym(RTLD_DEFAULT, n[i]); if (p) printf("%s %.17g\n", n[i], *p); else printf("%s absent\n", n[i]); }
    } else {
        SEL s = NSSelectorFromString(@"_catalystAccentColor"); Class c = UIColor.class;
        printf("responds %d type %s\n", [c respondsToSelector:s], method_getTypeEncoding(class_getClassMethod(c, s)) ?: "-");
        for (int k = 1; k < 3; k++) { UITraitCollection *t = [UITraitCollection traitCollectionWithUserInterfaceStyle:k];
            for (int j = 0; j < 4; j++) { UIColor *o = j == 0 ? ((id(*)(id, SEL))objc_msgSend)(c, s) : j == 1 ? UIColor.tintColor : j == 2 ? UIColor.systemBlueColor : UIColor.linkColor;
                CGFloat r = -1, g = -1, b = -1, a = -1; [[o resolvedColorWithTraitCollection:t] getRed:&r green:&g blue:&b alpha:&a];
                printf("style %d %s %.4f %.4f %.4f %.4f class %s\n", k, j == 0 ? "accent" : j == 1 ? "tint" : j == 2 ? "systemBlue" : "link", r, g, b, a, object_getClassName(o)); } }
    }
} }
