// SPDX-License-Identifier: GPL-3.0-only
// Copyright (C) 2026 Darling Developers

#include <stddef.h>
#include <CoreFoundation/CoreFoundation.h>

// Zero data and self-named strings: the .tbd lists names only, so values are guesses (see the PR body).
void *stub_p0000 __asm__("_APSBundleIdentifier") = NULL;
void *stub_p0001 __asm__("_APSConnectionInitiateEntitlement") = NULL;
void *stub_p0002 __asm__("_APSConnectionOverrideNamedDelegatePort") = NULL;
void *stub_p0003 __asm__("_APSConnectionSystemProcessEntitlement") = NULL;
void *stub_p0004 __asm__("_APSCriticalWakeEntitlement") = NULL;
void *stub_p0005 __asm__("_APSDarkWakeEntitlement") = NULL;
void *stub_p0006 __asm__("_APSDefaultUserID") = NULL;
void *stub_p0007 __asm__("_APSDefaultUserName") = NULL;
void *stub_p0008 __asm__("_APSEnvironmentDemo") = NULL;
void *stub_p0009 __asm__("_APSEnvironmentDevelopment") = NULL;
void *stub_p0010 __asm__("_APSEnvironmentProduction") = NULL;
void *stub_p0011 __asm__("_APSEnvironmentQA2") = NULL;
void *stub_p0012 __asm__("_APSForceAOPConnnection") = NULL;
void *stub_p0013 __asm__("_APSForceIdentityProvider") = NULL;
void *stub_p0014 __asm__("_APSForceMacSleep") = NULL;
void *stub_p0015 __asm__("_APSIsST") = NULL;
void *stub_p0016 __asm__("_APSLastFullHandshakeTime") = NULL;
void *stub_p0017 __asm__("_APSLaunchdJobLabel") = NULL;
void *stub_p0018 __asm__("_APSPushWakeEntitlement") = NULL;
void *stub_p0019 __asm__("_APSRollTokenEntitlement") = NULL;
void *stub_p0020 __asm__("_APSTrustAllHosts") = NULL;
void *stub_p0021 __asm__("_APSUltraConstrainedEntitlement") = NULL;
void *stub_p0022 __asm__("_APSUseMultiIdentityProvider") = NULL;
const CFStringRef stub_s0000 __asm__("_APSCachedIPKey") = CFSTR("APSCachedIPKey");
const CFStringRef stub_s0001 __asm__("_APSCarrierNameKey") = CFSTR("APSCarrierNameKey");
const CFStringRef stub_s0002 __asm__("_APSClientIdentityUpdatedNotification") = CFSTR("APSClientIdentityUpdatedNotification");
const CFStringRef stub_s0003 __asm__("_APSDemoHostsKey") = CFSTR("APSDemoHostsKey");
const CFStringRef stub_s0004 __asm__("_APSErrorDomain") = CFSTR("APSErrorDomain");
const CFStringRef stub_s0005 __asm__("_APSForceKeepAliveV1Key") = CFSTR("APSForceKeepAliveV1Key");
const CFStringRef stub_s0006 __asm__("_APSPerAppTokenAppIdsKey") = CFSTR("APSPerAppTokenAppIdsKey");
const CFStringRef stub_s0007 __asm__("_APSPersistentTopicsKey") = CFSTR("APSPersistentTopicsKey");
const CFStringRef stub_s0008 __asm__("_APSPrintInternalMessageAppContentsKey") = CFSTR("APSPrintInternalMessageAppContentsKey");
const CFStringRef stub_s0009 __asm__("_APSPubSubErrorDomain") = CFSTR("APSPubSubErrorDomain");
const CFStringRef stub_s0010 __asm__("_APSSystemUsersKey") = CFSTR("APSSystemUsersKey");
const CFStringRef stub_s0011 __asm__("_APSTokenInfosKey") = CFSTR("APSTokenInfosKey");
const CFStringRef stub_s0012 __asm__("_APSURLTokenErrorDomain") = CFSTR("APSURLTokenErrorDomain");
const CFStringRef stub_s0013 __asm__("_APSXPCMessageTypeKey") = CFSTR("APSXPCMessageTypeKey");
