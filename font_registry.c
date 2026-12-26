// CFLAGS: -framework ApplicationServices
// Copyright (C) 2026 Lubos Dolezel
//
// The read-only functions of libFontRegistry and libFontParser, which Font Book imports, for a font of the system.
// The expected results are those of macOS 26.7.3, where this test passes too. Prints OK, or the failures with a
// non-zero status.
#include <ApplicationServices/ApplicationServices.h>
#include <dlfcn.h>
#include <stdint.h>
#include <stdio.h>
#include <string.h>

#define REGISTRY "/System/Library/Frameworks/ApplicationServices.framework/Versions/A/Frameworks/ATS.framework/" \
	"Versions/A/Resources/libFontRegistry.dylib"
#define PARSER "/System/Library/PrivateFrameworks/FontServices.framework/libFontParser.dylib"

static int failures;

static void expect(int ok, const char* what)
{
	if (!ok)
	{
		printf("FAIL: %s\n", what);
		failures++;
	}
}

static CFDictionaryRef (*copyProperties)(CFURLRef, CFArrayRef, uint32_t);
static uint32_t (*getScope)(CFURLRef);

static CFURLRef withFragment(CFURLRef file, CFStringRef name)
{
	CFStringRef plain = CFURLGetString(file);
	CFRange hash = CFStringFind(plain, CFSTR("#"), 0);
	CFStringRef base = hash.location == kCFNotFound ? CFRetain(plain)
		: CFStringCreateWithSubstring(NULL, plain, CFRangeMake(0, hash.location));
	CFStringRef full = CFStringCreateWithFormat(NULL, NULL, CFSTR("%@#postscript-name=%@"), base, name);
	return CFURLCreateWithString(NULL, full, NULL);
}

static CFArrayRef list(CFStringRef first, CFStringRef second)
{
	const void* keys[] = {first, second};
	return CFArrayCreate(NULL, keys, second ? 2 : 1, &kCFTypeArrayCallBacks);
}

static void checkParser(CFStringRef name)
{
	void* library = dlopen(PARSER, RTLD_NOW);
	uint32_t (*protection)(void*) = library ? dlsym(library, "FPFontGetProtectionInfo") : NULL;
	void* (*parserFont)(CGFontRef) = dlsym(RTLD_DEFAULT, "CGFontGetParserFont");
	CGFontRef font = CGFontCreateWithFontName(name);
	expect(protection && parserFont && font, "the parser functions are there");
	if (!protection || !parserFont || !font)
		return;
	CFDataRef os2 = CGFontCopyTableForTag(font, 'OS/2');
	const UInt8* bytes = os2 && CFDataGetLength(os2) >= 10 ? CFDataGetBytePtr(os2) : NULL;
	uint32_t fsType = bytes ? bytes[8] << 8 | bytes[9] : 0;
	expect(protection(parserFont(font)) == fsType << 16, "the embedding bits of the font");
}

int main(void)
{
	void* library = dlopen(REGISTRY, RTLD_NOW);
	if (!library)
	{
		printf("FAIL: %s\n", dlerror());
		return 1;
	}
	getScope = dlsym(library, "XTGetScopeForFont");
	copyProperties = dlsym(library, "XTCopyPropertiesForFont");
	CFStringRef* enabledKey = dlsym(library, "kXTFontPropertyEnabled");
	CFStringRef* familyKey = dlsym(library, "kXTFontPropertyFamilyName");
	if (!getScope || !copyProperties || !enabledKey || !familyKey)
	{
		printf("FAIL: missing symbols\n");
		return 1;
	}
	expect(CFEqual(*enabledKey, CFSTR("NSCTFontEnabledAttribute")), "kXTFontPropertyEnabled");
	expect(CFEqual(*familyKey, CFSTR("NSFontFamilyAttribute")), "kXTFontPropertyFamilyName");

	// a font file of the system, whatever it is
	CTFontCollectionRef collection = CTFontCollectionCreateFromAvailableFonts(NULL);
	CFArrayRef fonts = CTFontCollectionCreateMatchingFontDescriptors(collection);
	CFStringRef name = NULL, family = NULL;
	CFURLRef file = NULL;
	for (CFIndex i = 0; fonts && i < CFArrayGetCount(fonts) && !file; i++)
	{
		CTFontDescriptorRef font = CFArrayGetValueAtIndex(fonts, i);
		name = CTFontDescriptorCopyAttribute(font, kCTFontNameAttribute);
		family = CTFontDescriptorCopyAttribute(font, kCTFontFamilyNameAttribute);
		if (name && family && CFStringGetLength(family) && CFStringGetCharacterAtIndex(family, 0) != '.')
			file = CTFontDescriptorCopyAttribute(font, kCTFontURLAttribute);
	}
	if (!file)
	{
		printf("FAIL: no font\n");
		return 1;
	}
	CFShow(file);

	CFURLRef face = withFragment(file, name);
	CFArrayRef both = list(*enabledKey, *familyKey);
	expect(getScope(face) == 2, "the scope of an installed font");
	for (uint32_t scopes = 2; scopes <= 7; scopes++)
	{
		CFDictionaryRef properties = copyProperties(face, both, scopes);
		int state = 0;
		expect(properties && CFDictionaryGetCount(properties) == 2, "the properties of an installed font");
		if (!properties)
			continue;
		CFTypeRef enabled = CFDictionaryGetValue(properties, *enabledKey);
		expect(enabled && CFGetTypeID(enabled) == CFNumberGetTypeID()
			&& CFNumberGetValue(enabled, kCFNumberIntType, &state) && state == 1, "enabled is the number 1");
		CFTypeRef found = CFDictionaryGetValue(properties, *familyKey);
		expect(found && CFEqual(found, family), "the family name");
	}
	expect(!copyProperties(face, both, 0), "no scope");
	expect(!copyProperties(face, both, 1), "an installed font is not one of the process");
	expect(!copyProperties(withFragment(file, CFSTR("NoSuchFontXq")), both, 6), "another font name");
	expect(!copyProperties(face, list(CFSTR("NoSuchKeyXq"), *familyKey), 6), "one unknown key");
	CFDictionaryRef none = copyProperties(face, CFArrayCreate(NULL, NULL, 0, &kCFTypeArrayCallBacks), 6);
	expect(none && CFDictionaryGetCount(none) == 0, "no keys");

	CFURLRef missing = CFURLCreateWithString(NULL, CFSTR("file:///no/such/font.ttf#postscript-name=NoSuchFontXq"), NULL);
	expect(getScope(missing) == 0, "the scope of a missing file");
	expect(!copyProperties(missing, both, 7), "the properties of a missing file");

	checkParser(name);
	printf(failures ? "FAILED\n" : "OK\n");
	return failures != 0;
}
