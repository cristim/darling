// CFLAGS:
// An app bundle started under another spelling (ASCII case) of its path: by exec, by open, and through a symbolic link.
#include <mach-o/dyld.h>
#include <spawn.h>
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include <sys/stat.h>
#include <sys/wait.h>
#include <unistd.h>

extern char **environ;
static int failures;

static int run(char *const argv[]) {
	pid_t pid;
	int status, error = posix_spawn(&pid, argv[0], NULL, NULL, argv, environ);
	if (error != 0) {
		printf("  posix_spawn: %s\n", strerror(error));
		return -1;
	}
	return waitpid(pid, &status, 0) == pid ? status : -1;
}

static void check(const char *what, char *const argv[], const char *mark) {
	unlink(mark);
	int status = run(argv), seconds = 0;
	while (access(mark, F_OK) != 0 && seconds < 20) {
		sleep(1);
		seconds++;
	}
	int good = access(mark, F_OK) == 0;
	printf("%s %s (status %#x)\n", good ? "ok  " : "FAIL", what, status);
	failures += !good;
}

int main(int argc, char **argv) {
	char self[4096], dir[1024], path[2048], mark[2048], text[4096];
	uint32_t size = sizeof(self);
	if (_NSGetExecutablePath(self, &size) != 0)
		return 2;
	(void)argc;
	char *app = strstr(self, ".app/Contents/MacOS/");
	if (app != NULL) { // started from the bundle: leave a mark beside it
		*app = '\0';
		*strrchr(self, '/') = '\0';
		snprintf(mark, sizeof(mark), "%s/started", self);
		FILE *f = fopen(mark, "w");
		if (f == NULL)
			return 3;
		fprintf(f, "%s\n", argv[0]);
		return fclose(f);
	}
	snprintf(dir, sizeof(dir), "%s/case.%d", getenv("HOME"), getpid());
	mkdir(dir, 0755);
	const char *const parts[] = { "Age Of Test.app", "Age Of Test.app/Contents", "Age Of Test.app/Contents/MacOS" };
	for (int i = 0; i < 3; i++) {
		snprintf(path, sizeof(path), "%s/%s", dir, parts[i]);
		if (mkdir(path, 0755) != 0) {
			perror(path);
			return 2;
		}
	}
	snprintf(path, sizeof(path), "%s/%s/Age Of Test", dir, parts[2]);
	if (run((char *[]){ "/bin/cp", self, path, NULL }) != 0)
		return 2;
	snprintf(path, sizeof(path), "%s/%s/Info.plist", dir, parts[1]);
	FILE *f = fopen(path, "w");
	if (f == NULL)
		return 2;
	fputs("<?xml version=\"1.0\"?><plist version=\"1.0\"><dict><key>CFBundleExecutable</key><string>Age Of Test</string>"
		"<key>CFBundleIdentifier</key><string>org.darling.casetest</string><key>CFBundlePackageType</key>"
		"<string>APPL</string></dict></plist>\n", f);
	fclose(f);
	snprintf(mark, sizeof(mark), "%s/started", dir);

	snprintf(path, sizeof(path), "%s/Age Of Test.app/Contents/MacOS/Age Of Test", dir);
	check("exec, the spelling on disk", (char *[]){ path, NULL }, mark);
	snprintf(path, sizeof(path), "%s/Age of Test.app/Contents/MacOS/Age of Test", dir);
	check("exec, another spelling", (char *[]){ path, NULL }, mark);
	snprintf(path, sizeof(path), "%s/Age Of Test.app", dir);
	check("open, the spelling on disk", (char *[]){ "/usr/bin/open", path, NULL }, mark);
	snprintf(path, sizeof(path), "%s/Age of Test.app", dir);
	check("open, another spelling", (char *[]){ "/usr/bin/open", path, NULL }, mark);
	snprintf(text, sizeof(text), "%s/link", dir);
	symlink(dir, text);
	snprintf(path, sizeof(path), "%s/link/Age of Test.app", dir);
	check("open, another spelling behind a link", (char *[]){ "/usr/bin/open", path, NULL }, mark);
	printf("%d failed\n", failures);
	return failures != 0;
}
