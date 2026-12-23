// What CTFontManagerUnregisterFontsForURL answers: scope, URLs that are no file, missing files, system fonts, fonts in use, the
// error pointer on success, and the notification. Public API; prints its own results only.
#import <CoreText/CoreText.h>
#import <Foundation/Foundation.h>
#include <stdio.h>
#include <unistd.h>

static int posted;
static void changed(CFNotificationCenterRef c, void *o, CFNotificationName n, const void *s, CFDictionaryRef i) { posted++; }

static void spin(void) { CFRunLoopRunInMode(kCFRunLoopDefaultMode, 0.5, false); }

static void show(const char *what, bool ok, CFErrorRef e) {
	spin();
	NSError *error = (__bridge NSError *)e;
	printf("%-34s %s error=%s %ld keys=%s notifications=%d\n", what, ok ? "true" : "false", error ? error.domain.UTF8String : "NULL",
		(long)error.code, [[error.userInfo.allKeys sortedArrayUsingSelector:@selector(compare:)] componentsJoinedByString:@","].UTF8String ?: "", posted);
	posted = 0;
}

static void reg(const char *what, NSURL *url, CTFontManagerScope scope) {
	CFErrorRef e = NULL;
	bool ok = CTFontManagerRegisterFontsForURL((__bridge CFURLRef)url, scope, &e);
	show(what, ok, e);
}

static void unreg(const char *what, NSURL *url, CTFontManagerScope scope) {
	CFErrorRef e = NULL;
	bool ok = CTFontManagerUnregisterFontsForURL((__bridge CFURLRef)url, scope, &e);
	show(what, ok, e);
}

int main(void) {
	@autoreleasepool {
		setvbuf(stdout, NULL, _IONBF, 0);
		CFNotificationCenterAddObserver(CFNotificationCenterGetLocalCenter(), &posted, changed, kCTFontManagerRegisteredFontsChangedNotification, NULL,
			CFNotificationSuspensionBehaviorDeliverImmediately);
		CFNotificationCenterAddObserver(CFNotificationCenterGetDistributedCenter(), &posted, changed, kCTFontManagerRegisteredFontsChangedNotification, NULL,
			CFNotificationSuspensionBehaviorDeliverImmediately);
		NSString *system = @"/System/Library/Fonts/Supplemental/Arial.ttf";
		NSString *copy = [NSTemporaryDirectory() stringByAppendingPathComponent:[NSString stringWithFormat:@"unregfont-%d.ttf", getpid()]];
		printf("copied %d\n", [NSFileManager.defaultManager copyItemAtPath:system toPath:copy error:NULL]);
		NSURL *url = [NSURL fileURLWithPath:copy];

		unreg("never registered", url, kCTFontManagerScopeProcess);
		reg("register process", url, kCTFontManagerScopeProcess);
		reg("register process again", url, kCTFontManagerScopeProcess);
		unreg("unregister session scope", url, kCTFontManagerScopeSession);
		unreg("unregister user scope", url, kCTFontManagerScopeUser);
		unreg("unregister none scope", url, kCTFontManagerScopeNone);
		unreg("unregister process", url, kCTFontManagerScopeProcess);
		unreg("unregister process again", url, kCTFontManagerScopeProcess);

		reg("register, then use it", url, kCTFontManagerScopeProcess);
		NSArray *d = CFBridgingRelease(CTFontManagerCreateFontDescriptorsFromURL((__bridge CFURLRef)url));
		CTFontRef font = d.count ? CTFontCreateWithFontDescriptor((__bridge CTFontDescriptorRef)d[0], 12, NULL) : NULL;
		printf("font made: %d\n", font != NULL);
		unreg("unregister while in use", url, kCTFontManagerScopeProcess);
		if (font) CFRelease(font);

		reg("register, then delete the file", url, kCTFontManagerScopeProcess);
		[NSFileManager.defaultManager removeItemAtPath:copy error:NULL];
		unreg("unregister deleted file", url, kCTFontManagerScopeProcess);
		unreg("missing file, never registered", [NSURL fileURLWithPath:@"/nonexistent/x.ttf"], kCTFontManagerScopeProcess);
		unreg("system font file", [NSURL fileURLWithPath:system], kCTFontManagerScopeProcess);
		unreg("directory", [NSURL fileURLWithPath:@"/private/tmp" isDirectory:YES], kCTFontManagerScopeProcess);
		unreg("not a font", [NSURL fileURLWithPath:@"/etc/hosts"], kCTFontManagerScopeProcess);
		unreg("http URL", [NSURL URLWithString:@"http://example.invalid/x.ttf"], kCTFontManagerScopeProcess);
		printf("NULL error pointer: %d\n", CTFontManagerUnregisterFontsForURL((__bridge CFURLRef)url, kCTFontManagerScopeProcess, NULL));
		printf("END\n");
		// last, as it may crash
		if (fork() == 0) { alarm(20); CFErrorRef e = NULL; bool ok = CTFontManagerUnregisterFontsForURL(NULL, kCTFontManagerScopeProcess, &e); printf("NULL URL: %d error %ld\n", ok, e ? (long)CFErrorGetCode(e) : 0L); _exit(0); }
		sleep(3);
	}
	return 0;
}
