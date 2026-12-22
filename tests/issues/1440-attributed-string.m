// CFLAGS: -framework Foundation
// The report names no method; it cites the NSAttributedString class cluster documentation. A failure
// would be a missing method (not compiled, or unrecognized selector) or a subclass that implements
// only the primitives and gets wrong results from the inherited methods.
#import <Foundation/Foundation.h>
#include <string.h>
#include <unistd.h>

@interface PrimitiveString : NSAttributedString {
	NSString *_text;
}
- (instancetype)initPrimitiveWithString:(NSString *)text;
@end

@implementation PrimitiveString
- (instancetype)initPrimitiveWithString:(NSString *)text
{
	if ((self = [super init]))
		_text = [text copy];
	return self;
}
- (NSString *)string
{
	return _text;
}
- (NSDictionary *)attributesAtIndex:(NSUInteger)index effectiveRange:(NSRangePointer)range
{
	if (range)
		*range = NSMakeRange(0, [_text length]);
	return [NSDictionary dictionary];
}
@end

static int failures;

#define TRY(name, condition) \
	do { \
		@try { \
			if (!(condition)) { \
				failures++; \
				printf("wrong result: %s\n", name); \
			} \
		} @catch (NSException *exception) { \
			failures++; \
			printf("exception in %s: %s\n", name, [[exception description] UTF8String]); \
		} \
	} while (0)

int main(void)
{
	char cwd[1024];

	setvbuf(stdout, NULL, _IONBF, 0);
	if (getcwd(cwd, sizeof(cwd)) != NULL && strlen(cwd) > 7 && strcmp(cwd + strlen(cwd) - 7, "/before") == 0) {
		printf("SKIP: runs in the after arm only\n");
		return 0;
	}
	alarm(20);
	@autoreleasepool {
		NSDictionary *attributes = [NSDictionary dictionaryWithObject:@"v" forKey:@"k"];
		NSRange range, all = NSMakeRange(0, 11);
		NSAttributedString *plain = [[NSAttributedString alloc] initWithString:@"hello world"];
		NSAttributedString *styled = [[NSAttributedString alloc] initWithString:@"hello world" attributes:attributes];
		NSMutableAttributedString *mutable = [[NSMutableAttributedString alloc] initWithAttributedString:styled];
		NSAttributedString *primitive = [[PrimitiveString alloc] initPrimitiveWithString:@"hello world"];
		__block int calls = 0;

		if (!plain || !styled || !mutable || !primitive) {
			printf("RESULT 1440: cannot tell: an object could not be created\n");
			return 0;
		}

		TRY("length", [plain length] == 11);
		TRY("attribute:atIndex:effectiveRange:", [[styled attribute:@"k" atIndex:0 effectiveRange:&range] isEqual:@"v"]);
		TRY("attributesAtIndex:longestEffectiveRange:inRange:",
			[[styled attributesAtIndex:0 longestEffectiveRange:&range inRange:all] count] == 1 && range.length == 11);
		TRY("attribute:atIndex:longestEffectiveRange:inRange:",
			[styled attribute:@"k" atIndex:0 longestEffectiveRange:&range inRange:all] != nil && range.length == 11);
		TRY("attributedSubstringFromRange:", [[[styled attributedSubstringFromRange:NSMakeRange(0, 5)] string] isEqual:@"hello"]);
		TRY("isEqualToAttributedString:", [mutable isEqualToAttributedString:styled]);
		calls = 0;
		TRY("enumerateAttributesInRange:options:usingBlock:",
			([styled enumerateAttributesInRange:all options:0 usingBlock:^(NSDictionary *found, NSRange r, BOOL *stop) { calls++; }], calls == 1));
		calls = 0;
		TRY("enumerateAttribute:inRange:options:usingBlock:",
			([styled enumerateAttribute:@"k" inRange:all options:0 usingBlock:^(id value, NSRange r, BOOL *stop) { calls++; }], calls == 1));

		TRY("addAttribute:value:range:", ([mutable addAttribute:@"a" value:@"1" range:NSMakeRange(0, 5)], [mutable attribute:@"a" atIndex:0 effectiveRange:NULL] != nil));
		TRY("addAttributes:range:", ([mutable addAttributes:[NSDictionary dictionaryWithObject:@"2" forKey:@"b"] range:all], [mutable attribute:@"b" atIndex:6 effectiveRange:NULL] != nil));
		TRY("removeAttribute:range:", ([mutable removeAttribute:@"b" range:all], [mutable attribute:@"b" atIndex:6 effectiveRange:NULL] == nil));
		TRY("setAttributes:range:", ([mutable setAttributes:attributes range:all], [mutable attribute:@"a" atIndex:0 effectiveRange:NULL] == nil));
		TRY("replaceCharactersInRange:withString:", ([mutable replaceCharactersInRange:NSMakeRange(0, 5) withString:@"HELLO"], [[mutable string] isEqual:@"HELLO world"]));
		TRY("appendAttributedString:", ([mutable appendAttributedString:plain], [mutable length] == 22));
		TRY("insertAttributedString:atIndex:", ([mutable insertAttributedString:plain atIndex:0], [mutable length] == 33));
		TRY("deleteCharactersInRange:", ([mutable deleteCharactersInRange:NSMakeRange(0, 22)], [mutable length] == 11));
		TRY("replaceCharactersInRange:withAttributedString:", ([mutable replaceCharactersInRange:NSMakeRange(0, 11) withAttributedString:styled], [mutable isEqualToAttributedString:styled]));
		TRY("setAttributedString:", ([mutable setAttributedString:plain], [mutable isEqualToAttributedString:plain]));
		TRY("mutableString", ([[mutable mutableString] appendString:@"!"], [mutable length] == 12));
		TRY("beginEditing/endEditing", ([mutable beginEditing], [mutable endEditing], YES));

		TRY("subclass: length", [primitive length] == 11);
		TRY("subclass: attributedSubstringFromRange:", [[[primitive attributedSubstringFromRange:NSMakeRange(6, 5)] string] isEqual:@"world"]);
		TRY("subclass: attribute:atIndex:effectiveRange:", [primitive attribute:@"k" atIndex:0 effectiveRange:NULL] == nil);
		TRY("subclass: isEqualToAttributedString:", [primitive isEqualToAttributedString:plain]);
		TRY("subclass: mutableCopy", [[[primitive mutableCopy] string] isEqual:@"hello world"]);
	}
	if (failures != 0) {
		printf("RESULT 1440: reproduced: %d NSAttributedString call(s) failed, listed above\n", failures);
		return 1;
	}
	printf("RESULT 1440: not reproduced: the documented core methods and a primitives-only subclass work\n");
	return 0;
}
