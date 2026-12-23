// CFLAGS: -DDARLING=1 -framework CoreServices -framework CoreFoundation
// (build it without -DDARLING=1 on macOS)
// Looking up users and groups with Identity Services. root, wheel, admin,
// nobody and the account that runs the test exist on macOS and in Darling. The
// rows outside DARLING follow what macOS 26.7.3 answers.
#include <CoreServices/CoreServices.h>
#include <pwd.h>
#include <stdio.h>
#include <string.h>
#include <unistd.h>

static int failures;
#define CHECK(cond, what) do { if (!(cond)) { failures++; printf("FAIL: %s\n", what); } } while (0)

// Executes and releases the query and returns its results, or NULL.
static CFArrayRef run(CSIdentityQueryRef query)
{
	CFArrayRef results = NULL;

	CHECK(query != NULL, "query was not created");
	if (query == NULL)
		return NULL;
	// Apple calls root and wheel hidden identities.
	if (CSIdentityQueryExecute(query, kCSIdentityQueryIncludeHiddenIdentities, NULL))
		results = CSIdentityQueryCopyResults(query);
	CFRelease(query);
	return results;
}

// The number of results of a query by name with these flags, or -1.
static long countWithFlags(CFStringRef name, CSIdentityClass wanted, CSIdentityQueryFlags flags)
{
	long count = -1;
	CSIdentityQueryRef query = CSIdentityQueryCreateForName(NULL, name, kCSIdentityQueryStringEquals,
		wanted, CSGetLocalIdentityAuthority());

	if (query && CSIdentityQueryExecute(query, flags, NULL)) {
		CFArrayRef results = CSIdentityQueryCopyResults(query);
		count = results ? CFArrayGetCount(results) : -1;
		if (results)
			CFRelease(results);
	}
	if (query)
		CFRelease(query);
	return count;
}

static CFArrayRef byName(CFStringRef name, CSIdentityQueryStringComparisonMethod method, CSIdentityClass wanted)
{
	return run(CSIdentityQueryCreateForName(NULL, name, method, wanted, CSGetLocalIdentityAuthority()));
}

// The identity with this POSIX ID, borrowed from the results.
static CSIdentityRef withID(CFArrayRef results, id_t posixID)
{
	for (CFIndex i = 0; results && i < CFArrayGetCount(results); i++) {
		CSIdentityRef identity = (CSIdentityRef) CFArrayGetValueAtIndex(results, i);
		if (CSIdentityGetPosixID(identity) == posixID)
			return identity;
	}
	return NULL;
}

static void release(CFArrayRef results)
{
	if (results)
		CFRelease(results);
}

int main(void)
{
	CHECK(CSGetLocalIdentityAuthority() != NULL, "no local authority");
	CHECK(CSGetDefaultIdentityAuthority() != NULL, "no default authority");
	CHECK(CSGetDefaultIdentityAuthority() != CSGetLocalIdentityAuthority(), "one authority for both");

	CFArrayRef users = byName(CFSTR("root"), kCSIdentityQueryStringEquals, kCSIdentityClassUser);
	CSIdentityRef root = withID(users, 0);
	CHECK(users && CFArrayGetCount(users) == 1, "more than one root");
	CHECK(root != NULL, "root not found by name");
	CHECK(root && CFEqual(CSIdentityGetPosixName(root), CFSTR("root")), "POSIX name of root");
	CHECK(root && CFEqual(CSIdentityGetFullName(root), CFSTR("System Administrator")), "full name of root");

	CFArrayRef found = byName(CFSTR("roo"), kCSIdentityQueryStringBeginsWith, kCSIdentityClassUser);
	CHECK(withID(found, 0) != NULL, "root not found by the start of its name");
	release(found);
	found = byName(CFSTR("roo"), kCSIdentityQueryStringEquals, kCSIdentityClassUser);
	CHECK(found && CFArrayGetCount(found) == 0, "part of a name matched as equal");
	release(found);
	// The full name is not searched, neither whole nor from its start.
	found = byName(CFSTR("System Administrator"), kCSIdentityQueryStringEquals, kCSIdentityClassUser);
	CHECK(found && CFArrayGetCount(found) == 0, "found by full name");
	release(found);
	found = byName(CFSTR("System Adm"), kCSIdentityQueryStringBeginsWith, kCSIdentityClassUser);
	CHECK(found && CFArrayGetCount(found) == 0, "found by the start of the full name");
	release(found);
	found = byName(CFSTR("ROOT"), kCSIdentityQueryStringEquals, kCSIdentityClassUser);
	CHECK(withID(found, 0) != NULL, "case of the name");
	release(found);
	found = byName(CFSTR("ROO"), kCSIdentityQueryStringBeginsWith, kCSIdentityClassUser);
	CHECK(withID(found, 0) != NULL, "case of the start of a name");
	release(found);
	// Comparison method 3, which has no public name, finds the short names that
	// contain the text.
	found = byName(CFSTR("oot"), 3, kCSIdentityClassUser);
	CHECK(withID(found, 0) != NULL, "method 3");
	release(found);
	found = byName(CFSTR("OOT"), 3, kCSIdentityClassUser);
	CHECK(withID(found, 0) != NULL, "method 3 in upper case");
	release(found);
	found = byName(CFSTR("Administr"), 3, kCSIdentityClassUser);
	CHECK(found && withID(found, 0) == NULL, "method 3 searched the full name");
	release(found);
	found = byName(CFSTR(""), kCSIdentityQueryStringEquals, kCSIdentityClassUser);
	CHECK(found && CFArrayGetCount(found) == 0, "empty name");
	release(found);

	// Hidden identities are only found when asked for.
	CHECK(countWithFlags(CFSTR("root"), kCSIdentityClassUser, 0) == 0, "root is not hidden");
	CHECK(countWithFlags(CFSTR("_www"), kCSIdentityClassUser, 0) == 0, "_www is not hidden");
	CHECK(countWithFlags(CFSTR("wheel"), kCSIdentityClassGroup, 0) == 0, "wheel is not hidden");
	CHECK(countWithFlags(CFSTR("admin"), kCSIdentityClassGroup, 0) == 1, "admin is hidden");
	CHECK(countWithFlags(CFSTR("nobody"), kCSIdentityClassGroup, 0) == 0, "group -2 is not hidden");
	CHECK(countWithFlags(CFSTR("daemon"), kCSIdentityClassGroup, 0) == 0, "group daemon is not hidden");
	CHECK(countWithFlags(CFSTR("staff"), kCSIdentityClassGroup, 0) == 0, "staff is not hidden");
	CHECK(countWithFlags(CFSTR("staff"), kCSIdentityClassGroup,
		kCSIdentityQueryIncludeHiddenIdentities) == 1, "staff not found");
	CHECK(countWithFlags(CFSTR("root"), kCSIdentityClassUser,
		0x100 | kCSIdentityQueryIncludeHiddenIdentities) == 1, "another flag changes the result");

	// An unknown class or comparison method finds nothing.
	CHECK(countWithFlags(CFSTR("root"), 0, kCSIdentityQueryIncludeHiddenIdentities) == 0, "class 0");
	CHECK(countWithFlags(CFSTR("root"), 3, kCSIdentityQueryIncludeHiddenIdentities) == 0, "class 3");
	found = byName(CFSTR("root"), 0, kCSIdentityClassUser);
	CHECK(found && CFArrayGetCount(found) == 0, "comparison method 0");
	release(found);

	found = byName(CFSTR("no-such-user-7f3a"), kCSIdentityQueryStringEquals, kCSIdentityClassUser);
	CHECK(found && CFArrayGetCount(found) == 0, "unknown name");
	release(found);

	found = run(CSIdentityQueryCreateForPosixID(NULL, 0, kCSIdentityClassUser, CSGetLocalIdentityAuthority()));
	CHECK(withID(found, 0) != NULL, "root not found by POSIX ID");
	release(found);

	struct passwd *pw = getpwuid(geteuid());
	found = run(CSIdentityQueryCreateForCurrentUser(NULL));
	CSIdentityRef me = withID(found, geteuid());
	CHECK(me != NULL, "current user not found");
	CFStringRef myName = pw ? CFStringCreateWithCString(NULL, pw->pw_name, kCFStringEncodingUTF8) : NULL;
	CHECK(me && myName && CFEqual(CSIdentityGetPosixName(me), myName), "POSIX name of the current user");
	release(found);
	// Without the flag, only an account with an ID above 500 is found.
	CSIdentityQueryRef own = CSIdentityQueryCreateForCurrentUser(NULL);
	CHECK(CSIdentityQueryExecute(own, 0, NULL), "query for the current user");
	found = CSIdentityQueryCopyResults(own);
	// A user with an ID up to 500, such as root, is hidden from this query too.
	CHECK(found && (withID(found, geteuid()) != NULL) == (geteuid() > 500), "current user without the flag");
	release(found);
	CFRelease(own);
	if (geteuid() > 500 && myName)
		CHECK(countWithFlags(myName, kCSIdentityClassUser, 0) == 1, "own account is hidden");
	// The full name of an ordinary account is not searched either.
	if (pw && pw->pw_gecos && myName) {
		CFStringRef full = CFStringCreateWithBytes(NULL, (const UInt8 *) pw->pw_gecos,
			strcspn(pw->pw_gecos, ","), kCFStringEncodingUTF8, false);
		if (full && CFStringGetLength(full) > 0
				&& CFStringCompare(full, myName, kCFCompareCaseInsensitive) != kCFCompareEqualTo) {
			found = byName(full, kCSIdentityQueryStringEquals, kCSIdentityClassUser);
			CHECK(found && withID(found, geteuid()) == NULL, "own account found by full name");
			release(found);
		}
		if (full)
			CFRelease(full);
	}

	CFArrayRef wheelResults = byName(CFSTR("wheel"), kCSIdentityQueryStringEquals, kCSIdentityClassGroup);
	CFArrayRef adminResults = byName(CFSTR("admin"), kCSIdentityQueryStringEquals, kCSIdentityClassGroup);
	CFArrayRef nobodyResults = byName(CFSTR("nobody"), kCSIdentityQueryStringEquals, kCSIdentityClassGroup);
	CSIdentityRef wheel = withID(wheelResults, 0), admin = withID(adminResults, 80);
	CHECK(wheel != NULL, "group wheel not found");
	CHECK(admin != NULL, "group admin not found");
	CHECK(withID(nobodyResults, (id_t) -2) != NULL, "group nobody is not -2");
	CHECK(root && wheel && CSIdentityIsMemberOfGroup(root, wheel), "root is not in wheel");
	CHECK(root && admin && CSIdentityIsMemberOfGroup(root, admin), "root is not in admin");
	CHECK(root && !CSIdentityIsMemberOfGroup(root, root), "a user is a member of a user");
	CHECK(wheel && !CSIdentityIsMemberOfGroup(wheel, wheel), "wheel is a member of itself");
	CHECK(root && nobodyResults && CFArrayGetCount(nobodyResults) == 1
		&& !CSIdentityIsMemberOfGroup(root, (CSIdentityRef) CFArrayGetValueAtIndex(nobodyResults, 0)),
		"root is in group nobody");
	release(wheelResults);
	release(adminResults);
	release(nobodyResults);
	release(users);

	CSIdentityQueryRef query = CSIdentityQueryCreateForName(NULL, CFSTR("root"),
		kCSIdentityQueryStringEquals, kCSIdentityClassUser, CSGetLocalIdentityAuthority());
	found = CSIdentityQueryCopyResults(query);
	CHECK(found && CFArrayGetCount(found) == 0, "results before execution");
	release(found);
	// Neither a successful nor a second execution writes to "error".
	CFErrorRef untouched = (CFErrorRef) query, error = untouched;
	CHECK(CSIdentityQueryExecute(query, kCSIdentityQueryIncludeHiddenIdentities, &error) && error == untouched,
		"execution and error");
	CHECK(!CSIdentityQueryExecute(query, kCSIdentityQueryIncludeHiddenIdentities, &error) && error == untouched,
		"second execution and error");
	found = CSIdentityQueryCopyResults(query);
	CHECK(withID(found, 0) != NULL, "results after the second execution");
	release(found);
	CFRelease(query);
	CHECK(CFEqual(kCSIdentityErrorDomain, CFSTR("CSIdentityErrorDomain")), "error domain");

	query = CSIdentityQueryCreateForPosixID(NULL, 0, kCSIdentityClassUser, CSGetLocalIdentityAuthority());
	CHECK(CSIdentityQueryExecute(query, 0, NULL), "query by ID");
	found = CSIdentityQueryCopyResults(query);
	CHECK(found && CFArrayGetCount(found) == 0, "root by ID is not hidden");
	release(found);
	CFRelease(query);

#ifdef DARLING
	// Not what macOS does: a NULL authority or name crashes there.
	query = CSIdentityQueryCreateForName(NULL, CFSTR("root"), kCSIdentityQueryStringEquals,
		kCSIdentityClassUser, NULL);
	error = NULL;
	CHECK(!CSIdentityQueryExecute(query, 0, &error) && error != NULL
		&& CFEqual(CFErrorGetDomain(error), kCSIdentityErrorDomain)
		&& CFErrorGetCode(error) == kCSIdentityUnknownAuthorityErr, "NULL authority");
	if (error)
		CFRelease(error);
	CFRelease(query);
	CHECK(CSIdentityQueryCreateForName(NULL, NULL, kCSIdentityQueryStringEquals, kCSIdentityClassUser,
		CSGetLocalIdentityAuthority()) == NULL, "NULL name");

	// Accounts Darling has: a service user (ID 282) and a service group.
	CHECK(countWithFlags(CFSTR("_trustd"), kCSIdentityClassUser, 0) == 0, "a service user is not hidden");
	CHECK(countWithFlags(CFSTR("_trustd"), kCSIdentityClassUser,
		kCSIdentityQueryIncludeHiddenIdentities) == 1, "service user not found");
	CHECK(countWithFlags(CFSTR("_appstore"), kCSIdentityClassGroup, 0) == 0, "a service group is not hidden");
#endif
	if (myName)
		CFRelease(myName);

	printf(failures ? "FAILED\n" : "PASS\n");
	return failures ? 1 : 0;
}
