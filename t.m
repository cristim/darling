// Black-box probe: which name of the name table does CTFontCopyName give for each key, by the language of the user?
#import <CoreText/CoreText.h>
#import <Foundation/Foundation.h>
#include <stdio.h>

extern CFStringRef CTFontCopyLocalizedNameByIDWithLanguages(CTFontRef font, CFIndex nameID, CFArrayRef languages, CFStringRef *actualLanguage);

static int failures;

static void expect(NSString *what, id got, id expected)
{
    if (got == expected || [got isEqual: expected])
        return;
    printf("FAIL: %s: got %s, expected %s\n", [what UTF8String], [[got description] UTF8String], [[expected description] UTF8String]);
    failures++;
}

static void append(NSMutableData *data, uint32_t value, int bytes)
{
    while (bytes-- > 0)
        [data appendBytes: &(uint8_t){ value >> (8 * bytes) } length: 1];
}

struct Name { int platform, encoding, language, nameID; NSString *text; };

static NSData *nameTable(const struct Name *names, int count)
{
    NSMutableData *table = [NSMutableData data], *strings = [NSMutableData data];
    append(table, 0, 2);
    append(table, count, 2);
    append(table, 6 + 12 * count, 2);
    for (int i = 0; i < count; i++) {
        NSData *text = [names[i].text dataUsingEncoding: names[i].platform == 3 ? NSUTF16BigEndianStringEncoding : NSMacOSRomanStringEncoding];
        int fields[] = { names[i].platform, names[i].encoding, names[i].language, names[i].nameID, (int) [text length], (int) [strings length] };
        for (int k = 0; k < 6; k++)
            append(table, fields[k], 2);
        [strings appendData: text];
    }
    [table appendData: strings];
    return table;
}

static CTFontRef createFont(const struct Name *names, int count)
{
    CTFontRef source = CTFontCreateWithName(CFSTR("Helvetica"), 12, NULL);
    NSArray *tags = [(NSArray *) CTFontCopyAvailableTables(source, kCTFontTableOptionNoOptions) autorelease];
    NSMutableData *header = [NSMutableData data], *body = [NSMutableData data];
    int tables = (int) [tags count], power = 1, shift = 0;
    while (power * 2 <= tables) { power *= 2; shift++; }
    BOOL compact = [(NSData *) CTFontCopyTable(source, kCTFontTableCFF, kCTFontTableOptionNoOptions) autorelease] != nil;
    append(header, compact ? 'OTTO' : 0x00010000, 4);
    append(header, tables, 2);
    append(header, power * 16, 2);
    append(header, shift, 2);
    append(header, tables * 16 - power * 16, 2);
    for (int i = 0; i < tables; i++) {
        // the array holds the tags themselves
        CTFontTableTag tag = (CTFontTableTag) (uintptr_t) CFArrayGetValueAtIndex((CFArrayRef) tags, i);
        NSData *table = tag == kCTFontTableName ? nameTable(names, count)
                                                : [(NSData *) CTFontCopyTable(source, tag, kCTFontTableOptionNoOptions) autorelease];
        NSMutableData *padded = [NSMutableData dataWithData: table];
        while ([padded length] % 4 != 0)
            append(padded, 0, 1);
        uint32_t sum = 0;
        const uint8_t *bytes = [padded bytes];
        for (NSUInteger k = 0; k < [padded length]; k += 4)
            sum += (uint32_t) bytes[k] << 24 | bytes[k + 1] << 16 | bytes[k + 2] << 8 | bytes[k + 3];
        append(header, tag, 4);
        append(header, sum, 4);
        append(header, 12 + 16 * tables + (uint32_t) [body length], 4);
        append(header, (uint32_t) [table length], 4);
        [body appendData: padded];
    }
    CFRelease(source);
    [header appendData: body];
    CGDataProviderRef provider = CGDataProviderCreateWithCFData((CFDataRef) header);
    CGFontRef graphicsFont = CGFontCreateWithDataProvider(provider);
    CGDataProviderRelease(provider);
    CTFontRef font = graphicsFont == NULL ? NULL : CTFontCreateWithGraphicsFont(graphicsFont, 12, NULL, NULL);
    CGFontRelease(graphicsFont);
    return font;
}

extern const CFStringRef kCTFontMarketingNameKey __attribute__((weak_import));

static void show(const char *what, CTFontRef font)
{
    const struct { const char *name; CFStringRef key; int nameID; } keys[] = {
        { "copyright", kCTFontCopyrightNameKey, 0 }, { "family", kCTFontFamilyNameKey, 1 }, { "subfamily", kCTFontSubFamilyNameKey, 2 },
        { "style", kCTFontStyleNameKey, 2 }, { "unique", kCTFontUniqueNameKey, 3 }, { "full", kCTFontFullNameKey, 4 },
        { "version", kCTFontVersionNameKey, 5 }, { "postscript", kCTFontPostScriptNameKey, 6 }, { "trademark", kCTFontTrademarkNameKey, 7 },
        { "manufacturer", kCTFontManufacturerNameKey, 8 }, { "designer", kCTFontDesignerNameKey, 9 }, { "description", kCTFontDescriptionNameKey, 10 },
        { "vendor URL", kCTFontVendorURLNameKey, 11 }, { "designer URL", kCTFontDesignerURLNameKey, 12 }, { "license", kCTFontLicenseNameKey, 13 },
        { "license URL", kCTFontLicenseURLNameKey, 14 }, { "sample", kCTFontSampleTextNameKey, 19 }, { "CID", kCTFontPostScriptCIDNameKey, 20 },
        { "unknown", CFSTR("Unknown"), 0 }, { "key text", CFSTR("CTFontDesignerName"), 9 },
    };
    printf("== %s\n", what);
    if (font == NULL) { printf("no font\n"); return; }
    for (size_t i = 0; i < sizeof(keys) / sizeof(*keys); i++) {
        CFStringRef language = NULL;
        NSString *name = [(NSString *) CTFontCopyName(font, keys[i].key) autorelease];
        NSString *localized = [(NSString *) CTFontCopyLocalizedName(font, keys[i].key, &language) autorelease];
        NSString *english = [(NSString *) CTFontCopyLocalizedNameByIDWithLanguages(font, keys[i].nameID, (CFArrayRef) [NSArray arrayWithObject: @"en"], NULL) autorelease];
        // the texts of the fonts of the system are not shown, only whether they are the same
        BOOL made = strncmp(what, "made", 4) == 0;
        printf("%s: %s; localized %s (%s); by ID in English %s\n", keys[i].name, made ? [[name description] UTF8String] : name ? "a name" : "(null)",
               made ? [[localized description] UTF8String] : localized == nil ? "(null)" : [localized isEqual: name] ? "the same" : "another",
               [[(NSString *) language description] UTF8String], made ? [[english description] UTF8String] : english == nil ? "(null)" : [english isEqual: name] ? "the same" : "another");
    }
}

int main(void)
{
    @autoreleasepool {
        printf("languages %s\n", [[[NSLocale preferredLanguages] componentsJoinedByString: @","] UTF8String]);
        struct Name all[80], some[80];
        int count = 0, few = 0;
        for (int platform = 1; platform <= 3; platform += 2)
            for (int language = 0; language < 2; language++)
                for (int nameID = 0; nameID <= 20; nameID++) {
                    if (nameID == 15 || nameID == 18 || (platform == 1 && language == 1))
                        continue;
                    int code = platform == 1 ? 0 : language == 0 ? 0x409 : 0x40C;
                    NSString *text = nameID == 6 ? @"MadeFont" : [NSString stringWithFormat: @"%s%d", platform == 1 ? "Mac" : language == 0 ? "Win" : "French", nameID];
                    all[count++] = (struct Name){ platform, platform == 1 ? 0 : 1, code, nameID, text };
                    if (platform == 3 && (language == 1 || nameID == 6)) // no English names but the PostScript name
                        some[few++] = (struct Name){ platform, 1, code, nameID, text };
                }
        show("made: English for Macintosh and Windows, French", createFont(all, count));
        show("made: French only", createFont(some, few));
        const struct Name minimal[] = { { 3, 1, 0x409, 1, @"Bare" }, { 3, 1, 0x409, 6, @"BareFont" }, { 3, 1, 0x409, 9, @"" } };
        show("made: family and PostScript name, empty designer", createFont(minimal, 3));
        const char *names[] = { "Helvetica", "Menlo-Regular", "TimesNewRomanPSMT", "HiraginoSans-W3", ".AppleSystemUIFont" };
        for (int i = 0; i < 5; i++) {
            CTFontRef font = CTFontCreateWithName((CFStringRef) [NSString stringWithUTF8String: names[i]], 12, NULL);
            show(names[i], font);
        }
        printf("NULL key: %s\n", [[(NSString *) CTFontCopyName(CTFontCreateWithName(CFSTR("Menlo-Regular"), 12, NULL), CFSTR("")) description] UTF8String]);
    }
    printf("done\n");
    return 0;
}
