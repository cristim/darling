// numbers only; own texts
#import <AppKit/AppKit.h>
#include <stdio.h>
static NSTextView *v;
static NSUInteger fwd(NSString *s, SEL c) { v.string = s; v.selectedRange = NSMakeRange(0, 0); NSUInteger n = s.length; [v doCommandBySelector: c]; return c == @selector(deleteForward:) ? n - v.string.length : v.selectedRange.location; }
static NSUInteger back(NSString *s) { v.string = s; v.selectedRange = NSMakeRange(s.length, 0); [v moveBackward: nil]; return s.length - v.selectedRange.location; }
static void row(const char *n, NSString *s) { printf("S %s: len %lu composed %lu forward-delete %lu move %lu back %lu\n", n, s.length, [s rangeOfComposedCharacterSequenceAtIndex: 0].length, fwd(s, @selector(deleteForward:)), fwd(s, @selector(moveForward:)), back(s)); }
static void sel(const char *n, NSString *s) { NSUInteger len = s.length; printf("S sel %s len %lu:", n, len); for (NSUInteger a = 0; a <= len; a++) for (NSUInteger l = 0; a + l <= len && l < 4; l++) { v.string = s; v.selectedRange = NSMakeRange(a, l); NSRange r = v.selectedRange; if (r.location != a || r.length != l) printf(" {%lu,%lu}->{%lu,%lu}", a, l, r.location, r.length); } printf("\n"); }
int main(void) { @autoreleasepool { [NSApplication sharedApplication]; v = [[NSTextView alloc] initWithFrame: NSMakeRect(0, 0, 300, 200)];
 struct { unichar base, vir; } V[] = {{0x915,0x94D},{0x995,0x9CD},{0xA15,0xA4D},{0xA95,0xACD},{0xB15,0xB4D},{0xB95,0xBCD},{0xC15,0xC4D},{0xC95,0xCCD},{0xD15,0xD4D},{0xD9A,0xDCA},{0xE01,0xE3A},{0xF40,0xF84},{0x1000,0x1039},{0x1000,0x103A},{0x1780,0x17D2}};
 for (int i = 0; i < 15; i++) { char n[32]; unichar b = V[i].base, r = V[i].vir; sprintf(n, "%x", r); row(n, [NSString stringWithFormat: @"%C%C%C", b, r, b]); sprintf(n, "%x x3", r); row(n, [NSString stringWithFormat: @"%C%C%C%C%C", b, r, b, r, b]); }
 row("virama zwj", @"\u0915\u094D\u200D\u0937"); row("virama zwnj", @"\u0915\u094D\u200C\u0937"); row("virama a", @"\u0915\u094Da"); row("kssi", @"\u0915\u094D\u0937\u093F"); row("nukta virama", @"\u0915\u093C\u094D\u0937"); row("virama space", @"\u0915\u094D ");
 row("thai am", @"\u0E01\u0E33"); row("thai tone am", @"\u0E01\u0E49\u0E33"); row("lao am", @"\u0E81\u0EB3"); row("a am", @"a\u0E33"); row("thai aa", @"\u0E01\u0E32"); row("space am", @" \u0E33"); row("am am", @"\u0E33\u0E33"); row("thai e ko", @"\u0E40\u0E01");
 row("cr lf", @"\r\n"); row("cr lf cr lf", @"\r\n\r\n"); row("a zwnj", @"a\u200Cb");
 for (int k = 0; k < 2; k++) { v.string = @"a\r\nb"; v.selectedRange = NSMakeRange(k + 1, 0); [v moveForwardAndModifySelection: nil]; NSRange r = v.selectedRange; printf("S crlf extend fwd from %d {%lu,%lu}", k + 1, r.location, r.length); [v moveBackwardAndModifySelection: nil]; r = v.selectedRange; printf(" shrink {%lu,%lu}\n", r.location, r.length); }
 sel("emoji", @"a\U0001F600b"); sel("skin", @"a\U0001F44D\U0001F3FDb"); sel("e acute", @"ae\u0301b"); sel("hebrew", @"a\u05D1\u05B8b"); sel("ki", @"a\u0915\u093Fb"); sel("kssa", @"a\u0915\u094D\u0937b"); sel("thai am", @"a\u0E01\u0E33b"); sel("crlf", @"a\r\nb"); sel("flags", @"\U0001F1E9\U0001F1EA\U0001F1EB\U0001F1F7"); sel("heart", @"\u2764\uFE0F");
 v.string = @"a\U0001F600b"; [v setSelectedRange: NSMakeRange(2, 0) affinity: NSSelectionAffinityDownstream stillSelecting: YES]; printf("S still selecting {%lu,%lu}\n", v.selectedRange.location, v.selectedRange.length);
 v.string = @"a\U0001F600b"; [v setMarkedText: @"\U0001F600" selectedRange: NSMakeRange(1, 0) replacementRange: NSMakeRange(0, 1)]; printf("S marked {%lu,%lu}\n", v.selectedRange.location, v.selectedRange.length);
} return 0; }
