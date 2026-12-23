// CFLAGS: -framework CoreServices -framework CoreFoundation
// Identity Services lookups: the constants and what Apple's pages leave open.
// Prints no user name except root. Queries include hidden identities unless a
// line says "flags 0". Invalid and crash-prone calls come last. It cannot tell
// the real from the effective user ID: both are the same here.
#include <CoreServices/CoreServices.h>
#include <dlfcn.h>
#include <pwd.h>
#include <stdio.h>
#include <string.h>
#include <unistd.h>

static CSIdentityAuthorityRef local;
#define HIDDEN kCSIdentityQueryIncludeHiddenIdentities

static void printError(CFErrorRef error)
{
	if (!error) {
		printf(" error=NULL");
		return;
	}
	char domain[128] = "?";
	CFStringGetCString(CFErrorGetDomain(error), domain, sizeof(domain), kCFStringEncodingUTF8);
	printf(" error=%s/%ld", domain, (long) CFErrorGetCode(error));
}

// Prints only counts, IDs and, for root and system groups, names.
static void dump(const char *what, CFArrayRef results)
{
	if (!results) {
		printf("%s: results=NULL\n", what);
		return;
	}
	printf("%s: count=%ld", what, (long) CFArrayGetCount(results));
	for (CFIndex i = 0; i < CFArrayGetCount(results) && i < 6; i++) {
		CSIdentityRef identity = (CSIdentityRef) CFArrayGetValueAtIndex(results, i);
		id_t posixID = CSIdentityGetPosixID(identity);
		printf(" [id=%d", (int) posixID);
		if (posixID == 0 || posixID == 80 || posixID == (id_t) -2) {
			char name[128] = "?", full[128] = "?";
			CFStringRef n = CSIdentityGetPosixName(identity), f = CSIdentityGetFullName(identity);
			if (n)
				CFStringGetCString(n, name, sizeof(name), kCFStringEncodingUTF8);
			if (f)
				CFStringGetCString(f, full, sizeof(full), kCFStringEncodingUTF8);
			printf(" name=%s full=%s", n ? name : "NULL", f ? full : "NULL");
		}
		printf("]");
	}
	printf("\n");
}

// PostgresPrefs releases this borrowed string, so its count matters.
static void retainCount(const char *what, CFArrayRef results)
{
	if (results && CFArrayGetCount(results)) {
		CFStringRef name = CSIdentityGetPosixName((CSIdentityRef) CFArrayGetValueAtIndex(results, 0));
		if (name)
			printf("%s: name retain count=%ld\n", what, (long) CFGetRetainCount(name));
	}
}

static void execute(const char *what, CSIdentityQueryRef query, CSIdentityQueryFlags flags)
{
	if (!query) {
		printf("%s: query=NULL\n", what);
		return;
	}
	CFErrorRef error = NULL;
	Boolean ok = CSIdentityQueryExecute(query, flags, &error);
	printf("%s: ok=%d", what, ok);
	printError(error);
	printf("\n");
	CFArrayRef results = CSIdentityQueryCopyResults(query);
	dump(what, results);
	if (results)
		CFRelease(results);
	CFRelease(query);
}

static void byName(const char *what, CFStringRef name, long method, long wanted)
{
	execute(what, CSIdentityQueryCreateForName(NULL, name, method, wanted, local), HIDDEN);
}

int main(void)
{
	setvbuf(stdout, NULL, _IONBF, 0);
	alarm(60);

	printf("constants: user=%d group=%d equals=%d begins=%d events=%d hidden=%d unknownAuthority=%d\n",
		(int) kCSIdentityClassUser, (int) kCSIdentityClassGroup, (int) kCSIdentityQueryStringEquals,
		(int) kCSIdentityQueryStringBeginsWith, (int) kCSIdentityQueryGenerateUpdateEvents,
		(int) kCSIdentityQueryIncludeHiddenIdentities, (int) kCSIdentityUnknownAuthorityErr);

	local = CSGetLocalIdentityAuthority();
	CSIdentityAuthorityRef fallback = CSGetDefaultIdentityAuthority();
	printf("authorities: local=%d default=%d same=%d stable=%d\n", local != NULL, fallback != NULL,
		local == fallback, local == CSGetLocalIdentityAuthority());

	byName("user root", CFSTR("root"), kCSIdentityQueryStringEquals, kCSIdentityClassUser);
	byName("user ROOT", CFSTR("ROOT"), kCSIdentityQueryStringEquals, kCSIdentityClassUser);
	byName("user full name", CFSTR("System Administrator"), kCSIdentityQueryStringEquals, kCSIdentityClassUser);
	byName("user full name lower", CFSTR("system administrator"), kCSIdentityQueryStringEquals, kCSIdentityClassUser);
	byName("user begins roo", CFSTR("roo"), kCSIdentityQueryStringBeginsWith, kCSIdentityClassUser);
	byName("user begins System Adm", CFSTR("System Adm"), kCSIdentityQueryStringBeginsWith, kCSIdentityClassUser);
	byName("user begins Admin", CFSTR("Administrator"), kCSIdentityQueryStringBeginsWith, kCSIdentityClassUser);
	byName("user unknown", CFSTR("no-such-user-7f3a"), kCSIdentityQueryStringEquals, kCSIdentityClassUser);
	byName("user _www", CFSTR("_www"), kCSIdentityQueryStringEquals, kCSIdentityClassUser);
	static const struct { const char *what; CFStringRef name; long wanted; } plain[] = {
		{ "flags 0 user root", CFSTR("root"), kCSIdentityClassUser },
		{ "flags 0 user _www", CFSTR("_www"), kCSIdentityClassUser },
		{ "flags 0 group wheel", CFSTR("wheel"), kCSIdentityClassGroup },
		{ "flags 0 group admin", CFSTR("admin"), kCSIdentityClassGroup },
	};
	for (int i = 0; i < 4; i++)
		execute(plain[i].what, CSIdentityQueryCreateForName(NULL, plain[i].name,
			kCSIdentityQueryStringEquals, plain[i].wanted, local), 0);
	byName("group admin", CFSTR("admin"), kCSIdentityQueryStringEquals, kCSIdentityClassGroup);
	byName("group Administrators", CFSTR("Administrators"), kCSIdentityQueryStringEquals, kCSIdentityClassGroup);
	byName("group wheel", CFSTR("wheel"), kCSIdentityQueryStringEquals, kCSIdentityClassGroup);
	byName("group nobody", CFSTR("nobody"), kCSIdentityQueryStringEquals, kCSIdentityClassGroup);
	byName("user root in groups", CFSTR("root"), kCSIdentityQueryStringEquals, kCSIdentityClassGroup);
	execute("posix 0", CSIdentityQueryCreateForPosixID(NULL, 0, kCSIdentityClassUser, local), HIDDEN);
	execute("posix unknown", CSIdentityQueryCreateForPosixID(NULL, 987654, kCSIdentityClassUser, local), HIDDEN);
	struct passwd *pw = getpwuid(geteuid());
	CSIdentityQueryRef current = CSIdentityQueryCreateForCurrentUser(NULL);
	if (current && pw) {
		Boolean ok = CSIdentityQueryExecute(current, HIDDEN, NULL);
		CFArrayRef results = CSIdentityQueryCopyResults(current);
		long count = results ? (long) CFArrayGetCount(results) : -1;
		int sameID = 0;
		if (count > 0)
			sameID = CSIdentityGetPosixID((CSIdentityRef) CFArrayGetValueAtIndex(results, 0)) == geteuid();
		printf("current user: ok=%d count=%ld sameID=%d\n", ok, count, sameID);
		retainCount("current user", results);
		if (results)
			CFRelease(results);
	}
	if (current)
		CFRelease(current);

	// The domain Apple declares for Identity Services errors.
	CFStringRef *domain = (CFStringRef *) dlsym(RTLD_DEFAULT, "kCSIdentityErrorDomain");
	char text[128] = "NULL";
	if (domain && *domain)
		CFStringGetCString(*domain, text, sizeof(text), kCFStringEncodingUTF8);
	printf("kCSIdentityErrorDomain=%s\n", text);

	CSIdentityRef root = NULL, wheel = NULL;
	CSIdentityQueryRef userQuery = CSIdentityQueryCreateForPosixID(NULL, 0, kCSIdentityClassUser, local);
	CSIdentityQueryRef groupQuery = CSIdentityQueryCreateForName(NULL, CFSTR("wheel"),
		kCSIdentityQueryStringEquals, kCSIdentityClassGroup, local);
	if (userQuery && groupQuery) {
		CSIdentityQueryExecute(userQuery, HIDDEN, NULL);
		CSIdentityQueryExecute(groupQuery, HIDDEN, NULL);
		CFArrayRef users = CSIdentityQueryCopyResults(userQuery);
		CFArrayRef groups = CSIdentityQueryCopyResults(groupQuery);
		retainCount("root", users);
		if (users && groups && CFArrayGetCount(users) && CFArrayGetCount(groups)) {
			root = (CSIdentityRef) CFArrayGetValueAtIndex(users, 0);
			wheel = (CSIdentityRef) CFArrayGetValueAtIndex(groups, 0);
			printf("member root/wheel=%d\n", CSIdentityIsMemberOfGroup(root, wheel));
		}
	}

	CSIdentityQueryRef query = CSIdentityQueryCreateForName(NULL, CFSTR("root"),
		kCSIdentityQueryStringEquals, kCSIdentityClassUser, local);
	if (query) {
		CFArrayRef before = CSIdentityQueryCopyResults(query);
		dump("before execute", before);
		if (before)
			CFRelease(before);
	}

	// Invalid calls.
	byName("user empty", CFSTR(""), kCSIdentityQueryStringEquals, kCSIdentityClassUser);
	static const unsigned long flags[] = { 1, 4, 8, 0x100 };
	for (int i = 0; i < 4; i++) {
		printf("flags 0x%lx\n", flags[i]);
		execute("  flags", CSIdentityQueryCreateForName(NULL, CFSTR("root"),
			kCSIdentityQueryStringEquals, kCSIdentityClassUser, local), flags[i] | HIDDEN);
	}
	for (long value = 0; value <= 3; value++) {
		printf("value %ld\n", value);
		byName("  as method", CFSTR("root"), value, kCSIdentityClassUser);
		byName("  as class", CFSTR("root"), kCSIdentityQueryStringEquals, value);
	}

	// Crash-prone calls.
	if (query) {
		for (int i = 0; i < 2; i++) {
			CFErrorRef error = NULL;
			printf("execute %d\n", i + 1);
			Boolean ok = CSIdentityQueryExecute(query, HIDDEN, &error);
			printf("execute %d: ok=%d", i + 1, ok);
			printError(error);
			printf("\n");
		}
		CFArrayRef after = CSIdentityQueryCopyResults(query);
		dump("after second execute", after);
		if (after)
			CFRelease(after);
	}
	if (root && wheel) {
		printf("member root/root\n");
		printf("member root/root=%d\n", CSIdentityIsMemberOfGroup(root, root));
		printf("member wheel/wheel\n");
		printf("member wheel/wheel=%d\n", CSIdentityIsMemberOfGroup(wheel, wheel));
	}
	printf("NULL authority\n");
	execute("  NULL authority", CSIdentityQueryCreateForName(NULL, CFSTR("root"),
		kCSIdentityQueryStringEquals, kCSIdentityClassUser, NULL), HIDDEN);
	printf("NULL name\n");
	byName("  NULL name", NULL, kCSIdentityQueryStringEquals, kCSIdentityClassUser);
	printf("done\n");
	return 0;
}
