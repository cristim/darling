// CFLAGS: -Wall
// darlinghq/darling#838 (open crashes, with and without an application) and #834 ("LSOpenURLsWithRole STUB", "Failed to
// launch: -4"). open starts a bundle made here, whose program (this file again) writes a marker.
// Exit code: 0 not reproduced, 1 reproduced, 3 cannot tell.
#include <fcntl.h>
#include <limits.h>
#include <mach-o/dyld.h>
#include <signal.h>
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include <sys/stat.h>
#include <sys/wait.h>
#include <unistd.h>

static int finish(int code, const char *crash, const char *stub) {
	printf("RESULT 838: %s\nRESULT 834: %s\n", crash, stub);
	return code;
}

static int unsure(const char *why) {
	printf("cannot tell: %s\n", why);
	return finish(3, "cannot tell", "cannot tell");
}

static void tooLong(int number) {
	static const char text[] = "RESULT 838: cannot tell: open does not end\nRESULT 834: cannot tell: open does not end\n";
	write(1, text, sizeof(text) - 1);
	_exit(3);
}

// Runs a command; its output goes to output.txt and is shown. Returns the signal that ended open, or 0.
static int run(const char *command, int *status) {
	char line[2 * PATH_MAX], text[4096] = "";
	snprintf(line, sizeof(line), "STUB_VERBOSE=1 %s >output.txt 2>&1 </dev/null", command);
	int result = system(line);
	FILE *file = fopen("output.txt", "r");
	if (file) {
		text[fread(text, 1, sizeof(text) - 1, file)] = 0;
		fclose(file);
	}
	*status = WIFEXITED(result) ? WEXITSTATUS(result) : 128 + WTERMSIG(result);
	printf("$ %s\n%s\nstatus %d\n", command, text, *status);
	if (strstr(text, "LSOpenURLsWithRole STUB") || strstr(text, "Failed to launch: -4"))
		return -1;
	return *status > 128 ? *status - 128 : 0;
}

int main(int argc, char **argv) {
	char self[PATH_MAX], real[PATH_MAX], folder[] = "/tmp/open-838-XXXXXX";
	uint32_t size = sizeof(self);
	if (_NSGetExecutablePath(self, &size) != 0 || !realpath(self, real))
		return unsure("no path of the test");
	char *inside = strstr(real, "/Marker.app/Contents/MacOS/");
	if (inside) {
		strcpy(inside, "/marker");
		close(open(real, O_CREAT | O_WRONLY, 0644));
		return 0;
	}

	setvbuf(stdout, NULL, _IONBF, 0);
	signal(SIGALRM, tooLong);
	alarm(75);
	if (!mkdtemp(folder) || chdir(folder) != 0)
		return unsure("no temporary folder");
	mkdir("Marker.app", 0755);
	mkdir("Marker.app/Contents", 0755);
	mkdir("Marker.app/Contents/MacOS", 0755);
	FILE *plist = fopen("Marker.app/Contents/Info.plist", "w");
	if (!plist)
		return unsure("the bundle cannot be written");
	fputs("<?xml version=\"1.0\" encoding=\"UTF-8\"?>\n<plist version=\"1.0\"><dict>"
	      "<key>CFBundleExecutable</key><string>Marker</string><key>CFBundleIdentifier</key><string>org.darlinghq.test.marker</string>"
	      "<key>CFBundleName</key><string>Marker</string><key>CFBundlePackageType</key><string>APPL</string></dict></plist>\n", plist);
	fclose(plist);
	char command[2 * PATH_MAX];
	int status, ended;
	snprintf(command, sizeof(command), "/bin/cp '%s' Marker.app/Contents/MacOS/Marker", real);
	run(command, &status);
	// The program has to work by itself, or its silence says nothing about open.
	run("Marker.app/Contents/MacOS/Marker", &status);
	if (access("marker", F_OK) != 0 || unlink("marker") != 0)
		return unsure("the program of the bundle does not run by itself");

	if ((ended = run("/usr/bin/open", &status)) > 0)
		return finish(1, "reproduced: open without arguments crashes", "cannot tell: open crashes");
	ended = run("/usr/bin/open Marker.app", &status);
	if (ended > 0)
		return finish(1, "reproduced: open crashes with an application", "cannot tell: open crashes");
	if (ended < 0)
		return finish(1, "cannot tell: open is a stub", "reproduced: open is a stub");
	for (int i = 0; i < 60 && access("marker", F_OK) != 0; i++)
		usleep(500000);
	if (access("marker", F_OK) == 0)
		return finish(0, "not reproduced: open starts an application", "not reproduced: open starts an application");
	return finish(3, "cannot tell: open does not crash, but the application does not start", "cannot tell: no stub message, but the application does not start");
}
