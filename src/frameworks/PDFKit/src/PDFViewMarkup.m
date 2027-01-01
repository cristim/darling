// SPDX-License-Identifier: GPL-3.0-or-later
// Copyright (C) 2026 Darling Developers
// Marks the selected text: one markup annotation per page, one quadrilateral per line (ISO 32000-1,
// 12.5.6.10). Darling's own, for the markup control of AnnotationKit. Nothing writes the marks to the file.
// Test: tests/src/pdfkit_markup.m

#import <PDFKit/PDFAnnotation.h>
#import <PDFKit/PDFDocument.h>
#import <PDFKit/PDFPage.h>
#import <PDFKit/PDFSelection.h>
#import <PDFKit/PDFView.h>
#import "PDFPageInternal.h"
#import "PDFPageText.h"

// One action of the undo manager: takes the marks off their pages or puts them back. The undo manager
// keeps this object as the argument of the action, and so keeps the target alive.
@interface DarlingPDFMarks : NSObject
{
@public
    NSArray *_annotations, *_pages;
    NSArray *_recolored; // marks that were there, and the colour each does not have at the moment
    NSMutableArray *_colors;
    NSUndoManager *_undoManager; // not retained: it owns the action
    BOOL _shown;
}
- (void)_darlingToggle:(id)marks;
@end

@implementation DarlingPDFMarks

- (void)dealloc
{
    [_annotations release];
    [_pages release];
    [_recolored release];
    [_colors release];
    [super dealloc];
}

- (void)_darlingRegister
{
    [_undoManager registerUndoWithTarget:self selector:@selector(_darlingToggle:) object:self];
    // Darling's own wording
    [_undoManager setActionName:@"Text Mark"];
}

- (void)_darlingToggle:(id)marks
{
    (void)marks;
    for (NSUInteger i = 0; i < [_annotations count]; i++) {
        PDFPage *page = [_pages objectAtIndex:i];
        PDFAnnotation *annotation = [_annotations objectAtIndex:i];
        if (_shown)
            [page removeAnnotation:annotation];
        else
            [page addAnnotation:annotation];
    }
    // the annotation stays, with its note and who made it
    for (NSUInteger i = 0; i < [_recolored count]; i++) {
        PDFAnnotation *annotation = [_recolored objectAtIndex:i];
        id next = [_colors objectAtIndex:i];
        [_colors replaceObjectAtIndex:i withObject:[annotation color] ?: (id)[NSNull null]];
        [annotation setColor:next == [NSNull null] ? nil : next];
    }
    _shown = !_shown;
    [self _darlingRegister];
}

@end

// The corners in the order top left, top right, bottom left, bottom right of the text.
static void addQuadrilateral(NSMutableArray *points, CGRect box, NSUInteger turns)
{
    // around the box from its upper left, and where each corner of upright text is on that way
    NSPoint around[4] = {
        NSMakePoint(CGRectGetMinX(box), CGRectGetMaxY(box)), NSMakePoint(CGRectGetMaxX(box), CGRectGetMaxY(box)),
        NSMakePoint(CGRectGetMaxX(box), CGRectGetMinY(box)), NSMakePoint(CGRectGetMinX(box), CGRectGetMinY(box)),
    };
    static const int place[4] = {0, 1, 3, 2};
    for (int i = 0; i < 4; i++)
        [points addObject:[NSValue valueWithPoint:around[(place[i] + 4 - turns) % 4]]];
}

// One quadrilateral for the text of a range, without the white space at its ends, turned to the nearest
// quarter as its first glyph is written.
static CGRect addRange(NSMutableArray *points, PDFPage *page, NSRange range)
{
    PDFPageText *text = [page _pageText];
    NSString *string = [text string];
    NSCharacterSet *space = [NSCharacterSet whitespaceAndNewlineCharacterSet];
    CGRect box = CGRectNull;
    CGFloat angle = 0;
    for (NSUInteger i = range.location; i < NSMaxRange(range); i++) {
        CGRect glyph = [text boundsAtIndex:i];
        // an empty box is also what the reader keeps for one that is not finite
        if ([space characterIsMember:[string characterAtIndex:i]] || CGRectIsEmpty(glyph))
            continue;
        if (CGRectIsNull(box))
            angle = [text angleAtIndex:i];
        box = CGRectUnion(box, glyph);
    }
    if (!CGRectIsNull(box))
        addQuadrilateral(points, box, (NSUInteger)(lround(angle / M_PI_2) + 4) % 4);
    return box;
}

static BOOL samePoint(NSPoint a, NSPoint b)
{
    return fabs(a.x - b.x) < 0.01 && fabs(a.y - b.y) < 0.01;
}

// The mark of this kind that is on exactly these words already, or nil.
static PDFAnnotation *markOnSameText(PDFPage *page, NSString *type, NSRect bounds, NSArray *points)
{
    for (PDFAnnotation *annotation in [page annotations]) {
        NSArray *other = [annotation quadrilateralPoints];
        if (![[annotation type] isEqualToString:type] || [other count] != [points count]
                || !samePoint([annotation bounds].origin, bounds.origin))
            continue;
        NSUInteger i = 0;
        while (i < [points count] && samePoint([[other objectAtIndex:i] pointValue], [[points objectAtIndex:i] pointValue]))
            i++;
        if (i == [points count])
            return annotation;
    }
    return nil;
}

@implementation PDFView (DarlingMarkup)

- (BOOL)_darlingCanMarkSelection
{
    NSString *selected = [[self currentSelection] string];
    return [self document] != nil && [[selected stringByTrimmingCharactersInSet:
        [NSCharacterSet whitespaceAndNewlineCharacterSet]] length] > 0;
}

// NO when nothing was marked. The subtype is Highlight, Underline or StrikeOut.
- (BOOL)_darlingMarkSelectionWithType:(NSString *)type color:(NSColor *)color
{
    if (![self _darlingCanMarkSelection])
        return NO;
    NSArray *lines = [[self currentSelection] selectionsByLine];
    DarlingPDFMarks *marks = [[[DarlingPDFMarks alloc] init] autorelease];
    NSMutableArray *annotations = [NSMutableArray array], *pages = [NSMutableArray array];
    NSMutableArray *recolored = [NSMutableArray array], *colors = [NSMutableArray array];
    BOOL there = NO;
    for (PDFPage *page in [[self currentSelection] pages]) {
        if ([page document] != [self document])
            continue;
        CGRect bounds = CGRectNull;
        NSMutableArray *points = [NSMutableArray array];
        for (PDFSelection *line in lines) {
            // apart on a line, each part has its own, so that none covers what is between them
            for (NSUInteger i = 0; i < [line numberOfTextRangesOnPage:page]; i++)
                bounds = CGRectUnion(bounds, addRange(points, page, [line rangeAtIndex:i onPage:page]));
        }
        if ([points count] == 0)
            continue;
        for (NSUInteger i = 0; i < [points count]; i++) {
            NSPoint point = [[points objectAtIndex:i] pointValue];
            [points replaceObjectAtIndex:i withObject:[NSValue valueWithPoint:
                NSMakePoint(point.x - bounds.origin.x, point.y - bounds.origin.y)]];
        }
        PDFAnnotation *old = markOnSameText(page, type, NSRectFromCGRect(bounds), points);
        if (old != nil) {
            there = YES;
            if (![[old color] isEqual:color]) {
                [recolored addObject:old];
                [colors addObject:[old color] ?: (id)[NSNull null]];
                [old setColor:color];
            }
            continue;
        }
        PDFAnnotation *annotation = [[[PDFAnnotation alloc] initWithBounds:NSRectFromCGRect(bounds)
            forType:type withProperties:nil] autorelease];
        [annotation setQuadrilateralPoints:points];
        [annotation setColor:color];
        [annotation setModificationDate:[NSDate date]];
        [page addAnnotation:annotation];
        // a locked page takes none
        if ([annotation page] != page)
            continue;
        [annotations addObject:annotation];
        [pages addObject:page];
    }
    if ([annotations count] == 0 && [recolored count] == 0) {
        if (there)
            [self clearSelection];
        return there;
    }
    marks->_annotations = [annotations copy];
    marks->_pages = [pages copy];
    marks->_recolored = [recolored copy];
    marks->_colors = [colors retain];
    marks->_undoManager = [[self window] undoManager];
    marks->_shown = YES;
    // an NSDocument counts this as a change of the document
    [marks _darlingRegister];
    // GUESS: the selection goes, so that the mark is seen
    [self clearSelection];
    return YES;
}

@end
