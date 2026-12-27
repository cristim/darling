// Prints booleans and numbers only.
#import <Cocoa/Cocoa.h>
#include <stdio.h>
#pragma clang diagnostic ignored "-Wdeprecated-declarations"
static int same(NSString *a, NSString *b) { return [a isEqualToString:b]; }
static void type(NSControl *c, NSString *s)
{
    NSTextView *e = (NSTextView *)[c currentEditor];
    [e setSelectedRange:NSMakeRange(0, e.string.length)];
    [e insertText:s replacementRange:NSMakeRange(NSNotFound, 0)];
}
static const char *w(NSString *s) { return same(s, @"old") ? "old" : same(s, @"new") ? "new" : same(s, @"set") ? "set" : "other"; }
@interface Obs : NSObject { @public int n; } @end
@implementation Obs
- (void)observeValueForKeyPath:(NSString *)k ofObject:(id)o change:(NSDictionary *)c context:(void *)x { n++; }
- (BOOL)control:(NSControl *)c textView:(NSTextView *)t doCommandBySelector:(SEL)s { return NO; }
@end
@interface T : NSObject <NSTableViewDataSource> @end
@implementation T
- (NSInteger)numberOfRowsInTableView:(NSTableView *)t { return 2; }
- (id)tableView:(NSTableView *)t objectValueForTableColumn:(NSTableColumn *)c row:(NSInteger)r { return @"old"; }
@end
int main(void)
{
    @autoreleasepool {
        [NSApplication sharedApplication];
        [NSApp setActivationPolicy:NSApplicationActivationPolicyAccessory];
        NSWindow *win = [[NSWindow alloc] initWithContentRect:NSMakeRect(50, 50, 400, 300) styleMask:NSWindowStyleMaskTitled backing:NSBackingStoreBuffered defer:NO];
        win.releasedWhenClosed = NO;
        [win makeKeyAndOrderFront:nil];
        // read: 0 nothing, 1 control stringValue, 2 cell stringValue, 3 validateEditing, 4 display, 5 program sets, 6 cell objectValue
        for (int kind = 0; kind < 3; kind++) for (int read = 0; read < 7; read++) for (int twice = 0; twice < 2; twice++) {
            NSControl *c; NSCell *cell;
            if (kind == 0) { c = [[NSTextField alloc] initWithFrame:NSMakeRect(10, 10, 200, 24)]; cell = c.cell; c.stringValue = @"old"; }
            else if (kind == 1) { NSForm *f = [[NSForm alloc] initWithFrame:NSMakeRect(10, 10, 200, 60)]; [f addEntry:@"t"]; [f addEntry:@"u"]; cell = [f cellAtIndex:0]; cell.stringValue = @"old"; c = f; }
            else { NSSearchField *f = [[NSSearchField alloc] initWithFrame:NSMakeRect(10, 10, 200, 24)]; f.stringValue = @"old"; cell = f.cell; c = f; }
            [win.contentView addSubview:c];
            Obs *o = [Obs new];
            [c addObserver:o forKeyPath:@"stringValue" options:0 context:NULL];
            if (kind == 1) [(NSForm *)c selectTextAtIndex:0]; else [win makeFirstResponder:c];
            int editor = c.currentEditor != nil;
            type(c, @"new");
            int kvoTyped = o->n;
            const char *r = "-";
            switch (read) {
            case 1: r = w(c.stringValue); break;
            case 2: r = w(cell.stringValue); break;
            case 3: [c validateEditing]; break;
            case 4: [c display]; break;
            case 5: cell.stringValue = @"set"; break;
            case 6: r = w([cell.objectValue description]); break;
            }
            if (twice) type(c, @"abc");
            BOOL aborted = [c abortEditing];
            printf("kind=%d read=%d twice=%d editor=%d aborted=%d kvo=%d,%d read=%s after=%s cell=%s\n", kind, read, twice, editor, aborted, kvoTyped, o->n, r, w(c.stringValue), w(cell.stringValue));
            [c removeObserver:o forKeyPath:@"stringValue"];
            [c removeFromSuperview];
        }
        // Commit, for comparison, and a formatter.
        for (int f = 0; f < 2; f++) for (int read = 0; read < 2; read++) for (int end = 0; end < 2; end++) {
            NSTextField *t = [[NSTextField alloc] initWithFrame:NSMakeRect(10, 10, 200, 24)];
            if (f) t.formatter = [NSNumberFormatter new];
            t.integerValue = 5;
            [win.contentView addSubview:t];
            [win makeFirstResponder:t];
            type(t, @"7");
            int during = read ? (int)t.integerValue : -1;
            if (end) [win makeFirstResponder:nil]; else [t abortEditing];
            printf("number formatter=%d during=%d end=%d after=%d\n", f, during, end, (int)t.integerValue);
            [t removeFromSuperview];
        }
        // The Escape key's command.
        NSTextField *t = [[NSTextField alloc] initWithFrame:NSMakeRect(10, 10, 200, 24)];
        t.stringValue = @"old";
        [win.contentView addSubview:t];
        [win makeFirstResponder:t];
        type(t, @"new");
        [(NSTextView *)t.currentEditor doCommandBySelector:@selector(cancelOperation:)];
        printf("cancel editor=%d value=%s\n", t.currentEditor != nil, w(t.stringValue));
    }
    return 0;
}
