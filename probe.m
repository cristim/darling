#import <AppKit/AppKit.h>
#include <stdio.h>

static void probeOne(const char *label, NSFontDescriptor *base, NSString *sysFam,
                     NSFontDescriptor *defRes, NSFontDescriptorSystemDesign design) {
    NSFontDescriptor *res = [base fontDescriptorWithDesign:design];
    if (res == nil) {
        printf("%s: nil=1\n", label);
        return;
    }
    NSString *fam = [res objectForKey:NSFontFamilyAttribute];
    NSFont *f = [NSFont fontWithDescriptor:res size:[res pointSize]];
    NSFontDescriptor *back = [res fontDescriptorWithDesign:NSFontDescriptorSystemDesignDefault];
    NSString *backFam = [back objectForKey:NSFontFamilyAttribute];
    int plainNil = -1;
    if (fam != nil && ![fam isEqualToString:sysFam]) {
        NSFontDescriptor *plain = [NSFontDescriptor fontDescriptorWithFontAttributes:@{NSFontFamilyAttribute: fam}];
        plainNil = ([plain fontDescriptorWithDesign:design] == nil) ? 1 : 0;
    }
    printf("%s: nil=0 eqBase=%d eqDef=%d sameFam=%d famNil=%d nameNil=%d sameSize=%d fontSameFam=%d backSameFam=%d plainNil=%d\n",
           label,
           [res isEqual:base] ? 1 : 0,
           (defRes && [res isEqual:defRes]) ? 1 : 0,
           (fam && [fam isEqualToString:sysFam]) ? 1 : 0,
           fam == nil ? 1 : 0,
           [res objectForKey:NSFontNameAttribute] == nil ? 1 : 0,
           [res pointSize] == [base pointSize] ? 1 : 0,
           (fam && [[f familyName] isEqualToString:fam]) ? 1 : 0,
           (backFam && [backFam isEqualToString:sysFam]) ? 1 : 0,
           plainNil);
}

int main(void) {
    @autoreleasepool {
        NSFont *sf = [NSFont systemFontOfSize:13];
        NSFontDescriptor *sys = [sf fontDescriptor];
        NSString *sysFam = [sf familyName];
        NSFontDescriptor *defRes = [sys fontDescriptorWithDesign:NSFontDescriptorSystemDesignDefault];
        probeOne("sys_default", sys, sysFam, defRes, NSFontDescriptorSystemDesignDefault);
        probeOne("sys_serif", sys, sysFam, defRes, NSFontDescriptorSystemDesignSerif);
        probeOne("sys_mono", sys, sysFam, defRes, NSFontDescriptorSystemDesignMonospaced);
        probeOne("sys_rounded", sys, sysFam, defRes, NSFontDescriptorSystemDesignRounded);
        probeOne("sys_bogus", sys, sysFam, defRes, @"NSCTFontUIFontDesignBogus");
        NSFont *helv = [NSFont fontWithName:@"Helvetica" size:13];
        if (helv != nil) {
            NSFontDescriptor *hd = [helv fontDescriptor];
            probeOne("helv_default", hd, sysFam, defRes, NSFontDescriptorSystemDesignDefault);
            probeOne("helv_serif", hd, sysFam, defRes, NSFontDescriptorSystemDesignSerif);
            probeOne("helv_rounded", hd, sysFam, defRes, NSFontDescriptorSystemDesignRounded);
            probeOne("helv_bogus", hd, sysFam, defRes, @"NSCTFontUIFontDesignBogus");
        }
        printf("DONE\n");
    }
    return 0;
}
