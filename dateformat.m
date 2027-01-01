// Does dateFormatFromTemplate: give the patterns we expect? Public Foundation only. Nothing the system returns is
// printed: only whether it equals our guess, its length and flags about its shape. The guesses were made with ICU 78
// on Linux: "ours" with the stripping we propose, "old" with the one that drops the spaces around the day period.
#import <Foundation/Foundation.h>
#include <stdio.h>
#include <unistd.h>

struct guess { const char *locale, *tmplate; NSString *ours, *old, *part; };

static BOOL isLetter(unichar c) { return (c >= 'a' && c <= 'z') || (c >= 'A' && c <= 'Z'); }

// Outside quotes: is a day period letter left, and do two different field letters touch?
static void shape(NSString *pattern, int *dayPeriod, int *touching) {
    BOOL quoted = NO;
    unichar previous = 0;
    *dayPeriod = *touching = 0;
    for (NSUInteger i = 0; i < pattern.length; i++) {
        unichar c = [pattern characterAtIndex:i];
        if (c == '\'') {
            quoted = !quoted;
            previous = 0;
            continue;
        }
        if (quoted || !isLetter(c)) {
            previous = 0;
            continue;
        }
        if (c == 'a' || c == 'b' || c == 'B') *dayPeriod = 1;
        if (previous && previous != c) *touching = 1;
        previous = c;
    }
}

int main(void) {
    setvbuf(stdout, NULL, _IONBF, 0);
    alarm(60);
    @autoreleasepool {
        // A 24 hour template in the fixed locale has one answer, HH:mm.
        NSString *fixed = [NSDateFormatter dateFormatFromTemplate:@"Hmm" options:0
            locale:[NSLocale localeWithLocaleIdentifier:@"en_US_POSIX"]];
        printf("CASE control-en_US_POSIX-Hmm-is-HH:mm = %d\n", [fixed isEqualToString:@"HH:mm"]);

        const struct guess guesses[] = {
    { "en_US", "Jmmz", @"h:mm z", @"h:mmz", @"h:mm z" },
    { "en_US", "Jmm", @"h:mm", @"h:mm", nil },
    { "en_US", "yMdJmm", @"M/d/y, h:mm", @"M/d/y, h:mm", nil },
    { "en_US", "Jmmssz", @"h:mm:ss z", @"h:mm:ssz", nil },
    { "en_US", "EJmm", @"EEE h:mm", @"EEE h:mm", nil },
    { "en_US", "jmmz", @"h:mm\u202fa z", @"h:mm\u202fa z", nil },
    { "en_GB", "Jmmz", @"HH:mm z", @"HH:mm z", nil },
    { "en_GB", "Jmm", @"HH:mm", @"HH:mm", nil },
    { "en_GB", "yMdJmm", @"dd/MM/y, HH:mm", @"dd/MM/y, HH:mm", nil },
    { "en_GB", "Jmmssz", @"HH:mm:ss z", @"HH:mm:ss z", nil },
    { "en_GB", "EJmm", @"EEE HH:mm", @"EEE HH:mm", nil },
    { "en_GB", "jmmz", @"HH:mm z", @"HH:mm z", nil },
    { "de_DE", "Jmmz", @"HH:mm z", @"HH:mm z", nil },
    { "de_DE", "Jmm", @"HH:mm", @"HH:mm", nil },
    { "de_DE", "yMdJmm", @"d.M.y, HH:mm", @"d.M.y, HH:mm", nil },
    { "de_DE", "Jmmssz", @"HH:mm:ss z", @"HH:mm:ss z", nil },
    { "de_DE", "EJmm", @"EEE, HH:mm", @"EEE, HH:mm", nil },
    { "de_DE", "jmmz", @"HH:mm z", @"HH:mm z", nil },
    { "zh_Hans_HK", "Jmmz", @"zh:mm", @"zh:mm", nil },
    { "zh_Hans_HK", "Jmm", @"h:mm", @"h:mm", nil },
    { "zh_Hans_HK", "yMdJmm", @"d/M/y h:mm", @"d/M/yh:mm", @"y h:mm" },
    { "zh_Hans_HK", "Jmmssz", @"z h:mm:ss", @"zh:mm:ss", nil },
    { "zh_Hans_HK", "EJmm", @"EEEh:mm", @"EEEh:mm", nil },
    { "zh_Hans_HK", "jmmz", @"zah:mm", @"zah:mm", nil },
    { "zh_Hant_TW", "Jmmz", @"h:mm [z]", @"h:mm [z]", nil },
    { "zh_Hant_TW", "Jmm", @"h:mm", @"h:mm", nil },
    { "zh_Hant_TW", "yMdJmm", @"y/M/d\u2009h:mm", @"y/M/d\u2009h:mm", nil },
    { "zh_Hant_TW", "Jmmssz", @"h:mm:ss [z]", @"h:mm:ss [z]", nil },
    { "zh_Hant_TW", "EJmm", @"EEEh:mm", @"EEEh:mm", nil },
    { "zh_Hant_TW", "jmmz", @"ah:mm [z]", @"ah:mm [z]", nil },
    { "ko_KR", "Jmmz", @"h:mm z", @"h:mm z", nil },
    { "ko_KR", "Jmm", @"h:mm", @"h:mm", nil },
    { "ko_KR", "yMdJmm", @"y. M. d. h:mm", @"y. M. d.h:mm", nil },
    { "ko_KR", "Jmmssz", @"h\uc2dc m\ubd84 s\ucd08 z", @"h\uc2dc m\ubd84 s\ucd08 z", nil },
    { "ko_KR", "EJmm", @"(EEE) h:mm", @"(EEE)h:mm", nil },
    { "ko_KR", "jmmz", @"a h:mm z", @"a h:mm z", nil },
    { "ja_JP", "Jmmz", @"H:mm z", @"H:mm z", nil },
    { "ja_JP", "Jmm", @"H:mm", @"H:mm", nil },
    { "ja_JP", "yMdJmm", @"y/M/d H:mm", @"y/M/d H:mm", nil },
    { "ja_JP", "Jmmssz", @"H:mm:ss z", @"H:mm:ss z", nil },
    { "ja_JP", "EJmm", @"H:mm (EEE)", @"H:mm (EEE)", nil },
    { "ja_JP", "jmmz", @"H:mm z", @"H:mm z", nil },
    { "ar_EG", "Jmmz", @"h:mm z", @"h:mmz", nil },
    { "ar_EG", "Jmm", @"h:mm", @"h:mm", nil },
    { "ar_EG", "yMdJmm", @"d\u200f/M\u200f/y\u060c h:mm", @"d\u200f/M\u200f/y\u060c h:mm", nil },
    { "ar_EG", "Jmmssz", @"h:mm:ss z", @"h:mm:ssz", nil },
    { "ar_EG", "EJmm", @"EEE h:mm", @"EEE h:mm", nil },
    { "ar_EG", "jmmz", @"h:mm a z", @"h:mm a z", nil },
    { "es_MX", "Jmmz", @"h:mm z", @"h:mmz", nil },
    { "es_MX", "Jmm", @"h:mm", @"h:mm", nil },
    { "es_MX", "yMdJmm", @"d/M/y, h:mm", @"d/M/y, h:mm", nil },
    { "es_MX", "Jmmssz", @"h:mm:ss z", @"h:mm:ssz", nil },
    { "es_MX", "EJmm", @"EEE h:mm", @"EEE h:mm", nil },
    { "es_MX", "jmmz", @"h:mm\u202fa z", @"h:mm\u202fa z", nil },
        };
        for (size_t i = 0; i < sizeof guesses / sizeof guesses[0]; i++) {
            const struct guess *g = &guesses[i];
            NSString *pattern = [NSDateFormatter dateFormatFromTemplate:@(g->tmplate) options:0
                locale:[NSLocale localeWithLocaleIdentifier:@(g->locale)]];
            if (!pattern) {
                printf("CASE %s-%s = nil\n", g->locale, g->tmplate);
                continue;
            }
            int dayPeriod, touching;
            shape(pattern, &dayPeriod, &touching);
            printf("CASE %s-%s = ours=%d old=%d length=%lu dayperiod=%d touching=%d", g->locale, g->tmplate,
                   [pattern isEqualToString:g->ours], [pattern isEqualToString:g->old],
                   (unsigned long)pattern.length, dayPeriod, touching);
            if (g->part) printf(" contains=%s", [pattern containsString:g->part] ? "yes" : "no");
            printf("\n");
        }
    }
    printf("DONE\n");
    return 0;
}
