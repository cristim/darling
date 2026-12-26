/*
 This file is part of Darling.

 Copyright (C) 2019 Lubos Dolezel

 Darling is free software: you can redistribute it and/or modify
 it under the terms of the GNU General Public License as published by
 the Free Software Foundation, either version 3 of the License, or
 (at your option) any later version.

 Darling is distributed in the hope that it will be useful,
 but WITHOUT ANY WARRANTY; without even the implied warranty of
 MERCHANTABILITY or FITNESS FOR A PARTICULAR PURPOSE.  See the
 GNU General Public License for more details.

 You should have received a copy of the GNU General Public License
 along with Darling.  If not, see <http://www.gnu.org/licenses/>.
*/

#import <PDFKit/PDFView.h>
#import <PDFKit/PDFSelection.h>
#import <darling-stub-forwarding.h>
#import <objc/runtime.h>
#include <math.h>

// The strings are the ones Apple's library holds, read with dlsym.
// Test: tests/src/pdfkit_documented_constants.m
NSNotificationName const PDFViewAnnotationHitNotification = @"PDFViewAnnotationHit";
NSNotificationName const PDFViewAnnotationWillHitNotification = @"PDFViewAnnotationWillHit";
NSNotificationName const PDFViewChangedHistoryNotification = @"PDFViewChangedHistory";
NSNotificationName const PDFViewCopyPermissionNotification = @"PDFViewCopyPermission";
NSNotificationName const PDFViewDisplayBoxChangedNotification = @"PDFViewDisplayBoxChanged";
NSNotificationName const PDFViewDisplayModeChangedNotification = @"PDFViewDisplayModeChanged";
NSNotificationName const PDFViewPrintPermissionNotification = @"PDFViewPrintPermission";
NSNotificationName const PDFViewScaleChangedNotification = @"PDFViewScaleChanged";

// The documentation gives no string values for these notification names. They are the strings macOS
// 26.7.3 and 10.14.4 report for these constants (black-box observation); they do not follow the
// symbol names. Test: tests/src/pdfkit_constants.m
NSNotificationName const PDFViewDocumentChangedNotification = @"PDFViewChangedDocument";
NSNotificationName const PDFViewPageChangedNotification = @"PDFViewChangedPage";
NSNotificationName const PDFViewSelectionChangedNotification = @"PDFViewSelectionChanged";
NSNotificationName const PDFViewVisiblePagesChangedNotification = @"PDFViewVisiblePagesChanged";

static NSInteger pageRotation90(PDFPage *page)
{
    NSInteger r = [page rotation] % 360;
    if (r < 0)
        r += 360;
    return ((r + 45) / 90 * 90) % 360;
}

static NSSize rotatedBoxSize(CGRect boxRect, NSInteger rot)
{
    return (rot == 90 || rot == 270)
        ? NSMakeSize(boxRect.size.height, boxRect.size.width)
        : NSMakeSize(boxRect.size.width, boxRect.size.height);
}


- (void)_initDefaults
{
    _displayMode = kPDFDisplaySinglePageContinuous;
    _displayBox = kPDFDisplayBoxCropBox;
    _displaysPageBreaks = YES;
    _pageBreakMargins = NSEdgeInsetsMake(4.0, 4.0, 4.0, 4.0);
    _autoScales = NO;
    _scaleFactor = 1.0;
    _minScaleFactor = 0.1;
    _maxScaleFactor = 20.0;
    _backgroundColor = [[NSColor grayColor] retain];
}

- (instancetype)initWithFrame:(NSRect)frameRect
{
    if ((self = [super initWithFrame:frameRect]))
        [self _initDefaults];
    return self;
}

- (instancetype)initWithCoder:(NSCoder *)coder
{
    if ((self = [super initWithCoder:coder])) {
        [self _initDefaults];
        if ([coder allowsKeyedCoding]) {
            if ([coder containsValueForKey:@"PDFView.displayMode"]) {
                PDFDisplayMode mode = (PDFDisplayMode)[coder decodeIntegerForKey:@"PDFView.displayMode"];
                if (mode >= kPDFDisplaySinglePage && mode <= kPDFDisplayTwoUpContinuous)
                    _displayMode = mode;
            }
            if ([coder containsValueForKey:@"PDFView.displayBox"]) {
                PDFDisplayBox box = (PDFDisplayBox)[coder decodeIntegerForKey:@"PDFView.displayBox"];
                if (box >= kPDFDisplayBoxMediaBox && box <= kPDFDisplayBoxArtBox)
                    _displayBox = box;
            }
            if ([coder containsValueForKey:@"PDFView.displaysPageBreaks"])
                _displaysPageBreaks = [coder decodeBoolForKey:@"PDFView.displaysPageBreaks"];
            if ([coder containsValueForKey:@"PDFView.displaysAsBook"])
                _displaysAsBook = [coder decodeBoolForKey:@"PDFView.displaysAsBook"];
            if ([coder containsValueForKey:@"PDFView.autoScales"])
                _autoScales = [coder decodeBoolForKey:@"PDFView.autoScales"];
            if ([coder containsValueForKey:@"PDFView.minScaleFactor"]) {
                CGFloat minS = (CGFloat)[coder decodeDoubleForKey:@"PDFView.minScaleFactor"];
                if (isfinite(minS) && minS > 0.0) _minScaleFactor = minS;
            }
            if ([coder containsValueForKey:@"PDFView.maxScaleFactor"]) {
                CGFloat maxS = (CGFloat)[coder decodeDoubleForKey:@"PDFView.maxScaleFactor"];
                if (isfinite(maxS) && maxS > 0.0) _maxScaleFactor = maxS;
            }
            if (_maxScaleFactor < _minScaleFactor)
                _maxScaleFactor = _minScaleFactor;
            if ([coder containsValueForKey:@"PDFView.scaleFactor"])
                _scaleFactor = [self _clampedScale:(CGFloat)[coder decodeDoubleForKey:@"PDFView.scaleFactor"]];
            _scaleFactor = [self _clampedScale:_scaleFactor];
            NSColor *bg = [coder decodeObjectForKey:@"PDFView.backgroundColor"];
            if ([bg isKindOfClass:[NSColor class]]) {
                [bg retain];
                [_backgroundColor release];
                _backgroundColor = bg;
            }
        }
    }
    return self;
}

- (void)encodeWithCoder:(NSCoder *)coder
{
    [super encodeWithCoder:coder];
    if ([coder allowsKeyedCoding]) {
        [coder encodeInteger:_displayMode forKey:@"PDFView.displayMode"];
        [coder encodeInteger:_displayBox forKey:@"PDFView.displayBox"];
        [coder encodeBool:_displaysPageBreaks forKey:@"PDFView.displaysPageBreaks"];
        [coder encodeBool:_displaysAsBook forKey:@"PDFView.displaysAsBook"];
        [coder encodeBool:_autoScales forKey:@"PDFView.autoScales"];
        [coder encodeDouble:(double)_minScaleFactor forKey:@"PDFView.minScaleFactor"];
        [coder encodeDouble:(double)_maxScaleFactor forKey:@"PDFView.maxScaleFactor"];
        [coder encodeDouble:(double)_scaleFactor forKey:@"PDFView.scaleFactor"];
        if (_backgroundColor != nil)
            [coder encodeObject:_backgroundColor forKey:@"PDFView.backgroundColor"];
    }
}

- (void)dealloc
{
    objc_storeWeak(&_delegate, nil);
    [_document release];
    [_currentPage release];
    [_backgroundColor release];
    [_currentSelection release];
    [super dealloc];
}

- (void)_postNotification:(NSNotificationName)name
{
    [[NSNotificationCenter defaultCenter] postNotificationName:name object:self];
}

- (CGFloat)_clampedScale:(CGFloat)scale
{
    if (!isfinite(scale) || scale <= 0.0)
        return _scaleFactor;
    if (scale < _minScaleFactor)
        return _minScaleFactor;
    if (scale > _maxScaleFactor)
        return _maxScaleFactor;
    return scale;
}

- (void)_applyScale:(CGFloat)newScale
{
    CGFloat clamped = [self _clampedScale:newScale];
    if (fabs(clamped - _scaleFactor) > 1e-6) {
        _scaleFactor = clamped;
        [self setNeedsDisplay:YES];
        [self _postNotification:PDFViewScaleChangedNotification];
    }
}

- (void)_updateAutoScale
{
    if (!_autoScales || _currentPage == nil)
        return;
    CGFloat fit = [self scaleFactorForSizeToFit];
    if (isfinite(fit) && fit > 0.0)
        [self _applyScale:fit];
}

- (NSRect)_pageRectInView:(PDFPage *)page
{
    if (page == nil)
        return NSZeroRect;
    CGRect boxRect = [page boundsForBox:_displayBox];
    NSSize size = rotatedBoxSize(boxRect, pageRotation90(page));
    CGFloat w = size.width * _scaleFactor;
    CGFloat h = size.height * _scaleFactor;
    NSRect bounds = [self bounds];
    return NSMakeRect(bounds.origin.x + (bounds.size.width - w) * 0.5,
                      bounds.origin.y + (bounds.size.height - h) * 0.5,
                      w, h);
}

- (PDFDocument *)document { return _document; }

- (void)setDocument:(PDFDocument *)document
{
    if (document == _document)
        return;
    PDFDocument *oldDoc = _document;
    PDFPage *oldPage = _currentPage;
    PDFSelection *oldSel = _currentSelection;
    PDFPage *newPage = ([document pageCount] > 0) ? [[document pageAtIndex:0] retain] : nil;
    _document = [document retain];
    _currentPage = newPage;
    _currentSelection = nil;
    BOOL pageChanged = (oldPage != newPage);
    BOOL selChanged = (oldSel != nil);
    [oldDoc release];
    [oldPage release];
    [oldSel release];
    [self _updateAutoScale];
    [self setNeedsDisplay:YES];
    [self _postNotification:PDFViewDocumentChangedNotification];
    if (selChanged && _currentSelection == nil)
        [self _postNotification:PDFViewSelectionChangedNotification];
    if (pageChanged && _currentPage == newPage) {
        [self _postNotification:PDFViewPageChangedNotification];
        [self _postNotification:PDFViewVisiblePagesChangedNotification];
    }
}

- (PDFPage *)currentPage { return _currentPage; }

- (PDFDestination *)currentDestination
{
    if (_currentPage == nil)
        return nil;
    CGRect boxRect = [_currentPage boundsForBox:_displayBox];
    return [[[PDFDestination alloc] initWithPage:_currentPage
                                         atPoint:CGPointMake(boxRect.origin.x, CGRectGetMaxY(boxRect))] autorelease];
}

- (NSArray<PDFPage *> *)visiblePages
{
    return (_currentPage != nil) ? [NSArray arrayWithObject:_currentPage] : [NSArray array];
}

- (id<PDFViewDelegate>)delegate { return objc_loadWeak(&_delegate); }
- (void)setDelegate:(id<PDFViewDelegate>)delegate { objc_storeWeak(&_delegate, delegate); }

- (PDFDisplayMode)displayMode { return _displayMode; }

- (void)setDisplayMode:(PDFDisplayMode)displayMode
{
    if (displayMode < kPDFDisplaySinglePage || displayMode > kPDFDisplayTwoUpContinuous ||
        displayMode == _displayMode)
        return;
    _displayMode = displayMode;
    [self setNeedsDisplay:YES];
    [self _postNotification:PDFViewDisplayModeChangedNotification];
}

- (PDFDisplayBox)displayBox { return _displayBox; }

- (void)setDisplayBox:(PDFDisplayBox)displayBox
{
    if (displayBox < kPDFDisplayBoxMediaBox || displayBox > kPDFDisplayBoxArtBox) {
        [NSException raise:NSRangeException format:@"setDisplayBox: box is out of range"];
        return;
    }
    if (displayBox == _displayBox)
        return;
    _displayBox = displayBox;
    [self _updateAutoScale];
    [self setNeedsDisplay:YES];
    [self _postNotification:PDFViewDisplayBoxChangedNotification];
}

- (BOOL)displaysPageBreaks { return _displaysPageBreaks; }
- (void)setDisplaysPageBreaks:(BOOL)displaysPageBreaks { _displaysPageBreaks = displaysPageBreaks; [self setNeedsDisplay:YES]; }
- (NSEdgeInsets)pageBreakMargins { return _pageBreakMargins; }
- (void)setPageBreakMargins:(NSEdgeInsets)margins { _pageBreakMargins = margins; [self setNeedsDisplay:YES]; }
- (BOOL)displaysAsBook { return _displaysAsBook; }
- (void)setDisplaysAsBook:(BOOL)displaysAsBook { _displaysAsBook = displaysAsBook; [self setNeedsDisplay:YES]; }

- (BOOL)autoScales { return _autoScales; }

- (void)setAutoScales:(BOOL)autoScales
{
    if (_autoScales == autoScales)
        return;
    _autoScales = autoScales;
    if (_autoScales)
        [self _updateAutoScale];
}

- (CGFloat)scaleFactor { return _scaleFactor; }

- (void)setScaleFactor:(CGFloat)scaleFactor
{
    if (!isfinite(scaleFactor) || scaleFactor <= 0.0)
        return;
    _autoScales = NO;
    [self _applyScale:scaleFactor];
}

- (NSMethodSignature *)methodSignatureForSelector:(SEL)aSelector
{
    return [super methodSignatureForSelector:aSelector] ?: DarlingStubMethodSignature(aSelector);
}

- (void)forwardInvocation:(NSInvocation *)anInvocation
{
    DarlingStubForwardInvocation(self, anInvocation);
}

+ (NSMethodSignature *)methodSignatureForSelector:(SEL)aSelector
{
    return [super methodSignatureForSelector:aSelector] ?: DarlingStubMethodSignature(aSelector);
}

+ (void)forwardInvocation:(NSInvocation *)anInvocation
{
    DarlingStubForwardInvocation(self, anInvocation);
}

@end
