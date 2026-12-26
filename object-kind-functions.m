// CFLAGS: -framework Foundation
// The _NSIs... functions answer what the object says about itself. The expected values are those of macOS 26.
#import <Foundation/Foundation.h>
#include <dlfcn.h>

typedef BOOL (*Check)(id object);

@interface Claims : NSObject
@end

@implementation Claims
- (BOOL)isNSNumber__ { return YES; }
- (BOOL)isNSURL__ { return YES; }
- (BOOL)isKindOfClass:(Class)cls { return YES; }
@end

@interface Forwarder : NSProxy {
@public
	id target;
}
@end

@implementation Forwarder
- (NSMethodSignature *)methodSignatureForSelector:(SEL)selector { return [target methodSignatureForSelector:selector]; }
- (void)forwardInvocation:(NSInvocation *)invocation { [invocation invokeWithTarget:target]; }
@end

static int failures;

// Asks one function about all objects: exactly those named in expected must be accepted.
static void check(const char *kind, NSDictionary *objects, NSArray *expected)
{
	Check function = (Check)dlsym(RTLD_DEFAULT, [[@"_NSIsNS" stringByAppendingFormat:@"%s", kind] UTF8String]);
	if (function == NULL) {
		printf("FAIL: _NSIsNS%s is missing\n", kind);
		failures++;
		return;
	}
	if (function(nil)) {
		printf("FAIL: _NSIsNS%s accepts nil\n", kind);
		failures++;
	}
	for (NSString *name in objects) {
		BOOL answer = function([objects objectForKey:name]);
		BOOL wanted = expected == nil || [expected containsObject:name];
		if (answer != wanted) {
			printf("FAIL: _NSIsNS%s gives %d for %s\n", kind, answer, [name UTF8String]);
			failures++;
		}
	}
}

int main(void)
{
	@autoreleasepool {
		Forwarder *forwarder = [Forwarder alloc];
		forwarder->target = @5;
		CFStringRef created = CFStringCreateWithCString(NULL, "a string made by CoreFoundation", kCFStringEncodingUTF8);
		NSDictionary *objects = @{
			@"constant string" : @"constant",
			@"created string" : (id)created,
			@"mutable string" : [NSMutableString stringWithString:@"mutable"],
			@"number" : @5,
			@"big number" : @(1ull << 62),
			@"double" : @1.5,
			@"boolean" : @YES,
			@"decimal" : [NSDecimalNumber one],
			@"forwarded number" : forwarder,
			@"range" : [NSValue valueWithRange:NSMakeRange(1, 2)],
			@"array" : @[ @1 ],
			@"mutable array" : [NSMutableArray array],
			@"dictionary" : @{ @1 : @2 },
			@"mutable dictionary" : [NSMutableDictionary dictionary],
			@"set" : [NSSet setWithObject:@1],
			@"counted set" : [NSCountedSet set],
			@"ordered set" : [NSOrderedSet orderedSetWithObject:@1],
			@"data" : [NSData dataWithBytes:"x" length:1],
			@"mutable data" : [NSMutableData data],
			@"date" : [NSDate date],
			@"url" : [NSURL URLWithString:@"http://example.com/"],
			@"attributed string" : [[[NSAttributedString alloc] initWithString:@"a"] autorelease],
			@"mutable attributed string" : [[[NSMutableAttributedString alloc] initWithString:@"a"] autorelease],
			@"null" : [NSNull null],
			@"claims" : [[[Claims alloc] init] autorelease],
			@"class" : (id)[NSString class],
		};

		check("Object", objects, nil);
		check("String", objects, @[ @"constant string", @"created string", @"mutable string" ]);
		check("CFConstantString", objects, @[ @"constant string" ]);
		check("Number", objects, @[ @"number", @"big number", @"double", @"boolean", @"decimal", @"forwarded number", @"claims" ]);
		check("Value", objects, @[ @"number", @"big number", @"double", @"boolean", @"decimal", @"forwarded number", @"range" ]);
		check("Array", objects, @[ @"array", @"mutable array" ]);
		check("Dictionary", objects, @[ @"dictionary", @"mutable dictionary" ]);
		check("Set", objects, @[ @"set", @"counted set" ]);
		check("OrderedSet", objects, @[ @"ordered set" ]);
		check("Data", objects, @[ @"data", @"mutable data" ]);
		check("Date", objects, @[ @"date" ]);
		check("URL", objects, @[ @"url", @"claims" ]);
		check("AttributedString", objects, @[ @"attributed string", @"mutable attributed string", @"claims" ]);

		CFRelease(created);
		printf("%s\n", failures ? "FAIL" : "PASS");
	}
	return failures != 0;
}
