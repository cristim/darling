// CFLAGS: -fno-objc-arc -framework Foundation -framework AppKit -framework CoreGraphics -framework PDFKit -lobjc
// SPDX-License-Identifier: GPL-3.0-only
// Copyright (C) 2026 Darling Developers
//
// Marking the selected words of a PDFView with the control of AnnotationKit's toolbar type 12. The control is taken
// from a controller of its own, which no view was given to, and put into a window. Needs a window server.
// AnnotationKit is 64-bit only, so the 32-bit build is skipped.
// At size 10 a glyph is 5 by 10 (a space 2.5 wide), from 2 below the baseline.
#import <AppKit/AppKit.h>
#import <PDFKit/PDFKit.h>
#import <objc/message.h>
#import "pdfkit_page_helpers.h"

static int redraws;
@interface Watcher : NSObject
@end
@implementation Watcher
- (void)changed:(NSNotification *)notification { redraws++; }
@end

static BOOL gone;
@interface Mortal : PDFView
@end
@implementation Mortal
- (void)dealloc
{
    gone = YES;
    [super dealloc];
}
@end

@interface MarkedDocument : NSDocument
@end
@implementation MarkedDocument
@end

static void spin(void)
{
    // the undo manager closes its group, which is what an NSDocument counts
    [[NSRunLoop currentRunLoop] runUntilDate:[NSDate dateWithTimeIntervalSinceNow:0.2]];
}

static PDFDocument *twoPages(NSString *entries)
{
    return documentOf([PDFDocument class], [NSArray arrayWithObjects:
        @"BT /F1 10 Tf 10 50 Td (abc abc) Tj 0 -20 Td (xyz) Tj ET", @"BT /F1 10 Tf 10 50 Td (ABC) Tj ET", nil],
        entries);
}

static NSWindow *window(void)
{
    NSWindow *window = [[NSWindow alloc] initWithContentRect:NSMakeRect(0, 0, 300, 340)
        styleMask:NSTitledWindowMask backing:NSBackingStoreBuffered defer:NO];
    [window setReleasedWhenClosed:NO];
    return window;
}

static PDFView *viewIn(NSWindow *window, PDFDocument *document)
{
    PDFView *view = [[[PDFView alloc] initWithFrame:NSMakeRect(0, 0, 300, 300)] autorelease];
    [[window contentView] addSubview:view];
    [view setDocument:document];
    return view;
}

// The container of the control, from a controller that no view was given to.
static NSView *container(void)
{
    id controller = [[[NSClassFromString(@"AKController") alloc] init] autorelease];
    return ((id (*)(id, SEL, unsigned long, unsigned long))objc_msgSend)(controller,
        sel_registerName("toolbarButtonItemOfType:style:"), 12, 0);
}

static void put(NSView *view, NSWindow *window)
{
    [view setFrameOrigin:NSMakePoint(0, 310)];
    [[window contentView] addSubview:view];
}

static void selectAll(PDFView *view)
{
    [view setCurrentSelection:[[view document] selectionForEntireDocument]];
}

static void press(NSSegmentedControl *control, NSInteger segment)
{
    [control setSelectedSegment:segment];
    [NSApp sendAction:[control action] to:[control target] from:control];
}

static NSMenuItem *entry(NSSegmentedControl *control, NSUInteger index)
{
    return [[control menuForSegment:1] itemAtIndex:index];
}

// As Darling delivers a choice: from the entry, then from the control with its second segment.
static void choose(NSSegmentedControl *control, NSUInteger index)
{
    NSMenuItem *item = entry(control, index);
    [NSApp sendAction:[item action] to:[item target] from:item];
    press(control, 1);
}

static BOOL offered(NSSegmentedControl *control, NSUInteger index)
{
    NSMenuItem *item = entry(control, index);
    return [(id)[item target] validateMenuItem:item];
}

static NSUInteger count(PDFDocument *document, NSUInteger page)
{
    return [[[document pageAtIndex:page] annotations] count];
}

static PDFAnnotation *last(PDFDocument *document, NSUInteger page)
{
    return [[[document pageAtIndex:page] annotations] lastObject];
}

// The corner in page coordinates.
static BOOL corner(PDFAnnotation *annotation, NSUInteger index, CGFloat x, CGFloat y)
{
    NSArray *points = [annotation quadrilateralPoints];
    if (index >= [points count])
        return NO;
    NSPoint point = [[points objectAtIndex:index] pointValue];
    NSPoint origin = [annotation bounds].origin;
    return fabs(origin.x + point.x - x) < 0.01 && fabs(origin.y + point.y - y) < 0.01;
}

static void marks(void)
{
    NSWindow *shown = window();
    PDFDocument *document = twoPages(@"");
    PDFView *view = viewIn(shown, document);
    NSView *holder = container();
    put(holder, shown);
    NSSegmentedControl *control = [[holder subviews] lastObject];
    CHECK([control isKindOfClass:[NSSegmentedControl class]]);

    // no selection
    CHECK(!offered(control, 0));
    press(control, 0);
    CHECK(count(document, 0) == 0 && count(document, 1) == 0);

    // only a space, then only a line break
    [view setCurrentSelection:[[document pageAtIndex:0] selectionForRange:NSMakeRange(3, 1)]];
    CHECK(!offered(control, 0));
    [view setCurrentSelection:[[document pageAtIndex:0] selectionForRange:NSMakeRange(7, 1)]];
    CHECK(!offered(control, 0));
    press(control, 0);
    CHECK(count(document, 0) == 0);

    // two lines on the first page and one on the second
    selectAll(view);
    CHECK(offered(control, 0));
    // the menu alone marks nothing
    press(control, 1);
    CHECK(count(document, 0) == 0);
    press(control, 0);
    CHECK(count(document, 0) == 1 && count(document, 1) == 1);
    PDFAnnotation *first = last(document, 0), *second = last(document, 1);
    CHECK([[first type] isEqualToString:@"Highlight"]);
    CHECK([[first quadrilateralPoints] count] == 8 && [[second quadrilateralPoints] count] == 4);
    CHECK(corner(first, 0, 10, 58) && corner(first, 1, 42.5, 58) && corner(first, 2, 10, 48) && corner(first, 3, 42.5, 48));
    CHECK(corner(first, 4, 10, 38) && corner(first, 5, 25, 38) && corner(first, 6, 10, 28) && corner(first, 7, 25, 28));
    CHECK(corner(second, 0, 10, 58) && corner(second, 3, 25, 48));
    CHECK([[first color] redComponent] > 0.9 && [[first color] blueComponent] < 0.5);
    CHECK([[[view currentSelection] pages] count] == 0);

    // one mark for one choice; the button repeats it
    selectAll(view);
    choose(control, 6);
    CHECK(count(document, 0) == 2 && [[last(document, 0) type] isEqualToString:@"Underline"]);
    selectAll(view);
    choose(control, 7);
    CHECK(count(document, 0) == 3 && [[last(document, 0) type] isEqualToString:@"StrikeOut"]);

    // the same words again: nothing is stacked, and another colour takes the place of the first
    selectAll(view);
    press(control, 0);
    CHECK(count(document, 0) == 3 && count(document, 1) == 3);
    // the marks so far are one group for the undo manager; the next is its own
    spin();
    selectAll(view);
    choose(control, 1);
    CHECK(count(document, 0) == 3 && [[[document pageAtIndex:0] annotations] objectAtIndex:0] == first);
    CHECK([[first color] greenComponent] > [[first color] redComponent]);
    spin();
    [[shown undoManager] undo];
    CHECK(count(document, 0) == 3 && [[[document pageAtIndex:0] annotations] containsObject:first]);
    CHECK([[first color] redComponent] > [[first color] greenComponent]);

    // two words of a line with one between them that is not selected
    PDFSelection *apart = [[document pageAtIndex:0] selectionForRange:NSMakeRange(0, 1)];
    [apart addSelection:[[document pageAtIndex:0] selectionForRange:NSMakeRange(4, 3)]];
    [view setCurrentSelection:apart];
    press(control, 0);
    PDFAnnotation *parts = last(document, 0);
    CHECK([[parts quadrilateralPoints] count] == 8 && corner(parts, 1, 15, 58) && corner(parts, 4, 27.5, 58));
    [shown close];
}

// The corners follow the text, not the turn of the page. By hand: at size 10 a glyph is 5 along the text, and
// reaches 8 above its baseline and 2 below. Written from (10, 50) to the right, three glyphs lie from x 10 to 25
// and y 48 to 58. Up from (50, 10), their top to the left: x 42 to 52, y 10 to 25. Upside down from (50, 50):
// x 35 to 50, y 42 to 52. Down from (50, 50), their top to the right: x 48 to 58, y 35 to 50.
static void turned(void)
{
    NSWindow *shown = window();
    PDFDocument *document = documentOf([PDFDocument class], [NSArray arrayWithObjects:
        @"BT /F1 10 Tf 10 50 Td (ABC) Tj ET",
        @"BT /F1 10 Tf 0 1 -1 0 50 10 Tm (ABC) Tj ET",
        @"BT /F1 10 Tf -1 0 0 -1 50 50 Tm (ABC) Tj ET",
        @"BT /F1 10 Tf 0 -1 1 0 50 50 Tm (ABC) Tj ET",
        // painted from right to left, each glyph left of the one before
        @"BT /F1 10 Tf 20 50 Td (C) Tj -5 0 Td (B) Tj -5 0 Td (A) Tj ET",
        // a raised digit drawn back over its letter: almost straight above it
        @"BT /F1 10 Tf 10 50 Td [(i) 400] TJ 4 Ts (2) Tj ET", nil], @"/Rotate 90");
    PDFView *view = viewIn(shown, document);
    NSView *holder = container();
    put(holder, shown);
    NSSegmentedControl *control = [[holder subviews] lastObject];
    selectAll(view);
    press(control, 0);
    PDFAnnotation *right = last(document, 0), *up = last(document, 1), *over = last(document, 2),
        *down = last(document, 3), *backwards = last(document, 4), *raised = last(document, 5);
    CHECK(corner(right, 0, 10, 58) && corner(right, 1, 25, 58) && corner(right, 2, 10, 48) && corner(right, 3, 25, 48));
    CHECK(corner(up, 0, 42, 10) && corner(up, 1, 42, 25) && corner(up, 2, 52, 10) && corner(up, 3, 52, 25));
    CHECK(corner(over, 0, 50, 42) && corner(over, 1, 35, 42) && corner(over, 2, 50, 52) && corner(over, 3, 35, 52));
    CHECK(corner(down, 0, 58, 50) && corner(down, 1, 58, 35) && corner(down, 2, 48, 50) && corner(down, 3, 48, 35));
    CHECK(corner(backwards, 0, 10, 58) && corner(backwards, 1, 25, 58) && corner(backwards, 2, 10, 48));
    CHECK(corner(raised, 0, 10, 62) && corner(raised, 1, 16, 62) && corner(raised, 2, 10, 48) && corner(raised, 3, 16, 48));
    // one glyph
    [view setCurrentSelection:[[document pageAtIndex:1] selectionForRange:NSMakeRange(0, 1)]];
    press(control, 0);
    PDFAnnotation *one = last(document, 1);
    CHECK(corner(one, 0, 42, 10) && corner(one, 1, 42, 15) && corner(one, 2, 52, 10) && corner(one, 3, 52, 15));
    [shown close];
}

// A mark that the file has is recoloured as it is: it keeps its note, its pop-up and who made it.
static void recolored(void)
{
    NSWindow *shown = window();
    PDFPage *page = annotatedPage(@"/Resources << /Font << /F1 5 0 R >> >> /Annots [6 0 R 7 0 R]",
        @"BT /F1 10 Tf 10 50 Td (ABC) Tj ET", [NSArray arrayWithObjects:font(@"/Encoding /WinAnsiEncoding"),
        @"<< /Type /Annot /Subtype /Highlight /Rect [10 48 25 58] /QuadPoints [10 58 25 58 10 48 25 48] "
        @"/C [1 0 0] /Contents (note) /T (someone) /Popup 7 0 R >>",
        @"<< /Type /Annot /Subtype /Popup /Rect [0 0 10 10] /Parent 6 0 R >>", nil]);
    PDFDocument *document = [page document];
    PDFView *view = viewIn(shown, document);
    NSView *holder = container();
    put(holder, shown);
    NSUInteger had = count(document, 0);
    PDFAnnotation *mark = [[page annotations] objectAtIndex:0];
    PDFAnnotation *popup = [mark popup];
    CHECK(popup != nil);
    spin();
    selectAll(view);
    choose([[holder subviews] lastObject], 1);
    CHECK(count(document, 0) == had && [[page annotations] objectAtIndex:0] == mark);
    CHECK([[mark color] greenComponent] > [[mark color] redComponent]);
    CHECK([[mark contents] isEqualToString:@"note"] && [[mark userName] isEqualToString:@"someone"] && [mark popup] == popup);
    spin();
    [[shown undoManager] undo];
    CHECK(count(document, 0) == had && [[mark color] redComponent] > 0.9 && [[mark color] greenComponent] < 0.1);
    [[shown undoManager] redo];
    CHECK(count(document, 0) == had && [[mark color] greenComponent] > [[mark color] redComponent]);
    CHECK([[mark contents] isEqualToString:@"note"] && [mark popup] == popup);
    [shown close];
}

static void undoAndRedo(void)
{
    NSWindow *shown = window();
    MarkedDocument *file = [[[MarkedDocument alloc] init] autorelease];
    NSWindowController *controller = [[[NSWindowController alloc] initWithWindow:shown] autorelease];
    [file addWindowController:controller];
    PDFDocument *document = twoPages(@"");
    PDFView *view = viewIn(shown, document);
    NSView *holder = container();
    put(holder, shown);
    spin();
    CHECK(![file isDocumentEdited]);
    selectAll(view);
    choose([[holder subviews] lastObject], 6);
    spin();
    CHECK(count(document, 0) == 1 && count(document, 1) == 1);
    CHECK([file isDocumentEdited]);
    CHECK([[shown undoManager] canUndo]);
    [[shown undoManager] undo];
    spin();
    CHECK(count(document, 0) == 0 && count(document, 1) == 0);
    CHECK(![file isDocumentEdited]);
    CHECK([[shown undoManager] canRedo]);
    [[shown undoManager] redo];
    spin();
    CHECK(count(document, 0) == 1 && count(document, 1) == 1);
    CHECK([file isDocumentEdited]);
    [[shown undoManager] undo];
    spin();
    CHECK(count(document, 0) == 0 && count(document, 1) == 0);
    [file removeWindowController:controller];
    [shown close];
}

static void twoWindows(void)
{
    NSWindow *one = window(), *other = window();
    PDFDocument *first = twoPages(@""), *second = twoPages(@"");
    PDFView *firstView = viewIn(one, first), *secondView = viewIn(other, second);
    selectAll(firstView);
    selectAll(secondView);
    NSView *holder = container();
    NSSegmentedControl *control = [[holder subviews] lastObject];
    // in no window
    CHECK(!offered(control, 0));
    press(control, 0);
    CHECK(count(first, 0) == 0 && count(second, 0) == 0);
    put(holder, other);
    press(control, 0);
    CHECK(count(first, 0) == 0 && count(second, 0) == 1);
    put(holder, one);
    press(control, 0);
    CHECK(count(first, 0) == 1 && count(second, 0) == 1);

    // hidden, then with another document's selection
    selectAll(secondView);
    put(holder, other);
    [secondView setHidden:YES];
    CHECK(!offered(control, 0));
    [secondView setHidden:NO];
    CHECK(offered(control, 0));
    [secondView setCurrentSelection:[first selectionForEntireDocument]];
    press(control, 0);
    CHECK(count(first, 0) == 1);
    put(holder, one);

    // of two views in a window the one with the keyboard is the only one that counts
    PDFDocument *third = twoPages(@"");
    PDFView *beside = viewIn(one, third);
    [firstView clearSelection];
    selectAll(beside);
    CHECK([one makeFirstResponder:firstView] && !offered(control, 0));
    CHECK([one makeFirstResponder:beside] && offered(control, 0));
    selectAll(firstView);
    press(control, 0);
    CHECK(count(third, 0) == 1 && count(first, 0) == 1);
    [beside removeFromSuperview];

    // the view leaves the window
    selectAll(firstView);
    [firstView removeFromSuperview];
    CHECK(!offered(control, 0));
    press(control, 0);
    CHECK(count(first, 0) == 1);
    [one close];
    [other close];
}

// The view is told to draw again, and the control's list of views does not keep it alive.
static void redrawnAndReleased(void)
{
    NSWindow *shown = window();
    PDFDocument *document = twoPages(@"");
    Watcher *watcher = [[[Watcher alloc] init] autorelease];
    NSView *holder = container();
    put(holder, shown);
    @autoreleasepool {
        Mortal *view = [[Mortal alloc] initWithFrame:NSMakeRect(0, 0, 300, 300)];
        [[shown contentView] addSubview:view];
        [view setDocument:document];
        [[NSNotificationCenter defaultCenter] addObserver:watcher selector:@selector(changed:)
            name:PDFViewAnnotationsDidChangeNotification object:view];
        selectAll(view);
        press([[holder subviews] lastObject], 0);
        CHECK(redraws > 0);
        [[NSNotificationCenter defaultCenter] removeObserver:watcher];
        [view removeFromSuperview];
        [view release];
    }
    spin();
    CHECK(gone);
    CHECK(!offered([[holder subviews] lastObject], 0));
    [shown close];
}

int main(void)
{
#if !__LP64__
    printf("SKIP: AnnotationKit is 64-bit only\n");
    return 77;
#endif
    @autoreleasepool {
        [NSApplication sharedApplication];
        ((void (*)(id, SEL))objc_msgSend)([PDFView class], sel_registerName("EnableAnnotationKit"));
        @autoreleasepool { marks(); }
        @autoreleasepool { turned(); }
        @autoreleasepool { recolored(); }
        @autoreleasepool { undoAndRedo(); }
        @autoreleasepool { twoWindows(); }
        @autoreleasepool { redrawnAndReleased(); }
    }
    printf("%s: pdfkit_markup, %d failures\n", failures ? "FAIL" : "PASS", failures);
    return failures != 0;
}
