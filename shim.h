// Stand-ins, by public API, for the two internal methods that Darling's PDFDocumentOutlineItem.m calls.
#import <PDFKit/PDFKit.h>
@interface PDFDocument (Ours)
- (PDFOutline *)ourOutlineItemForSelection:(PDFSelection *)selection;
@end
@interface PDFPage (Shim)
- (NSUInteger)_pageIndex;
@end
@interface PDFSelection (Shim)
- (BOOL)_getPage:(PDFPage **)page location:(NSUInteger *)location atEnd:(BOOL)end;
@end
