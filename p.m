// transpose: in our own texts: the characters afterwards as code units, and the selection.
#import <Cocoa/Cocoa.h>
#include <stdio.h>
int main(void) { @autoreleasepool { [NSApplication sharedApplication];
    NSString *texts[] = {@"abcd", @"abcd", @"abcd", @"abcd", @"abcd", @"abcd", @"a\nbc", @"a\nbc", @"x\U0001F600y", @"x\U0001F600y", @"x\U0001F600y", @"ae\u0301b", @"ae\u0301b", @"ab\ncd", @"a", @"", @"ab\n", @"x\U0001F600"};
    NSRange at[] = {{0,0},{1,0},{2,0},{4,0},{1,1},{1,2},{1,0},{2,0},{1,0},{3,0},{4,0},{1,0},{3,0},{2,0},{1,0},{0,0},{3,0},{3,0}};
    for (int editable = 1; editable >= 0; editable--) for (int i = 0; i < 18; i++) {
        NSTextView *v = [[NSTextView alloc] initWithFrame:NSMakeRect(0, 0, 200, 100)]; v.allowsUndo = YES; v.string = texts[i]; v.editable = editable; v.selectedRange = at[i];
        [v transpose:nil]; NSString *r = v.string; printf("editable %d case %d at %lu+%lu: changed %d ->", editable, i, (unsigned long)at[i].location, (unsigned long)at[i].length, ![r isEqual:texts[i]]);
        for (NSUInteger k = 0; k < r.length; k++) printf(" %x", [r characterAtIndex:k]); printf(" selection %lu+%lu\n", (unsigned long)v.selectedRange.location, (unsigned long)v.selectedRange.length); if (!editable && i == 2) break; }
    printf("PASS end\n"); } return 0; }
