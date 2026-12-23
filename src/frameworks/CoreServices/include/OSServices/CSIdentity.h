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

#ifndef _OSSERVICES_CSIDENTITY_H
#define _OSSERVICES_CSIDENTITY_H

// The part of Identity Services that looks up users and groups and reads
// them. Identities cannot be created, changed or monitored.

#include <CoreFoundation/CoreFoundation.h>
#include <sys/types.h>

#ifdef __cplusplus
extern "C" {
#endif

typedef struct __CSIdentity *CSIdentityRef;
typedef struct __CSIdentityQuery *CSIdentityQueryRef;
typedef struct __CSIdentityAuthority *CSIdentityAuthorityRef;

typedef CFIndex CSIdentityClass;
enum {
	kCSIdentityClassUser = 1,
	kCSIdentityClassGroup = 2
};

typedef CFIndex CSIdentityQueryStringComparisonMethod;
enum {
	kCSIdentityQueryStringEquals = 1,
	kCSIdentityQueryStringBeginsWith = 2
};

typedef CFOptionFlags CSIdentityQueryFlags;
enum {
	kCSIdentityQueryGenerateUpdateEvents = 0x0001,
	kCSIdentityQueryIncludeHiddenIdentities = 0x0002
};

CF_EXPORT const CFStringRef kCSIdentityErrorDomain;
enum {
	kCSIdentityUnknownAuthorityErr = -1
};

CSIdentityAuthorityRef CSGetDefaultIdentityAuthority(void);
CSIdentityAuthorityRef CSGetLocalIdentityAuthority(void);

CSIdentityQueryRef CSIdentityQueryCreateForName(CFAllocatorRef allocator, CFStringRef name,
	CSIdentityQueryStringComparisonMethod comparisonMethod, CSIdentityClass identityClass,
	CSIdentityAuthorityRef authority);
CSIdentityQueryRef CSIdentityQueryCreateForPosixID(CFAllocatorRef allocator, id_t posixID,
	CSIdentityClass identityClass, CSIdentityAuthorityRef authority);
CSIdentityQueryRef CSIdentityQueryCreateForCurrentUser(CFAllocatorRef allocator);
Boolean CSIdentityQueryExecute(CSIdentityQueryRef query, CSIdentityQueryFlags flags, CFErrorRef *error);
CFArrayRef CSIdentityQueryCopyResults(CSIdentityQueryRef query);

id_t CSIdentityGetPosixID(CSIdentityRef identity);
CFStringRef CSIdentityGetPosixName(CSIdentityRef identity);
CFStringRef CSIdentityGetFullName(CSIdentityRef identity);
Boolean CSIdentityIsMemberOfGroup(CSIdentityRef identity, CSIdentityRef group);

#ifdef __cplusplus
}
#endif

#endif
