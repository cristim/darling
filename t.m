#import <Foundation/Foundation.h>
#include <dlfcn.h>
#include <objc/runtime.h>
#include <stdio.h>
#include <sys/wait.h>
#include <unistd.h>
@interface NSObject (P)
+ (id)axAttributedStringWithString:(id)s;
- (id)initWithString:(id)s;
- (id)initWithCFAttributedString:(CFAttributedStringRef)s;
- (void)setAttribute:(id)v forKey:(id)k;
- (void)setAttribute:(id)v forKey:(id)k withRange:(NSRange)r;
- (void)setAttributes:(id)a;
- (void)setAttributes:(id)a withRange:(NSRange)r;
- (void)removeAttributes:(id)a;
- (id)attributedString;
- (id)attributeValueForKey:(id)k;
- (BOOL)hasAttribute:(id)k;
- (id)string;
- (CFAttributedStringRef)cfAttributedString;
- (id)attributesAtIndex:(NSUInteger)i effectiveRange:(NSRange *)r;
- (void)enumerateAttributesUsingBlock:(void (^)(NSRange, id, BOOL *))b;
- (void)appendAXAttributedString:(id)s;
- (id)coalescedAttributes;
- (BOOL)isAXAttributedString;
@end
static Class A;
static NSString *one(id o) { NSString *d = [o description]; return o ? [[d componentsSeparatedByCharactersInSet:[NSCharacterSet newlineCharacterSet]] componentsJoinedByString:@" "] : @"nil"; }
static NSString *runs(NSAttributedString *a) { if (!a) return @"nil"; NSMutableString *s = [NSMutableString stringWithFormat:@"'%@' ", a.string]; [a enumerateAttributesInRange:NSMakeRange(0, a.length) options:0 usingBlock:^(NSDictionary *d, NSRange r, BOOL *x) { NSMutableArray *k = [NSMutableArray array]; for (id q in [d.allKeys sortedArrayUsingSelector:@selector(compare:)]) [k addObject:[NSString stringWithFormat:@"%@=%@", q, one(d[q])]]; [s appendFormat:@"%lu+%lu{%@}", r.location, r.length, [k componentsJoinedByString:@","]]; }]; return s; }
static void show(const char *n, id s) { printf("AS %s %s\n", n, runs((__bridge id)[s cfAttributedString]).UTF8String); }
static void part(const char *name, void (^b)(void)) { pid_t p = fork(); if (!p) { alarm(15); @autoreleasepool { @try { b(); } @catch (NSException *e) { printf("AS %s raises %s: %.160s\n", name, e.name.UTF8String, one(e.reason).UTF8String); } } _exit(0); } int s; waitpid(p, &s, 0); if (s) printf("AS %s signal %d exit %d\n", name, WTERMSIG(s), WEXITSTATUS(s)); }
static id make(void) { id s = [[A alloc] initWithString:@"hello"]; [s setAttribute:@"v" forKey:@"k"]; [s setAttribute:@"w" forKey:@"r" withRange:NSMakeRange(1, 2)]; return s; }
int main(void) { setvbuf(stdout, NULL, _IONBF, 0); dlopen("/System/Library/PrivateFrameworks/AXRuntime.framework/AXRuntime", RTLD_NOW); A = objc_getClass("AXAttributedString");
	part("fmt", ^{ id s = make(); [s appendFormat:@"%d", 5]; show("appendFormat directly", s); });
	part("fmt none", ^{ id s = make(); [s appendFormat:@"xy"]; show("appendFormat no arguments", s); });
	part("insert end", ^{ id s = make(); [s insertString:@"ZZ" atIndex:5]; show("insert at end", s); });
	part("replace end", ^{ id s = make(); [s replaceCharactersInRange:NSMakeRange(5, 0) withString:@"ZZ"]; show("replace at end", s); });
	part("self", ^{ id s = make(); [s appendString:s]; show("append itself", s); s = make(); [s appendAXAttributedString:s]; show("appendAX itself", s); });
	part("replace AX", ^{ id s = make(), o = [[A alloc] initWithString:@"YY"]; [o setAttribute:@"y" forKey:@"y"]; [s insertString:o atIndex:2]; show("insert an AX", s); s = make(); [s setString:o]; show("setString of an AX", s); });
	for (NSString *n in @[ @"uppercaseString", @"lowercaseString", @"capitalizedString", @"localizedUppercaseString", @"decomposedStringWithCanonicalMapping", @"stringByStandardizingPath", @"stringByRemovingPercentEncoding", @"lastPathComponent", @"stringByDeletingPathExtension" ]) part(n.UTF8String, ^{ id s = [make() valueForKey:n]; if ([s isKindOfClass:A]) show([@"AX " stringByAppendingString:n].UTF8String, s); else printf("AS plain %s '%s'\n", n.UTF8String, [s UTF8String]); });
	part("sub", ^{ id v[] = { [make() substringFromIndex:2], [make() substringToIndex:2], [make() substringWithRange:NSMakeRange(0, 5)], [make() stringByTrimmingCharactersInSet:[NSCharacterSet characterSetWithCharactersInString:@"h"]], [make() stringByReplacingOccurrencesOfString:@"l" withString:@"L"], [make() componentsSeparatedByString:@"e"][0], [make() stringByPaddingToLength:7 withString:@"-" startingAtIndex:0], [make() stringByReplacingCharactersInRange:NSMakeRange(0, 1) withString:@"J"], [make() stringByAppendingFormat:@"%d", 1] }; for (int i = 0; i < 9; i++) if ([v[i] isKindOfClass:A]) show([NSString stringWithFormat:@"AX sub %d", i].UTF8String, v[i]); else printf("AS plain sub %d '%s'\n", i, [v[i] UTF8String]); });
	part("mutate", ^{ id s = make(); [s replaceOccurrencesOfString:@"l" withString:@"LL" options:0 range:NSMakeRange(0, 5)]; show("replaceOccurrences", s); s = make(); CFStringUppercase((__bridge CFMutableStringRef)s, NULL); show("CFStringUppercase", s); s = make(); CFStringAppend((__bridge CFMutableStringRef)s, CFSTR("cf")); show("CFStringAppend", s); s = make(); CFStringAppendCString((__bridge CFMutableStringRef)s, "cf", kCFStringEncodingUTF8); show("CFStringAppendCString", s); });
	printf("AS end\n"); return 0; }
