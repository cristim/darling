// CFLAGS: -framework CoreServices
// Copyright (C) 2026 Darling Team
//
// An application named by a relative URL starts, as with "open App.app": launchd, which starts it, runs in another
// directory. The bundle's program is a script that leaves a file next to the bundle.
#include <CoreServices/CoreServices.h>
#include <stdio.h>
#include <stdlib.h>
#include <sys/stat.h>
#include <unistd.h>

static void put(const char *path, const char *text) {
	FILE *file = fopen(path, "w");
	if (!file || fputs(text, file) == EOF || fclose(file) != 0) {
		perror(path);
		exit(1);
	}
}

int main(void) {
	char folder[] = "/tmp/open-relative-XXXXXX";
	if (!mkdtemp(folder) || chdir(folder) != 0) {
		perror(folder);
		return 1;
	}
	mkdir("Marker.app", 0755);
	mkdir("Marker.app/Contents", 0755);
	mkdir("Marker.app/Contents/MacOS", 0755);
	put("Marker.app/Contents/Info.plist",
		"<?xml version=\"1.0\" encoding=\"UTF-8\"?>\n<plist version=\"1.0\"><dict>"
		"<key>CFBundleExecutable</key><string>Marker</string>"
		"<key>CFBundleIdentifier</key><string>org.darlinghq.test.open-relative</string>"
		"<key>CFBundlePackageType</key><string>APPL</string></dict></plist>\n");
	put("Marker.app/Contents/MacOS/Marker", "#!/bin/sh\necho started > \"${0%/Marker.app/*}/started\"\n");
	chmod("Marker.app/Contents/MacOS/Marker", 0755);

	CFURLRef url = CFURLCreateWithFileSystemPath(NULL, CFSTR("Marker.app"), kCFURLPOSIXPathStyle, true);
	OSStatus status = LSOpenCFURLRef(url, NULL);
	CFRelease(url);
	for (int i = 0; i < 100 && access("started", F_OK) != 0; i++)
		usleep(100000);
	int started = access("started", F_OK) == 0;
	printf("%s: LSOpenCFURLRef %d, the application %s\n", status == noErr && started ? "PASS" : "FAIL", (int)status,
		started ? "started" : "did not start");

	unlink("started");
	unlink("Marker.app/Contents/MacOS/Marker");
	unlink("Marker.app/Contents/Info.plist");
	rmdir("Marker.app/Contents/MacOS");
	rmdir("Marker.app/Contents");
	rmdir("Marker.app");
	chdir("/");
	rmdir(folder);
	return status != noErr || !started;
}
