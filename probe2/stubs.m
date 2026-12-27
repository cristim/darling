// What the sources need from Onyx2D; the test's fonts use none of it.
#import <Onyx2D/O2Font.h>
#import <Onyx2D/O2PDFCharWidths.h>
unichar O2FontUnicodeForGlyphName(CFStringRef name) {
    return CFStringGetLength(name) == 1 ? CFStringGetCharacterAtIndex(name, 0) : 0;
}
@implementation O2PDFCharWidths
- (id)initWithCIDWidths:(O2PDFArray *)widths defaultWidth:(CGFloat)width { return self; }
@end
void O2PDFCharWidthsGetAdvances(O2PDFCharWidths *widths, O2Size *advance, const uint8_t *bytes, unsigned length) {
    advance->width = 0.8;
}
