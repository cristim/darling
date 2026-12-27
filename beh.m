#import <UIKit/UIKit.h>
/* Catalyst marks the class unavailable, so it is looked up by name and sent its documented messages. */
@protocol Descriptor
- (instancetype)initWithAttributes:(NSDictionary *)attributes;
- (instancetype)initWithString:(NSAttributedString *)string range:(NSRange)range;
@property (nonatomic) BOOL strikethroughPresent;
@end
int main(void) { @autoreleasepool {
	setvbuf(stdout, NULL, _IONBF, 0);
	Class c = NSClassFromString(@"UITextFormattingViewControllerFormattingDescriptor");
	printf("SY class %d\n", c != nil);
	#define A(d) [(id<Descriptor>)[c alloc] initWithAttributes:d]
	printf("SY empty %d\n", A(@{}).strikethroughPresent);
	printf("SY one %d\n", A(@{NSStrikethroughStyleAttributeName: @1}).strikethroughPresent);
	printf("SY zero %d\n", A(@{NSStrikethroughStyleAttributeName: @0}).strikethroughPresent);
	NSMutableAttributedString *s = [[NSMutableAttributedString alloc] initWithString:@"abcdef"];
	[s addAttribute:NSStrikethroughStyleAttributeName value:@1 range:NSMakeRange(2, 2)];
	NSRange r[] = {{0, 6}, {0, 2}, {2, 2}, {4, 2}, {0, 3}, {3, 0}};
	for (int i = 0; i < 6; i++) @try {
		printf("SY range %d,%d = %d\n", (int)r[i].location, (int)r[i].length, ((id<Descriptor>)[(id<Descriptor>)[c alloc] initWithString:s range:r[i]]).strikethroughPresent);
	} @catch (NSException *e) { printf("SY range %d,%d throws %s\n", (int)r[i].location, (int)r[i].length, e.name.UTF8String); }
} return 0; }
