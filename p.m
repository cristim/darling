// Named destinations, old style (catalog /Dests) and new style (name tree /Names /Dests)
#import <Foundation/Foundation.h>
#import <CoreGraphics/CoreGraphics.h>
#include <dlfcn.h>
#include <sys/wait.h>
#include <unistd.h>
static NSData *make(void) {
	NSArray *o = @[
		@"<</Type/Catalog/Pages 2 0 R/Dests 5 0 R/Names<</Dests 6 0 R>>>>",
		@"<</Type/Pages/Count 2/Kids[3 0 R 4 0 R]>>",
		@"<</Type/Page/Parent 2 0 R/MediaBox[0 0 100 100]>>",
		@"<</Type/Page/Parent 2 0 R/MediaBox[0 0 100 100]>>",
		@"<</old[3 0 R/XYZ 1 2 0]/oldd<</D[4 0 R/Fit]>>/both[3 0 R/Fit]>>",
		@"<</Kids[7 0 R 8 0 R]>>",
		@"<</Limits[(aone)(both)]/Names[(aone)[4 0 R/XYZ 3 4 0](both)[4 0 R/FitB]]>>",
		@"<</Limits[(dict)(two)]/Names[(dict)<</D[3 0 R/Fit]>>(num)[1/Fit](str)(junk)(two)[4 0 R/FitH 9]]>>" ];
	NSMutableString *s = [NSMutableString stringWithString:@"%PDF-1.4\n"]; NSMutableArray *at = [NSMutableArray array];
	for (NSUInteger i = 0; i < o.count; i++) { [at addObject:@(s.length)]; [s appendFormat:@"%lu 0 obj\n%@\nendobj\n", i + 1, o[i]]; }
	NSUInteger x = s.length; [s appendFormat:@"xref\n0 %lu\n0000000000 65535 f \n", o.count + 1];
	for (NSNumber *n in at) [s appendFormat:@"%010lu 00000 n \n", n.unsignedLongValue];
	[s appendFormat:@"trailer\n<</Size %lu/Root 1 0 R>>\nstartxref\n%lu\n%%%%EOF\n", o.count + 1, x];
	return [s dataUsingEncoding:NSASCIIStringEncoding];
}
int main(void) { setvbuf(stdout, NULL, _IONBF, 0); @autoreleasepool {
	CGPDFDocumentRef doc = CGPDFDocumentCreateWithProvider(CGDataProviderCreateWithCFData((__bridge CFDataRef)make()));
	printf("PD doc %d pages %zu\n", doc != NULL, CGPDFDocumentGetNumberOfPages(doc));
	void *f = dlsym(RTLD_DEFAULT, "CGPDFDocumentGetDestination"); printf("PD there %d\n", f != NULL);
	const char *names[] = { "old", "oldd", "both", "aone", "dict", "num", "str", "two", "none", "" };
	for (int k = 0; k < 2; k++) for (int i = 0; i < 10; i++) {
		pid_t p = fork();
		if (!p) { alarm(8);
			const void *a = k ? (const void *)CFStringCreateWithCString(NULL, names[i], kCFStringEncodingUTF8) : names[i];
			void *r = ((void *(*)(CGPDFDocumentRef, const void *))f)(doc, a);
			printf("PD %s '%s' -> %s\n", k ? "CF" : "C", names[i], r ? "something" : "NULL");
			if (r) { // an array of the PDF, or a CF object?
				void *again = ((void *(*)(CGPDFDocumentRef, const void *))f)(doc, a); printf("PD   same again %d\n", again == r);
				CGPDFDictionaryRef d = NULL; CGPDFArrayRef arr = NULL; CGPDFDictionaryGetDictionary(CGPDFDocumentGetCatalog(doc), "Dests", &d);
				if (d && CGPDFDictionaryGetArray(d, names[i], &arr)) printf("PD   equals the array in Dests %d\n", (void *)arr == r);
				fflush(stdout); size_t n = CGPDFArrayGetCount(r); printf("PD   as array: count %zu\n", n);
				CGPDFDictionaryRef page = NULL; if (n < 9 && CGPDFArrayGetDictionary(r, 0, &page)) for (int g = 1; g <= 2; g++) if (CGPDFPageGetDictionary(CGPDFDocumentGetPage(doc, g)) == page) printf("PD   page %d\n", g);
				const char *how = NULL; if (n < 9 && CGPDFArrayGetName(r, 1, &how)) printf("PD   %s\n", how);
			}
			_exit(0); }
		int st; waitpid(p, &st, 0); if (st) printf("PD %s '%s' status %d signal %d\n", k ? "CF" : "C", names[i], st, WTERMSIG(st));
	}
} return 0; }
