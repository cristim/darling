// The order that kCTFontCollectionCopyStandardSort gives, with the traits of every face (public API).
#import <CoreText/CoreText.h>
#import <Foundation/Foundation.h>
#include <stdio.h>
#include <sys/wait.h>
#include <unistd.h>
#define P(...) printf("ORD %s\n", [[[NSString stringWithFormat:__VA_ARGS__] stringByReplacingOccurrencesOfString:@"\n" withString:@" "] UTF8String])
static NSArray *copy(CTFontCollectionRef c, CFStringRef k, int o) { return CFBridgingRelease(CTFontCollectionCopyFontAttribute(c, k, o)); }
static CTFontDescriptorRef named(NSString *n) { return CTFontDescriptorCreateWithNameAndSize((__bridge CFStringRef)n, 0); }
static CTFontCollectionRef with(NSArray *names) { NSMutableArray *a = [NSMutableArray array]; for (NSString *n in names) [a addObject:CFBridgingRelease(named(n))]; return CTFontCollectionCreateWithFontDescriptors((__bridge CFArrayRef)a, NULL); }
static id attribute(NSString *n, CFStringRef k) { CTFontDescriptorRef d = named(n); id v = CFBridgingRelease(CTFontDescriptorCopyAttribute(d, k)); CFRelease(d); return v; }
static void child(const char *l, void (^f)(void)) { fflush(stdout); pid_t p = fork(); if (!p) { alarm(20); @try { f(); } @catch (id e) { P(@"%s raised %@", l, e); } fflush(stdout); _exit(0); } int s; waitpid(p, &s, 0); if (!WIFEXITED(s)) P(@"%s signal %d", l, WTERMSIG(s)); }
int main(void)
{
	@autoreleasepool {
		CTFontCollectionRef all = CTFontCollectionCreateFromAvailableFonts(NULL);
		NSArray *plain = copy(all, kCTFontNameAttribute, 0), *sorted = copy(all, kCTFontNameAttribute, 2);
		for (NSUInteger i = 0; i < sorted.count; i++) {
			NSString *n = sorted[i]; NSDictionary *t = attribute(n, kCTFontTraitsAttribute);
			P(@"all %lu | %@ | %@ | %@ | %08x | w %@ | d %@ | s %@ | p %@ | %@", (unsigned long)i, n, attribute(n, kCTFontFamilyNameAttribute), attribute(n, kCTFontDisplayNameAttribute), [t[(id)kCTFontSymbolicTrait] unsignedIntValue], t[(id)kCTFontWeightTrait], t[(id)kCTFontWidthTrait], t[(id)kCTFontSlantTrait], attribute(n, kCTFontPriorityAttribute), attribute(n, kCTFontStyleNameAttribute));
		}
		NSArray *byName = copy(with(plain), kCTFontNameAttribute, 2);
		P(@"by name count %lu equal %d", (unsigned long)byName.count, [byName isEqual:sorted]);
		if (![byName isEqual:sorted]) for (NSUInteger i = 0; i < byName.count; i++) P(@"named %lu | %@", (unsigned long)i, byName[i]);
		NSArray *back = copy(with([[plain reverseObjectEnumerator] allObjects]), kCTFontNameAttribute, 2);
		P(@"reversed input equal %d", [back isEqual:byName]);
		NSArray *sets = @[@[@"Times-Roman", @"Courier", @"Menlo-Regular", @"Helvetica", @"ArialMT"], @[@"Courier", @"Helvetica"], @[@"Helvetica", @"Courier"], @[@"Times-Roman", @"Helvetica"], @[@"Times-Roman", @"Courier"], @[@"Georgia", @"Verdana", @"Courier", @"Avenir-Book", @"Didot", @"AmericanTypewriter", @"Zapfino", @"Monaco"], @[@"Times-Bold", @"Times-Roman", @"Helvetica-Bold", @"Helvetica"]];
		for (NSArray *s in sets) for (int size = 0; size <= 12; size += 12) {
			NSMutableArray *a = [NSMutableArray array]; for (NSString *n in s) [a addObject:CFBridgingRelease(CTFontDescriptorCreateWithNameAndSize((__bridge CFStringRef)n, size))];
			CTFontCollectionRef c = CTFontCollectionCreateWithFontDescriptors((__bridge CFArrayRef)a, NULL);
			P(@"set %@ size %d -> %@ sizes %@", [s componentsJoinedByString:@","], size, [copy(c, kCTFontNameAttribute, 2) componentsJoinedByString:@","], [copy(c, kCTFontSizeAttribute, 0) componentsJoinedByString:@","]);
		}
		CTFontCollectionRef two = with(@[@"Courier", @"Helvetica"]);
		for (id k in @[(id)kCTFontTraitsAttribute, (id)kCTFontVariationAttribute, (id)kCTFontMatrixAttribute, (id)kCTFontCascadeListAttribute, (id)kCTFontCharacterSetAttribute, (id)kCTFontLanguagesAttribute, (id)kCTFontBaselineAdjustAttribute, (id)kCTFontFormatAttribute, (id)kCTFontURLAttribute, (id)kCTFontStyleNameAttribute, (id)kCTFontPriorityAttribute, (id)kCTFontEnabledAttribute]) { NSMutableArray *kinds = [NSMutableArray array]; for (id v in copy(two, (__bridge CFStringRef)k, 0)) [kinds addObject:[v isKindOfClass:[NSNull class]] ? @"null" : NSStringFromClass([v class])]; P(@"key %@ %@", k, [kinds componentsJoinedByString:@","]); }
		child("null collection", ^{ P(@"null collection %@", copy(NULL, kCTFontNameAttribute, 0)); });
		child("null attribute", ^{ P(@"null attribute %@", copy(two, NULL, 0)); });
		P(@"end");
	}
	return 0;
}
