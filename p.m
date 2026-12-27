// Copyright (C) 2026 Lubos Dolezel
//
// Editing begins with the first change by the user. The delegate is asked before that, until it agrees, and it is asked before
// editing ends only if editing began (https://developer.apple.com/documentation/appkit/nstextdelegate and
// /nscontroltexteditingdelegate). Changes by the program do not begin editing. The order of the messages was observed on macOS
// 26.7.3. Prints PASS.
// Build: clang -framework AppKit appkit-text-begin-editing.m (no ARC)
#import <AppKit/AppKit.h>
#include <stdio.h>

static NSMutableString *messages;
static int failures;
static NSWindow *window;

@interface Delegate : NSObject {
@public
    BOOL refusesBegin, refusesEnd;
}
@end

@implementation Delegate
- (BOOL) mayBegin { [messages appendString: @"begin? "]; return !refusesBegin; }
- (BOOL) mayEnd { [messages appendString: @"end? "]; return !refusesEnd; }
- (BOOL) control: (NSControl *) control textShouldBeginEditing: (NSText *) editor { return [self mayBegin]; }
- (BOOL) control: (NSControl *) control textShouldEndEditing: (NSText *) editor { return [self mayEnd]; }
- (void) controlTextDidBeginEditing: (NSNotification *) note { [messages appendString: @"began "]; }
- (void) controlTextDidChange: (NSNotification *) note { [messages appendString: @"changed "]; }
- (void) controlTextDidEndEditing: (NSNotification *) note { [messages appendString: @"ended "]; }
- (BOOL) textShouldBeginEditing: (NSText *) text { return [self mayBegin]; }
- (BOOL) textShouldEndEditing: (NSText *) text { return [self mayEnd]; }
- (void) textDidBeginEditing: (NSNotification *) note { [messages appendString: @"began "]; }
- (void) textDidChange: (NSNotification *) note { [messages appendString: @"changed "]; }
- (void) textDidEndEditing: (NSNotification *) note { [messages appendString: @"ended "]; }
@end

// A text view that also tells when its text may change
@interface ChangeDelegate : Delegate
@end
@implementation ChangeDelegate
- (BOOL) textView: (NSTextView *) view shouldChangeTextInRange: (NSRange) range replacementString: (NSString *) string {
    [messages appendString: @"change? "];
    return YES;
}
@end

static NSTextView *editorOf(id view) {
    return [view isKindOfClass: [NSTextView class]] ? view : (NSTextView *) [view currentEditor];
}

static void type(id view, NSString *string) {
    [editorOf(view) insertText: string replacementRange: NSMakeRange(NSNotFound, 0)];
}

// The messages since the last call, and the text
static void expect(id view, const char *step, NSString *expected, NSString *text) {
    NSString *now = editorOf(view) != nil ? [editorOf(view) string] : [view stringValue];
    if (![messages isEqual: expected] || ![now isEqual: text]) {
        printf("FAIL %s, %s: \"%s\" \"%s\"\n", [NSStringFromClass([view class]) UTF8String], step, [messages UTF8String], [now UTF8String]);
        failures++;
    }
    [messages setString: @""];
}

static void test(id view, Delegate *delegate, NSString *change) {
    [view setDelegate: (id) delegate];
    [[window contentView] addSubview: view];

    [window makeFirstResponder: view];
    expect(view, "focus", @"", @"");
    delegate->refusesBegin = YES;
    type(view, @"a");
    expect(view, "type, refused", @"begin? ", @"");
    type(view, @"a");
    expect(view, "type again, refused", @"begin? ", @"");
    if ([editorOf(view) shouldChangeTextInRange: NSMakeRange(0, 0) replacementString: @"q"])
        [messages appendString: @"allowed "];
    expect(view, "shouldChangeTextInRange:, refused", @"begin? ", @"");
    [editorOf(view) setString: @"zz"];
    expect(view, "setString:", @"", @"zz");
    [editorOf(view) deleteBackward: nil];
    expect(view, "delete, refused", @"begin? ", @"zz");
    [window makeFirstResponder: nil];
    expect(view, "leave without editing", @"ended ", @"zz");

    delegate->refusesBegin = NO;
    [window makeFirstResponder: view];
    [editorOf(view) setSelectedRange: NSMakeRange(2, 0)];
    type(view, @"a");
    expect(view, "type", [NSString stringWithFormat: @"begin? began %@changed ", change], @"zza");
    type(view, @"b");
    expect(view, "type again", [NSString stringWithFormat: @"%@changed ", change], @"zzab");
    delegate->refusesEnd = YES;
    if ([window makeFirstResponder: nil])
        [messages appendString: @"left "];
    expect(view, "leave, refused", @"end? ", @"zzab");
    delegate->refusesEnd = NO;
    [window makeFirstResponder: nil];
    expect(view, "leave", @"end? ended ", @"zzab");
    [window makeFirstResponder: view];
    [window makeFirstResponder: nil];
    expect(view, "focus and leave", @"ended ", @"zzab");

    [view setDelegate: nil];
    [view removeFromSuperview];
}

int main(void) {
    @autoreleasepool {
        [NSApplication sharedApplication];
        messages = [[NSMutableString alloc] init];
        window = [[NSWindow alloc] initWithContentRect: NSMakeRect(100, 100, 300, 200) styleMask: NSTitledWindowMask
                                               backing: NSBackingStoreBuffered defer: NO];
        test([[[NSTextField alloc] initWithFrame: NSMakeRect(10, 10, 150, 24)] autorelease], [[[Delegate alloc] init] autorelease], @"");
        test([[[NSTextView alloc] initWithFrame: NSMakeRect(10, 10, 150, 80)] autorelease], [[[ChangeDelegate alloc] init] autorelease], @"change? ");
        printf("%s\n", failures ? "FAIL" : "PASS");
    }
    return failures != 0;
}
