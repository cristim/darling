// CFLAGS: -framework CoreText -framework Foundation
// CTFontDescriptorIsVisible is false for the descriptor of a font whose family name starts with a period, for that of
// a system UI font and for NULL. The names a descriptor merely asks for do not hide it. Every value was observed on
// macOS 15.8.3.
#import <CoreText/CoreText.h>
#import <Foundation/Foundation.h>
#include <stdio.h>
#include <string.h>

extern bool CTFontDescriptorIsVisible(CTFontDescriptorRef descriptor);

static int failures;
static void expect(const char *what, CTFontDescriptorRef descriptor, bool visible)
{
    if (CTFontDescriptorIsVisible(descriptor) == visible)
        return;
    printf("FAIL: %s: expected %s\n", what, visible ? "visible" : "hidden");
    failures++;
}

static void expectAttributes(const char *what, NSDictionary *attributes)
{
    CTFontDescriptorRef descriptor = CTFontDescriptorCreateWithAttributes((CFDictionaryRef)attributes);
    expect(what, descriptor, true);
    CFRelease(descriptor);
}

// Puts a period in place of the first letter of the family name, in every 8-bit and UTF-16BE copy of it.
static void hideFamily(NSMutableData *data, NSString *family)
{
    NSStringEncoding encodings[] = {NSASCIIStringEncoding, NSUTF16BigEndianStringEncoding};
    for (int i = 0; i < 2; i++) {
        NSData *name = [family dataUsingEncoding:encodings[i]];
        NSRange left = NSMakeRange(0, [data length]), found;
        while ((found = [data rangeOfData:name options:0 range:left]).location != NSNotFound) {
            ((char *)[data mutableBytes])[found.location + (NSUInteger)i] = '.';
            left = NSMakeRange(NSMaxRange(found), [data length] - NSMaxRange(found));
        }
    }
}

static void testFontData(void)
{
    for (NSURL *url in [(NSArray *)CTFontManagerCopyAvailableFontURLs() autorelease]) {
        NSMutableData *data = [NSMutableData dataWithContentsOfFile:[url path]];
        CTFontDescriptorRef font = data ? CTFontManagerCreateFontDescriptorFromData((CFDataRef)data) : NULL;
        if (font == NULL)
            continue;
        NSString *family = [(NSString *)CTFontDescriptorCopyAttribute(font, kCTFontFamilyNameAttribute) autorelease];
        if ([family length] > 3 && ![family hasPrefix:@"."] && [family canBeConvertedToEncoding:NSASCIIStringEncoding]) {
            hideFamily(data, family);
            CTFontDescriptorRef hidden = CTFontManagerCreateFontDescriptorFromData((CFDataRef)data);
            NSString *now = hidden ? [(NSString *)CTFontDescriptorCopyAttribute(hidden, kCTFontFamilyNameAttribute) autorelease] : nil;
            if ([now hasPrefix:@"."]) {
                expect("a font read from data", font, true);
                expect("a font read from data whose family starts with a period", hidden, false);
                CFRelease(hidden);
                CFRelease(font);
                return;
            }
            if (hidden != NULL)
                CFRelease(hidden);
        }
        CFRelease(font);
    }
    printf("FAIL: no installed font could be used for the test\n");
    failures++;
}

int main(void)
{
    @autoreleasepool {
        id name = (id)kCTFontNameAttribute, family = (id)kCTFontFamilyNameAttribute;
        expectAttributes("no attributes", @{});
        expectAttributes("name Helvetica", @{name: @"Helvetica"});
        expectAttributes("a name that no font has", @{name: @"NoSuchFont"});
        expectAttributes("a name with a period that no font has", @{name: @".NoSuchFont"});
        expectAttributes("a family with a period that no font has", @{family: @".NoSuchFamily"});
        expectAttributes("name Helvetica, family with a period", @{name: @"Helvetica", family: @".NoSuchFamily"});
        testFontData();

        CTFontRef ui = CTFontCreateUIFontForLanguage(kCTFontUIFontSystem, 12, NULL);
        CTFontDescriptorRef descriptor = CTFontCopyFontDescriptor(ui);
        expect("the system UI font", descriptor, false);
        CFRelease(descriptor);
        CFRelease(ui);
        expect("NULL", NULL, false);
        if (failures == 0)
            printf("PASS: coretext-font-descriptor-visible\n");
    }
    return failures != 0;
}
