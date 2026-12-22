#include "shim.h"
#include "cut.inc"

typedef dispatch_data_t (*decoder_t)(dispatch_data_t);
static dispatch_data_t from32(dispatch_data_t d)
{
	return _dispatch_transform_from_base32_with_table(d, base32_decode_table, base32_decode_table_size);
}

static dispatch_data_t from32hex(dispatch_data_t d)
{
	return _dispatch_transform_from_base32_with_table(d, base32hex_decode_table, base32hex_decode_table_size);
}

typedef int dispatch_data_format_type_t;
#define DISPATCH_DATA_FORMAT_TYPE_NONE 0
#define DISPATCH_DATA_FORMAT_TYPE_BASE32 32
#define DISPATCH_DATA_FORMAT_TYPE_BASE32HEX 33
#define DISPATCH_DATA_FORMAT_TYPE_BASE64 64
static dispatch_data_t dispatch_data_create_with_transform(dispatch_data_t d, int in, int out)
{
	(void)out;
	return in == 64 ? _dispatch_transform_from_base64(d) : in == 33 ? from32hex(d) : from32(d);
}
static dispatch_data_t dispatch_data_create_map(dispatch_data_t d, const void **p, size_t *n)
{
	*p = d->bytes; *n = d->size; dispatch_retain(d); return d;
}
#define test_ptr_notnull(l, p) do { if (!(p)) failures++; } while (0)
#define test_long(l, a, b) do { if ((long)(a) != (long)(b)) { \
		if (++failures < 40) printf("  repo test: \"%s\": got %ld want %ld\n", l, (long)(a), (long)(b)); } } while (0)
#include "repotest.inc"

/* Decodes in regions split where bit i of cuts says so (or at the listed points). */
static void check(decoder_t dec, const char *name, const char *in, size_t len,
		const uint8_t *want, size_t wn, size_t c1, size_t c2, uint64_t mask)
{
	dispatch_data_t d = dispatch_data_empty;
	size_t start = 0;
	for (size_t i = 1; i <= len; i++) {
		if (i == len || i == c1 || i == c2 || (i < 64 && (mask >> (i - 1) & 1))) {
			size_t n = i - start;
			dispatch_data_t r = dispatch_data_create(in + start, n, NULL, DISPATCH_DATA_DESTRUCTOR_DEFAULT);
			dispatch_data_t j = dispatch_data_create_concat(d, r);
			dispatch_release(r); dispatch_release(d);
			d = j; start = i;
		}
	}
	int before = failures;
	dispatch_data_t out = dec(d);
	if (!out || out->size != wn || (wn && memcmp(out->bytes, want, wn))) {
		if (failures == before) failures++;
		static int shown;
		if (shown++ < 25) printf("  %s \"%.*s\" cuts %zu,%zu mask %llx: got %ld want %zu\n", name,
				(int)len, in, c1, c2, (unsigned long long)mask, out ? (long)out->size : -1L, wn);
	}
	if (out) dispatch_release(out);
	dispatch_release(d);
}

/* kind 0 is base64, 1 base32, 2 base32hex */
static const char *const alphabet[] = {
	"ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz0123456789+/",
	"ABCDEFGHIJKLMNOPQRSTUVWXYZ234567",
	"0123456789ABCDEFGHIJKLMNOPQRSTUV",
};
static const decoder_t decoder[] = { _dispatch_transform_from_base64, from32, from32hex };
static const char *const kind_name[] = { "base64", "base32", "base32hex" };

/* Reference for the stated rule: each complete group is trimmed by its own padding. */
static size_t ref(int kind, const char *in, size_t len, uint8_t *out)
{
	const char *alpha = alphabet[kind];
	int bits = kind ? 5 : 6;
	int group = bits == 6 ? 4 : 8, bytes = group * bits / 8, n = 0, pad = 0;
	uint64_t x = 0;
	size_t o = 0;
	for (size_t i = 0; i < len; i++) {
		if (strchr(" \t\n", in[i])) continue;
		uint64_t v = 0;
		if (in[i] == '=') pad++; else v = (uint64_t)(strchr(alpha, in[i]) - alpha);
		x = (x << bits) | v;
		if (++n < group) continue;
		int trim = 0;
		if (bits == 6) trim = pad > 3 ? 3 : pad;
		else if (pad == 1) trim = 1; else if (pad == 3) trim = 2;
		else if (pad == 4) trim = 3; else if (pad == 6) trim = 4;
		for (int b = 0; b < bytes - trim; b++) out[o++] = (uint8_t)(x >> (8 * (bytes - 1 - b)));
		n = 0; pad = 0; x = 0;
	}
	return o;
}

static size_t encode(int kind, const uint8_t *in, size_t len, char *out)
{
	const char *alpha = alphabet[kind];
	int bits = kind ? 5 : 6;
	int group = bits == 6 ? 4 : 8;
	uint32_t x = 0;
	int have = 0;
	size_t o = 0;
	for (size_t i = 0; i < len; i++) {
		x = (x << 8) | in[i]; have += 8;
		while (have >= bits) { have -= bits; out[o++] = alpha[(x >> have) & ((1 << bits) - 1)]; }
	}
	if (have) out[o++] = alpha[(x << (bits - have)) & ((1 << bits) - 1)];
	while (o % group) out[o++] = '=';
	return o;
}

int main(int argc, char **argv)
{
	setvbuf(stdout, NULL, _IONBF, 0);
	static const char *const in64[] = { "====", "A===", "=AAA", "AA==\n", "AA==AAAA", "Zg==Zm9v",
		"AAA", "=", "A=", "A=A=", "Zg===", "Zm9vZg=", "Zm9vZg== \n\t", "Zm9vYmFy", "========" };
	static const char *const in32[] = { "=", "====", "========", "MY======\n", "MY======MZXQ====",
		"MZXW6===", "MZXW6YQ=", "MZXW6YTB=", "AAAAAAA" };
	static const char *const in32hex[] = { "=", "====", "========", "CO======\n", "CO======CPNG====",
		"CPNMU===", "CPNMUOG=", "CPNMUOJ1=", "0000000" };
	uint8_t want[512], raw[64];
	char text[256];

	/* 1: listed inputs, every way of cutting them into regions */
	for (int k = 0; k < 3; k++) {
		decoder_t dec = decoder[k];
		const char *const *v = k == 0 ? in64 : k == 1 ? in32 : in32hex;
		size_t count = k == 0 ? sizeof(in64) / sizeof(*in64) : k == 1 ? sizeof(in32) / sizeof(*in32)
				: sizeof(in32hex) / sizeof(*in32hex);
		for (size_t i = 0; i < count; i++) {
			size_t len = strlen(v[i]), wn = ref(k, v[i], len, want);
			int before = failures;
			for (uint64_t m = 0; m < (1ull << (len - 1)); m++)
				check(dec, "listed", v[i], len, want, wn, 0, 0, m);
			printf("%s \"%s\": %zu bytes expected, %llu splits, %d failed\n", kind_name[k],
					v[i], wn, 1ull << (len - 1), failures - before);
		}
	}
	printf("listed failures: %d\n", failures);

	/* 2: well-formed input must decode to the original bytes, at every two cuts */
	int before = failures;
	srand(1);
	for (int k = 0; k < 3; k++) {
		decoder_t dec = decoder[k];
		for (size_t n = 1; n <= 40; n++) {
			for (size_t i = 0; i < n; i++) raw[i] = (uint8_t)rand();
			size_t len = encode(k, raw, n, text);
			for (size_t a = 1; a <= len; a++)
				for (size_t b = a; b <= len; b++)
					check(dec, "roundtrip", text, len, raw, n, a, b, 0);
		}
	}
	printf("roundtrip failures: %d\n", failures - before);

	/* 3: random text with stray padding, against the reference */
	before = failures;
	for (int it = 0; it < 6000; it++) {
		int k = it % 3;
		size_t len = 1 + (size_t)rand() % (k ? 18 : 10);
		for (size_t i = 0; i < len; i++) text[i] = (k == 2 ? "ABV27===\n " : "ABZ27===\n ")[rand() % 10];
		size_t wn = ref(k, text, len, want);
		for (size_t a = 1; a <= len; a++)
			for (size_t b = a; b <= len; b++)
				check(decoder[k], "random", text, len, want, wn, a, b, 0);
		check(decoder[k], "bytewise", text, len, want, wn, 0, 0, ~0ull);
	}
	printf("random failures: %d\n", failures - before);

	before = failures;
	padding_test();
	printf("repo padding_test failures: %d\n", failures - before);

	printf("TOTAL failures: %d\n", failures);
	return failures != 0;
}
