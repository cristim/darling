// CFLAGS: -framework CoreServices -framework CoreFoundation
// Identity Services, third round: is an account found by a full name that
// differs from its short name, and where does "hidden" end. No existing account
// on a hosted runner answers this, so it makes four records that cannot log in
// (no password, no home) and deletes them. It does so only on a throw-away
// GitHub-hosted runner. Only its own made-up names are printed.
// The queries run in a child process, so a crash there does not skip the
// deletion.
#include <CoreServices/CoreServices.h>
#include <ctype.h>
#include <dlfcn.h>
#include <pwd.h>
#include <spawn.h>
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include <sys/wait.h>
#include <unistd.h>

extern char **environ;

static const struct account { const char *name, *uid, *full, *middle; } accounts[] = {
	{ "csp19a", "777", "Zebrafish Quokka", "fish Quo" },
	{ "_csp19b", "778", "Walrus Tamarin", "rus Tam" },
	{ "csp19c", "499", "Narwhal Ibex", "whal Ib" },
	{ "csp19d", "500", "Pangolin Axolotl", "olin Axo" },
};
#define ACCOUNTS (sizeof(accounts) / sizeof(accounts[0]))

static int spawn(char *const argv[])
{
	pid_t pid;
	int status = 0;
	if (posix_spawn(&pid, argv[0], NULL, NULL, argv, environ) != 0 || waitpid(pid, &status, 0) != pid)
		return -1;
	return WIFEXITED(status) ? WEXITSTATUS(status) : 128 + WTERMSIG(status);
}

static int dscl(const char *verb, const char *name, const char *key, const char *value)
{
	char path[64];
	snprintf(path, sizeof(path), "/Users/%s", name);
	char *argv[] = { "/usr/bin/sudo", "-n", "/usr/bin/dscl", ".", (char *) verb, path,
		(char *) key, (char *) value, NULL };
	return spawn(argv);
}

static void show(const char *what, CSIdentityQueryRef query, CSIdentityQueryFlags flags, uid_t wanted)
{
	long count = -1;
	int hit = 0;
	if (query && CSIdentityQueryExecute(query, flags, NULL)) {
		CFArrayRef results = CSIdentityQueryCopyResults(query);
		count = results ? (long) CFArrayGetCount(results) : -1;
		for (CFIndex i = 0; i < count; i++)
			hit |= CSIdentityGetPosixID((CSIdentityRef) CFArrayGetValueAtIndex(results, i)) == wanted;
		if (results)
			CFRelease(results);
	}
	if (query)
		CFRelease(query);
	printf("  %s flags=%d: count=%ld found=%d\n", what, (int) flags, count, hit);
}

static void byName(const char *what, const char *text, long method, uid_t wanted, CSIdentityQueryFlags flags)
{
	CFStringRef name = CFStringCreateWithCString(NULL, text, kCFStringEncodingUTF8);
	show(what, CSIdentityQueryCreateForName(NULL, name, method, kCSIdentityClassUser,
		CSGetLocalIdentityAuthority()), flags, wanted);
	CFRelease(name);
}

static void details(const char *text, uid_t wanted, const char *full)
{
	CFStringRef name = CFStringCreateWithCString(NULL, text, kCFStringEncodingUTF8);
	CSIdentityQueryRef query = CSIdentityQueryCreateForName(NULL, name, kCSIdentityQueryStringEquals,
		kCSIdentityClassUser, CSGetLocalIdentityAuthority());
	CFRelease(name);
	if (!query || !CSIdentityQueryExecute(query, kCSIdentityQueryIncludeHiddenIdentities, NULL))
		return;
	CFArrayRef results = CSIdentityQueryCopyResults(query);
	if (results && CFArrayGetCount(results)) {
		CSIdentityRef identity = (CSIdentityRef) CFArrayGetValueAtIndex(results, 0);
		Boolean (*isHidden)(CSIdentityRef) =
			(Boolean (*)(CSIdentityRef)) dlsym(RTLD_DEFAULT, "CSIdentityIsHidden");
		CFStringRef expected = CFStringCreateWithCString(NULL, full, kCFStringEncodingUTF8);
		CFStringRef got = CSIdentityGetFullName(identity);
		printf("  id=%d hidden=%d fullNameAsSet=%d\n", (int) CSIdentityGetPosixID(identity),
			isHidden ? isHidden(identity) : -1, got && CFEqual(got, expected));
		CFRelease(expected);
	}
	if (results)
		CFRelease(results);
	CFRelease(query);
}

static void upper(char *out, size_t size, const char *text)
{
	size_t i = 0;
	for (; text[i] && i + 1 < size; i++)
		out[i] = (char) toupper((unsigned char) text[i]);
	out[i] = '\0';
}

static void queries(void)
{
	for (unsigned i = 0; i < ACCOUNTS; i++) {
		const struct account *a = &accounts[i];
		uid_t uid = (uid_t) atoi(a->uid);
		char shortMiddle[8], shortUpper[8], fullUpper[32], start[32], lower[32];
		snprintf(shortMiddle, sizeof(shortMiddle), "%.3s", a->name + 2);
		snprintf(start, sizeof(start), "%.*s", (int) strlen(a->full) - 2, a->full);
		snprintf(lower, sizeof(lower), "%s", a->full);
		for (char *p = lower; *p; p++)
			if (*p >= 'A' && *p <= 'Z')
				*p += 'a' - 'A';
		upper(shortUpper, sizeof(shortUpper), shortMiddle);
		upper(fullUpper, sizeof(fullUpper), a->middle);
		printf("%s uid %s\n", a->name, a->uid);
		details(a->name, uid, a->full);
		for (CSIdentityQueryFlags flags = 0; flags <= 2; flags += 2) {
			byName("short name", a->name, kCSIdentityQueryStringEquals, uid, flags);
			byName("full name", a->full, kCSIdentityQueryStringEquals, uid, flags);
			show("by ID", CSIdentityQueryCreateForPosixID(NULL, uid, kCSIdentityClassUser,
				CSGetLocalIdentityAuthority()), flags, uid);
		}
		byName("full name, lower case", lower, kCSIdentityQueryStringEquals, uid, 2);
		byName("start of full name", start, kCSIdentityQueryStringBeginsWith, uid, 2);
		byName("method 3, middle of short name", shortMiddle, 3, uid, 2);
		byName("method 3, middle of short name in upper case", shortUpper, 3, uid, 2);
		byName("method 3, middle of full name", a->middle, 3, uid, 2);
		byName("method 3, middle of full name in upper case", fullUpper, 3, uid, 2);
	}
}

int main(int argc, char **argv)
{
	setvbuf(stdout, NULL, _IONBF, 0);
	if (argc > 1 && strcmp(argv[1], "queries") == 0) {
		alarm(60);
		queries();
		return 0;
	}
	if (argc > 1 && strcmp(argv[1], "asroot") == 0) {
		alarm(30);
		printf("as euid %d, current user\n", (int) geteuid());
		for (CSIdentityQueryFlags flags = 0; flags <= 2; flags += 2)
			show("current user", CSIdentityQueryCreateForCurrentUser(NULL), flags, geteuid());
		return 0;
	}

	const char *actions = getenv("GITHUB_ACTIONS"), *runner = getenv("RUNNER_ENVIRONMENT");
	if (!actions || strcmp(actions, "true") || !runner || strcmp(runner, "github-hosted")) {
		printf("skipped: not a GitHub-hosted runner\n");
		return 0;
	}
	// The current user query of a hidden account (root); this changes nothing.
	char *asRoot[] = { "/usr/bin/sudo", "-n", argv[0], "asroot", NULL };
	printf("asroot exit=%d\n", spawn(asRoot));

	// Stop if any name or ID is there already: nothing that existed is deleted.
	for (unsigned i = 0; i < ACCOUNTS; i++)
		if (getpwnam(accounts[i].name) || getpwuid((uid_t) atoi(accounts[i].uid))
				|| dscl("-read", accounts[i].name, NULL, NULL) == 0) {
			printf("skipped: a name or ID is taken\n");
			return 0;
		}

	int attempted[ACCOUNTS] = { 0 };
	for (unsigned i = 0; i < ACCOUNTS; i++) {
		const struct account *a = &accounts[i];
		// Marked before the create: one that fails midway may leave a record.
		attempted[i] = 1;
		int record = dscl("-create", a->name, "UniqueID", a->uid);
		int group = dscl("-create", a->name, "PrimaryGroupID", "20");
		int real = dscl("-create", a->name, "RealName", a->full);
		printf("created %s: uid=%d group=%d realName=%d\n", a->name, record, group, real);
	}
	sleep(3);
	char *child[] = { argv[0], "queries", NULL };
	printf("queries exit=%d\n", spawn(child));
	for (unsigned i = 0; i < ACCOUNTS; i++)
		if (attempted[i])
			printf("deleted %s: %d\n", accounts[i].name, dscl("-delete", accounts[i].name, NULL, NULL));
	return 0;
}
