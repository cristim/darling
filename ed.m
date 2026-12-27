#import <Cocoa/Cocoa.h>
static NSString *N = @"NSParagraphStyle";
static NSParagraphStyle *ps(int n) { NSMutableParagraphStyle *p = [NSMutableParagraphStyle new]; p.lineSpacing = n; return p; }
#define RS(r) NSStringFromRange(r).UTF8String
typedef void (^Block)(NSTextStorage *);
static void state(const char *w, NSTextStorage *t) { printf("R     %s editedRange %s mask %lu delta %ld\n", w, RS(t.editedRange), (unsigned long) t.editedMask, (long) t.changeInLength); }
@interface W : NSObject <NSTextStorageDelegate> @property (copy) Block will, did; @end
@implementation W
- (void)textStorage:(NSTextStorage *)t willProcessEditing:(NSTextStorageEditActions)m range:(NSRange)r changeInLength:(NSInteger)d { printf("R   will mask %lu %s delta %ld\n", (unsigned long) m, RS(r), (long) d); state("will", t); if (self.will) { Block b = self.will; self.will = nil; b(t); state("will after change", t); } }
- (void)textStorage:(NSTextStorage *)t didProcessEditing:(NSTextStorageEditActions)m range:(NSRange)r changeInLength:(NSInteger)d { printf("R   did mask %lu %s delta %ld\n", (unsigned long) m, RS(r), (long) d); state("did", t); if (self.did) { Block b = self.did; self.did = nil; b(t); state("did after change", t); } }
- (void)n:(NSNotification *)n { state([n.name hasPrefix:@"NSTextStorageWill"] ? "will note" : "did note", n.object); }
@end
@interface LM : NSLayoutManager @end
@implementation LM
- (void)processEditingForTextStorage:(NSTextStorage *)t edited:(NSTextStorageEditActions)m range:(NSRange)r changeInLength:(NSInteger)d invalidatedRange:(NSRange)i { printf("R   layout mask %lu %s delta %ld invalidated %s\n", (unsigned long) m, RS(r), (long) d, RS(i)); state("layout", t); [super processEditingForTextStorage:t edited:m range:r changeInLength:d invalidatedRange:i]; }
@end
static void watch(const char *name, Block edit, Block will, Block did) {
    printf("R watch %s\n", name); W *w = [W new]; LM *l = [LM new]; w.will = will; w.did = did;
    NSTextStorage *t = [[NSTextStorage alloc] initWithString:@"abcd\nefgh\nijkl"]; [t addAttribute:N value:ps(1) range:NSMakeRange(0, 14)]; [t addAttribute:NSFontAttributeName value:[NSFont fontWithName:@"Helvetica" size:12] range:NSMakeRange(0, 14)]; [t addLayoutManager:l]; t.delegate = w;
    [NSNotificationCenter.defaultCenter addObserver:w selector:@selector(n:) name:NSTextStorageWillProcessEditingNotification object:t]; [NSNotificationCenter.defaultCenter addObserver:w selector:@selector(n:) name:NSTextStorageDidProcessEditingNotification object:t];
    edit(t); state("after", t);
}
int main(void) { @autoreleasepool { setvbuf(stdout, NULL, _IONBF, 0);
    Block first = ^(NSTextStorage *t) { [t addAttribute:N value:ps(7) range:NSMakeRange(0, 1)]; }, part = ^(NSTextStorage *t) { [t addAttribute:N value:ps(7) range:NSMakeRange(2, 1)]; };
    Block insert = ^(NSTextStorage *t) { [t replaceCharactersInRange:NSMakeRange(2, 0) withString:@"x"]; }, color = ^(NSTextStorage *t) { [t addAttribute:NSForegroundColorAttributeName value:NSColor.redColor range:NSMakeRange(11, 2)]; };
    Block join = ^(NSTextStorage *t) { [t addAttribute:N value:ps(3) range:NSMakeRange(5, 5)]; [t deleteCharactersInRange:NSMakeRange(4, 1)]; }, lateText = ^(NSTextStorage *t) { [t replaceCharactersInRange:NSMakeRange(12, 0) withString:@"yz"]; };
    Block font = ^(NSTextStorage *t) { [t replaceCharactersInRange:NSMakeRange(2, 1) withString:@"\u4e2d\u4e2d"]; };
    watch("style on first", first, nil, nil); watch("style on part", part, nil, nil); watch("insert", insert, nil, nil); watch("join", join, nil, nil); watch("other font", font, nil, nil);
    watch("group", ^(NSTextStorage *t) { [t beginEditing]; insert(t); first(t); [t endEditing]; }, nil, nil);
    watch("insert, color in will", insert, color, nil); watch("insert, color in did", insert, nil, color); watch("insert, text in will", insert, lateText, nil); watch("insert, style in did", insert, nil, first);
    watch("style first, color in did", first, nil, color);
} return 0; }
