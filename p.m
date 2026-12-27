// Copyright (C) 2026 Lubos Dolezel
//
// The delegate protocols of text and controls declare the messages that Apple documents for them, and all are optional
// (https://developer.apple.com/documentation/appkit/nscontroltexteditingdelegate and /nstextfielddelegate, /nscomboboxdelegate,
// /nstextviewdelegate). This is a test of the headers: it does not compile if a message is missing or required, or if a
// protocol does not adopt the one it is documented to. It also checks that a text field and a matrix
// send the messages, and that a delegate can keep the editing from ending. Prints PASS.
// Build: clang -framework AppKit appkit-text-delegate-protocols.m (no ARC)
#pragma clang diagnostic error "-Wobjc-method-access"
#pragma clang diagnostic error "-Wprotocol"
#pragma clang diagnostic error "-Wincompatible-pointer-types"
#import <AppKit/AppKit.h>
#include <stdio.h>

void callControl(id<NSControlTextEditingDelegate> delegate, NSNotification *note) {
    [delegate controlTextDidBeginEditing: note];
    [delegate controlTextDidChange: note];
    [delegate controlTextDidEndEditing: note];
}

void callField(id<NSTextFieldDelegate> field, id<NSComboBoxDelegate> comboBox, id<NSSearchFieldDelegate> search, NSNotification *note) {
    id<NSTextFieldDelegate> also = comboBox;

    callControl(field, note);
    callControl(also, note);
    callControl(search, note);
    [comboBox comboBoxSelectionDidChange: note];
}

void callText(id<NSTextViewDelegate> delegate, NSTextView *view, NSNotification *note) {
    [delegate textDidChange: note];
    [delegate textViewDidChangeSelection: note];
    [delegate textView: view doCommandBySelector: @selector(insertNewline:)];
    [delegate textView: view shouldChangeTextInRange: NSMakeRange(0, 0) replacementString: @""];
    [delegate undoManagerForTextView: view];
}

// Implements nothing, which is allowed
@interface Empty : NSObject <NSTextFieldDelegate, NSComboBoxDelegate, NSTextViewDelegate>
@end
@implementation Empty
@end

@interface Recorder : NSObject <NSTextFieldDelegate> {
@public
    int began, changed, ended, mayBegin, mayEnd;
    BOOL refuses;
}
@end
@implementation Recorder
- (void) controlTextDidBeginEditing: (NSNotification *) note { began++; }
- (void) controlTextDidChange: (NSNotification *) note { changed++; }
- (void) controlTextDidEndEditing: (NSNotification *) note { ended++; }
- (BOOL) control: (NSControl *) control textShouldBeginEditing: (NSText *) editor { mayBegin++; return YES; }
- (BOOL) control: (NSControl *) control textShouldEndEditing: (NSText *) editor { mayEnd++; return !refuses; }
@end

// The controls declare what the field editor sends them, so that a subclass can call super
@interface Field : NSTextField
@end
@implementation Field
- (BOOL) textShouldBeginEditing: (NSText *) text { return [super textShouldBeginEditing: text]; }
- (BOOL) textShouldEndEditing: (NSText *) text { return [super textShouldEndEditing: text]; }
- (void) textDidBeginEditing: (NSNotification *) note { [super textDidBeginEditing: note]; }
- (void) textDidChange: (NSNotification *) note { [super textDidChange: note]; }
- (void) textDidEndEditing: (NSNotification *) note { [super textDidEndEditing: note]; }
@end
@interface Matrix : NSMatrix
@end
@implementation Matrix
- (BOOL) textShouldBeginEditing: (NSText *) text { return [super textShouldBeginEditing: text]; }
- (BOOL) textShouldEndEditing: (NSText *) text { return [super textShouldEndEditing: text]; }
- (void) textDidBeginEditing: (NSNotification *) note { [super textDidBeginEditing: note]; }
- (void) textDidChange: (NSNotification *) note { [super textDidChange: note]; }
- (void) textDidEndEditing: (NSNotification *) note { [super textDidEndEditing: note]; }
@end

static BOOL edit(NSWindow *window, NSControl *control, const char *name) {
    Recorder *recorder = [[[Recorder alloc] init] autorelease];

    [(NSTextField *) control setDelegate: (id) recorder];
    [[window contentView] addSubview: control];
    [window makeFirstResponder: control];
    [(NSTextView *) [control currentEditor] insertText: @"a" replacementRange: NSMakeRange(NSNotFound, 0)];
    recorder->refuses = YES;
    [window makeFirstResponder: nil];
    BOOL kept = [control currentEditor] != nil && recorder->ended == 0;
    recorder->refuses = NO;
    [window makeFirstResponder: nil];
    BOOL ended = [control currentEditor] == nil;
    [(NSTextField *) control setDelegate: nil];
    printf("%s: may begin %d, began %d, changed %d, may end %d, kept %d, ended %d %d\n", name, recorder->mayBegin, recorder->began,
           recorder->changed, recorder->mayEnd, kept, ended, recorder->ended);
    return recorder->mayBegin == 1 && recorder->began == 1 && recorder->changed == 1 && recorder->mayEnd == 2 && kept && ended && recorder->ended == 1;
}

int main(void) {
    @autoreleasepool {
        [NSApplication sharedApplication];
        NSWindow *window = [[NSWindow alloc] initWithContentRect: NSMakeRect(100, 100, 200, 100) styleMask: NSTitledWindowMask
                                                         backing: NSBackingStoreBuffered defer: NO];
        NSTextField *field = [[[Field alloc] initWithFrame: NSMakeRect(10, 10, 150, 24)] autorelease];
        NSTextFieldCell *cell = [[[NSTextFieldCell alloc] initTextCell: @""] autorelease];
        [cell setEditable: YES];
        NSMatrix *matrix = [[[Matrix alloc] initWithFrame: NSMakeRect(10, 50, 150, 24) mode: NSRadioModeMatrix prototype: cell
                                             numberOfRows: 1 numberOfColumns: 1] autorelease];
        BOOL passed = edit(window, field, "field");
        passed = edit(window, matrix, "matrix") && passed;

        printf("%s\n", passed ? "PASS" : "FAIL");
        return passed ? 0 : 1;
    }
}
