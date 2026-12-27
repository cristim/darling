#!/bin/bash
sw_vers
cat > t.m <<'END_T'
#import <Foundation/Foundation.h>
// Shared by the macOS probe and the host build: UTF-16 unit cases, 0 units included.
typedef struct { int hn, nn; unsigned short h[6], n[6]; } Case;
#define E1 'e', 0x301
static const Case FIND[] = {
 {3,2,{'a','b','c'},{'c',0}}, {3,2,{'a','b',0},{0,0}}, {2,2,{'a','b'},{'b',0}}, {3,1,{'a','b','c'},{0}},
 {3,1,{'a','b',0},{0}}, {3,2,{'a','b',0},{'b',0}}, {3,2,{'a',0,'b'},{0,'b'}}, {3,2,{'a',0,'b'},{'a',0}},
 {4,2,{'a','b','c',0},{'c',0}}, {5,2,{'a','b',0,'c','d'},{0,'c'}}, {1,2,{'a'},{'a',0}}, {3,3,{'x',E1},{E1,0}},
 {1,2,{0xe9},{0xe9,0}}, {2,3,{'a',0},{'a',0,0}}, {2,3,{'a','b'},{'a','b',0}}, {2,1,{0,0},{0}},
 {3,1,{0,'a','b'},{0}}, {4,2,{'a','b','c','d'},{'D',0}}, {2,2,{E1},{0xe9,0}},
};
static const Case COMPARE[] = {
 {2,3,{'a','b'},{'a','b',0}}, {3,2,{'a','b',0},{'a','b'}}, {1,2,{'c'},{'c',0}}, {2,1,{'c',0},{'c'}},
 {2,2,{E1},{'e',0}}, {2,2,{'e',0},{E1}}, {1,2,{0xe9},{0xe9,0}}, {3,3,{'a',0,'b'},{'a',0,'c'}},
 {3,3,{'a',0,'c'},{'a',0,'b'}}, {2,2,{'a',0},{'a',0}}, {1,0,{0},{0}}, {0,1,{0},{0}},
 {3,3,{'a',0,'b'},{'A',0,'C'}}, {3,3,{'a',0,'b'},{'A',0,'B'}}, {4,4,{0xe9,0,'a'},{0xe9,0,'b'}},
 {4,3,{'a',0,E1},{'a',0,0xe9}}, {3,2,{'a',0,'b'},{'a',0}}, {2,3,{'a',0},{'a',0,'b'}},
};
static const int FOPT[] = {0, 1, 4, 8, 12, 2, 128}, COPT[] = {0, 1, 16, 17, 64, 128, 512};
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
END_T
clang -framework Foundation -o t t.m 2>cc.txt || { grep -E '^t.m:[0-9]+:[0-9]+: error:' cc.txt | head; exit 1; }
./t | grep -E '^PASS'; echo "== end"
