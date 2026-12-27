#import <Foundation/Foundation.h>
#import <CoreGraphics/CoreGraphics.h>
typedef CGSize O2Size;
@class O2PDFArray;
@interface O2PDFCharWidths : NSObject
- (id)initWithCIDWidths:(O2PDFArray *)widths defaultWidth:(CGFloat)width;
@end
void O2PDFCharWidthsGetAdvances(O2PDFCharWidths *widths, O2Size *advance, const uint8_t *bytes, unsigned length);
