#import <UIKit/UIKit.h>
#include <dlfcn.h>
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
static void *sym(const char *n) { void *p = dlsym(RTLD_DEFAULT, n); if (!p) { printf("missing %s\n", n); exit(3); } return p; }
int main(int argc, char **argv) { @autoreleasepool {
    setvbuf(stdout, NULL, _IONBF, 0);
    const char *t = argv[1]; printf("-- %s: ", t);
    if (!strcmp(t, "names")) {
        printf("%s | %s\n", (*(__unsafe_unretained NSString **)sym("_UISceneWillBeginSystemSnapshotSequence")).UTF8String, (*(__unsafe_unretained NSString **)sym("_UISceneDidCompleteSystemSnapshotSequence")).UTF8String);
    } else if (!strcmp(t, "screen")) {
        void *p = ((void *(*)(void))sym("_UICreateScreenUIImage"))();
        id o = (__bridge id)p; printf("%s", o ? object_getClassName(o) : "nil");
        if ([o isKindOfClass:UIImage.class]) printf(" size %s scale %g screen %s", NSStringFromCGSize([(UIImage *)o size]).UTF8String, [(UIImage *)o scale], NSStringFromCGRect(UIScreen.mainScreen.bounds).UTF8String);
        if (p) printf(" retain count %ld", (long)CFGetRetainCount(p)); printf("\n");
    } else if (!strcmp(t, "form-none")) {
        CGSize s = ((CGSize(*)(void))sym("_UISheetFormSize"))(); printf("%s\n", NSStringFromCGSize(s).UTF8String);
    } else if (!strncmp(t, "form-", 5)) {
        UITraitCollection *c = !strcmp(t, "form-default") ? [UITraitCollection new] : [UITraitCollection traitCollectionWithPreferredContentSizeCategory:!strcmp(t, "form-large") ? UIContentSizeCategoryLarge : UIContentSizeCategoryAccessibilityExtraExtraExtraLarge];
        CGSize s = ((CGSize(*)(id))sym("_UISheetFormSize"))(c); printf("%s\n", NSStringFromCGSize(s).UTF8String);
    } else if (!strcmp(t, "inset-none")) {
        printf("%g\n", ((double(*)(void))sym("_UISheetMinimumTopInset"))());
    } else if (!strcmp(t, "inset-traits")) {
        printf("%g\n", ((double(*)(id))sym("_UISheetMinimumTopInset"))([UITraitCollection new]));
    } else if (!strcmp(t, "keyboard")) {
        ((void (*)(BOOL))sym("UIKeyboardForceOrderOutAutomaticAnimated"))(NO); printf("returned\n");
    }
} }
