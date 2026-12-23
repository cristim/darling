// CFLAGS: -framework CoreServices -framework CoreFoundation
// Identity Services, second round: which accounts are hidden, whether an
// ordinary account is found by full name, and how long the returned name lives.
// Prints no user name, full name, UUID or mail address of a real account: only
// lengths, counts and yes/no. System account names are constants here.
#include <CoreServices/CoreServices.h>
#include <dlfcn.h>
#include <pwd.h>
#include <stdio.h>
#include <string.h>
#include <unistd.h>

#define HIDDEN kCSIdentityQueryIncludeHiddenIdentities

// Executes and releases the query; the results, or NULL.
static CFArrayRef run(CSIdentityQueryRef query, CSIdentityQueryFlags flags)
{
	CFArrayRef results = NULL;
	if (query && CSIdentityQueryExecute(query, flags, NULL))
		results = CSIdentityQueryCopyResults(query);
	if (query)
		CFRelease(query);
	return results;
}

static long count(CFArrayRef results)
{
	long n = results ? (long) CFArrayGetCount(results) : -1;
	if (results)
		CFRelease(results);
	return n;
}

static CSIdentityQueryRef named(CFStringRef name, long method, long wanted, CSIdentityAuthorityRef authority)
{
	return CSIdentityQueryCreateForName(NULL, name, method, wanted, authority);
}

// One system record: found without and with the flag, its ID, whether Apple
// calls it hidden, and how often its short name is retained.
static void systemRecord(const char *text, long wanted)
{
	CFStringRef name = CFStringCreateWithCString(NULL, text, kCFStringEncodingUTF8);
	CSIdentityAuthorityRef local = CSGetLocalIdentityAuthority();
	long plain = count(run(named(name, kCSIdentityQueryStringEquals, wanted, local), 0));
	CFArrayRef all = run(named(name, kCSIdentityQueryStringEquals, wanted, local), HIDDEN);

	printf("%s %s: flags0=%ld flags2=%ld", wanted == kCSIdentityClassUser ? "user" : "group", text,
		plain, all ? (long) CFArrayGetCount(all) : -1);
	if (all && CFArrayGetCount(all)) {
		CSIdentityRef identity = (CSIdentityRef) CFArrayGetValueAtIndex(all, 0);
		Boolean (*isHidden)(CSIdentityRef) =
			(Boolean (*)(CSIdentityRef)) dlsym(RTLD_DEFAULT, "CSIdentityIsHidden");
		CFStringRef posixName = CSIdentityGetPosixName(identity);
		printf(" id=%d hidden=%d", (int) CSIdentityGetPosixID(identity), isHidden ? isHidden(identity) : -1);
		if (posixName)
			printf(" nameLength=%ld retainCount=%ld", (long) CFStringGetLength(posixName),
				(long) CFGetRetainCount(posixName));
	}
	printf("\n");
	if (all)
		CFRelease(all);
	CFRelease(name);
}

// What a second execution does to the error variable. The sentinel is only
// compared, never used.
static void secondExecution(void)
{
	static int marker;
	CFErrorRef sentinel = (CFErrorRef) &marker, error = sentinel;
	CSIdentityQueryRef query = named(CFSTR("root"), kCSIdentityQueryStringEquals, kCSIdentityClassUser,
		CSGetLocalIdentityAuthority());
	if (!query)
		return;
	Boolean ok = CSIdentityQueryExecute(query, HIDDEN, &error);
	printf("first execution: ok=%d error=%s\n", ok,
		error == sentinel ? "untouched" : error == NULL ? "NULL" : "other");
	error = sentinel;
	printf("second execution\n");
	ok = CSIdentityQueryExecute(query, HIDDEN, &error);
	printf("second execution: ok=%d error=%s\n", ok,
		error == sentinel ? "untouched" : error == NULL ? "NULL" : "other");
	CFRelease(query);
}

static void currentUser(void)
{
	struct passwd *pw = getpwuid(geteuid());
	if (!pw || !pw->pw_gecos)
		return;
	CFStringRef name = CFStringCreateWithCString(NULL, pw->pw_name, kCFStringEncodingUTF8);
	CFStringRef full = CFStringCreateWithBytes(NULL, (const UInt8 *) pw->pw_gecos,
		strcspn(pw->pw_gecos, ","), kCFStringEncodingUTF8, false);
	if (!name || !full)
		return;
	long fullLength = CFStringGetLength(full);
	printf("account: uid=%d nameLength=%ld fullLength=%ld sameIgnoringCase=%d\n", (int) geteuid(),
		(long) CFStringGetLength(name), fullLength,
		CFStringCompare(name, full, kCFCompareCaseInsensitive) == kCFCompareEqualTo);
	printf("current user query: flags0=%ld flags2=%ld\n",
		count(run(CSIdentityQueryCreateForCurrentUser(NULL), 0)),
		count(run(CSIdentityQueryCreateForCurrentUser(NULL), HIDDEN)));

	CSIdentityAuthorityRef authorities[2] = { CSGetLocalIdentityAuthority(), CSGetDefaultIdentityAuthority() };
	for (int i = 0; i < 2; i++) {
		const char *where = i ? "default" : "local";
		printf("%s: by short name=%ld by full name=%ld", where,
			count(run(named(name, kCSIdentityQueryStringEquals, kCSIdentityClassUser, authorities[i]), HIDDEN)),
			count(run(named(full, kCSIdentityQueryStringEquals, kCSIdentityClassUser, authorities[i]), HIDDEN)));
		if (fullLength > 1) {
			CFStringRef start = CFStringCreateWithSubstring(NULL, full, CFRangeMake(0, fullLength - 1));
			printf(" by start of full name=%ld", count(run(named(start,
				kCSIdentityQueryStringBeginsWith, kCSIdentityClassUser, authorities[i]), HIDDEN)));
			CFRelease(start);
		}
		printf("\n");
	}

	CFArrayRef me = run(CSIdentityQueryCreateForCurrentUser(NULL), HIDDEN);
	if (me && CFArrayGetCount(me)) {
		CFStringRef got = CSIdentityGetFullName((CSIdentityRef) CFArrayGetValueAtIndex(me, 0));
		printf("full name: present=%d equalsFirstGecosField=%d\n", got != NULL,
			got && CFEqual(got, full));
	}
	if (me)
		CFRelease(me);
	CFRelease(name);
	CFRelease(full);
}

int main(void)
{
	setvbuf(stdout, NULL, _IONBF, 0);
	alarm(60);

	static const char *users[] = { "root", "daemon", "nobody", "_www", "_spotlight", "_analyticsd" };
	static const char *groups[] = { "wheel", "daemon", "kmem", "sys", "tty", "operator", "mail", "bin",
		"staff", "everyone", "localaccounts", "admin", "nobody", "nogroup", "_developer", "_analyticsusers" };
	for (unsigned i = 0; i < sizeof(users) / sizeof(users[0]); i++)
		systemRecord(users[i], kCSIdentityClassUser);
	for (unsigned i = 0; i < sizeof(groups) / sizeof(groups[0]); i++)
		systemRecord(groups[i], kCSIdentityClassGroup);

	currentUser();

	CSIdentityAuthorityRef local = CSGetLocalIdentityAuthority();
	printf("root by ID, flags0=%ld\n",
		count(run(CSIdentityQueryCreateForPosixID(NULL, 0, kCSIdentityClassUser, local), 0)));
	printf("begins ROO=%ld\n", count(run(named(CFSTR("ROO"), kCSIdentityQueryStringBeginsWith,
		kCSIdentityClassUser, local), HIDDEN)));

	// Risky: a second execution, values Apple does not name, and a NULL name.
	secondExecution();
	static const char *parts[] = { "root", "roo", "oot", "administrator", "system" };
	for (unsigned i = 0; i < sizeof(parts) / sizeof(parts[0]); i++) {
		CFStringRef part = CFStringCreateWithCString(NULL, parts[i], kCFStringEncodingUTF8);
		printf("method 3 '%s'=%ld\n", parts[i],
			count(run(named(part, 3, kCSIdentityClassUser, local), HIDDEN)));
		CFRelease(part);
	}
	printf("NULL name\n");
	CSIdentityQueryRef query = named(NULL, kCSIdentityQueryStringEquals, kCSIdentityClassUser, local);
	printf("NULL name: created=%d\n", query != NULL);
	printf("NULL name: count=%ld\n", count(run(query, HIDDEN)));
	printf("done\n");
	return 0;
}
