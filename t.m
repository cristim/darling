// CFLAGS: -framework AppKit
// The horizontal alignment that goes with each public alignment, both ways, and where the text is drawn.
#import <AppKit/AppKit.h>

@interface NSParagraphStyle (HorizontalAlignment)
- (NSInteger) horizontalAlignment;
@end
@interface NSMutableParagraphStyle (HorizontalAlignment)
- (void) setHorizontalAlignment: (NSInteger) alignment;
@end

static double startOfLine(NSParagraphStyle *style) {
    NSTextStorage *storage = [[NSTextStorage alloc] initWithString: @"W"
            attributes: @{NSFontAttributeName: [NSFont fontWithName: @"Helvetica" size: 12], NSParagraphStyleAttributeName: style}];
    NSLayoutManager *manager = [NSLayoutManager new];
    NSTextContainer *container = [[NSTextContainer alloc] initWithContainerSize: NSMakeSize(200, 1000)];
    [container setLineFragmentPadding: 0];
    [manager addTextContainer: container];
    [storage addLayoutManager: manager];
    [manager glyphRangeForTextContainer: container];
    return [manager lineFragmentUsedRectForGlyphAtIndex: 0 effectiveRange: NULL].origin.x;
}

static NSString *describe(id value, NSDictionary *plist, int depth) {
    if ([[value description] hasPrefix: @"<CFKeyedArchiverUID"]) {
        const void *p = (__bridge const void *) value; (void) p;
        unsigned index = 0; sscanf([[value description] UTF8String], "%*[^=]= %u", &index) || 0;
        NSString *text = [value description]; NSRange r = [text rangeOfString: @"value = "];
        if (r.length) index = (unsigned) [[text substringFromIndex: NSMaxRange(r)] integerValue];
        id object = plist[@"$objects"][index];
        return depth > 4 ? @"..." : describe(object, plist, depth + 1);
    }
    if ([value isKindOfClass: [NSDictionary class]]) {
        NSMutableArray *parts = [NSMutableArray array];
        for (NSString *key in [[value allKeys] sortedArrayUsingSelector: @selector(compare:)])
            if (![key isEqual: @"$class"] && ![key isEqual: @"$classes"])
                [parts addObject: [NSString stringWithFormat: @"%@=%@", key, describe(value[key], plist, depth + 1)]];
        return [NSString stringWithFormat: @"{%@}", [parts componentsJoinedByString: @", "]];
    }
    if ([value isKindOfClass: [NSArray class]]) {
        NSMutableArray *parts = [NSMutableArray array];
        for (id item in value) [parts addObject: describe(item, plist, depth + 1)];
        return [NSString stringWithFormat: @"[%@]", [parts componentsJoinedByString: @", "]];
    }
    return [NSString stringWithFormat: @"%@(%s)", value, [value isKindOfClass: [NSNumber class]] ? [value objCType] : "object"];
}

static void show(const char *what, NSParagraphStyle *style) {
    NSKeyedArchiver *coder = [[NSKeyedArchiver alloc] initRequiringSecureCoding: NO];
    [style encodeWithCoder: coder];
    [coder finishEncoding];
    NSDictionary *plist = [NSPropertyListSerialization propertyListWithData: [coder encodedData] options: 0 format: NULL error: NULL];
    NSData *data = [NSKeyedArchiver archivedDataWithRootObject: style requiringSecureCoding: NO error: NULL];
    NSKeyedUnarchiver *decoder = [[NSKeyedUnarchiver alloc] initForReadingFromData: data error: NULL];
    [decoder setRequiresSecureCoding: NO];
    NSParagraphStyle *back = [decoder decodeObjectForKey: NSKeyedArchiveRootObjectKey];
    printf("%s: %s%s\n", what, [describe(plist[@"$top"] ?: @{}, plist, 0) UTF8String], [back isEqual: style] ? "" : " NOT EQUAL AFTER READING");
}

#define CASE(what, ...) do { NSMutableParagraphStyle *s = [NSMutableParagraphStyle new]; __VA_ARGS__; show(what, s); } while (0)

static void archives(void) {
    CASE("alignment center", s.alignment = NSTextAlignmentCenter);
    CASE("no tabs", s.tabStops = @[]);
    for (int i = 0; i <= 4; i++) { char w[60]; snprintf(w, sizeof w, "tab at 40 aligned %d", i);
        CASE(w, s.tabStops = @[[[NSTextTab alloc] initWithTextAlignment: i location: 40 options: @{}]]); }
    for (int i = 0; i <= 3; i++) { char w[60]; snprintf(w, sizeof w, "tab at 40 of type %d", i);
        CASE(w, s.tabStops = @[[[NSTextTab alloc] initWithType: i location: 40]]); }
    CASE("tab with terminators", s.tabStops = @[[[NSTextTab alloc] initWithTextAlignment: NSTextAlignmentRight location: 40
            options: @{NSTabColumnTerminatorsAttributeName: [NSCharacterSet characterSetWithCharactersInString: @","]}]]);
    CASE("textLists", s.textLists = @[[[NSTextList alloc] initWithMarkerFormat: @"{disc}" options: 0]]);
    CASE("textBlocks", s.textBlocks = @[[NSTextBlock new]]);
}

int main(void) {
    @autoreleasepool {
#if defined(__arm64__)
        printf("arm64\n");
#else
        printf("x86_64\n");
#endif
        printf("left %ld center %ld right %ld justified %ld natural %ld\n", (long) NSTextAlignmentLeft, (long) NSTextAlignmentCenter,
                (long) NSTextAlignmentRight, (long) NSTextAlignmentJustified, (long) NSTextAlignmentNatural);
        for (NSInteger value = 0; value <= 4; value++) {
            NSMutableParagraphStyle *style = [NSMutableParagraphStyle new];
            [style setAlignment: (NSTextAlignment) value];
            printf("alignment %ld: horizontal %ld x %.1f\n", (long) value, (long) [style horizontalAlignment], startOfLine(style));
        }
        for (NSInteger value = -1; value <= 6; value++) {
            for (int before = 0; before < 2; before++) {
                NSMutableParagraphStyle *style = [NSMutableParagraphStyle new];
                if (before)
                    [style setAlignment: NSTextAlignmentJustified];
                [style setHorizontalAlignment: value];
                printf("horizontal %ld after %s: alignment %ld horizontal %ld x %.1f\n", (long) value, before ? "justified" : "natural",
                        (long) [style alignment], (long) [style horizontalAlignment], startOfLine(style));
            }
        }
        for (NSInteger h = 1; h <= 4; h++)
            for (int justified = 0; justified < 2; justified++)
                for (int direction = -1; direction <= 1; direction++) {
                    NSMutableParagraphStyle *style = [NSMutableParagraphStyle new];
                    if (justified)
                        [style setAlignment: NSTextAlignmentJustified];
                    [style setBaseWritingDirection: direction];
                    [style setHorizontalAlignment: h];
                    printf("horizontal %ld direction %d %s: x %.1f", (long) h, direction, justified ? "justified" : "natural", startOfLine(style));
                    NSBitmapImageRep *rep = [[NSBitmapImageRep alloc] initWithBitmapDataPlanes: NULL pixelsWide: 200 pixelsHigh: 40 bitsPerSample: 8
                            samplesPerPixel: 4 hasAlpha: YES isPlanar: NO colorSpaceName: NSDeviceRGBColorSpace bytesPerRow: 800 bitsPerPixel: 32];
                    [NSGraphicsContext saveGraphicsState];
                    [NSGraphicsContext setCurrentContext: [NSGraphicsContext graphicsContextWithBitmapImageRep: rep]];
                    [@"W" drawWithRect: NSMakeRect(0, 0, 200, 40) options: NSStringDrawingUsesLineFragmentOrigin
                            attributes: @{NSFontAttributeName: [NSFont fontWithName: @"Helvetica" size: 12], NSParagraphStyleAttributeName: style}];
                    [NSGraphicsContext restoreGraphicsState];
                    int first = -1;
                    for (int x = 0; x < 200 && first < 0; x++)
                        for (int y = 0; y < 40; y++)
                            if ([rep bitmapData][y * [rep bytesPerRow] + x * 4 + 3] > 64) { first = x; break; }
                    printf(" drawn at %d\n", first);
                }
        archives();
    }
    return 0;
}
