// CFLAGS: -O1 -Wno-deprecated-declarations -framework Security -framework CoreFoundation
// Copyright (C) 2026 Lubos Dolezel
//
// A trust evaluation of a user process finds intermediate certificates in the user's keychain search list: the
// leaf is evaluated against a root given as the only anchor, and the intermediate that links them exists only in a
// keychain that was added to the search list. The three certificates are throw-away test certificates (EC P-256,
// created with openssl for this test; no relation to any real CA).
#include <Security/Security.h>
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include <unistd.h>

static const char *kRootB64 =
    "MIIBnzCCAUWgAwIBAgIUKq2whuHTggSn3MO06kMbc0Pdb/8wCgYIKoZIzj0EAwIw"
    "HDEaMBgGA1UEAwwRRGFybGluZyBUZXN0IFJvb3QwIBcNMjYxMjE5MTUyMDU2WhgP"
    "MjEyNjExMjUxNTIwNTZaMBwxGjAYBgNVBAMMEURhcmxpbmcgVGVzdCBSb290MFkw"
    "EwYHKoZIzj0CAQYIKoZIzj0DAQcDQgAEKBHOHOBlRa8WwigNI/xuKL+huU6UMy36"
    "NDt6wE3QvtkwIssopAN7ykzHDbLXFQy9MjG0L+BvOQ7bh3G2qYjcZKNjMGEwHQYD"
    "VR0OBBYEFOni1X8VA0bUhMQXz40b1xKABa7OMB8GA1UdIwQYMBaAFOni1X8VA0bU"
    "hMQXz40b1xKABa7OMA8GA1UdEwEB/wQFMAMBAf8wDgYDVR0PAQH/BAQDAgEGMAoG"
    "CCqGSM49BAMCA0gAMEUCICxPPZ3hLMW+ekFhDRQp5L5w3ZO6hri+Rzo7+PuGOvTq"
    "AiEAm7uUSIBkceId5/Pg9DQItL+iE/hJbYn7bQQcE/NfuoA="
;
static const char *kIntB64 =
    "MIIBqzCCAVCgAwIBAgIUX62bTjoy4/c0ZahBbW6w1PBhuwswCgYIKoZIzj0EAwIw"
    "HDEaMBgGA1UEAwwRRGFybGluZyBUZXN0IFJvb3QwIBcNMjYxMjE5MTUyMDU2WhgP"
    "MjEyNTA3MTMxNTIwNTZaMCQxIjAgBgNVBAMMGURhcmxpbmcgVGVzdCBJbnRlcm1l"
    "ZGlhdGUwWTATBgcqhkjOPQIBBggqhkjOPQMBBwNCAAR4lzXrhJ77qpQNExPkaOMy"
    "kG/fCc5LlXg+WdY3gKQj/K5Z5NXeIyEP77U6cAhIjFFx91mTh6UMy//7J2vyCLEi"
    "o2YwZDASBgNVHRMBAf8ECDAGAQH/AgEAMA4GA1UdDwEB/wQEAwIBBjAdBgNVHQ4E"
    "FgQUNOOG1wxEMzB8lIFw4Bh+awFX+acwHwYDVR0jBBgwFoAU6eLVfxUDRtSExBfP"
    "jRvXEoAFrs4wCgYIKoZIzj0EAwIDSQAwRgIhAIg17x6hDV4hNDZoe7bW4euIELfG"
    "ah+fJI0446y6Z9+PAiEAt5rmHcJBslt/IV0WMEF/qh2IzPcdSkKT6i+TjeqoxFI="
;
static const char *kLeafB64 =
    "MIIBuTCCAV+gAwIBAgIUXGZmSFwNBGArUmOUTsmVPCbLM1EwCgYIKoZIzj0EAwIw"
    "JDEiMCAGA1UEAwwZRGFybGluZyBUZXN0IEludGVybWVkaWF0ZTAgFw0yNjEyMTkx"
    "NTIwNTZaGA8yMTIyMTAxNzE1MjA1NlowHDEaMBgGA1UEAwwRRGFybGluZyBUZXN0"
    "IExlYWYwWTATBgcqhkjOPQIBBggqhkjOPQMBBwNCAAS7iQHD+o+R35grYUBvQ+ng"
    "QzEqdQe0ItxqVOBK1YlLpaP+xn7s0hrOB8vIlBMUk3wsMDJq0bYXjfVVqrYOYXw3"
    "o3UwczAMBgNVHRMBAf8EAjAAMA4GA1UdDwEB/wQEAwIHgDATBgNVHSUEDDAKBggr"
    "BgEFBQcDAzAdBgNVHQ4EFgQURaJaAuWVictLFJP5ski9u5Y4W9YwHwYDVR0jBBgw"
    "FoAUNOOG1wxEMzB8lIFw4Bh+awFX+acwCgYIKoZIzj0EAwIDSAAwRQIhAKTwYgk9"
    "865HqYj6r1ZqVZw6bJ/gvpF/IpT6WD4Cmm2MAiA9TsaQXK0pb6BH1vtbgPOMgS+1"
    "50riqagCj9NQxioYYQ=="
;

static SecCertificateRef cert_from_b64(const char *b64)
{
    CFStringRef s = CFStringCreateWithCString(NULL, b64, kCFStringEncodingASCII);
    SecTransformRef dec = NULL;
    CFErrorRef err = NULL;
    CFDataRef der = NULL;
    CFDataRef in = CFStringCreateExternalRepresentation(NULL, s, kCFStringEncodingASCII, 0);
    dec = SecDecodeTransformCreate(kSecBase64Encoding, &err);
    if (dec) {
        SecTransformSetAttribute(dec, kSecTransformInputAttributeName, in, &err);
        der = SecTransformExecute(dec, &err);
        CFRelease(dec);
    }
    CFRelease(in);
    CFRelease(s);
    if (!der)
        return NULL;
    SecCertificateRef c = SecCertificateCreateWithData(NULL, der);
    CFRelease(der);
    return c;
}

static int evaluate(SecCertificateRef leaf, SecCertificateRef root)
{
    SecPolicyRef policy = SecPolicyCreateBasicX509();
    SecTrustRef trust = NULL;
    CFArrayRef certs = CFArrayCreate(NULL, (const void **)&leaf, 1, &kCFTypeArrayCallBacks);
    if (SecTrustCreateWithCertificates(certs, policy, &trust) != errSecSuccess)
        return -1;
    CFArrayRef anchors = CFArrayCreate(NULL, (const void **)&root, 1, &kCFTypeArrayCallBacks);
    SecTrustSetAnchorCertificates(trust, anchors);
    SecTrustSetAnchorCertificatesOnly(trust, true);
    SecTrustResultType result = kSecTrustResultInvalid;
    OSStatus st = SecTrustEvaluate(trust, &result);
    static int shown;
    if (shown++ == 0) {
        CFErrorRef error = NULL;
        SecTrustEvaluateWithError(trust, &error);
        fprintf(stderr, "status %d, result %d, chain %ld\n", (int)st, (int)result, (long)SecTrustGetCertificateCount(trust));
        if (error)
            CFShow(error);
        CFDictionaryRef details = SecTrustCopyResult(trust);
        if (details)
            CFShow(details);
    }
    CFRelease(anchors);
    CFRelease(certs);
    CFRelease(trust);
    CFRelease(policy);
    if (st != errSecSuccess)
        return 0;
    return result == kSecTrustResultUnspecified || result == kSecTrustResultProceed;
}

int main(void)
{
    // Looks for the issuer of the intermediate, so that the trust service is running and has read the search list
    // before trust-keychain-intermediate changes it.
    SecCertificateRef root = cert_from_b64(kRootB64), inter = cert_from_b64(kIntB64), leaf = cert_from_b64(kLeafB64);
    if (!root || !inter || !leaf)
        return 1;
    int ok = evaluate(inter, leaf);
    printf("trust service started: %d\n", ok);
    return ok != 0; // not trusted: the only anchor is another certificate
}
