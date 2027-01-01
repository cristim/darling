// FBO-6: results of one call of +[NSLocale scriptCodeFromLanguage:], a private selector that Font Book sends.
// Prints "equal" (the result matches our own guess), a returned code of 4 letters, or only its length and kind.
#import <Foundation/Foundation.h>
#include <ctype.h>
#include <stdio.h>

static void probe(const char *label, NSString *input, NSString *guess) {
    SEL sel = NSSelectorFromString(@"scriptCodeFromLanguage:");
    id got = [NSLocale performSelector:sel withObject:input];
    printf("%s guess=%s ", label, guess ? [guess UTF8String] : "nil");
    if (got == nil) {
        printf("%s\n", guess == nil ? "equal" : "returned=nil");
    } else if (![got isKindOfClass:[NSString class]]) {
        printf("class=not-a-string\n");
    } else if (guess != nil && [got isEqualToString:guess]) {
        printf("equal\n");
    } else {
        NSUInteger n = [got length];
        int letters = n == 4;
        for (NSUInteger i = 0; letters && i < n; i++) {
            unichar c = [got characterAtIndex:i];
            letters = c < 128 && isalpha(c);
        }
        if (letters) {
            printf("returned=%s\n", [got UTF8String]);
        } else {
            printf("length=%lu class=string\n", (unsigned long)n);
        }
    }
}

int main(int argc, char **argv) {
    setvbuf(stdout, NULL, _IONBF, 0);
    @autoreleasepool {
        BOOL responds = [NSLocale respondsToSelector:NSSelectorFromString(@"scriptCodeFromLanguage:")];
        printf("responds=%d\n", responds);
        if (!responds) {
            return 0;
        }
        if (argc > 1) {
            probe("input=nil", nil, nil);
            return 0;
        }
        struct { const char *input; const char *guess; } cases[] = {
            {"en", "Latn"}, {"en-US", "Latn"}, {"ru", "Cyrl"}, {"ar", "Arab"}, {"he", "Hebr"},
            {"iw", "Hebr"}, {"ja", "Jpan"}, {"ko", "Kore"}, {"zh", "Hans"}, {"zh-TW", "Hant"}, {"zh_CN", "Hans"},
            {"zh-Hans", "Hans"}, {"zh-Hant-CN", "Hant"}, {"sr", "Cyrl"}, {"sr-Latn", "Latn"},
            {"sr_Latn_RS", "Latn"}, {"en@calendar=buddhist", "Latn"}, {"uz-Cyrl", "Cyrl"}, {"English", NULL},
            {"", NULL}, {"und", NULL}, {"qqq", NULL}, {"@@@", NULL},
        };
        for (size_t i = 0; i < sizeof(cases) / sizeof(cases[0]); i++) {
            char label[64];
            snprintf(label, sizeof(label), "input=\"%s\"", cases[i].input);
            probe(label, [NSString stringWithUTF8String:cases[i].input],
                  cases[i].guess ? [NSString stringWithUTF8String:cases[i].guess] : nil);
        }
    }
    return 0;
}
