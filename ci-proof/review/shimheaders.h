#include <assert.h>
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include <strings.h>
typedef long CFIndex; typedef int Boolean; typedef const char *CFStringRef;
typedef struct { const char *v[32]; CFIndex n; } *CFArrayRef;
struct _CFURLRequest { Boolean _mutable; CFArrayRef _keys, _values; };
typedef struct _CFURLRequest *CFURLRequestRef, *CFMutableURLRequestRef;
#define kCFNotFound (-1L)
#define kCFCompareCaseInsensitive 1
#define kCFCompareEqualTo 0
#define kCFAllocatorDefault 0
#define CFSTR(s) s
static CFIndex CFArrayGetCount(CFArrayRef a) { return a->n; }
static const char *CFArrayGetValueAtIndex(CFArrayRef a, CFIndex i) { assert(i >= 0 && i < a->n); return a->v[i]; }
static void CFArrayRemoveValueAtIndex(CFArrayRef a, CFIndex i) { assert(i >= 0 && i < a->n); memmove(a->v + i, a->v + i + 1, (a->n - i - 1) * sizeof *a->v); a->n--; }
static void CFArraySetValueAtIndex(CFArrayRef a, CFIndex i, const char *s) { assert(i >= 0 && i < a->n); a->v[i] = strdup(s); }
static void CFArrayAppendValue(CFArrayRef a, const char *s) { if (!s) { puts("FAIL: NULL appended"); exit(2); } a->v[a->n++] = s; }
static CFIndex CFArrayGetFirstIndexOfValueIn(CFArrayRef a, const char *s) { for (CFIndex i = 0; i < a->n; i++) if (!strcmp(a->v[i], s)) return i; return kCFNotFound; }
/* the base code calls this with a CFRange */
#define CFRangeMake(a, b) 0
#define CFArrayGetFirstIndexOfValue(a, range, s) CFArrayGetFirstIndexOfValueIn(a, s)
static int CFStringCompare(const char *a, const char *b, int flags) { return (flags ? strcasecmp(a, b) : strcmp(a, b)) != 0; }
static CFStringRef CFStringCreateWithFormat(const void *a, const void *o, const char *f, const char *x, const char *y)
{
    assert(!strcmp(f, "%@; %@") || !strcmp(f, "%@,%@"));
    char *r = malloc(strlen(x) + strlen(y) + 3);
    sprintf(r, "%s%s%s", x, strcmp(f, "%@,%@") ? "; " : ",", y);
    return r;
}
static void CFRelease(CFStringRef s) {}
