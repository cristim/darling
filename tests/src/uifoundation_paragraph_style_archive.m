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

static NSDictionary *written(NSParagraphStyle *style) {
    NSMutableData *data = [NSMutableData data];
    NSKeyedArchiver *coder = [[[NSKeyedArchiver alloc] initForWritingWithMutableData: data] autorelease];
    [style encodeWithCoder: coder];
    [coder finishEncoding];
    return [[NSPropertyListSerialization propertyListWithData: data options: 0 format: NULL error: NULL] objectForKey: @"$top"];
}

static NSParagraphStyle *readFrom(NSDictionary *values) {
    NSMutableData *data = [NSMutableData data];
    NSKeyedArchiver *coder = [[[NSKeyedArchiver alloc] initForWritingWithMutableData: data] autorelease];
    for (NSString *key in values) {
        NSNumber *value = [values objectForKey: key];
        if (strcmp([value objCType], @encode(double)) == 0)
            [coder encodeDouble: [value doubleValue] forKey: key];
        else if ([value isEqual: @YES] && [key hasPrefix: @"NSUses"])
            [coder encodeBool: YES forKey: key];
        else
            [coder encodeInteger: [value integerValue] forKey: key];
    }
    [coder finishEncoding];
    NSKeyedUnarchiver *decoder = [[[NSKeyedUnarchiver alloc] initForReadingWithData: data] autorelease];
    return [[[NSParagraphStyle alloc] initWithCoder: decoder] autorelease];
}

int main(void) {
    @autoreleasepool {
        // property, key, value
        NSArray *settings = @[
            @[@"lineSpacing", @"NSLineSpacing", @3.5], @[@"paragraphSpacing", @"NSParagraphSpacing", @4.5],
            @[@"paragraphSpacingBefore", @"NSParagraphSpacingBefore", @5.5], @[@"firstLineHeadIndent", @"NSFirstLineHeadIndent", @6.5],
            @[@"headIndent", @"NSHeadIndent", @7.5], @[@"tailIndent", @"NSTailIndent", @-8.5], @[@"minimumLineHeight", @"NSMinLineHeight", @9.5],
            @[@"maximumLineHeight", @"NSMaxLineHeight", @10.5], @[@"lineHeightMultiple", @"NSLineHeightMultiple", @1.5],
            @[@"defaultTabInterval", @"NSDefaultTabInterval", @11.5], @[@"hyphenationFactor", @"NSHyphenationFactor", @0.5],
            @[@"tighteningFactorForTruncation", @"NSTighteningFactorForTruncation", @0.25], @[@"headerLevel", @"NSHeaderLevel", @2.0],
            @[@"usesDefaultHyphenation", @"NSUsesDefaultHyphenation", @YES], @[@"lineBreakStrategy", @"NSLineBreakStrategy", @1],
            @[@"lineBreakMode", @"NSLineBreakMode", @4], @[@"allowsDefaultTighteningForTruncation", @"NSAllowsTighteningForTruncation", @1],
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

        if (access("/Volumes/SystemRoot", F_OK) == 0) {
            NSParagraphStyle *earlier = readFrom(@{@"Alignment": @(NSTextAlignmentCenter), @"LineSpacing": @3.5, @"MinimumLineHeight": @9.5,
                                                   @"TighteningFactor": @0.25, @"LineBreakMode": @4, @"HeaderLevel": @2});
            expect([earlier alignment] == NSTextAlignmentCenter && [earlier lineSpacing] == 3.5 && [earlier minimumLineHeight] == 9.5 &&
                   [earlier tighteningFactorForTruncation] == 0.25f && [earlier lineBreakMode] == NSLineBreakByTruncatingTail && [earlier headerLevel] == 2,
                   @"an archive of an earlier version is read");
        }
    }
    printf(failures ? "FAILED\n" : "PASS\n");
    return failures != 0;
}
