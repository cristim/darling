#import <AppKit/AppKit.h>
@interface NSFont (P) + (NSFont *) _lightSystemFontOfSize: (CGFloat) s; @end
static double weightOf(NSFont *f) {
    NSDictionary *t = [[f fontDescriptor] objectForKey: NSFontTraitsAttribute];
    if (!t) t = [(NSDictionary *) CTFontCopyTraits((CTFontRef) f) autorelease];
    return [[t objectForKey: NSFontWeightTrait] doubleValue];
}
int main(void) { @autoreleasepool {
    printf("responds %d\n", [NSFont respondsToSelector: @selector(_lightSystemFontOfSize:)]);
    NSMethodSignature *m = [NSFont methodSignatureForSelector: @selector(_lightSystemFontOfSize:)];
    printf("args %lu ret_is_obj %d arg_is_double %d\n", (unsigned long) [m numberOfArguments] - 2,
           !strcmp([m methodReturnType], "@"), !strcmp([m getArgumentTypeAtIndex: 2], "d"));
    double sizes[] = {0, -1, 9, 13, 24.5, 96};
    for (int i = 0; i < 6; i++) {
        CGFloat s = sizes[i];
        @try {
            NSFont *f = [NSFont _lightSystemFontOfSize: s];
            NSFont *l = [NSFont systemFontOfSize: s weight: NSFontWeightLight];
            NSFont *t = [NSFont systemFontOfSize: s weight: NSFontWeightThin];
            NSFont *r = [NSFont systemFontOfSize: s];
            printf("size %g got %g weight %g lightWeight %g eqLight %d samePtr %d nameLight %d eqThin %d eqRegular %d\n", s,
                   f.pointSize, weightOf(f), weightOf(l), [f isEqual: l], f == l, [f.fontName isEqual: l.fontName], [f isEqual: t], [f isEqual: r]);
        } @catch (NSException *e) { printf("size %g raised %d\n", s, 1); }
    }
} return 0; }
