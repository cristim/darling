/*
 This file is part of Darling.

 Copyright (C) 2026 Darling Developers

 Darling is free software: you can redistribute it and/or modify
 it under the terms of the GNU General Public License as published by
 the Free Software Foundation, either version 3 of the License, or
 (at your option) any later version.

 Darling is distributed in the hope that it will be useful,
 but WITHOUT ANY WARRANTY; without even the implied warranty of
 MERCHANTABILITY or FITNESS FOR A PARTICULAR PURPOSE.  See the
 GNU General Public License for more details.

 You should have received a copy of the GNU General Public License
 along with Darling.  If not, see <http://www.gnu.org/licenses/>.
*/

#include <OSServices/CSIdentity.h>
#include <CoreFoundation/CFRuntime.h>
#include <errno.h>
#include <grp.h>
#include <pthread.h>
#include <pwd.h>
#include <stdlib.h>
#include <string.h>
#include <unistd.h>

// The records are Libinfo's. A group has no full name here and answers with its
// short name. QUIRK: a name query never matches a full name, although Apple's
// guide says it matches full names and aliases; there are no aliases here
// (tests: the full name rows).
// The QUIRKs were seen with a public-API program on macOS 26.7.3 (black-box,
// tier 2) and are pinned by tests/src/coreservices_identity_lookup.c.
// QUIRK: the string of the domain is "CSIdentityErrorDomain".
const CFStringRef kCSIdentityErrorDomain = CFSTR("CSIdentityErrorDomain");

// the comparison method without a public name
static const CSIdentityQueryStringComparisonMethod comparisonContains = 3;

struct __CSIdentityAuthority {
	CFRuntimeBase base;
};

struct __CSIdentity {
	CFRuntimeBase base;
	CSIdentityClass identityClass;
	id_t posixID;
	gid_t primaryGroup;
	char *cName;
	CFStringRef posixName;
	CFStringRef fullName;
};

struct __CSIdentityQuery {
	CFRuntimeBase base;
	CSIdentityAuthorityRef authority;
	CSIdentityClass identityClass;
	CFStringRef name; // NULL for a query by POSIX ID
	CSIdentityQueryStringComparisonMethod method;
	id_t posixID;
	Boolean includeHidden;
	CFArrayRef results; // NULL until the query has been executed
};

static void identityFinalize(CFTypeRef cf)
{
	const struct __CSIdentity *identity = cf;
	free(identity->cName);
	if (identity->posixName)
		CFRelease(identity->posixName);
	if (identity->fullName)
		CFRelease(identity->fullName);
}

static void queryFinalize(CFTypeRef cf)
{
	const struct __CSIdentityQuery *query = cf;
	if (query->name)
		CFRelease(query->name);
	if (query->results)
		CFRelease(query->results);
}

static const CFRuntimeClass authorityClass = {
	0, "CSIdentityAuthority", NULL, NULL, NULL, NULL, NULL, NULL, NULL,
};
static const CFRuntimeClass identityClass = {
	0, "CSIdentity", NULL, NULL, identityFinalize, NULL, NULL, NULL, NULL,
};
static const CFRuntimeClass queryClass = {
	0, "CSIdentityQuery", NULL, NULL, queryFinalize, NULL, NULL, NULL, NULL,
};

static CFTypeID identityTypeID, queryTypeID;
// Static instances: a caller that releases one too often does not free it.
static struct __CSIdentityAuthority defaultAuthority, localAuthority;
static pthread_once_t registerOnce = PTHREAD_ONCE_INIT;

static void registerClasses(void)
{
	CFTypeID authorityTypeID = _CFRuntimeRegisterClass(&authorityClass);
	identityTypeID = _CFRuntimeRegisterClass(&identityClass);
	queryTypeID = _CFRuntimeRegisterClass(&queryClass);
	_CFRuntimeInitStaticInstance(&defaultAuthority, authorityTypeID);
	_CFRuntimeInitStaticInstance(&localAuthority, authorityTypeID);
}

// Darling has no network directory, so both authorities hold the same records.
CSIdentityAuthorityRef CSGetDefaultIdentityAuthority(void)
{
	pthread_once(&registerOnce, registerClasses);
	return &defaultAuthority;
}

CSIdentityAuthorityRef CSGetLocalIdentityAuthority(void)
{
	pthread_once(&registerOnce, registerClasses);
	return &localAuthority;
}

static CSIdentityQueryRef createQuery(CFAllocatorRef allocator, CSIdentityClass wantedClass,
	CSIdentityAuthorityRef authority)
{
	pthread_once(&registerOnce, registerClasses);
	struct __CSIdentityQuery *query = (struct __CSIdentityQuery *) _CFRuntimeCreateInstance(allocator,
		queryTypeID, sizeof(struct __CSIdentityQuery) - sizeof(CFRuntimeBase), NULL);
	if (query == NULL)
		return NULL;
	query->authority = authority;
	query->identityClass = wantedClass;
	query->name = NULL;
	query->method = 0;
	query->posixID = 0;
	query->includeHidden = false;
	query->results = NULL;
	return query;
}

CSIdentityQueryRef CSIdentityQueryCreateForName(CFAllocatorRef allocator, CFStringRef name,
	CSIdentityQueryStringComparisonMethod comparisonMethod, CSIdentityClass wantedClass,
	CSIdentityAuthorityRef authority)
{
	if (name == NULL)
		return NULL;
	CSIdentityQueryRef query = createQuery(allocator, wantedClass, authority);
	if (query == NULL)
		return NULL;
	query->name = CFStringCreateCopy(allocator, name);
	query->method = comparisonMethod;
	if (query->name == NULL) {
		CFRelease(query);
		return NULL;
	}
	return query;
}

CSIdentityQueryRef CSIdentityQueryCreateForPosixID(CFAllocatorRef allocator, id_t posixID,
	CSIdentityClass wantedClass, CSIdentityAuthorityRef authority)
{
	CSIdentityQueryRef query = createQuery(allocator, wantedClass, authority);
	if (query != NULL)
		query->posixID = posixID;
	return query;
}

// GUESS: the current user is the one of the effective user ID, as for
// CSCopyUserName(), so a process that gave up root is not answered as root.
CSIdentityQueryRef CSIdentityQueryCreateForCurrentUser(CFAllocatorRef allocator)
{
	return CSIdentityQueryCreateForPosixID(allocator, geteuid(), kCSIdentityClassUser,
		CSGetDefaultIdentityAuthority());
}

static Boolean nameMatches(CSIdentityQueryRef query, CFStringRef value)
{
	// QUIRK: short names match without regard to case (tests: "ROOT", "ROO").
	// GUESS: group names do too.
	// QUIRK: method 3, which has no public name, finds the short names that
	// contain the text, without regard to case (test: "method 3").
	CFStringCompareFlags options = kCFCompareCaseInsensitive;

	if (query->method == kCSIdentityQueryStringEquals)
		return CFStringCompare(value, query->name, options) == kCFCompareEqualTo;
	if (query->method == kCSIdentityQueryStringBeginsWith)
		options |= kCFCompareAnchored;
	return CFStringFindWithOptions(value, query->name, CFRangeMake(0, CFStringGetLength(value)), options, NULL);
}

// QUIRK: a query without the flag that includes hidden identities finds no user
// with an ID of -2 or up to 500, and no group below that except admin (80) (test:
// the flags 0 rows). GUESS: -1 too, users with IDs 264 to 498 and groups with IDs 251 to 499.
static Boolean isHidden(CSIdentityClass identityClass, id_t posixID)
{
	if (posixID >= (id_t) -2)
		return true;
	if (identityClass == kCSIdentityClassGroup)
		return posixID < 500 && posixID != 80;
	return posixID <= 500;
}

// Adds the record unless it is hidden and not asked for, is there already, or
// "filter" is set and its name does not match. A non UTF-8 name is left out.
static void appendRecord(CSIdentityQueryRef query, CFMutableArrayRef results, const char *name,
	const char *fullName, id_t posixID, gid_t primaryGroup, Boolean filter)
{
	if (!query->includeHidden && isHidden(query->identityClass, posixID))
		return;

	CFAllocatorRef allocator = CFGetAllocator(query);
	struct __CSIdentity *identity = (struct __CSIdentity *) _CFRuntimeCreateInstance(allocator,
		identityTypeID, sizeof(struct __CSIdentity) - sizeof(CFRuntimeBase), NULL);
	if (identity == NULL)
		return;
	identity->identityClass = query->identityClass;
	identity->posixID = posixID;
	identity->primaryGroup = primaryGroup;
	identity->cName = strdup(name);
	identity->posixName = CFStringCreateWithCString(allocator, name, kCFStringEncodingUTF8);
	// The full name is the first field of the comment, as in CSCopyUserName().
	identity->fullName = fullName ? CFStringCreateWithBytes(allocator, (const UInt8 *) fullName,
		strcspn(fullName, ","), kCFStringEncodingUTF8, false) : NULL;
	if (identity->fullName == NULL)
		identity->fullName = CFSTR("");

	Boolean wanted = identity->cName != NULL && identity->posixName != NULL
		&& (!filter || nameMatches(query, identity->posixName));
	for (CFIndex i = 0; wanted && i < CFArrayGetCount(results); i++) {
		CSIdentityRef other = (CSIdentityRef) CFArrayGetValueAtIndex(results, i);
		wanted = !CFEqual(other->posixName, identity->posixName);
	}
	if (wanted)
		CFArrayAppendValue(results, identity);
	CFRelease(identity);
}

// Adds what Libinfo answers for the short name, or for the POSIX ID when "name"
// is NULL. Returns 0, also when there is no such record, or an errno value.
static int lookUpRecord(CSIdentityQueryRef query, CFMutableArrayRef results, const char *name)
{
	for (size_t size = 4096;; size *= 2) {
		char *buffer = malloc(size);
		int err;

		if (buffer == NULL)
			return ENOMEM;
		if (query->identityClass == kCSIdentityClassUser) {
			struct passwd pw, *found = NULL;
			err = name ? getpwnam_r(name, &pw, buffer, size, &found)
				: getpwuid_r(query->posixID, &pw, buffer, size, &found);
			if (err == 0 && found != NULL)
				appendRecord(query, results, pw.pw_name, pw.pw_gecos, pw.pw_uid, pw.pw_gid, false);
		} else {
			struct group gr, *found = NULL;
			err = name ? getgrnam_r(name, &gr, buffer, size, &found)
				: getgrgid_r(query->posixID, &gr, buffer, size, &found);
			if (err == 0 && found != NULL)
				appendRecord(query, results, gr.gr_name, gr.gr_name, gr.gr_gid, gr.gr_gid, false);
		}
		free(buffer);
		if (err != ERANGE || size >= 16 * 1024 * 1024)
			return err;
	}
}

static int searchByName(CSIdentityQueryRef query, CFMutableArrayRef results)
{
	// The record with exactly this short name comes first.
	if (query->method == kCSIdentityQueryStringEquals) {
		CFIndex length = CFStringGetLength(query->name), used = 0;
		CFIndex capacity = CFStringGetMaximumSizeForEncoding(length, kCFStringEncodingUTF8);
		char *name = malloc(capacity + 1);
		int err = 0;

		if (name == NULL)
			return ENOMEM;
		if (CFStringGetBytes(query->name, CFRangeMake(0, length), kCFStringEncodingUTF8, 0, false,
				(UInt8 *) name, capacity, &used) == length) {
			name[used] = '\0';
			// an embedded NUL would cut the name short
			if (used > 0 && strlen(name) == (size_t) used)
				err = lookUpRecord(query, results, name);
		}
		free(name);
		if (err != 0)
			return err;
	}

	if (query->identityClass == kCSIdentityClassUser) {
		struct passwd *pw;
		setpwent();
		while ((pw = getpwent()) != NULL)
			appendRecord(query, results, pw->pw_name, pw->pw_gecos, pw->pw_uid, pw->pw_gid, true);
		endpwent();
	} else {
		struct group *gr;
		setgrent();
		while ((gr = getgrent()) != NULL)
			appendRecord(query, results, gr->gr_name, gr->gr_name, gr->gr_gid, gr->gr_gid, true);
		endgrent();
	}
	return 0;
}

// Only asynchronous execution, which is not implemented, sends update events.
// QUIRK: other flags are ignored, an unknown class or comparison method 0 finds
// nothing, a second execution returns false, and neither it nor a successful
// one writes to "error" (tests: flag 0x100, class 0 and 3, method 0, "error").
// A NULL authority crashes on macOS; here it is refused.
Boolean CSIdentityQueryExecute(CSIdentityQueryRef query, CSIdentityQueryFlags flags, CFErrorRef *error)
{
	CFStringRef domain = kCSIdentityErrorDomain;
	CFIndex code = kCSIdentityUnknownAuthorityErr;

	if (query->results != NULL)
		return false;
	if (query->authority != NULL) {
		CFMutableArrayRef results = CFArrayCreateMutable(CFGetAllocator(query), 0, &kCFTypeArrayCallBacks);
		int err = ENOMEM;

		if (flags & kCSIdentityQueryIncludeHiddenIdentities)
			query->includeHidden = true;
		if (results != NULL) {
			err = 0;
			if ((query->identityClass == kCSIdentityClassUser || query->identityClass == kCSIdentityClassGroup)
				&& (query->name == NULL || (query->method >= kCSIdentityQueryStringEquals
					&& query->method <= comparisonContains)))
				err = query->name ? searchByName(query, results) : lookUpRecord(query, results, NULL);
		}
		if (err == 0) {
			query->results = results;
			return true;
		}
		if (results != NULL)
			CFRelease(results);
		domain = kCFErrorDomainPOSIX;
		code = err;
	}
	if (error != NULL)
		*error = CFErrorCreate(kCFAllocatorDefault, domain, code, NULL);
	return false;
}

// QUIRK: before execution the result is an empty array, not NULL (test:
// "results before execution").
CFArrayRef CSIdentityQueryCopyResults(CSIdentityQueryRef query)
{
	if (query->results == NULL)
		return CFArrayCreate(CFGetAllocator(query), NULL, 0, &kCFTypeArrayCallBacks);
	return CFArrayCreateCopy(CFGetAllocator(query), query->results);
}

id_t CSIdentityGetPosixID(CSIdentityRef identity)
{
	return identity->posixID;
}

CFStringRef CSIdentityGetPosixName(CSIdentityRef identity)
{
	return identity->posixName;
}

CFStringRef CSIdentityGetFullName(CSIdentityRef identity)
{
	return identity->fullName;
}

// A group is not a member of a group here. QUIRK: not even of itself, as seen
// for wheel (test: "wheel is a member of itself").
Boolean CSIdentityIsMemberOfGroup(CSIdentityRef identity, CSIdentityRef group)
{
	if (identity->identityClass != kCSIdentityClassUser || group->identityClass != kCSIdentityClassGroup)
		return false;

	for (int capacity = 64;; capacity *= 2) {
		int *groups = malloc(capacity * sizeof(*groups));
		int count = capacity;

		if (groups == NULL)
			return false;
		int status = getgrouplist(identity->cName, (int) identity->primaryGroup, groups, &count);
		if (status >= 0 || capacity >= 65536) {
			Boolean member = false;
			for (int i = 0; i < count && i < capacity; i++)
				member = member || (gid_t) groups[i] == (gid_t) group->posixID;
			free(groups);
			return member;
		}
		free(groups);
	}
}
