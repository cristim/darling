// CFLAGS: -O1 -framework Foundation -framework Cocoa -framework AddressBook -framework Automator -framework AVFoundation -framework AVKit -framework CalendarStore -framework CloudKit -framework Collaboration -framework Contacts -framework ContactsUI -framework CoreAudioKit -framework CoreImage -framework CoreLocation -framework CoreSpotlight -framework CoreTelephony -framework CoreWLAN -framework DiscRecording -framework DiscRecordingUI -framework EventKit -framework GameController -framework GLKit -framework ImageCaptureCore -framework InputMethodKit -framework InstantMessage -framework IOBluetooth -framework IOBluetoothUI -framework IOSurface -framework MapKit -framework MediaLibrary -framework ModelIO -framework MultipeerConnectivity -framework Network -framework OpenDirectory -framework OSAKit -framework PDFKit -framework Photos -framework QTKit -framework Quartz -framework QuickLook -framework SceneKit -framework ScreenSaver -framework ScriptingBridge -framework SecurityFoundation -framework SecurityInterface -framework ShazamKit -framework Speech -framework SpriteKit -framework StoreKit -framework SyncServices -framework UserNotifications -framework Vision -framework WebKit -framework AuthenticationServices -framework AudioVideoBridging -framework Accounts -framework GameplayKit
// libobjc learns its start-up settings from the first batch of images dyld reports, and the main program is the last
// image in it. A program with more than 64 Objective-C images has to get the same treatment as a small one:
// its __objc_rawisa section counts, and its own class wins over a library's class of the same name.
#import <Foundation/Foundation.h>
#import <objc/runtime.h>
#include <mach-o/dyld.h>
#include <mach-o/getsect.h>
#include <mach-o/loader.h>
#include <stdio.h>
#include <string.h>

__attribute__((used, section("__DATA,__objc_rawisa"))) static char rawIsa[4] = { 1 };

@interface Plain : NSObject
@end
@implementation Plain
@end

// Foundation has this class too, and nothing here uses it.
#pragma clang diagnostic ignored "-Wincomplete-implementation"
@implementation NSProtocolChecker
@end

static int hasObjC(const struct mach_header *mh)
{
	unsigned long size;
	const char *segments[] = { "__DATA_CONST", "__DATA", "__OBJC" };
	const char *names[] = { "__objc_imageinfo", "__objc_imageinfo", "__image_info" };
	for (int i = 0; i < 3; i++) {
		if (getsectiondata((const void *)mh, segments[i], names[i], &size) != NULL)
			return 1;
	}
	return 0;
}

int main(int argc, char **argv)
{
	int images = 0, bad = 0;
	for (uint32_t i = 0; i < _dyld_image_count(); i++)
		images += hasObjC(_dyld_get_image_header(i));
	printf("%d Objective-C images\n", images);
	if (images <= 64) {
		printf("RESULT SKIP too few images\n");
		return 77;
	}

	id object = class_createInstance([Plain class], 0);
	int ok = *(void **)(__bridge void *)object == (__bridge void *)[Plain class];
	printf("%s: the program's __objc_rawisa section\n", ok ? "PASS" : "FAIL");
	bad += !ok;

	const char *image = class_getImageName(objc_getClass("NSProtocolChecker"));
	const char *base = strrchr(argv[0], '/');
	base = base != NULL ? base + 1 : argv[0];
	size_t length = image != NULL ? strlen(image) : 0, want = strlen(base);
	ok = length >= want && strcmp(image + length - want, base) == 0;
	printf("%s: the program's class wins (%s)\n", ok ? "PASS" : "FAIL", image != NULL ? image : "none");
	bad += !ok;
	return bad != 0;
}
