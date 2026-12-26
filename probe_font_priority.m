// Clean-room public-API probe for CoreText kCTFontPriorityAttribute.
// Compile with: -fobjc-arc.
// Reports:
//   1. Level returned by the system UI font descriptor.
//   2. Bucket counts of (font URL directory class, priority level or NULL) across available fonts.
//   3. Value returned by an unmatched synthetic font descriptor.
// Prints no home paths and reads no Apple binary or private source.
#import <CoreText/CoreText.h>
#import <Foundation/Foundation.h>
#include <objc/runtime.h>
#include <stdio.h>

static NSString *classify_url(CFTypeRef maybe_url, NSString *userFontsPrefix) {
    if (!maybe_url) return @"no-url";
    if (CFGetTypeID(maybe_url) != CFURLGetTypeID()) return @"non-url";
    CFStringRef path = CFURLCopyFileSystemPath((CFURLRef)maybe_url, kCFURLPOSIXPathStyle);
    if (!path) return @"no-path";
    NSString *s = (__bridge NSString *)path;
    NSString *bucket = @"other";
    if ([s hasPrefix:@"/System/Library/Fonts/"]) {
        bucket = @"/System/Library/Fonts";
    } else if ([s hasPrefix:@"/Library/Fonts/"]) {
        bucket = @"/Library/Fonts";
    } else if (userFontsPrefix.length > 0 && [s hasPrefix:userFontsPrefix]) {
        bucket = @"~/Library/Fonts";
    }
    CFRelease(path);
    return bucket;
}

static NSString *describe_priority(CFTypeRef val) {
    if (!val) return @"NULL";
    CFTypeID tid = CFGetTypeID(val);
    CFStringRef desc = CFCopyTypeIDDescription(tid);
    NSString *typeName = desc ? [NSString stringWithString:(__bridge NSString *)desc] : @"?";
    if (desc) CFRelease(desc);
    if (tid == CFNumberGetTypeID()) {
        long long level = 0;
        if (CFNumberGetValue((CFNumberRef)val, kCFNumberLongLongType, &level)) {
            return [NSString stringWithFormat:@"CFNumber(%lld)", level];
        }
        return @"CFNumber(unreadable)";
    }
    return [NSString stringWithFormat:@"%@(%s)", typeName, object_getClassName((__bridge id)val)];
}

int main(void) {
    @autoreleasepool {
        NSString *userFontsPrefix = [NSHomeDirectory() stringByAppendingString:@"/Library/Fonts/"];

        // 1. System UI font descriptor.
        CTFontRef sysFont = CTFontCreateUIFontForLanguage(kCTFontUIFontSystem, 12.0, NULL);
        if (sysFont) {
            CTFontDescriptorRef sysDesc = CTFontCopyFontDescriptor(sysFont);
            if (sysDesc) {
                CFTypeRef p = CTFontDescriptorCopyAttribute(sysDesc, kCTFontPriorityAttribute);
                printf("system_ui_font_priority=%s\n", describe_priority(p).UTF8String);
                if (p) CFRelease(p);
                CFRelease(sysDesc);
            } else {
                printf("system_ui_font_priority=no-descriptor\n");
            }
            CFRelease(sysFont);
        } else {
            printf("system_ui_font_priority=no-font\n");
        }

        // 2. Available fonts bucketed by URL prefix and priority value.
        CTFontCollectionRef col = CTFontCollectionCreateFromAvailableFonts(NULL);
        CFArrayRef descs = col ? CTFontCollectionCreateMatchingFontDescriptors(col) : NULL;
        CFIndex total = descs ? CFArrayGetCount(descs) : -1;
        printf("available_fonts_count=%ld\n", (long)total);
        if (descs) {
            NSCountedSet *buckets = [NSCountedSet new];
            for (CFIndex i = 0; i < total; i++) {
                CTFontDescriptorRef d = (CTFontDescriptorRef)CFArrayGetValueAtIndex(descs, i);
                CFTypeRef url = CTFontDescriptorCopyAttribute(d, kCTFontURLAttribute);
                CFTypeRef p = CTFontDescriptorCopyAttribute(d, kCTFontPriorityAttribute);
                NSString *key = [NSString stringWithFormat:@"%@ -> %@",
                                                           classify_url(url, userFontsPrefix), describe_priority(p)];
                [buckets addObject:key];
                if (url) CFRelease(url);
                if (p) CFRelease(p);
            }
            NSArray<NSString *> *sorted = [[buckets allObjects] sortedArrayUsingSelector:@selector(compare:)];
            for (NSString *k in sorted) {
                printf("bucket count=%lu %s\n", (unsigned long)[buckets countForObject:k], k.UTF8String);
            }
            CFRelease(descs);
        }
        if (col) CFRelease(col);

        // 3. Unmatched synthetic descriptor.
        CTFontDescriptorRef missing = CTFontDescriptorCreateWithNameAndSize(CFSTR("NonExistentFontProbeXYZ"), 12.0);
        if (missing) {
            CFTypeRef p = CTFontDescriptorCopyAttribute(missing, kCTFontPriorityAttribute);
            printf("unmatched_descriptor_priority=%s\n", describe_priority(p).UTF8String);
            if (p) CFRelease(p);
            CFRelease(missing);
        } else {
            printf("unmatched_descriptor_priority=no-descriptor\n");
        }
    }
    return 0;
}
