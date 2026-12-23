// CFLAGS: -O1 -Wno-deprecated-declarations
// CommonCrypto-600035: known answers for digests and HMAC (computed with Python's hashlib), PBKDF2, AES-CBC (NIST SP
// 800-38A F.2.5), key wrap (RFC 3394 4.6), GCM (McGrew and Viega, test case 14), and Diffie-Hellman between two parties.
#include <CommonCrypto/CommonCrypto.h>
#include <stdbool.h>
#include <stdint.h>
#include <stdio.h>
#include <stdlib.h>
#include <string.h>

typedef struct CCDHRef_s *DHRef;
extern int CCDigest(uint32_t algorithm, const uint8_t *data, size_t length, uint8_t *output);
extern CCHmacContext *CCHmacCreate(uint32_t digest, const void *key, size_t keyLength);
extern CCHmacContext *CCHmacClone(CCHmacContext *ctx);
extern void CCHmacDestroy(CCHmacContext *ctx);
extern CCCryptorStatus CCCryptorGCMOneshotEncrypt(CCAlgorithm alg, const void *key, size_t keyLength, const void *iv, size_t ivLength,
	const void *aData, size_t aDataLength, const void *dataIn, size_t dataInLength, void *cipherOut, void *tagOut, size_t tagLength);
extern DHRef CCDHCreate(const void *parameter);
extern void CCDHRelease(DHRef ref);
extern int CCDHGenerateKey(DHRef ref, void *output, size_t *outputLength);
extern int CCDHComputeKey(unsigned char *shared, size_t *sharedLength, const void *peer, size_t peerLength, DHRef ref);

static int failures;

static void check(bool ok, const char *what)
{
	printf("%s: %s\n", ok ? "PASS" : "FAIL", what);
	failures += !ok;
}

static bool equal(const uint8_t *data, const char *hex)
{
	char text[2 * 200 + 1] = "";
	size_t length = strlen(hex) / 2;
	for (size_t i = 0; i < length; i++)
		snprintf(text + 2 * i, 3, "%02x", data[i]);
	return strcmp(text, hex) == 0;
}

static const struct { const char *name; uint32_t digest; const char *hash, *mac; } digests[] = {
	{ "SHA1", 8, "c9c960a0b925474fab83942cc27d504fc24ac37b",
	  "dbfbdfa2c0b338fa1ce69f69597017b800649a2d" },
	{ "SHA224", 9, "c182669a7f6629dc7fd8a9198f15af15adbbaeffa1842e854f681357",
	  "f2972c31520bdfee65a677516241ee2c64e082f42fdf966bb04f02b6" },
	{ "SHA256", 10, "4e4c294b331f7a2099a379bec34b9f9fc03dc46ab465d998f4d683da53487e6d",
	  "aa3712908588b5fdfd5bf60dc6469f852a28271644ba610e732b517104b444ae" },
	{ "SHA384", 11, "7a2f8c7f12344964a13cb9260492b845e56615d6152b9eb9e54b580fc88405e64f31813bfda10de2a642fdf1676c61b4",
	  "5e832b1a03f277fba5e00303b044d1012212213338ce62d15b1433ef015be7459e7b17c14737aa5f985742264aff25eb" },
	{ "SHA512", 12, "5096498d96f50f9a137c4db5b8b0cd38383ad55350fb5a98805fedc31fa1262f1f0cf4d6f12d7ecd8dedd933a4c9126344fe22e937a8ad35fdeae1e876ae698b",
	  "975b20751923b66a482376d55eb219231a6dfefc20c14a61df670bae62adb25f016e908364054a6afa87f207c1546715159f9ce3f458ab20e8f1c5c20e44d4ff" },
	{ "SHA3-224", 13, "51481b8dbd6b73dd110a967f438aa22facfcdce1eb5d2b36a5ec023f",
	  "197c9dea8f6807a419a12dbec257d6084e0eddb3a673b1e3a2794d8d" },
	{ "SHA3-256", 14, "48e66a01861d0eadaacdb7a6ae7db6b9ac79242ecced4154a9fbb33c4e3cc571",
	  "0a0cd9a906d8e93713eb1af537e92cb660811dd5c6cfc8b851191983f1f4b36c" },
	{ "SHA3-384", 15, "43e60a7ef818a0e367fcd4ede8f5fabbdb7090cb45972bb7a84038cc3abf4fc26c4f44b59d3a0306c973b66e84c8890b",
	  "8ebf761f9d63c6e7340d29c4e3cefcc8ca36bc67cd33741fcc5271cae2fcf3a806b971535c2c779f64b8c494aea6f03b" },
	{ "SHA3-512", 16, "b8030d306ae990bc794bfb3a6100f67851889d6c272257afac7d1077a18660d6ea8d0da5d2299c3ebaa0d34baf62cc58ac1fd4476506cf512a4897bb083a6fc4",
	  "9ca7d0f8956965f1873eb7f17cc022987604099145b6bd09445e7d9ad932131da103828a0aca0f8388e4e098d3dae4a33cda0bd2fe35c3099e487044bf5b883d" },
};

static void test_digests(void)
{
	uint8_t data[1000], key[200], out[64], cloned[64];
	char what[80];
	for (size_t i = 0; i < sizeof(data); i++) data[i] = (uint8_t)(i % 251);
	for (size_t i = 0; i < sizeof(key); i++) key[i] = (uint8_t)(i + 1);
	for (size_t i = 0; i < sizeof(digests) / sizeof(digests[0]); i++) {
		memset(out, 0, sizeof(out));
		snprintf(what, sizeof(what), "%s digest", digests[i].name);
		check(CCDigest(digests[i].digest, data, sizeof(data), out) == 0 && equal(out, digests[i].hash), what);

		CCHmacContext *mac = CCHmacCreate(digests[i].digest, key, sizeof(key));
		snprintf(what, sizeof(what), "%s HMAC, split and cloned", digests[i].name);
		if (mac == NULL) {
			check(false, what);
			continue;
		}
		CCHmacUpdate(mac, data, 333);
		CCHmacContext *copy = CCHmacClone(mac);
		CCHmacUpdate(mac, data + 333, sizeof(data) - 333);
		memset(out, 0, sizeof(out));
		CCHmacFinal(mac, out);
		CCHmacDestroy(mac);
		memset(cloned, 0, sizeof(cloned));
		if (copy != NULL) {
			CCHmacUpdate(copy, data + 333, sizeof(data) - 333);
			CCHmacFinal(copy, cloned);
			CCHmacDestroy(copy);
		}
		check(equal(out, digests[i].mac) && equal(cloned, digests[i].mac), what);
	}
}

static void test_ciphers(void)
{
	static const uint8_t key[32] = { 0x60, 0x3d, 0xeb, 0x10, 0x15, 0xca, 0x71, 0xbe, 0x2b, 0x73, 0xae, 0xf0, 0x85, 0x7d, 0x77, 0x81,
		0x1f, 0x35, 0x2c, 0x07, 0x3b, 0x61, 0x08, 0xd7, 0x2d, 0x98, 0x10, 0xa3, 0x09, 0x14, 0xdf, 0xf4 };
	static const uint8_t plain[16] = { 0x6b, 0xc1, 0xbe, 0xe2, 0x2e, 0x40, 0x9f, 0x96, 0xe9, 0x3d, 0x7e, 0x11, 0x73, 0x93, 0x17, 0x2a };
	uint8_t iv[16], out[80], back[80], tag[16];
	size_t moved = 0, moved2 = 0;
	for (int i = 0; i < 16; i++) iv[i] = (uint8_t)i;

	CCCryptorStatus status = CCCrypt(kCCEncrypt, kCCAlgorithmAES, 0, key, sizeof(key), iv, plain, sizeof(plain), out, sizeof(out), &moved);
	check(status == kCCSuccess && moved == 16 && equal(out, "f58c4c04d6e5f1ba779eabfb5f7bfbd6"), "AES-256-CBC");
	status = CCCrypt(kCCEncrypt, kCCAlgorithmAES, kCCOptionPKCS7Padding, key, sizeof(key), iv, plain, 13, out, sizeof(out), &moved);
	CCCryptorStatus status2 = CCCrypt(kCCDecrypt, kCCAlgorithmAES, kCCOptionPKCS7Padding, key, sizeof(key), iv, out, moved, back, sizeof(back), &moved2);
	check(status == kCCSuccess && status2 == kCCSuccess && moved == 16 && moved2 == 13 && memcmp(back, plain, 13) == 0, "AES-256-CBC with padding, there and back");

	uint8_t kek[32], secret[32];
	for (int i = 0; i < 32; i++) kek[i] = (uint8_t)i;
	for (int i = 0; i < 16; i++) secret[i] = (uint8_t)(i * 0x11), secret[16 + i] = (uint8_t)i;
	size_t wrapped = sizeof(out), unwrapped = sizeof(back);
	int rc = CCSymmetricKeyWrap(kCCWRAPAES, CCrfc3394_iv, CCrfc3394_ivLen, kek, sizeof(kek), secret, sizeof(secret), out, &wrapped);
	check(rc == kCCSuccess && wrapped == 40 && equal(out, "28c9f404c4b810f4cbccb35cfb87f8263f5786e2d80ed326cbc7f0e71a99f43bfb988b9b7a02dd21"), "AES key wrap");
	rc = CCSymmetricKeyUnwrap(kCCWRAPAES, CCrfc3394_iv, CCrfc3394_ivLen, kek, sizeof(kek), out, wrapped, back, &unwrapped);
	check(rc == kCCSuccess && unwrapped == 32 && memcmp(back, secret, 32) == 0, "AES key unwrap");
	out[3] ^= 1;
	unwrapped = sizeof(back);
	check(CCSymmetricKeyUnwrap(kCCWRAPAES, CCrfc3394_iv, CCrfc3394_ivLen, kek, sizeof(kek), out, wrapped, back, &unwrapped) != kCCSuccess, "AES key unwrap refuses a changed key");

	static const uint8_t zero[32];
	rc = CCCryptorGCMOneshotEncrypt(kCCAlgorithmAES, zero, 32, zero, 12, NULL, 0, zero, 16, out, tag, sizeof(tag));
	check(rc == kCCSuccess && equal(out, "cea7403d4d606b6e074ec5d3baf39d18") && equal(tag, "d0d1c8a799996bf0265b98b5d48ab919"), "AES-256-GCM");

	uint8_t derived[40];
	rc = CCKeyDerivationPBKDF(kCCPBKDF2, "password", 8, (const uint8_t *)"saltsalt", 8, kCCPRFHmacAlgSHA256, 4096, derived, sizeof(derived));
	check(rc == kCCSuccess && equal(derived, "662303fd5b832012ccf2b4fd665164726f2f3b8e0f1f68edbe9b07eace29c2f5823ae3a3143af5ef"), "PBKDF2 with SHA-256");
}

static void test_dh(void)
{
	const void *group = (const void *)1; // kCCDHRFC3526Group5
	uint8_t public1[192], public2[192], shared1[192], shared2[192];
	size_t length1 = sizeof(public1), length2 = sizeof(public2), size1 = sizeof(shared1), size2 = sizeof(shared2);
	DHRef a = CCDHCreate(group), b = CCDHCreate(group);
	check(a != NULL && b != NULL, "CCDHCreate takes kCCDHRFC3526Group5");
	if (a == NULL || b == NULL)
		return;
	memset(shared1, 1, sizeof(shared1));
	memset(shared2, 2, sizeof(shared2));
	check(CCDHGenerateKey(a, public1, &length1) == 0 && CCDHGenerateKey(b, public2, &length2) == 0, "two DH key pairs");
	check(memcmp(public1, public2, sizeof(public1)) != 0, "the DH keys differ");
	check(CCDHComputeKey(shared1, &size1, public2, length2, a) == 0 && CCDHComputeKey(shared2, &size2, public1, length1, b) == 0 &&
		size1 == size2 && size1 > 0 && memcmp(shared1, shared2, size1) == 0, "both sides get the same DH secret");
	CCDHRelease(a);
	CCDHRelease(b);
}

int main(void)
{
	setvbuf(stdout, NULL, _IONBF, 0);
	test_digests();
	test_ciphers();
	test_dh();
	printf("%d failures\n", failures);
	return failures != 0;
}
