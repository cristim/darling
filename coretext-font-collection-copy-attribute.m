// CTFontCollectionCopyFontAttribute gives one value for each matching descriptor, and can sort them or drop repeated ones.
// Build: clang coretext-font-collection-copy-attribute.m -framework Foundation -framework CoreText
#import <CoreText/CoreText.h>
#import <Foundation/Foundation.h>
#include <stdio.h>

static int failures;
#define CHECK(...) do { if (!(__VA_ARGS__)) { printf("FAIL line %d: %s\n", __LINE__, #__VA_ARGS__); failures++; } } while (0)

static NSArray *copyAttribute(NSArray *names, CFStringRef attribute, CTFontCollectionCopyOptions options)
{
    NSMutableArray *descriptors = [NSMutableArray array];
    for (NSString *name in names)
        [descriptors addObject: [(id) CTFontDescriptorCreateWithNameAndSize((CFStringRef) name, 12) autorelease]];
    CTFontCollectionRef collection = CTFontCollectionCreateWithFontDescriptors((CFArrayRef) descriptors, NULL);
    NSArray *values = (NSArray *) CTFontCollectionCopyFontAttribute(collection, attribute, options);
    CFRelease(collection);
    return [values autorelease];
}

int main(void)
{
    @autoreleasepool {
        CTFontCollectionCopyOptions unique = kCTFontCollectionCopyUnique, sorted = kCTFontCollectionCopyStandardSort;
        CTFontCollectionRef available = CTFontCollectionCreateFromAvailableFonts(NULL);
        NSArray *matching = [(id) CTFontCollectionCreateMatchingFontDescriptors(available) autorelease];
        NSArray *families = [(id) CTFontCollectionCopyFontAttribute(available, kCTFontFamilyNameAttribute, 0) autorelease];
        NSArray *names = [(id) CTFontCollectionCopyFontAttribute(available, kCTFontNameAttribute, 0) autorelease];
        CHECK([matching count] > 0 && [families count] == [matching count] && [names count] == [matching count]);
        for (NSUInteger i = 0; i < [matching count] && i < [names count]; i++) {
            CTFontDescriptorRef descriptor = (CTFontDescriptorRef) [matching objectAtIndex: i];
            id name = [(id) CTFontDescriptorCopyAttribute(descriptor, kCTFontNameAttribute) autorelease];
            CHECK([[names objectAtIndex: i] isEqual: name]);
        }

        NSArray *once = [(id) CTFontCollectionCopyFontAttribute(available, kCTFontFamilyNameAttribute, unique) autorelease];
        CHECK([once isEqual: [[NSOrderedSet orderedSetWithArray: families] array]]);
        NSArray *all = [(id) CTFontCollectionCopyFontAttribute(available, kCTFontFamilyNameAttribute, sorted) autorelease];
        NSArray *both = [(id) CTFontCollectionCopyFontAttribute(available, kCTFontFamilyNameAttribute, unique | sorted) autorelease];
        CHECK([all count] == [families count] && [[NSSet setWithArray: all] isEqual: [NSSet setWithArray: families]]);
        CHECK([both isEqual: [[NSOrderedSet orderedSetWithArray: all] array]]);
        CFRelease(available);

        // The lighter face comes first, then the upright one.
        NSArray *faces = copyAttribute(@[ @"Helvetica", @"Helvetica-Oblique", @"Helvetica-Bold" ], kCTFontNameAttribute, 0);
        NSArray *mixed = copyAttribute(@[ @"Helvetica-Bold", @"Helvetica-Oblique", @"Helvetica" ], kCTFontNameAttribute, 0);
        CHECK([faces count] == 3 && [[NSSet setWithArray: faces] count] == 3);
        CHECK([mixed isEqual: [[faces reverseObjectEnumerator] allObjects]]);
        CHECK([copyAttribute(@[ @"Helvetica-Bold", @"Helvetica-Oblique", @"Helvetica" ], kCTFontNameAttribute, sorted) isEqual: faces]);
        // The family decides before the weight.
        NSArray *two = @[ @"Helvetica", @"Courier-Bold" ];
        CHECK([copyAttribute(two, kCTFontNameAttribute, sorted) isEqual: [[copyAttribute(two, kCTFontNameAttribute, 0) reverseObjectEnumerator] allObjects]]);
        CHECK([copyAttribute(@[ @"Helvetica-Bold", @"Helvetica" ], kCTFontFamilyNameAttribute, 0) count] == 2);
        CHECK([copyAttribute(@[ @"Helvetica-Bold", @"Helvetica" ], kCTFontFamilyNameAttribute, unique) count] == 1);

        // A font that two descriptors ask for is there twice.
        CHECK([copyAttribute(@[ @"Courier", @"Courier" ], kCTFontNameAttribute, 0) count] == 2);
        CHECK([copyAttribute(@[ @"Courier", @"Courier" ], kCTFontNameAttribute, sorted) count] == 2);
        CHECK([copyAttribute(@[ @"Courier", @"Courier" ], kCTFontNameAttribute, unique) count] == 1);

        // Missing values are NSNull, and left out with any option.
        NSArray *nulls = @[ [NSNull null], [NSNull null] ];
        CHECK([copyAttribute(two, CFSTR("NoSuchAttribute"), 0) isEqual: nulls]);
        CHECK([copyAttribute(two, CFSTR("NoSuchAttribute"), unique) isEqual: @[]]);
        CHECK([copyAttribute(two, CFSTR("NoSuchAttribute"), sorted) isEqual: @[]]);
        CHECK([copyAttribute(@[], kCTFontNameAttribute, 0) isEqual: @[]]);
        CHECK([copyAttribute(@[ @"NoSuchFont" ], kCTFontNameAttribute, 0) isEqual: @[]]);
    }
    if (failures == 0)
        printf("PASS\n");
    return failures != 0;
}
