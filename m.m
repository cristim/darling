// up and down: which insertion point is chosen; own texts, numbers only
#import <AppKit/AppKit.h>
#include <stdio.h>
static NSTextView *v;
static double x(NSUInteger i) { NSLayoutManager *m = v.layoutManager; NSUInteger n = v.string.length; if (i >= n) { if (n && [v.string characterAtIndex: n - 1] != '\n') { NSRect r = [m boundingRectForGlyphRange: NSMakeRange(n - 1, 1) inTextContainer: v.textContainer]; return NSMaxX(r); } return 5; } NSRect f = [m lineFragmentRectForGlyphAtIndex: i effectiveRange: NULL]; return f.origin.x + [m locationForGlyphAtIndex: i].x; }
static void go(const char *n, SEL s, int times) { printf("S  %s:", n); for (int k = 0; k < times; k++) { [v doCommandBySelector: s]; NSRange r = v.selectedRange; printf(" {%lu,%lu}", r.location, r.length); } printf("\n"); }
static void set(NSString *t, double w) { [v setFrameSize: NSMakeSize(w, 300)]; v.string = t; v.font = [NSFont fontWithName: @"Helvetica" size: 20]; [v.layoutManager ensureLayoutForTextContainer: v.textContainer]; }
static void dump(void) { printf("S  x:"); for (NSUInteger i = 0; i <= v.string.length; i++) printf(" %lu=%.2f", i, x(i)); printf("\n"); }
#define AT(a, l) v.selectedRange = NSMakeRange(a, l)
int main(void) { @autoreleasepool { [NSApplication sharedApplication]; NSWindow *w = [[NSWindow alloc] initWithContentRect: NSMakeRect(0, 0, 400, 300) styleMask: NSWindowStyleMaskTitled backing: NSBackingStoreBuffered defer: NO]; v = [[NSTextView alloc] initWithFrame: NSMakeRect(0, 0, 400, 300)]; [w.contentView addSubview: v]; [w makeFirstResponder: v];
 SEL dn = @selector(moveDown:), up = @selector(moveUp:), dm = @selector(moveDownAndModifySelection:), um = @selector(moveUpAndModifySelection:), rt = @selector(moveRight:);
 set(@"iiiiiiiiii\nWWWW\niiiiiiiiii", 400); printf("S == proportional\n"); dump(); for (int i = 0; i <= 10; i += 1) { AT(i, 0); go([[NSString stringWithFormat: @"down from %d", i] UTF8String], dn, 3); } AT(27, 0); go("up from end", up, 4); AT(10, 0); go("down", dn, 2); go("then up", up, 3);
 set(@"WWWWWW\ni\nWWWWWW", 400); printf("S == short line between\n"); dump(); AT(5, 0); go("down (goal kept?)", dn, 4); AT(5, 0); go("down", dn, 1); go("right", rt, 1); go("up", up, 1); AT(5, 0); go("down", dn, 1); AT(8, 0); go("set again, down", dn, 1); AT(5, 0); go("down", dn, 1); [v insertText: @"j" replacementRange: NSMakeRange(NSNotFound, 0)]; go("typed, down", dn, 1);
 set(@"WWWWWW\n\nWWWWWW\n", 400); printf("S == empty lines\n"); AT(4, 0); go("down", dn, 5); go("up", up, 5);
 set(@"abcdef", 400); printf("S == one line\n"); AT(3, 0); go("down", dn, 1); go("up", up, 1); AT(3, 0); go("up", up, 1); go("down", dn, 1); AT(3, 0); go("extend down", dm, 2); go("extend up", um, 2);
 set(@"a\U0001F600\U0001F600\U0001F600\nWWWW\na\U0001F600\U0001F600\U0001F600", 400); printf("S == emoji\n"); dump(); for (int i = 9; i <= 12; i++) { AT(i, 0); go([[NSString stringWithFormat: @"down from %d", i] UTF8String], dn, 1); AT(i, 0); go("up", up, 1); }
 set(@"WWWW WWWW WWWW WWWW", 100); printf("S == wrapped\n"); dump(); AT(2, 0); go("down", dn, 5); go("up", up, 5); AT(4, 0); go("down from 4", dn, 4); AT(5, 0); go("down from 5", dn, 4); AT(5, 0); go("up from 5", up, 2);
 set(@"WWWWWW\nWWWWWW\nWWWWWW\nWWWWWW", 400); printf("S == selections\n"); AT(8, 3); go("down", dn, 1); AT(8, 3); go("up", up, 1); AT(10, 0); go("extend down", dm, 3); go("extend up", um, 5); AT(8, 3); go("extend down with a selection", dm, 1); AT(8, 3); go("extend up with a selection", um, 2); AT(24, 0); go("extend down at the last line", dm, 2); AT(3, 0); go("extend up at the first line", um, 2);
} return 0; }
