// Does *actualLanguage come back retained? A heap string (long enough to never be a tagged pointer) tells.
#import <CoreText/CoreText.h>
#import <Foundation/Foundation.h>
extern CFStringRef CTFontCopyLocalizedNameByIDWithLanguages(CTFontRef font, CFIndex nameID, CFArrayRef languages, CFStringRef *actualLanguage);
int main(void) {
    CTFontRef f = CTFontCreateWithName(CFSTR("Helvetica"), 12, NULL);
    CFMutableStringRef en = CFStringCreateMutable(NULL, 0); CFStringAppend(en, CFSTR("en"));
    const void *v[] = { en }; CFArrayRef l = CFArrayCreate(NULL, v, 1, &kCFTypeArrayCallBacks);
    for (int i = 0; i < 3; i++) {
        CFIndex before = CFGetRetainCount(en), after; CFStringRef out = NULL, name;
        @autoreleasepool { name = CTFontCopyLocalizedNameByIDWithLanguages(f, 1, l, &out); after = CFGetRetainCount(en); }
        printf("OWNER by ID: same object %d, before %ld inside pool %ld after pool %ld\n", out == en, before, after, CFGetRetainCount(en));
        if (name) CFRelease(name);
    }
    CFStringRef out = NULL, name = CTFontCopyLocalizedName(f, kCTFontFamilyNameKey, &out);
    printf("OWNER public: name %ld language %ld\n", name ? CFGetRetainCount(name) : -1, out ? CFGetRetainCount(out) : -1);
    return 0;
}
