#import <Foundation/Foundation.h>
typedef uint16_t O2Glyph;
@interface O2Font : NSObject
@end
unichar O2FontUnicodeForGlyphName(CFStringRef name);
