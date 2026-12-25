// Prints what the CoreMedia of macOS does with tags, tag collections and tagged buffer groups.
// All CoreMedia names are looked up at run time with declarations of our own; no CoreMedia header is used.
#include <CoreFoundation/CoreFoundation.h>
#include <CoreVideo/CVPixelBuffer.h>
#include <dlfcn.h>
#include <math.h>
#include <stdio.h>
#include <stdlib.h>
#include <string.h>

typedef struct { uint32_t a, b; uint64_t v; } Tag; // members in memory order
typedef CFTypeRef Col, Group;
static void *lib;
static void *sym(const char *n) { void *p = dlsym(lib, n); if (!p) { printf("no symbol %s\n", n); exit(3); } return p; }
#define F(ret, name, ...) ((ret (*)(__VA_ARGS__)) sym(#name))
static void cc(uint32_t x) { char s[5] = {x >> 24, x >> 16, x >> 8, x, 0}; for (int i = 0; i < 4; i++) if (s[i] < 32 || s[i] > 126) { printf("%u", x); return; } printf("'%s'", s); }
static void show(const char *n, Tag t) { printf("%s: ", n); cc(t.a); printf(" type "); cc(t.b); printf(" value 0x%llx\n", (unsigned long long) t.v); }
static void str(const char *n, CFTypeRef o) { char b[4000] = "(null)"; if (o) { CFStringRef d = CFGetTypeID(o) == CFStringGetTypeID() ? CFRetain(o) : CFCopyDescription(o); CFStringGetCString(d, b, sizeof b, kCFStringEncodingUTF8); CFRelease(d); } printf("%s: %s\n", n, b); }
static Tag con(const char *n) { return *(Tag *) sym(n); }
static Tag mkI(uint32_t c, int64_t v) { return F(Tag, CMTagMakeWithSInt64Value, uint32_t, int64_t)(c, v); }
static Tag mkD(uint32_t c, double v) { return F(Tag, CMTagMakeWithFloat64Value, uint32_t, double)(c, v); }
static Tag mkO(uint32_t c, uint32_t v) { return F(Tag, CMTagMakeWithOSTypeValue, uint32_t, uint32_t)(c, v); }
static Tag mkF(uint32_t c, uint64_t v) { return F(Tag, CMTagMakeWithFlagsValue, uint32_t, uint64_t)(c, v); }
static Col make(const Tag *t, long n) { Col c = NULL; int r = F(int, CMTagCollectionCreate, CFAllocatorRef, const Tag *, long, Col *)(NULL, t, n, &c); if (r) printf("create: %d\n", r); return c; }
static void tags(const char *n, Col c) {
	if (!c) { printf("%s: NULL\n", n); return; }
	Tag t[32]; long k = -1; int r = F(int, CMTagCollectionGetTags, Col, Tag *, long, long *)(c, t, 32, &k);
	printf("%s: rc %d count %ld:", n, r, k); for (long i = 0; i < k && i < 32; i++) { printf(" "); cc(t[i].a); printf("=%llx", (unsigned long long) t[i].v); } printf("\n");
}
static CVPixelBufferRef pb(int w, OSType f) { CVPixelBufferRef p = NULL; CVPixelBufferCreate(NULL, w, 4, f, NULL, &p); return p; }
static CFArrayRef arr(const void **v, long n) { return CFArrayCreate(NULL, v, n, &kCFTypeArrayCallBacks); }

static void constants(void) {
	const char *n[] = {"Invalid", "MediaTypeVideo", "MediaTypeAudio", "MediaTypeMetadata", "MediaSubTypeMebx", "PackingTypeNone", "PackingTypeSideBySide", "PackingTypeOverUnder", "ProjectionTypeRectangular", "ProjectionTypeEquirectangular", "ProjectionTypeHalfEquirectangular", "ProjectionTypeFisheye", "ProjectionTypeParametricImmersive", "StereoInterpretationOrderReversed", "StereoLeftAndRightEye", "StereoLeftEye", "StereoRightEye", "StereoNone"};
	for (unsigned i = 0; i < sizeof n / sizeof *n; i++) { char s[80]; snprintf(s, sizeof s, "kCMTag%s", n[i]); Tag *t = dlsym(lib, s); if (t) show(s, *t); else printf("%s: not exported\n", s); }
	const char *k[] = {"kCVImageBufferHorizontalDisparityAdjustmentKey", "kCVImageBufferDisplayMaskRectangleStereoLeftKey", "kCVImageBufferDisplayMaskRectangleStereoRightKey", "kCMTagCategoryKey", "kCMTagDataTypeKey", "kCMTagValueKey", "kCMTagCollectionTagsArrayKey"};
	for (unsigned i = 0; i < sizeof k / sizeof *k; i++) { CFStringRef *s = dlsym(RTLD_DEFAULT, k[i]); str(k[i], s ? *s : NULL); }
}
static void tag(void) {
	Tag m[] = {mkI('abcd', -5), mkD('abcd', 1.5), mkO('abcd', 'wxyz'), mkF('abcd', 6), mkI('abce', 1), con("kCMTagInvalid"), {'abcd', 1, 7}, {'abcd', 4, 7}, {'abcd', 99, 7}};
	for (int i = 0; i < 9; i++) {
		char s[40]; snprintf(s, sizeof s, "tag %d", i); show(s, m[i]);
		printf(" datatype %u has %d%d%d%d\n", F(uint32_t, CMTagGetValueDataType, Tag)(m[i]), F(unsigned char, CMTagHasSInt64Value, Tag)(m[i]), F(unsigned char, CMTagHasFloat64Value, Tag)(m[i]), F(unsigned char, CMTagHasOSTypeValue, Tag)(m[i]), F(unsigned char, CMTagHasFlagsValue, Tag)(m[i]));
		printf(" hash %lx\n", F(unsigned long, CMTagHash, Tag)(m[i]));
		CFTypeRef d = F(CFTypeRef, CMTagCopyDescription, CFAllocatorRef, Tag)(NULL, m[i]); str(" description", d);
		d = F(CFTypeRef, CMTagCopyAsDictionary, Tag, CFAllocatorRef)(m[i], NULL); str(" dictionary", d);
		if (d) show(" back", F(Tag, CMTagMakeFromDictionary, CFDictionaryRef)((CFDictionaryRef) d));
	}
}
static void compare(void) {
	Tag m[] = {mkI('abcd', -5), mkI('abcd', 3), mkD('abcd', -2.5), mkD('abcd', 1.5), mkD('abcd', NAN), mkO('abcd', 3), mkF('abcd', 3), mkI('abce', -9), mkI(1, 3), con("kCMTagInvalid")};
	for (int i = 0; i < 10; i++) { printf("row %d:", i); for (int j = 0; j < 10; j++) printf(" %ld/%d", F(long, CMTagCompare, Tag, Tag)(m[i], m[j]), F(unsigned char, CMTagEqualToTag, Tag, Tag)(m[i], m[j])); printf("\n"); }
	Tag z = mkD('abcd', 0.0), nz = mkD('abcd', -0.0); printf("0 and -0: %ld/%d\n", F(long, CMTagCompare, Tag, Tag)(z, nz), F(unsigned char, CMTagEqualToTag, Tag, Tag)(z, nz));
}
static void wrong_i(void) { printf("SInt64 of OSType: %lld\n", F(long long, CMTagGetSInt64Value, Tag)(mkO('abcd', 7))); printf("SInt64 of flags: %lld\n", F(long long, CMTagGetSInt64Value, Tag)(mkF('abcd', 7))); }
static void wrong_d(void) { printf("Float64 of SInt64: %g\n", F(double, CMTagGetFloat64Value, Tag)(mkI('abcd', 7))); }
static void wrong_o(void) { printf("OSType of SInt64: %u\n", F(uint32_t, CMTagGetOSTypeValue, Tag)(mkI('abcd', 7))); }
static void wrong_f(void) { printf("flags of SInt64: %llu\n", F(unsigned long long, CMTagGetFlagsValue, Tag)(mkI('abcd', 7))); }
static void categories(void) {
	const char *c[] = {"mdia", "msub", "trak", "chnl", "vlay", "vlid", "chid", "tkid", "pixf", "pixl", "pack", "proj", "eyes", "eyei", "view", "strv", "layr", "medt", "meds"};
	for (unsigned i = 0; i < sizeof c / sizeof *c; i++) { uint32_t x = (uint32_t) c[i][0] << 24 | c[i][1] << 16 | c[i][2] << 8 | c[i][3]; str(c[i], F(CFTypeRef, CMTagCopyDescription, CFAllocatorRef, Tag)(NULL, mkI(x, 1))); str(" as OSType", F(CFTypeRef, CMTagCopyDescription, CFAllocatorRef, Tag)(NULL, mkO(x, 'rect'))); }
	const char *p[] = {"rect", "equi", "hequ", "fish", "prim", "none", "side", "over"};
	for (int i = 0; i < 8; i++) { uint32_t x = (uint32_t) p[i][0] << 24 | p[i][1] << 16 | p[i][2] << 8 | p[i][3]; str(p[i], F(CFTypeRef, CMTagCopyDescription, CFAllocatorRef, Tag)(NULL, mkO(con(i < 5 ? "kCMTagProjectionTypeRectangular" : "kCMTagPackingTypeNone").a, x))); }
	for (int i = 0; i < 4; i++) str("interpretation", F(CFTypeRef, CMTagCopyDescription, CFAllocatorRef, Tag)(NULL, mkF(con("kCMTagStereoInterpretationOrderReversed").a, i)));
}
static void collection(void) {
	Tag v = con("kCMTagMediaTypeVideo"), l = con("kCMTagStereoLeftEye"), r = con("kCMTagStereoRightEye"), i3 = mkI('abcd', 3), i1 = mkI('abcd', 1), in = con("kCMTagInvalid");
	Tag a[] = {v, r, l, v, i3, i1}; Col c = make(a, 6); tags("create with a duplicate", c); str("description", c); str("copy description", F(CFTypeRef, CMTagCollectionCopyDescription, CFAllocatorRef, Col)(NULL, c));
	Tag b[] = {i1, v}; Col d = make(b, 2); tags("two", d); Col e = NULL;
	F(int, CMTagCollectionCreateUnion, Col, Col, Col *)(d, c, &e); tags("union", e); F(int, CMTagCollectionCreateIntersection, Col, Col, Col *)(c, d, &e); tags("intersection", e);
	F(int, CMTagCollectionCreateDifference, Col, Col, Col *)(c, d, &e); tags("difference", e); F(int, CMTagCollectionCreateExclusiveOr, Col, Col, Col *)(c, d, &e); tags("exclusive or", e);
	Col z = make(NULL, 0); tags("empty", z); printf("contains empty %d, equal copies %d\n", F(unsigned char, CMTagCollectionContainsTagsOfCollection, Col, Col)(c, z), CFEqual(d, make((Tag[]) {v, i1}, 2)));
	Tag t[6]; long n = -1; printf("tags in a small buffer: %d", F(int, CMTagCollectionGetTags, Col, Tag *, long, long *)(c, t, 2, &n)); printf(" count %ld\n", n);
	n = -1; printf("category not there: %d", F(int, CMTagCollectionGetTagsWithCategory, Col, uint32_t, Tag *, long, long *)(c, 'zzzz', t, 6, &n)); printf(" count %ld\n", n);
	n = -1; printf("category, small buffer: %d", F(int, CMTagCollectionGetTagsWithCategory, Col, uint32_t, Tag *, long, long *)(c, 'abcd', t, 1, &n)); printf(" count %ld\n", n);
	Col x = NULL; printf("with an invalid tag: %d", F(int, CMTagCollectionCreate, CFAllocatorRef, const Tag *, long, Col *)(NULL, &in, 1, &x)); printf(" %s\n", x ? "made" : "NULL"); tags("", x);
	x = NULL; printf("negative count: %d\n", F(int, CMTagCollectionCreate, CFAllocatorRef, const Tag *, long, Col *)(NULL, a, -1, &x));
	x = NULL; printf("NULL tags, count 2: %d\n", F(int, CMTagCollectionCreate, CFAllocatorRef, const Tag *, long, Col *)(NULL, NULL, 2, &x));
}
static void null_out(void) { Tag v = con("kCMTagMediaTypeVideo"); printf("NULL result pointer: %d\n", F(int, CMTagCollectionCreate, CFAllocatorRef, const Tag *, long, Col *)(NULL, &v, 1, NULL)); }
static void null_union(void) { Col e = NULL; printf("union with NULL: %d\n", F(int, CMTagCollectionCreateUnion, Col, Col, Col *)(make(NULL, 0), NULL, &e)); }
static void null_count(void) { printf("count of NULL: %ld\n", F(long, CMTagCollectionGetCount, Col)(NULL)); }
static void change(void) {
	Tag v = con("kCMTagMediaTypeVideo"), i1 = mkI('abcd', 1), i2 = mkI('abcd', 2), in = con("kCMTagInvalid"); Col m = NULL;
	printf("mutable, capacity 1: %d\n", F(int, CMTagCollectionCreateMutable, CFAllocatorRef, long, Col *)(NULL, 1, &m));
	for (int k = 0; k < 3; k++) printf("add: %d\n", F(int, CMTagCollectionAddTag, Col, Tag)(m, k == 0 ? i2 : k == 1 ? v : i1)); tags("after", m);
	printf("add again: %d\n", F(int, CMTagCollectionAddTag, Col, Tag)(m, v)); printf("add invalid: %d\n", F(int, CMTagCollectionAddTag, Col, Tag)(m, in)); tags("after", m);
	printf("remove: %d\n", F(int, CMTagCollectionRemoveTag, Col, Tag)(m, v)); printf("remove again: %d\n", F(int, CMTagCollectionRemoveTag, Col, Tag)(m, v));
	printf("remove a category: %d\n", F(int, CMTagCollectionRemoveAllTagsOfCategory, Col, uint32_t)(m, 'abcd')); printf("again: %d\n", F(int, CMTagCollectionRemoveAllTagsOfCategory, Col, uint32_t)(m, 'abcd')); tags("after", m);
	printf("remove all: %d\n", F(int, CMTagCollectionRemoveAllTags, Col)(m)); printf("negative capacity: %d\n", F(int, CMTagCollectionCreateMutable, CFAllocatorRef, long, Col *)(NULL, -1, &m));
}
static void change_fixed(void) { Tag v = con("kCMTagMediaTypeVideo"); Col c = make(NULL, 0); printf("add to an immutable one: %d\n", F(int, CMTagCollectionAddTag, Col, Tag)(c, v)); tags("after", c); }
static unsigned char never(Tag t, void *x) { return 0; }
static void until(void) { Tag v = con("kCMTagMediaTypeVideo"); show("until, no match", F(Tag, CMTagCollectionApplyUntil, Col, void *, void *)(make(&v, 1), never, NULL)); }
static void data(void) {
	Tag a[] = {con("kCMTagMediaTypeVideo"), mkI('abcd', 3), mkD('abce', 1.5)}; Col c = make(a, 3), e = NULL; CFDataRef d = F(CFDataRef, CMTagCollectionCopyAsData, Col, CFAllocatorRef)(c, NULL);
	if (d) { printf("data %ld:", CFDataGetLength(d)); for (long i = 0; i < CFDataGetLength(d); i++) printf(" %02x", CFDataGetBytePtr(d)[i]); printf("\n"); printf("back %d\n", F(int, CMTagCollectionCreateFromData, CFDataRef, CFAllocatorRef, Col *)(d, NULL, &e)); tags("", e); }
	d = F(CFDataRef, CMTagCollectionCopyAsData, Col, CFAllocatorRef)(make(NULL, 0), NULL); if (d) { printf("empty data %ld:", CFDataGetLength(d)); for (long i = 0; i < CFDataGetLength(d); i++) printf(" %02x", CFDataGetBytePtr(d)[i]); printf("\n"); }
	e = NULL; printf("wrong data: %d\n", F(int, CMTagCollectionCreateFromData, CFDataRef, CFAllocatorRef, Col *)(CFDataCreate(NULL, (const UInt8 *) "0123456789abcdefghijklmnopqrstuv", 32), NULL, &e)); printf("no data: %d\n", F(int, CMTagCollectionCreateFromData, CFDataRef, CFAllocatorRef, Col *)(CFDataCreate(NULL, NULL, 0), NULL, &e));
	CFDictionaryRef k = F(CFDictionaryRef, CMTagCollectionCopyAsDictionary, Col, CFAllocatorRef)(c, NULL); str("dictionary", k); printf("back %d\n", F(int, CMTagCollectionCreateFromDictionary, CFDictionaryRef, CFAllocatorRef, Col *)(k, NULL, &e)); tags("", e);
	CFDictionaryRef none = CFDictionaryCreate(NULL, NULL, NULL, 0, &kCFTypeDictionaryKeyCallBacks, &kCFTypeDictionaryValueCallBacks); e = NULL; printf("empty dictionary: %d\n", F(int, CMTagCollectionCreateFromDictionary, CFDictionaryRef, CFAllocatorRef, Col *)(none, NULL, &e)); show("tag from an empty dictionary", F(Tag, CMTagMakeFromDictionary, CFDictionaryRef)(none));
}
static int group(const void **c, long nc, const void **b, long nb, Group *g) { return F(int, CMTaggedBufferGroupCreate, CFAllocatorRef, CFArrayRef, CFArrayRef, Group *)(NULL, arr(c, nc), arr(b, nb), g); }
static void groups(void) {
	Tag v = con("kCMTagMediaTypeVideo"), l = con("kCMTagStereoLeftEye"), r = con("kCMTagStereoRightEye"); Tag tl[] = {v, l}, tr[] = {v, r}; const void *c[] = {make(tl, 2), make(tr, 2)}, *b[] = {pb(8, 'BGRA'), pb(16, 'BGRA')}; Group g = NULL, h = NULL;
	printf("create: %d\n", group(c, 2, b, 2, &g)); str("group", g); long i = -7; void *p;
	p = F(void *, CMTaggedBufferGroupGetCVPixelBufferForTag, Group, Tag, long *)(g, r, &i); printf("right eye: %s index %ld\n", p == b[1] ? "second" : p ? "other" : "NULL", i);
	i = -7; p = F(void *, CMTaggedBufferGroupGetCVPixelBufferForTag, Group, Tag, long *)(g, v, &i); printf("both match: %s index %ld\n", p ? "found" : "NULL", i);
	i = -7; p = F(void *, CMTaggedBufferGroupGetCVPixelBufferForTag, Group, Tag, long *)(g, mkI('abcd', 1), &i); printf("none matches: %s index %ld\n", p ? "found" : "NULL", i);
	i = -7; p = F(void *, CMTaggedBufferGroupGetCMSampleBufferForTag, Group, Tag, long *)(g, r, &i); printf("a sample buffer where a pixel buffer is: %s index %ld\n", p ? "found" : "NULL", i);
	printf("matches: %ld, of an empty collection %ld\n", F(long, CMTaggedBufferGroupGetNumberOfMatchesForTagCollection, Group, Col)(g, make(&v, 1)), F(long, CMTaggedBufferGroupGetNumberOfMatchesForTagCollection, Group, Col)(g, make(NULL, 0)));
	printf("counts differ: %d\n", group(c, 2, b, 1, &h)); printf("empty: %d\n", group(c, 0, b, 0, &h)); const void *s[] = {CFSTR("x"), CFSTR("y")}; printf("strings as buffers: %d\n", group(c, 2, s, 2, &h)); printf("strings as collections: %d\n", group(s, 2, b, 2, &h));
	const void *same[] = {c[0], c[0]}; h = NULL; printf("same collection twice: %d\n", group(same, 2, b, 2, &h));
	CFTypeRef f = NULL; printf("format: %d\n", F(int, CMTaggedBufferGroupFormatDescriptionCreateForTaggedBufferGroup, CFAllocatorRef, Group, CFTypeRef *)(NULL, g, &f)); str("format", f);
	if (f) { printf("media "); cc(F(uint32_t, CMFormatDescriptionGetMediaType, CFTypeRef)(f)); printf(" subtype "); cc(F(uint32_t, CMFormatDescriptionGetMediaSubType, CFTypeRef)(f)); printf("\n"); str("extensions", F(CFTypeRef, CMFormatDescriptionGetExtensions, CFTypeRef)(f));
		b[1] = pb(32, 'BGRA'); group(c, 2, b, 2, &h); printf("matches itself %d, another size %d\n", F(unsigned char, CMTaggedBufferGroupFormatDescriptionMatchesTaggedBufferGroup, CFTypeRef, Group)(f, g), F(unsigned char, CMTaggedBufferGroupFormatDescriptionMatchesTaggedBufferGroup, CFTypeRef, Group)(f, h)); }
}
static void index_out(void) { Tag v = con("kCMTagMediaTypeVideo"); const void *c[] = {make(&v, 1)}, *b[] = {pb(8, 'BGRA')}; Group g = NULL; group(c, 1, b, 1, &g); printf("index 5: %s\n", F(void *, CMTaggedBufferGroupGetCVPixelBufferAtIndex, Group, long)(g, 5) ? "found" : "NULL"); }
static void fig_constants(void) {
	const char *n[] = {"kFigTagInvalid", "kFigTagMediaSubTypeMebx", "kFigTagMediaTypeMetadata", "kFigTagMediaTypeVideo", "kFigTagPackingTypeNone", "kFigTagPackingTypeOverUnder", "kFigTagPackingTypeSideBySide", "kFigTagProjectionTypeFisheye", "kFigTagProjectionTypeRectangular", "kFigTagResourceTypeVenueDescription", "kFigTagStereoLeftAndRightEye", "kFigTagStereoLeftEye", "kFigTagStereoNone", "kFigTagStereoRightEye"};
	for (unsigned i = 0; i < sizeof n / sizeof *n; i++) { Tag *t = dlsym(lib, n[i]); if (t) show(n[i], *t); else printf("%s: not exported\n", n[i]); }
}
// GUESS under test: the Fig functions take the same arguments as the CM functions of the same name.
static void fig_equal(void) { Tag m[] = {mkI('abcd', 3), mkO('abcd', 3), mkI('abcd', 4), con("kCMTagInvalid")}; for (int i = 0; i < 4; i++) for (int j = 0; j < 4; j++) printf("%d%s", F(unsigned char, FigTagEqualToTag, Tag, Tag)(m[i], m[j]), F(unsigned char, FigTagEqualToTag, Tag, Tag)(m[i], m[j]) == F(unsigned char, CMTagEqualToTag, Tag, Tag)(m[i], m[j]) ? " " : "! "); printf("\n"); }
static void fig_int(void) { printf("%lld\n", F(long long, FigTagGetSInt64Value, Tag)(mkI('abcd', -5))); }
static void fig_contains(void) { Tag v[] = {mkI('abcd', 3)}; Col c = make(v, 1); printf("%d %d\n", F(unsigned char, FigTagCollectionContainsTag, Col, Tag)(c, v[0]), F(unsigned char, FigTagCollectionContainsTag, Col, Tag)(c, mkI('abcd', 4))); }
static void fig_category(void) { Tag v[] = {mkI('abcd', 3), mkI('abce', 4)}, t[4]; long n = -1; int r = F(int, FigTagCollectionGetTagsWithCategory, Col, uint32_t, Tag *, long, long *)(make(v, 2), 'abce', t, 4, &n); printf("rc %d count %ld\n", r, n); if (n == 1) show("tag", t[0]); }
static void group_null(void) { Group g = NULL; printf("NULL arrays: %d\n", F(int, CMTaggedBufferGroupCreate, CFAllocatorRef, CFArrayRef, CFArrayRef, Group *)(NULL, NULL, NULL, &g)); }

#define C(f) {#f, f}
static const struct { const char *n; void (*f)(void); } cases[] = {C(constants), C(tag), C(compare), C(wrong_i), C(wrong_d), C(wrong_o), C(wrong_f), C(categories), C(collection), C(null_out), C(null_union), C(null_count), C(change), C(change_fixed), C(until), C(data), C(groups), C(index_out), C(group_null), C(fig_constants), C(fig_equal), C(fig_int), C(fig_contains), C(fig_category)};
int main(int argc, char **argv) {
	setvbuf(stdout, NULL, _IONBF, 0); lib = dlopen("/System/Library/Frameworks/CoreMedia.framework/CoreMedia", RTLD_NOW); if (!lib) { puts(dlerror()); return 2; }
	for (unsigned i = 0; i < sizeof cases / sizeof *cases; i++) { if (argc < 2) puts(cases[i].n); else if (!strcmp(argv[1], cases[i].n)) { cases[i].f(); return 0; } }
	return argc > 1;
}
