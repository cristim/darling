// CFLAGS: -O1 -Wno-unguarded-availability-new -Wno-deprecated-declarations -framework Security -framework CoreFoundation
// The ECDSA algorithms with raw r and s signatures (RFC 4754) verify signatures made by OpenSSL and sign.
#include <CommonCrypto/CommonDigest.h>
#include <CoreFoundation/CoreFoundation.h>
#include <Security/SecItem.h>
#include <Security/SecKey.h>
#include <stdio.h>

static const char message[] = "Darling RFC 4754 test message";
// throwaway P-256 test key: 04, x, y, private value
static const UInt8 keyBytes[] = {
	0x04, 0x63, 0xf8, 0x2f, 0x1b, 0xa5, 0x9e, 0xd6, 0xf4, 0x81, 0xa5, 0xcc, 0x73, 0xa3, 0x1e, 0x19,
	0x15, 0x6c, 0xbd, 0xf1, 0x71, 0x30, 0xf7, 0xb0, 0xf8, 0x1a, 0xe8, 0x5a, 0xf8, 0x59, 0xba, 0xad,
	0x27, 0x18, 0x3f, 0xd1, 0x68, 0x46, 0x52, 0xa1, 0x24, 0xc9, 0x58, 0x18, 0x29, 0x22, 0xac, 0x9c,
	0xf8, 0x4e, 0xb3, 0xf1, 0xb2, 0x12, 0x48, 0x4a, 0x62, 0x05, 0xbd, 0x1f, 0xbe, 0xed, 0x15, 0x06,
	0xea, 0x28, 0x53, 0x6e, 0xc0, 0x76, 0x25, 0x68, 0xa2, 0x61, 0xcb, 0x84, 0x1b, 0x5d, 0xf9, 0x56,
	0xc5, 0xfc, 0x80, 0x61, 0x41, 0xc4, 0xf3, 0xb5, 0x01, 0x22, 0x22, 0xf4, 0xf3, 0x56, 0xd3, 0x45,
	0x3f
};

// OpenSSL signatures of message, r then s
static const UInt8 signatures[5][64] = {
	{ 0x61, 0xfa, 0xbf, 0x56, 0x14, 0xe3, 0x56, 0x0f, 0x7c, 0x88, 0x83, 0x5d, 0xea, 0x63, 0xa9, 0x66, 0xfb, 0xb4, 0xc7, 0xa7, 0x0c, 0xc8, 0xd1, 0x62, 0x73, 0xe2, 0xf3, 0x39, 0xd2, 0x48, 0xc7, 0x50, 0x8a, 0x82, 0x63, 0x92, 0x0c, 0x3a, 0x0d, 0x61, 0xbc, 0xc4, 0x04, 0xf3, 0xb8, 0xb4, 0x14, 0x7c, 0x65, 0x88, 0xab, 0xd7, 0xdf, 0x6c, 0x4a, 0xcb, 0x20, 0xc1, 0xde, 0x3e, 0xe7, 0x4c, 0x49, 0xbb },
	{ 0x9d, 0x79, 0x5f, 0xe4, 0x6f, 0x67, 0xa7, 0x4c, 0xd0, 0x57, 0xf4, 0xf9, 0xe9, 0xb7, 0x75, 0x2d, 0x19, 0xd0, 0x96, 0x8d, 0x12, 0x8e, 0x38, 0xc2, 0x70, 0x66, 0xb1, 0xcd, 0x1c, 0xed, 0xf2, 0xd1, 0xef, 0x27, 0x0c, 0x40, 0x6b, 0xfa, 0x76, 0x58, 0x5e, 0x69, 0x1a, 0x8e, 0x8d, 0x6e, 0x1a, 0x23, 0x48, 0xf8, 0xe6, 0x54, 0x45, 0x5c, 0xe6, 0xad, 0xc1, 0x83, 0x41, 0x4b, 0x0e, 0xe2, 0xb2, 0x4d },
	{ 0x4c, 0xe1, 0x56, 0x48, 0x43, 0xef, 0xec, 0xfb, 0xfe, 0xd7, 0x0e, 0x1e, 0x1d, 0x02, 0x38, 0xd3, 0x80, 0xbd, 0x59, 0x28, 0x26, 0x66, 0xda, 0x37, 0xc8, 0x4a, 0x60, 0xd6, 0x95, 0x6b, 0xbc, 0xf5, 0x31, 0xde, 0xe3, 0x16, 0xec, 0xdd, 0x99, 0x34, 0x9d, 0xc1, 0xd0, 0x57, 0x33, 0x6c, 0x6d, 0x82, 0x15, 0xe3, 0xd2, 0x58, 0x36, 0x7d, 0x3c, 0xe7, 0x03, 0xa6, 0x5d, 0xaf, 0x44, 0x72, 0x2b, 0x0b },
	{ 0xbc, 0xc7, 0x53, 0xdd, 0x93, 0xc6, 0x6f, 0x64, 0x87, 0x08, 0x80, 0x1e, 0x46, 0x5b, 0x32, 0x1d, 0xb7, 0x52, 0x45, 0xa0, 0x29, 0x7e, 0xc6, 0xf4, 0x62, 0x71, 0xf6, 0xbc, 0xc8, 0x8a, 0x23, 0x71, 0x8a, 0x94, 0x0c, 0x82, 0xee, 0x63, 0x5a, 0x02, 0x94, 0xb1, 0x0f, 0xce, 0xd0, 0x2f, 0xbc, 0x26, 0x96, 0x24, 0x7c, 0xd6, 0xf1, 0x52, 0x2a, 0xff, 0x89, 0xc7, 0x2b, 0x33, 0x3c, 0x49, 0xe5, 0x87 },
	{ 0xda, 0x01, 0xda, 0xdb, 0x9a, 0x89, 0x6c, 0x19, 0x90, 0xff, 0x8c, 0xe5, 0xe1, 0x4a, 0x46, 0x20, 0x64, 0xd1, 0x58, 0x45, 0x4f, 0xcc, 0x5b, 0x1d, 0xa8, 0x6e, 0x82, 0xe9, 0xc8, 0x3c, 0x2d, 0xac, 0x04, 0xc3, 0x6f, 0x9e, 0xdb, 0x14, 0x27, 0x40, 0x55, 0x4f, 0x75, 0x24, 0x0d, 0x29, 0x2f, 0x41, 0xfa, 0x40, 0x88, 0x64, 0x5a, 0x8c, 0x33, 0x4e, 0x3a, 0x5b, 0x46, 0x1a, 0x88, 0x0d, 0xf3, 0xcf }
};

static int bad;

static void expect(int ok, const char* what, const char* hash)
{
	printf("%s %s: %s\n", ok ? "ok" : "FAIL", hash, what);
	bad |= !ok;
}

static void check(int i, const char* hash, SecKeyRef key, SecKeyRef publicKey, CFDataRef digest,
	SecKeyAlgorithm messageAlgorithm, SecKeyAlgorithm digestAlgorithm)
{
	CFDataRef data = CFDataCreate(NULL, (const UInt8*)message, sizeof(message) - 1);
	CFDataRef known = CFDataCreate(NULL, signatures[i], 64);
	CFMutableDataRef changed = CFDataCreateMutableCopy(NULL, 0, known);
	CFMutableDataRef shortDigest = CFDataCreateMutableCopy(NULL, 0, digest);
	CFDataRef signature;

	CFDataGetMutableBytePtr(changed)[63] ^= 1;
	CFDataSetLength(shortDigest, CFDataGetLength(digest) - 1);
	expect(SecKeyVerifySignature(publicKey, messageAlgorithm, data, known, NULL), "message verified", hash);
	expect(SecKeyVerifySignature(publicKey, digestAlgorithm, digest, known, NULL), "digest verified", hash);
	expect(SecKeyVerifySignature(publicKey, kSecKeyAlgorithmECDSASignatureDigestRFC4754, digest, known, NULL), "any digest verified", hash);
	expect(!SecKeyVerifySignature(publicKey, messageAlgorithm, data, changed, NULL), "changed signature refused", hash);
	expect(!SecKeyCreateSignature(key, digestAlgorithm, shortDigest, NULL), "short digest refused", hash);

	signature = SecKeyCreateSignature(key, messageAlgorithm, data, NULL);
	expect(signature && CFDataGetLength(signature) == 64, "message signed", hash);
	// the older algorithm has the same signature format
	expect(signature && SecKeyVerifySignature(publicKey, kSecKeyAlgorithmECDSASignatureRFC4754, digest, signature, NULL), "message signature verified", hash);
	signature = SecKeyCreateSignature(key, digestAlgorithm, digest, NULL);
	expect(signature && SecKeyVerifySignature(publicKey, messageAlgorithm, data, signature, NULL), "digest signature verified", hash);
	signature = SecKeyCreateSignature(key, kSecKeyAlgorithmECDSASignatureDigestRFC4754, digest, NULL);
	expect(signature && SecKeyVerifySignature(publicKey, messageAlgorithm, data, signature, NULL), "any digest signature verified", hash);
}

// SecKeyCreateRandomKey returns another kind of key, with its own signature code
static void checkGenerated(CFDataRef digest)
{
	int bits = 256;
	const void* names[] = { kSecAttrKeyType, kSecAttrKeySizeInBits };
	const void* values[] = { kSecAttrKeyTypeECSECPrimeRandom, CFNumberCreate(NULL, kCFNumberIntType, &bits) };
	const void* publicNames[] = { kSecAttrKeyType, kSecAttrKeyClass };
	const void* publicValues[] = { kSecAttrKeyTypeECSECPrimeRandom, kSecAttrKeyClassPublic };
	SecKeyRef key = SecKeyCreateRandomKey(CFDictionaryCreate(NULL, names, values, 2, &kCFTypeDictionaryKeyCallBacks, &kCFTypeDictionaryValueCallBacks), NULL);
	SecKeyRef publicKey = key ? SecKeyCopyPublicKey(key) : NULL;
	CFDataRef publicData = publicKey ? SecKeyCopyExternalRepresentation(publicKey, NULL) : NULL;
	SecKeyRef copy = publicData ? SecKeyCreateWithData(publicData, CFDictionaryCreate(NULL, publicNames, publicValues, 2, &kCFTypeDictionaryKeyCallBacks, &kCFTypeDictionaryValueCallBacks), NULL) : NULL;
	SecKeyAlgorithm algorithms[] = { kSecKeyAlgorithmECDSASignatureDigestRFC4754, kSecKeyAlgorithmECDSASignatureDigestRFC4754SHA256, kSecKeyAlgorithmECDSASignatureMessageRFC4754SHA256 };
	CFDataRef data = CFDataCreate(NULL, (const UInt8*)message, sizeof(message) - 1);

	expect(copy != NULL, "key made and public key copied", "generated key");
	for (int i = 0; copy && i < 3; i++) {
		CFDataRef input = i == 2 ? data : digest;
		CFDataRef signature = SecKeyCreateSignature(key, algorithms[i], input, NULL);

		printf("algorithm %d: %ld bytes\n", i, signature ? (long)CFDataGetLength(signature) : -1);
		expect(signature && CFDataGetLength(signature) == 64, "signature is 64 bytes", "generated key");
		expect(signature && SecKeyVerifySignature(publicKey, algorithms[i], input, signature, NULL), "verified", "generated key");
		expect(signature && SecKeyVerifySignature(copy, kSecKeyAlgorithmECDSASignatureRFC4754, digest, signature, NULL), "verified by the copied key", "generated key");
	}
}

int main(void)
{
	const void* names[] = { kSecAttrKeyType, kSecAttrKeyClass };
	const void* values[] = { kSecAttrKeyTypeECSECPrimeRandom, kSecAttrKeyClassPrivate };
	CFDictionaryRef attributes = CFDictionaryCreate(NULL, names, values, 2, &kCFTypeDictionaryKeyCallBacks, &kCFTypeDictionaryValueCallBacks);
	SecKeyRef key = SecKeyCreateWithData(CFDataCreate(NULL, keyBytes, sizeof(keyBytes)), attributes, NULL);
	SecKeyRef publicKey = key ? SecKeyCopyPublicKey(key) : NULL;
	UInt8 digest[CC_SHA512_DIGEST_LENGTH];

	if (!publicKey) {
		printf("FAIL: key not read\n");
		return 1;
	}
#define CHECK(i, hash) \
	CC_##hash(message, sizeof(message) - 1, digest); \
	check(i, #hash, key, publicKey, CFDataCreate(NULL, digest, CC_##hash##_DIGEST_LENGTH), \
		kSecKeyAlgorithmECDSASignatureMessageRFC4754##hash, kSecKeyAlgorithmECDSASignatureDigestRFC4754##hash)
	CHECK(0, SHA1);
	CHECK(1, SHA224);
	CHECK(2, SHA256);
	CHECK(3, SHA384);
	CHECK(4, SHA512);
	CC_SHA256(message, sizeof(message) - 1, digest);
	checkGenerated(CFDataCreate(NULL, digest, CC_SHA256_DIGEST_LENGTH));
	printf(bad ? "FAIL\n" : "PASS\n");
	return bad;
}
