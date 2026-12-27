#import <Cocoa/Cocoa.h>
// Each character's style as its line spacing: digit, '.' for no style, 'd' for one equal to the default.
static NSString *N = @"NSParagraphStyle";
static NSParagraphStyle *ps(int n) { if (n == 0) return NSParagraphStyle.defaultParagraphStyle; NSMutableParagraphStyle *p = [NSMutableParagraphStyle new]; p.lineSpacing = n; return p; }
static void apply(NSMutableAttributedString *t, const char *m) { for (NSUInteger i = 0; m[i] && i < t.length; i++) if (m[i] != '.') [t addAttribute:N value:ps(m[i] - '0') range:NSMakeRange(i, 1)]; }
static NSString *map(NSAttributedString *t) { NSMutableString *r = [NSMutableString string]; for (NSUInteger i = 0; i < t.length; i++) { NSParagraphStyle *p = [t attribute:N atIndex:i effectiveRange:NULL];
    [r appendString:!p ? @"." : [p isEqual:NSParagraphStyle.defaultParagraphStyle] ? @"d" : [NSString stringWithFormat:@"%d", (int) p.lineSpacing]]; } return r; }
static NSString *vis(NSString *s) { NSMutableString *r = [NSMutableString string]; for (NSUInteger i = 0; i < s.length; i++) { unichar c = [s characterAtIndex:i]; if (c > 32 && c < 127) [r appendFormat:@"%C", c]; else [r appendFormat:@"<%x>", c]; } return r; }
static void fix(NSString *s, const char *m, NSUInteger loc, NSUInteger len) {
    NSMutableAttributedString *t = [[NSMutableAttributedString alloc] initWithString:s]; apply(t, m);
    NSString *what = @"";
    @try { [t fixParagraphStyleAttributeInRange:NSMakeRange(loc, len)]; } @catch (NSException *e) { what = e.name; }
    printf("fix %s %s {%lu,%lu} -> %s %s\n", vis(s).UTF8String, m, loc, len, map(t).UTF8String, what.UTF8String);
}
static void storage(const char *name, NSString *s, const char *m, void (^edit)(NSTextStorage *)) {
    NSMutableAttributedString *a = [[NSMutableAttributedString alloc] initWithString:s]; apply(a, m);
    NSTextStorage *t = [[NSTextStorage alloc] initWithAttributedString:a]; NSString *before = map(t);
    NSLayoutManager *l = [NSLayoutManager new]; NSTextContainer *c = [[NSTextContainer alloc] initWithContainerSize:NSMakeSize(500, 1e6)]; [l addTextContainer:c]; [t addLayoutManager:l];
    edit(t); NSString *mid = map(t); [l ensureLayoutForTextContainer:c];
    printf("storage %s: %s %s: before %s, edited %s, laid out %s, text %s\n", name, vis(s).UTF8String, m, before.UTF8String, mid.UTF8String, map(t).UTF8String, vis(t.string).UTF8String);
}
@interface W : NSObject <NSTextStorageDelegate> @end
@implementation W
- (void)textStorage:(NSTextStorage *)t willProcessEditing:(NSTextStorageEditActions)m range:(NSRange)r changeInLength:(NSInteger)d { printf("  will mask %lu %s delta %ld\n", (unsigned long) m, NSStringFromRange(r).UTF8String, (long) d); }
- (void)textStorage:(NSTextStorage *)t didProcessEditing:(NSTextStorageEditActions)m range:(NSRange)r changeInLength:(NSInteger)d { printf("  did mask %lu %s delta %ld map %s\n", (unsigned long) m, NSStringFromRange(r).UTF8String, (long) d, map(t).UTF8String); }
@end
@interface LM : NSLayoutManager @end
@implementation LM
- (void)processEditingForTextStorage:(NSTextStorage *)t edited:(NSTextStorageEditActions)m range:(NSRange)r changeInLength:(NSInteger)d invalidatedRange:(NSRange)i { printf("  layout mask %lu %s delta %ld invalidated %s\n", (unsigned long) m, NSStringFromRange(r).UTF8String, (long) d, NSStringFromRange(i).UTF8String); [super processEditingForTextStorage:t edited:m range:r changeInLength:d invalidatedRange:i]; }
@end
static void watch(const char *name, void (^edit)(NSTextStorage *)) {
    printf("watch %s\n", name); W *w = [W new]; LM *l = [LM new];
    NSTextStorage *t = [[NSTextStorage alloc] initWithString:@"abcd\nefgh"]; [t addAttribute:N value:ps(1) range:NSMakeRange(0, 9)]; [t addLayoutManager:l]; t.delegate = w; edit(t);
}
int main(void) { @autoreleasepool {
    setvbuf(stdout, NULL, _IONBF, 0);
    fix(@"abcd\nefgh", "1122233344", 0, 9); fix(@"abcd\nefgh", "111122333", 0, 9); fix(@"abcd\nefgh", ".1122.333", 0, 9); fix(@"abcd\nefgh", "0112203333", 0, 9);
    fix(@"abcd\nefgh", "123412345", 2, 1); fix(@"abcd\nefgh", "123412345", 0, 0); fix(@"abcd\nefgh", "123412345", 2, 0); fix(@"abcd\nefgh", "123412345", 4, 1); fix(@"abcd\nefgh", "123412345", 5, 0); fix(@"abcd\nefgh", "123412345", 5, 1);
    fix(@"abcd\nefgh", "123412345", 3, 3); fix(@"abcd\nefgh", "123412345", 9, 0); fix(@"abcd\nefgh", "123412345", 7, 5); fix(@"", "", 0, 0); fix(@"\n\nab", "1234", 0, 4);
    unichar seps[] = {'\r', '\n', 0x0b, 0x0c, 0x85, 0x2028, 0x2029};
    for (int i = 0; i < 7; i++) fix([NSString stringWithFormat:@"ab%Ccd", seps[i]], "12345", 0, 5);
    fix(@"ab\r\ncd", "123456", 0, 6); fix(@"ab\r\ncd", "123456", 3, 1);
    storage("no edit", @"abcd\nefgh", "123412345", ^(NSTextStorage *t) {});
    storage("set text", @"", "", ^(NSTextStorage *t) { NSMutableAttributedString *a = [[NSMutableAttributedString alloc] initWithString:@"abcd\nefgh"]; apply(a, "123412345"); [t setAttributedString:a]; });
    storage("insert in 1", @"abcd\nefgh", "123412345", ^(NSTextStorage *t) { [t replaceCharactersInRange:NSMakeRange(2, 0) withString:@"x"]; });
    storage("style on part", @"abcd\nefgh", "111112222", ^(NSTextStorage *t) { [t addAttribute:N value:ps(7) range:NSMakeRange(2, 1)]; });
    storage("style on first", @"abcd\nefgh", "111112222", ^(NSTextStorage *t) { [t addAttribute:N value:ps(7) range:NSMakeRange(0, 1)]; });
    storage("style on middle to next", @"abcd\nefgh", "111112222", ^(NSTextStorage *t) { [t addAttribute:N value:ps(7) range:NSMakeRange(3, 4)]; });
    storage("join", @"abcd\nefgh", "111112222", ^(NSTextStorage *t) { [t deleteCharactersInRange:NSMakeRange(4, 1)]; });
    storage("split", @"abcdefgh", "11111111", ^(NSTextStorage *t) { [t replaceCharactersInRange:NSMakeRange(4, 0) withString:@"\n"]; });
    storage("remove on part", @"abcd", "1111", ^(NSTextStorage *t) { [t removeAttribute:N range:NSMakeRange(1, 1)]; });
    storage("remove on first", @"abcd", "1111", ^(NSTextStorage *t) { [t removeAttribute:N range:NSMakeRange(0, 1)]; });
    watch("style on first", ^(NSTextStorage *t) { [t addAttribute:N value:ps(7) range:NSMakeRange(0, 1)]; });
    watch("style on part", ^(NSTextStorage *t) { [t addAttribute:N value:ps(7) range:NSMakeRange(2, 1)]; });
    watch("insert", ^(NSTextStorage *t) { [t replaceCharactersInRange:NSMakeRange(2, 0) withString:@"x"]; });
} return 0; }
