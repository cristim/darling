#import <Foundation/Foundation.h>
#include "cases.h"
static CFStringRef mk(const unsigned short *u, int n, int wide) {
    return wide ? CFStringCreateWithCharactersNoCopy(NULL, u, n, kCFAllocatorNull) : CFStringCreateWithCharacters(NULL, u, n);
}
int main(void) { @autoreleasepool {
    for (int w = 0; w < 2; w++) {
        for (int i = 0; i < (int)(sizeof FIND / sizeof *FIND); i++) {
            const Case *c = &FIND[i];
            NSString *h = (NSString *)mk(c->h, c->hn, w), *n = (NSString *)mk(c->n, c->nn, w);
            printf("PASS F %d %d", w, i);
            for (int o = 0; o < 7; o++) { NSRange r = [h rangeOfString:n options:FOPT[o]]; printf(" %ld,%ld", r.location == NSNotFound ? -1L : (long)r.location, (long)r.length); }
            CFRange r; if (!CFStringFindWithOptions((CFStringRef)h, (CFStringRef)n, CFRangeMake(0, c->hn), 0, &r)) r = CFRangeMake(-1, 0);
            printf(" cf0 %ld,%ld\n", (long)r.location, (long)r.length);
        }
        for (int i = 0; i < (int)(sizeof COMPARE / sizeof *COMPARE); i++) {
            const Case *c = &COMPARE[i];
            CFStringRef h = mk(c->h, c->hn, w), n = mk(c->n, c->nn, w);
            printf("PASS C %d %d", w, i);
            for (int o = 0; o < 7; o++) printf(" %ld", (long)CFStringCompareWithOptions(h, n, CFRangeMake(0, c->hn), COPT[o]));
            printf("\n");
        }
    }
} return 0; }
