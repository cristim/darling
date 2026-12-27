#import <CoreText/CoreText.h>
#import <Foundation/Foundation.h>
#include <stdio.h>
int main(void) { CTFontRef b = CTFontCreateWithName(CFSTR("Helvetica"), 20, NULL);
 NSArray *t = @[@"a\u2764\uFE0F", @"\u2764\uFE0Fa", @"A\uFE0F", @"1\uFE0F", @"a\U0001F600", @"\U0001F600a", @"\u4E2D\u2764\uFE0F", @"\u2764\uFE0F\u4E2D"];
 for (int i = 0; i < (int) t.count; i++) { CTFontRef f = CTFontCreateForString(b, (__bridge CFStringRef) t[i], CFRangeMake(0, [t[i] length])); printf("S case %d same %d color %d\n", i, CFEqual(f, b), (CTFontGetSymbolicTraits(f) & kCTFontTraitColorGlyphs) != 0); } return 0; }
