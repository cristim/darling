#import <CoreGraphics/CoreGraphics.h>
#import <Foundation/Foundation.h>
#include <stdio.h>
static NSString *dump(CGPDFObjectRef o, int depth);
static NSString *dictionary(CGPDFDictionaryRef d, int depth) { NSMutableArray *a = [NSMutableArray array]; CGPDFDictionaryApplyBlock(d, ^bool(const char *k, CGPDFObjectRef v, void *i) { [a addObject:[NSString stringWithFormat:@"/%s %@", k, (!strcmp(k, "P") || !strcmp(k, "Pg") || !strcmp(k, "Parent")) ? @"^" : dump(v, depth + 1)]]; return true; }, NULL); [a sortUsingSelector:@selector(compare:)]; return [NSString stringWithFormat:@"<<%@>>", [a componentsJoinedByString:@" "]]; }
static NSString *dump(CGPDFObjectRef o, int depth) { if (depth > 9) return @"..."; switch (CGPDFObjectGetType(o)) {
	case kCGPDFObjectTypeInteger: { CGPDFInteger i; CGPDFObjectGetValue(o, kCGPDFObjectTypeInteger, &i); return [@(i) stringValue]; }
	case kCGPDFObjectTypeReal: { CGPDFReal r; CGPDFObjectGetValue(o, kCGPDFObjectTypeReal, &r); return [@(r) stringValue]; }
	case kCGPDFObjectTypeName: { const char *n; CGPDFObjectGetValue(o, kCGPDFObjectTypeName, &n); return [NSString stringWithFormat:@"/%s", n]; }
	case kCGPDFObjectTypeString: { CGPDFStringRef s; CGPDFObjectGetValue(o, kCGPDFObjectTypeString, &s); return [[NSData dataWithBytes:CGPDFStringGetBytePtr(s) length:CGPDFStringGetLength(s)] description]; }
	case kCGPDFObjectTypeArray: { CGPDFArrayRef a; CGPDFObjectGetValue(o, kCGPDFObjectTypeArray, &a); NSMutableArray *m = [NSMutableArray array]; for (size_t i = 0; i < CGPDFArrayGetCount(a); i++) { CGPDFObjectRef x = NULL; CGPDFArrayGetObject(a, i, &x); [m addObject:x ? dump(x, depth + 1) : @"nil"]; } return [NSString stringWithFormat:@"[%@]", [m componentsJoinedByString:@" "]]; }
	case kCGPDFObjectTypeDictionary: { CGPDFDictionaryRef d; CGPDFObjectGetValue(o, kCGPDFObjectTypeDictionary, &d); const char *t; if (CGPDFDictionaryGetName(d, "Type", &t) && (!strcmp(t, "Page") || !strcmp(t, "Pages"))) return [NSString stringWithFormat:@"(%s)", t]; return dictionary(d, depth); }
	default: return [NSString stringWithFormat:@"type%d", CGPDFObjectGetType(o)]; } }
static void make(const char *label, void (^draw)(CGContextRef)) { NSMutableData *data = [NSMutableData data]; CGDataConsumerRef c = CGDataConsumerCreateWithCFData((__bridge CFMutableDataRef)data); CGContextRef x = CGPDFContextCreate(c, NULL, NULL); draw(x); CGPDFContextClose(x); CGContextRelease(x); CGPDFDocumentRef d = CGPDFDocumentCreateWithProvider(CGDataProviderCreateWithCFData((__bridge CFDataRef)data)); printf("NAM %s catalog %s\n", label, dictionary(CGPDFDocumentGetCatalog(d), 0).UTF8String); }
int main(void) { setvbuf(stdout, NULL, _IOLBF, 0); @autoreleasepool {
	for (int i = 0; i < 1000; i++) { const char *n = CGPDFTagTypeGetName(i); if (n) printf("NAM type %d '%s'\n", i, n); } printf("NAM type -1 %s\n", CGPDFTagTypeGetName(-1) ?: "NULL");
	make("nested", ^(CGContextRef x) { CGPDFContextBeginPage(x, NULL); CGPDFContextBeginTag(x, CGPDFTagTypeSection, NULL); CGPDFContextBeginTag(x, CGPDFTagTypeParagraph, NULL); CGContextFillRect(x, CGRectMake(1, 1, 5, 5)); CGPDFContextEndTag(x); CGPDFContextBeginTag(x, CGPDFTagTypeSpan, NULL); CGPDFContextEndTag(x); CGPDFContextEndTag(x); CGPDFContextBeginTag(x, CGPDFTagTypeParagraph, NULL); CGPDFContextEndTag(x); CGPDFContextEndPage(x); });
	make("open", ^(CGContextRef x) { CGPDFContextBeginPage(x, NULL); CGPDFContextBeginTag(x, CGPDFTagTypeSection, NULL); CGPDFContextEndPage(x); CGPDFContextBeginPage(x, NULL); CGPDFContextBeginTag(x, CGPDFTagTypeParagraph, NULL); CGPDFContextEndTag(x); CGPDFContextEndPage(x); });
	make("unknown", ^(CGContextRef x) { CGPDFContextBeginPage(x, NULL); CGPDFContextBeginTag(x, 5555, NULL); CGPDFContextEndTag(x); CGPDFContextEndPage(x); });
	make("one destination", ^(CGContextRef x) { CGPDFContextBeginPage(x, NULL); CGPDFContextAddDestinationAtPoint(x, CFSTR("b"), CGPointMake(1, 1)); CGPDFContextEndPage(x); });
	make("destinations", ^(CGContextRef x) { CGPDFContextBeginPage(x, NULL); for (NSString *n in @[@"b", @"a\u65e5", @"a", @"\u00e9"]) CGPDFContextAddDestinationAtPoint(x, (__bridge CFStringRef)n, CGPointMake(1, 1)); CGPDFContextEndPage(x); });
	printf("NAM end\n"); } }
