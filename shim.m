#import "shim.h"
@implementation PDFPage (Shim)
- (NSUInteger)_pageIndex { return [[self document] indexForPage:self]; }
@end
@implementation PDFSelection (Shim)
- (BOOL)_getPage:(PDFPage **)page location:(NSUInteger *)location atEnd:(BOOL)end
{
    PDFPage *first = [[self pages] firstObject];
    if (first == nil || [self numberOfTextRangesOnPage:first] == 0)
        return NO;
    *page = first;
    *location = [self rangeAtIndex:0 onPage:first].location;
    return YES;
}
@end
