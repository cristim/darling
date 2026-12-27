// The keys and numbers under which a keyed archive holds a paragraph style, one public property at a time.
#import <AppKit/AppKit.h>

static NSString *describe(id value, NSDictionary *plist, int depth) {
    if ([NSStringFromClass([value class]) containsString: @"UID"]) {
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

int main(void) {
    @autoreleasepool {
        CASE("default", (void) s);
        CASE("lineSpacing 3.5", s.lineSpacing = 3.5);
        CASE("paragraphSpacing 4.5", s.paragraphSpacing = 4.5);
        CASE("paragraphSpacingBefore 5.5", s.paragraphSpacingBefore = 5.5);
        CASE("firstLineHeadIndent 6.5", s.firstLineHeadIndent = 6.5);
        CASE("headIndent 7.5", s.headIndent = 7.5);
        CASE("tailIndent -8.5", s.tailIndent = -8.5);
        CASE("minimumLineHeight 9.5", s.minimumLineHeight = 9.5);
        CASE("maximumLineHeight 10.5", s.maximumLineHeight = 10.5);
        CASE("lineHeightMultiple 1.5", s.lineHeightMultiple = 1.5);
        CASE("defaultTabInterval 11.5", s.defaultTabInterval = 11.5);
        CASE("hyphenationFactor 0.5", s.hyphenationFactor = 0.5);
        CASE("tighteningFactorForTruncation 0.25", s.tighteningFactorForTruncation = 0.25);
        CASE("headerLevel 2", s.headerLevel = 2);
        CASE("usesDefaultHyphenation", s.usesDefaultHyphenation = YES);
        CASE("allowsDefaultTighteningForTruncation", s.allowsDefaultTighteningForTruncation = YES);
        CASE("lineBreakStrategy 1", s.lineBreakStrategy = NSLineBreakStrategyPushOut);
        CASE("lineBreakStrategy standard", s.lineBreakStrategy = NSLineBreakStrategyStandard);
        for (int i = 0; i <= 5; i++) { char w[40]; snprintf(w, sizeof w, "lineBreakMode %d", i); CASE(w, s.lineBreakMode = i); }
        for (int i = -1; i <= 1; i++) { char w[40]; snprintf(w, sizeof w, "baseWritingDirection %d", i); CASE(w, s.baseWritingDirection = i); }
        CASE("no tabs", s.tabStops = @[]);
        for (int i = 0; i <= 4; i++) { char w[60]; snprintf(w, sizeof w, "tab at 40 aligned %d", i);
            CASE(w, s.tabStops = @[[[NSTextTab alloc] initWithTextAlignment: i location: 40 options: @{}]]); }
        CASE("textLists", s.textLists = @[[[NSTextList alloc] initWithMarkerFormat: @"{disc}" options: 0]]);
        CASE("textBlocks", s.textBlocks = @[[NSTextBlock new]]);
        CASE("textLists empty", s.textLists = @[]);
    }
    return 0;
}
