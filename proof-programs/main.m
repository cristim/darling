// Prints public CoreMedia tag constants and the behaviour of public functions on macOS.
#import <Foundation/Foundation.h>
#import <CoreMedia/CoreMedia.h>
#import <CoreVideo/CoreVideo.h>
#define P(c) printf("%s = %lld 0x%llx\n", #c, (long long) (c), (unsigned long long) (uint32_t) (c))
static CMTagCollectionRef col(const CMTag *t, CMItemCount n) { CMTagCollectionRef c = NULL; OSStatus r = CMTagCollectionCreate(NULL, t, n, &c); if (r) printf("create %d\n", (int) r); return c; }
static void show(const char *n, const CMTag *t, int k) { printf("%s:", n); for (int i = 0; i < k; i++) printf(" [%x %x %llx]", t[i].category, t[i].dataType, (unsigned long long) t[i].value); printf("\n"); }
static void desc(const char *n, CFTypeRef c) { printf("%s: %s\n", n, [(__bridge NSString *) CFCopyDescription(c) UTF8String]); }
static Boolean isLeft(CMTag t, void *x) { return CMTagEqualToTag(t, kCMTagStereoLeftEye); }
static CMSampleBufferRef sample(void) { CMSampleBufferRef s = NULL; CMSampleBufferCreate(NULL, NULL, true, NULL, NULL, NULL, 0, 0, NULL, 0, NULL, &s); return s; }
static CVPixelBufferRef pixels(int w) { CVPixelBufferRef p = NULL; CVPixelBufferCreate(NULL, w, 4, kCVPixelFormatType_32BGRA, NULL, &p); return p; }
static void constants(void) {
	P(kCMTagCategory_Undefined); P(kCMTagCategory_MediaType); P(kCMTagCategory_MediaSubType); P(kCMTagCategory_TrackID); P(kCMTagCategory_ChannelID); P(kCMTagCategory_VideoLayerID); P(kCMTagCategory_PixelFormat); P(kCMTagCategory_PackingType); P(kCMTagCategory_ProjectionType); P(kCMTagCategory_StereoView); P(kCMTagCategory_StereoViewInterpretation);
	P(kCMTagDataType_Invalid); P(kCMTagDataType_SInt64); P(kCMTagDataType_Float64); P(kCMTagDataType_OSType); P(kCMTagDataType_Flags);
	P(kCMProjectionType_HalfEquirectangular); P(kCMProjectionType_Fisheye); P(kCMProjectionType_ParametricImmersive); P(kCMStereoViewInterpretation_Default); P(kCMStereoViewInterpretation_StereoOrderReversed); P(kCMStereoViewInterpretation_AdditionalViews);
	P(kCMTagError_ParamErr); P(kCMTagError_AllocationFailed);
	P(kCMTagCollectionError_ParamErr); P(kCMTagCollectionError_AllocationFailed); P(kCMTagCollectionError_InternalError); P(kCMTagCollectionError_InvalidTag); P(kCMTagCollectionError_InvalidTagCollectionDictionary); P(kCMTagCollectionError_InvalidTagCollectionData); P(kCMTagCollectionError_TagNotFound); P(kCMTagCollectionError_InvalidTagCollectionDataVersion); P(kCMTagCollectionError_ExhaustedBufferSize); P(kCMTagCollectionError_NotYetImplemented);
	P(kCMTaggedBufferGroupError_ParamErr); P(kCMTaggedBufferGroupError_AllocationFailed); P(kCMTaggedBufferGroupError_InternalError);
}
static void remainder_(void) {
	CMTag a[] = {kCMTagStereoLeftEye, kCMTagMediaTypeVideo}, t[5]; CMItemCount n; CMTagCollectionRef c = col(a, 2);
	memset(t, 0xAA, sizeof t); n = -1; int r = CMTagCollectionGetTags(c, t, 5, &n); printf("GetTags rc %d count %ld\n", r, (long) n); show(" slots", t, 5);
	memset(t, 0xAA, sizeof t); n = -1; r = CMTagCollectionGetTagsWithCategory(c, kCMTagCategory_MediaType, t, 5, &n); printf("WithCategory rc %d count %ld\n", r, (long) n); show(" slots", t, 5);
	memset(t, 0xAA, sizeof t); n = -1; r = CMTagCollectionGetTagsWithFilterFunction(c, t, 5, &n, isLeft, NULL); printf("WithFilter rc %d count %ld\n", r, (long) n); show(" slots", t, 5);
	memset(t, 0xAA, sizeof t); n = -1; r = CMTagCollectionGetTags(col(NULL, 0), t, 3, &n); printf("empty rc %d count %ld\n", r, (long) n); show(" slots", t, 3);
	memset(t, 0xAA, sizeof t); n = -1; r = CMTagCollectionGetTags(c, t, 1, &n); printf("too small rc %d count %ld\n", r, (long) n); show(" slots", t, 2);
}
static void mixed(void) {
	CMTag v = kCMTagMediaTypeVideo; CMTagCollectionRef c = col(&v, 1); CVPixelBufferRef p = pixels(8); CMSampleBufferRef s = sample(); CMTaggedBufferGroupRef g = NULL;
	printf("sample %d\n", s != NULL); if (!s) return;
	OSStatus r = CMTaggedBufferGroupCreate(NULL, (__bridge CFArrayRef) @[(__bridge id) c, (__bridge id) c], (__bridge CFArrayRef) @[(__bridge id) p, (__bridge id) s], &g); printf("create %d\n", (int) r); if (!g) return;
	CFIndex i = -7; printf("matches %ld\n", (long) CMTaggedBufferGroupGetNumberOfMatchesForTagCollection(g, c));
	printf("pixel for tag %d", CMTaggedBufferGroupGetCVPixelBufferForTag(g, v, &i) == p); printf(" index %ld\n", (long) i); i = -7;
	printf("sample for tag %d", CMTaggedBufferGroupGetCMSampleBufferForTag(g, v, &i) == s); printf(" index %ld\n", (long) i); i = -7;
	printf("pixel for collection %d", CMTaggedBufferGroupGetCVPixelBufferForTagCollection(g, c, &i) == p); printf(" index %ld\n", (long) i); i = -7;
	printf("sample for collection %d", CMTaggedBufferGroupGetCMSampleBufferForTagCollection(g, c, &i) == s); printf(" index %ld\n", (long) i);
}
static void zeros(void) {
	CMTag z[] = {CMTagMakeWithFloat64Value('abcd', 0.0), CMTagMakeWithFloat64Value('abcd', -0.0)}, t[4]; CMItemCount n = 0; CMTagCollectionRef c = col(z, 2); CMTagCollectionGetTags(c, t, 4, &n); show("0 and -0", t, (int) n);
	printf("contains 0 %d, -0 %d\n", CMTagCollectionContainsTag(col(z, 1), z[0]), CMTagCollectionContainsTag(col(z, 1), z[1]));
	CMTag q[] = {CMTagMakeWithFloat64Value('abcd', NAN), CMTagMakeWithFloat64Value('abcd', 1.5), CMTagMakeWithFloat64Value('abcd', -NAN), CMTagMakeWithFloat64Value('abcd', NAN)}; n = 0; c = col(q, 4); CMTagCollectionGetTags(c, t, 4, &n); show("NaN, 1.5, -NaN, NaN", t, (int) n);
	CMTag i[] = {CMTagMakeWithSInt64Value('abcd', 3), CMTagMakeWithSInt64Value('abcd', -5)}; n = 0; c = col(i, 2); CMTagCollectionGetTags(c, t, 4, &n); show("3 and -5", t, (int) n);
}
static void text(void) {
	desc("empty", col(NULL, 0)); CMTag odd = {.category = 'abcd', .dataType = kCMTagDataType_Invalid, .value = 7}; printf("odd: %s\n", [(__bridge NSString *) CMTagCopyDescription(NULL, odd) UTF8String]);
	printf("1234.567: %s\n", [(__bridge NSString *) CMTagCopyDescription(NULL, CMTagMakeWithFloat64Value('abcd', 1234.567)) UTF8String]);
	CMTag l[] = {kCMTagStereoLeftEye}, r[] = {kCMTagStereoRightEye}; CVPixelBufferRef p = pixels(8); CMTaggedBufferGroupRef g = NULL, h = NULL; CMTaggedBufferGroupFormatDescriptionRef f = NULL;
	CMTaggedBufferGroupCreate(NULL, (__bridge CFArrayRef) @[(__bridge id) col(l, 1)], (__bridge CFArrayRef) @[(__bridge id) p], &g); CMTaggedBufferGroupCreate(NULL, (__bridge CFArrayRef) @[(__bridge id) col(r, 1)], (__bridge CFArrayRef) @[(__bridge id) p], &h);
	CMTaggedBufferGroupFormatDescriptionCreateForTaggedBufferGroup(NULL, g, &f); printf("format matches itself %d, other tags %d\n", CMTaggedBufferGroupFormatDescriptionMatchesTaggedBufferGroup(f, g), CMTaggedBufferGroupFormatDescriptionMatchesTaggedBufferGroup(f, h));
}
int main(int argc, char **argv) { @autoreleasepool { setvbuf(stdout, NULL, _IONBF, 0); const char *a = argc > 1 ? argv[1] : ""; if (!strcmp(a, "constants")) constants(); else if (!strcmp(a, "remainder")) remainder_(); else if (!strcmp(a, "mixed")) mixed(); else if (!strcmp(a, "zeros")) zeros(); else if (!strcmp(a, "text")) text(); else return 2; } return 0; }
