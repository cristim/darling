// CFLAGS: -framework AppKit
// The keys and numbers of a keyed archive of a paragraph style. All of it also holds on macOS 26, but for the archives of
// earlier versions of Darling.
#import <AppKit/AppKit.h>
#include <stdio.h>
#include <unistd.h>

static int failures;

static void expect(BOOL ok, NSString *what) {
    if (!ok) {
        printf("FAIL %s\n", [what UTF8String]);
        failures++;
    }
}

static NSDictionary *written(id<NSCoding> style) {
    NSMutableData *data = [NSMutableData data];
    NSKeyedArchiver *coder = [[[NSKeyedArchiver alloc] initForWritingWithMutableData: data] autorelease];
    [style encodeWithCoder: coder];
    [coder finishEncoding];
    return [[NSPropertyListSerialization propertyListWithData: data options: 0 format: NULL error: NULL] objectForKey: @"$top"];
}

static id readAs(Class class, NSDictionary *values) {
    NSMutableData *data = [NSMutableData data];
    NSKeyedArchiver *coder = [[[NSKeyedArchiver alloc] initForWritingWithMutableData: data] autorelease];
    for (NSString *key in values) {
        NSNumber *value = [values objectForKey: key];
        if (![value isKindOfClass: [NSNumber class]])
            [coder encodeObject: value forKey: key];
        else if (strcmp([value objCType], @encode(double)) == 0)
            [coder encodeDouble: [value doubleValue] forKey: key];
        else if ([key hasSuffix: @"UsesDefaultHyphenation"] || [key hasPrefix: @"AllowsDefault"])
            [coder encodeBool: [value boolValue] forKey: key];
        else
            [coder encodeInteger: [value integerValue] forKey: key];
    }
    [coder finishEncoding];
    NSKeyedUnarchiver *decoder = [[[NSKeyedUnarchiver alloc] initForReadingWithData: data] autorelease];
    return [[[class alloc] initWithCoder: decoder] autorelease];
}

static NSParagraphStyle *readFrom(NSDictionary *values) {
    return readAs([NSParagraphStyle class], values);
}

int main(void) {
    @autoreleasepool {
        // property, key, value, key of earlier versions
        NSArray *settings = @[
            @[@"lineSpacing", @"NSLineSpacing", @3.5, @"LineSpacing"], @[@"paragraphSpacing", @"NSParagraphSpacing", @4.5, @"ParagraphSpacing"],
            @[@"paragraphSpacingBefore", @"NSParagraphSpacingBefore", @5.5, @"ParagraphSpacingBefore"], @[@"firstLineHeadIndent", @"NSFirstLineHeadIndent", @6.5, @"FirstLineHeadIndent"],
            @[@"headIndent", @"NSHeadIndent", @7.5, @"HeadIndent"], @[@"tailIndent", @"NSTailIndent", @-8.5, @"TailIndent"], @[@"minimumLineHeight", @"NSMinLineHeight", @9.5, @"MinimumLineHeight"],
            @[@"maximumLineHeight", @"NSMaxLineHeight", @10.5, @"MaximumLineHeight"], @[@"lineHeightMultiple", @"NSLineHeightMultiple", @1.5, @"LineHeightMultiple"],
            @[@"defaultTabInterval", @"NSDefaultTabInterval", @11.5, @"DefaultTabInterval"], @[@"hyphenationFactor", @"NSHyphenationFactor", @0.5, @"HyphenationFactor"],
            @[@"tighteningFactorForTruncation", @"NSTighteningFactorForTruncation", @0.25, @"TighteningFactor"], @[@"headerLevel", @"NSHeaderLevel", @2.0, @"HeaderLevel"],
            @[@"usesDefaultHyphenation", @"NSUsesDefaultHyphenation", @YES, @"UsesDefaultHyphenation"], @[@"lineBreakStrategy", @"NSLineBreakStrategy", @1, @"LineBreakStrategy"],
            @[@"lineBreakMode", @"NSLineBreakMode", @4, @"LineBreakMode"], @[@"allowsDefaultTighteningForTruncation", @"NSAllowsTighteningForTruncation", @1, @"AllowsDefaultTighteningForTruncation"],
        ];
        for (NSArray *setting in settings) {
            NSString *property = [setting objectAtIndex: 0], *key = [setting objectAtIndex: 1];
            NSNumber *value = [setting objectAtIndex: 2];
            NSMutableParagraphStyle *style = [[[NSMutableParagraphStyle alloc] init] autorelease];
            [style setValue: value forKey: property];
            NSNumber *number = [written(style) objectForKey: key];
            expect([number isEqual: value], [NSString stringWithFormat: @"%@ is written as %@ %@", property, key, number]);
            NSNumber *back = [readFrom(@{key: value}) valueForKey: property];
            expect([back isEqual: value], [NSString stringWithFormat: @"%@ %@ is read as %@ %@", key, value, property, back]);
            NSData *data = [NSKeyedArchiver archivedDataWithRootObject: style];
            expect([[NSKeyedUnarchiver unarchiveObjectWithData: data] isEqual: style], [property stringByAppendingString: @" survives archiving"]);
        }

        // The numbers of x86_64, on arm64 too.
        NSTextAlignment alignments[] = {NSTextAlignmentLeft, NSTextAlignmentRight, NSTextAlignmentCenter, NSTextAlignmentJustified, NSTextAlignmentNatural};
        for (NSInteger archived = 0; archived <= 4; archived++) {
            NSMutableParagraphStyle *style = [[[NSMutableParagraphStyle alloc] init] autorelease];
            [style setAlignment: alignments[archived]];
            NSInteger number = [[written(style) objectForKey: @"NSAlignment"] integerValue];
            expect(number == archived, [NSString stringWithFormat: @"alignment %ld is written as %ld", (long) archived, (long) number]);
            NSTextAlignment back = [readFrom(@{@"NSAlignment": @(archived)}) alignment];
            expect(back == alignments[archived], [NSString stringWithFormat: @"NSAlignment %ld is read as %ld", (long) archived, (long) back]);
        }
        expect([readFrom(@{}) alignment] == NSTextAlignmentLeft, @"no alignment is left");
        expect([[readFrom(@{}) tabStops] isEqual: [[NSParagraphStyle defaultParagraphStyle] tabStops]], @"no tab stops are the default ones");

        for (NSInteger archived = 0; archived <= 4; archived++) {
            NSTextTab *tab = [[[NSTextTab alloc] initWithTextAlignment: alignments[archived] location: 40.5 options: @{}] autorelease];
            NSDictionary *fields = written(tab);
            expect([[fields objectForKey: @"NSTextAlignment"] integerValue] == archived && [[fields objectForKey: @"NSLocation"] isEqual: @40.5] &&
                   [[fields objectForKey: @"NSType"] integerValue] == (archived <= 2 ? archived : 0),
                   [NSString stringWithFormat: @"tab with alignment %ld is written as %@", (long) archived, fields]);
            NSTextTab *back = readAs([NSTextTab class], @{@"NSTextAlignment": @(archived), @"NSLocation": @40.5, @"NSType": @(archived <= 2 ? archived : 0)});
            expect([back alignment] == alignments[archived] && [back location] == 40.5,
                   [NSString stringWithFormat: @"tab with NSTextAlignment %ld is read as %ld at %g", (long) archived, (long) [back alignment], [back location]]);
        }
        NSDictionary *decimal = written([[[NSTextTab alloc] initWithType: NSDecimalTabStopType location: 40.5] autorelease]);
        expect([[decimal objectForKey: @"NSType"] integerValue] == 3 && [[decimal objectForKey: @"NSTextAlignment"] integerValue] == 4,
               [NSString stringWithFormat: @"a decimal tab is written as %@", decimal]);
        NSData *defaults = [NSKeyedArchiver archivedDataWithRootObject: [NSParagraphStyle defaultParagraphStyle]];
        expect([defaults rangeOfData: [NSData dataWithBytes: "NSTextTab" length: 9] options: 0 range: NSMakeRange(0, [defaults length])].location == NSNotFound,
               @"the default tab stops are not written");
        for (NSInteger type = 0; type <= 3; type++) {
            NSMutableParagraphStyle *style = [[[NSMutableParagraphStyle alloc] init] autorelease];
            [style setTabStops: @[[[[NSTextTab alloc] initWithType: type location: 40.5] autorelease]]];
            NSParagraphStyle *back = [NSKeyedUnarchiver unarchiveObjectWithData: [NSKeyedArchiver archivedDataWithRootObject: style]];
            NSTextTab *tab = [[back tabStops] lastObject];
            expect([[back tabStops] count] == 1 && (NSInteger) [tab tabStopType] == type && [tab location] == 40.5,
                   [NSString stringWithFormat: @"tab of type %ld comes back as %ld", (long) type, (long) [tab tabStopType]]);
        }
        NSMutableParagraphStyle *none = [[[NSMutableParagraphStyle alloc] init] autorelease];
        [none setTabStops: @[]];
        NSParagraphStyle *back = [NSKeyedUnarchiver unarchiveObjectWithData: [NSKeyedArchiver archivedDataWithRootObject: none]];
        expect([back tabStops] != nil && [[back tabStops] count] == 0, @"no tab stops at all survive archiving");

        NSMutableParagraphStyle *list = [[[NSMutableParagraphStyle alloc] init] autorelease];
        [list setTextLists: @[[[[NSTextList alloc] initWithMarkerFormat: @"{decimal}" options: 0] autorelease]]];
        expect([written(list) objectForKey: @"NSTextLists"] != nil && ![written(none) objectForKey: @"NSTextLists"], @"lists are written if there are any");
        back = [NSKeyedUnarchiver unarchiveObjectWithData: [NSKeyedArchiver archivedDataWithRootObject: list]];
        expect([[back textLists] count] == 1, @"a list survives archiving");

        if (access("/Volumes/SystemRoot", F_OK) == 0) {
            for (NSArray *setting in settings) {
                NSNumber *old = [readFrom(@{[setting objectAtIndex: 3]: [setting objectAtIndex: 2]}) valueForKey: [setting objectAtIndex: 0]];
                expect([old isEqual: [setting objectAtIndex: 2]], [NSString stringWithFormat: @"%@ is read as %@", [setting objectAtIndex: 3], old]);
            }
            NSParagraphStyle *earlier = readFrom(@{@"Alignment": @(NSTextAlignmentCenter), @"LineSpacing": @3.5, @"MinimumLineHeight": @9.5,
                                                   @"TighteningFactor": @0.25, @"LineBreakMode": @4, @"HeaderLevel": @2});
            expect([earlier alignment] == NSTextAlignmentCenter && [earlier lineSpacing] == 3.5 && [earlier minimumLineHeight] == 9.5 &&
                   [earlier tighteningFactorForTruncation] == 0.25f && [earlier lineBreakMode] == NSLineBreakByTruncatingTail && [earlier headerLevel] == 2,
                   @"an archive of an earlier version is read");
            NSTextTab *earlierTab = readAs([NSTextTab class], @{@"Type": @2, @"Alignment": @(NSTextAlignmentCenter), @"Location": @40.5});
            expect([earlierTab alignment] == NSTextAlignmentCenter && [earlierTab location] == 40.5, @"a tab of an earlier version is read");
            expect([readFrom(@{@"Tabs": @[]}) tabStops] != nil && [[readFrom(@{@"Tabs": @[]}) tabStops] count] == 0, @"the tab stops of an earlier version are read");
            expect([readAs([NSTextTab class], @{@"NSType": @1, @"NSLocation": @40.5}) alignment] == NSTextAlignmentRight, @"a tab with only a type has its alignment");
        }
    }
    printf(failures ? "FAILED\n" : "PASS\n");
    return failures != 0;
}
