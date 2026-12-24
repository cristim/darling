// CFLAGS: -arch i386 -framework Cocoa
// darling#1675, #1676: a 32-bit AppKit program crashes while it reads its preferences for the first time (the URL of the
// home directory is not a valid object). Every step is the first thing a new process does, with three kinds of environment.
#import <Cocoa/Cocoa.h>
#include <spawn.h>
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include <sys/wait.h>
extern char **environ;
// The header calls CFCopyHomeDirectoryURL unavailable on macOS, but CoreFoundation exports it.
extern CFURLRef copyHomeDirectoryURL(void) __asm__("_CFCopyHomeDirectoryURL");
static const char *steps[] = { "CFPreferencesCopyAppValue", "preferredLanguages", "standardUserDefaults", "sharedApplication", "NSHomeDirectory", "home URL used 1000 times" };
static int step(int n)
{
	@autoreleasepool {
		switch (n) {
		case 0: { CFPropertyListRef v = CFPreferencesCopyAppValue(CFSTR("AppleLanguages"), kCFPreferencesCurrentApplication); if (v) CFRelease(v); break; }
		case 1: if (![NSLocale preferredLanguages]) return 3; break;
		case 2: if (![NSUserDefaults standardUserDefaults]) return 3; break;
		case 3: if (![NSApplication sharedApplication]) return 3; break;
		case 4: if (![NSHomeDirectory() length]) return 3; break;
		case 5:
			for (int i = 0; i < 1000; i++) {
				@autoreleasepool {
					CFPreferencesAppSynchronize(kCFPreferencesCurrentApplication);
					CFURLRef home = copyHomeDirectoryURL(), abs = home ? CFURLCopyAbsoluteURL(home) : NULL;
					if (!abs) return 3;
					CFRelease(abs); CFRelease(home);
				}
			}
			break;
		}
	}
	return 42;
}
int main(int argc, char **argv)
{
	if (argc > 1)
		return step(atoi(argv[1]));
	const char *envs[] = { "as is", "HOME unset", "CFFIXED_USER_HOME=/tmp" };
	int bad = 0;
	for (int e = 0; e < 3; e++) {
		if (e == 1) unsetenv("HOME");
		if (e == 2) setenv("CFFIXED_USER_HOME", "/tmp", 1);
		for (int s = 0; s < 6; s++) {
			char n[4]; snprintf(n, sizeof n, "%d", s);
			char *args[] = { argv[0], n, NULL };
			pid_t pid; int status = 0, error = posix_spawn(&pid, argv[0], NULL, NULL, args, environ);
			if (!error) waitpid(pid, &status, 0);
			int ok = !error && WIFEXITED(status) && WEXITSTATUS(status) == 42;
			bad += !ok;
			printf("%s, %s: %s (spawn error %d, status 0x%x)\n", envs[e], steps[s], ok ? "ok" : "FAILED", error, status); fflush(stdout);
		}
	}
	printf("RESULT 1675: %s: %d of 18 steps failed, %zu-bit\n", bad ? "reproduced or another failure, see the steps" : "not reproduced", bad, 8 * sizeof(void *));
	return bad != 0;
}
