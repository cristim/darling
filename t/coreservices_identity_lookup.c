// CFLAGS: -DDARLING=1 -framework CoreServices -framework CoreFoundation
// (build it without -DDARLING=1 on macOS)
// Looking up users and groups with Identity Services. root, wheel, admin and
// the account that runs the test exist on macOS and in Darling.
#include <CoreServices/CoreServices.h>
#include <pwd.h>
#include <stdio.h>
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

	CFArrayRef users = byName(CFSTR("root"), kCSIdentityQueryStringEquals, kCSIdentityClassUser);
	CSIdentityRef root = withID(users, 0);
	CHECK(root != NULL, "root not found by name");
	CHECK(root && CFEqual(CSIdentityGetPosixName(root), CFSTR("root")), "POSIX name of root");
	CFStringRef fullName = root ? CSIdentityGetFullName(root) : NULL;
	CHECK(fullName && CFStringGetLength(fullName) > 0, "root has no full name");
	if (fullName) {
		CFArrayRef found = byName(fullName, kCSIdentityQueryStringEquals, kCSIdentityClassUser);
		CHECK(withID(found, 0) != NULL, "root not found by full name");
		release(found);
	}

	CFArrayRef found = byName(CFSTR("roo"), kCSIdentityQueryStringBeginsWith, kCSIdentityClassUser);
	CHECK(withID(found, 0) != NULL, "root not found by the start of its name");
	release(found);
	found = byName(CFSTR("roo"), kCSIdentityQueryStringEquals, kCSIdentityClassUser);
	CHECK(found && CFArrayGetCount(found) == 0, "part of a name matched as equal");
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
	if (myName)
		CFRelease(myName);
	release(found);

	CFArrayRef wheelResults = byName(CFSTR("wheel"), kCSIdentityQueryStringEquals, kCSIdentityClassGroup);
	CFArrayRef adminResults = byName(CFSTR("admin"), kCSIdentityQueryStringEquals, kCSIdentityClassGroup);
	CFArrayRef nobodyResults = byName(CFSTR("nobody"), kCSIdentityQueryStringEquals, kCSIdentityClassGroup);
	CSIdentityRef wheel = withID(wheelResults, 0), admin = withID(adminResults, 80);
	CHECK(wheel != NULL, "group wheel not found");
	CHECK(admin != NULL, "group admin not found");
	CHECK(root && wheel && CSIdentityIsMemberOfGroup(root, wheel), "root is not in wheel");
	CHECK(root && admin && CSIdentityIsMemberOfGroup(root, admin), "root is not in admin");
	CHECK(root && nobodyResults && CFArrayGetCount(nobodyResults) == 1
		&& !CSIdentityIsMemberOfGroup(root, (CSIdentityRef) CFArrayGetValueAtIndex(nobodyResults, 0)),
		"root is in group nobody");
	release(wheelResults);
	release(adminResults);
	release(nobodyResults);
	release(users);

#ifdef DARLING
	// What Apple does not document, as Darling does it.
	found = byName(CFSTR("ROOT"), kCSIdentityQueryStringEquals, kCSIdentityClassUser);
	CHECK(withID(found, 0) != NULL, "case of the name");
	release(found);
	found = byName(CFSTR(""), kCSIdentityQueryStringEquals, kCSIdentityClassUser);
	CHECK(found && CFArrayGetCount(found) == 0, "empty name");
	release(found);

	CSIdentityQueryRef query = CSIdentityQueryCreateForName(NULL, CFSTR("root"),
		kCSIdentityQueryStringEquals, kCSIdentityClassUser, CSGetLocalIdentityAuthority());
	found = CSIdentityQueryCopyResults(query);
	CHECK(found && CFArrayGetCount(found) == 0, "results before execution");
	release(found);
	CFErrorRef error = NULL;
	CHECK(!CSIdentityQueryExecute(query, 0x100, &error) && error != NULL, "unknown flag accepted");
	if (error)
		CFRelease(error);
	error = NULL;
	CHECK(CSIdentityQueryExecute(query, kCSIdentityQueryIncludeHiddenIdentities, &error) && error == NULL,
		"execution");
	CHECK(!CSIdentityQueryExecute(query, kCSIdentityQueryIncludeHiddenIdentities, &error) && error != NULL,
		"executed twice");
	if (error)
		CFRelease(error);
	found = CSIdentityQueryCopyResults(query);
	CHECK(withID(found, 0) != NULL, "results after the refused execution");
	release(found);
	CFRelease(query);

	found = byName(CFSTR("root"), 99, kCSIdentityClassUser);
	CHECK(found == NULL, "unknown comparison method accepted");
	release(found);
	found = byName(CFSTR("root"), kCSIdentityQueryStringEquals, 99);
	CHECK(found == NULL, "unknown identity class accepted");
	release(found);
#endif

	printf(failures ? "FAILED\n" : "PASS\n");
	return failures ? 1 : 0;
}
