// CFLAGS: -DDARLING=1 -framework Accelerate
// vDSP conversions between floating point and integers of 8, 16, 24 and 32 bits.
#include <Accelerate/Accelerate.h>
#include <limits.h>
#include <math.h>
#include <stdio.h>
#include <string.h>

static int failures;
#define EXPECT(c) do { if (!(c)) { printf("FAIL line %d: %s\n", __LINE__, #c); failures++; } } while (0)

// Five values with input stride 2 and output stride 3; the gaps hold 77 and must keep it.
#define CHECK(NAME, IN, OUT, ...) do { \
	static const struct { IN from; OUT to; } rows[5] = { __VA_ARGS__ }; \
	IN in[10]; OUT out[15]; \
	for (int i = 0; i < 10; i++) in[i] = 55; \
	for (int i = 0; i < 15; i++) out[i] = 77; \
	for (int i = 0; i < 5; i++) in[2 * i] = rows[i].from; \
	NAME(in, 2, out, 3, 0); \
	EXPECT(out[0] == 77); \
	NAME(in, 2, out, 3, 5); \
	for (int i = 0; i < 15; i++) \
		if (out[i] != (i % 3 ? 77 : rows[i / 3].to)) { printf("FAIL %s, output %d: %.17g\n", #NAME, i, (double)out[i]); failures++; } \
} while (0)

// The output over the input, both with stride 1, as a caller with one buffer does. GUESS: Apple's pages for the
// routines to integers do not mention it.
#define IN_PLACE(NAME, IN, OUT) do { \
	IN in[9], same[9]; OUT want[9], got[9]; \
	for (int i = 0; i < 9; i++) in[i] = same[i] = (IN)(i * 9.25); \
	NAME(in, 1, want, 1, 9); \
	NAME(same, 1, (OUT *)same, 1, 9); \
	memcpy(got, same, sizeof(got)); \
	EXPECT(want[8] == 74 && !memcmp(got, want, sizeof(got))); \
} while (0)

#define TO_FLOAT(SUFFIX, T) do { \
	CHECK(vDSP_vflt8##SUFFIX, char, T, { 0, 0 }, { 1, 1 }, { -1, -1 }, { 127, 127 }, { -128, -128 }); \
	CHECK(vDSP_vfltu8##SUFFIX, unsigned char, T, { 0, 0 }, { 1, 1 }, { 127, 127 }, { 128, 128 }, { 255, 255 }); \
	CHECK(vDSP_vflt16##SUFFIX, short, T, { 0, 0 }, { 300, 300 }, { -1, -1 }, { 32767, 32767 }, { -32768, -32768 }); \
	CHECK(vDSP_vfltu16##SUFFIX, unsigned short, T, { 0, 0 }, { 300, 300 }, { 32767, 32767 }, { 32768, 32768 }, { 65535, 65535 }); \
	CHECK(vDSP_vflt32##SUFFIX, int, T, { 0, 0 }, { 70000, 70000 }, { -1, -1 }, { 0x7fffff00, 0x7fffff00 }, { INT_MIN, -2147483648.0 }); \
	CHECK(vDSP_vfltu32##SUFFIX, unsigned int, T, { 0, 0 }, { 70000, 70000 }, { 0x7fffff00, 0x7fffff00 }, { 0x80000000u, 2147483648.0 }, { 0xffffff00u, 4294967040.0 }); \
} while (0)

// Towards zero, then to the nearest. GUESS: halves go to the even neighbour.
#define TO_INTEGER(SUFFIX, T) do { \
	CHECK(vDSP_vfix8##SUFFIX, T, char, { 1.75, 1 }, { -1.75, -1 }, { 2.5, 2 }, { 127, 127 }, { -128, -128 }); \
	CHECK(vDSP_vfixu8##SUFFIX, T, unsigned char, { -0.75, 0 }, { 1.75, 1 }, { 3.5, 3 }, { 128.25, 128 }, { 255, 255 }); \
	CHECK(vDSP_vfix16##SUFFIX, T, short, { 1.75, 1 }, { -1.75, -1 }, { 300.5, 300 }, { 32767, 32767 }, { -32768, -32768 }); \
	CHECK(vDSP_vfixu16##SUFFIX, T, unsigned short, { -0.75, 0 }, { 1.75, 1 }, { 300.5, 300 }, { 32768.5, 32768 }, { 65535, 65535 }); \
	CHECK(vDSP_vfix32##SUFFIX, T, int, { 1.75, 1 }, { -1.75, -1 }, { 70000.5, 70000 }, { 2147483520.0, 2147483520 }, { -2147483648.0, INT_MIN }); \
	CHECK(vDSP_vfixu32##SUFFIX, T, unsigned int, { -0.75, 0 }, { 1.75, 1 }, { 70000.5, 70000 }, { 2147483648.0, 0x80000000u }, { 4294967040.0, 4294967040u }); \
	CHECK(vDSP_vfixr8##SUFFIX, T, char, { 1.75, 2 }, { -1.75, -2 }, { 2.5, 2 }, { -3.5, -4 }, { 1.25, 1 }); \
	CHECK(vDSP_vfixru8##SUFFIX, T, unsigned char, { 0.25, 0 }, { 1.75, 2 }, { 2.5, 2 }, { 3.5, 4 }, { 254.75, 255 }); \
	CHECK(vDSP_vfixr16##SUFFIX, T, short, { 1.75, 2 }, { -1.75, -2 }, { 300.5, 300 }, { -301.5, -302 }, { 32766.75, 32767 }); \
	CHECK(vDSP_vfixru16##SUFFIX, T, unsigned short, { 0.25, 0 }, { 1.75, 2 }, { 300.5, 300 }, { 301.5, 302 }, { 65534.75, 65535 }); \
	CHECK(vDSP_vfixr32##SUFFIX, T, int, { 1.75, 2 }, { -1.75, -2 }, { 70000.5, 70000 }, { -70001.5, -70002 }, { 2147483520.0, 2147483520 }); \
	CHECK(vDSP_vfixru32##SUFFIX, T, unsigned int, { 0.25, 0 }, { 1.75, 2 }, { 70000.5, 70000 }, { 70001.5, 70002 }, { 4294967040.0, 4294967040u }); \
	IN_PLACE(vDSP_vfix8##SUFFIX, T, char); IN_PLACE(vDSP_vfix16##SUFFIX, T, short); IN_PLACE(vDSP_vfix32##SUFFIX, T, int); \
	IN_PLACE(vDSP_vfixr16##SUFFIX, T, short); IN_PLACE(vDSP_vfixru32##SUFFIX, T, unsigned int); \
} while (0)

#ifdef DARLING
// Undefined or not mentioned on Apple's pages. Darling gives the nearest value that fits, and 0 for a NaN.
#define OUT_OF_RANGE(SUFFIX, T) do { \
	CHECK(vDSP_vfix8##SUFFIX, T, char, { 128, 127 }, { 1e9f, 127 }, { -129, -128 }, { INFINITY, 127 }, { NAN, 0 }); \
	CHECK(vDSP_vfixu8##SUFFIX, T, unsigned char, { 256, 255 }, { -1, 0 }, { -INFINITY, 0 }, { INFINITY, 255 }, { NAN, 0 }); \
	CHECK(vDSP_vfixr16##SUFFIX, T, short, { 32767.5, 32767 }, { 40000, 32767 }, { -40000, -32768 }, { -INFINITY, -32768 }, { NAN, 0 }); \
	CHECK(vDSP_vfixu16##SUFFIX, T, unsigned short, { 65536, 65535 }, { -1, 0 }, { -INFINITY, 0 }, { INFINITY, 65535 }, { NAN, 0 }); \
	CHECK(vDSP_vfix32##SUFFIX, T, int, { 2147483648.0, INT_MAX }, { 1e20f, INT_MAX }, { -1e20f, INT_MIN }, { -INFINITY, INT_MIN }, { NAN, 0 }); \
	CHECK(vDSP_vfixru32##SUFFIX, T, unsigned int, { 4294967296.0, UINT_MAX }, { 1e20f, UINT_MAX }, { -1, 0 }, { INFINITY, UINT_MAX }, { NAN, 0 }); \
} while (0)
#endif

static void bits24(void)
{
	const vDSP_int24 in[8] = { { { 1, 0, 0 } }, { { 9, 9, 9 } }, { { 0xff, 0xff, 0xff } }, { { 9, 9, 9 } }, { { 0xff, 0xff, 0x7f } }, { { 9, 9, 9 } }, { { 0, 0, 0x80 } }, { { 9, 9, 9 } } };
	const float want[4] = { 1, -1, 8388607, -8388608 }, wantu[4] = { 1, 16777215, 8388607, 8388608 }, half = 0.5f, twice = 2;
	vDSP_uint24 inu[8]; float out[4];
	memcpy(inu, in, sizeof(in));
	vDSP_vflt24(in, 2, out, 1, 4); EXPECT(!memcmp(out, want, sizeof(out)));
	vDSP_vfltu24(inu, 2, out, 1, 4); EXPECT(!memcmp(out, wantu, sizeof(out)));
	vDSP_vfltsm24(in, 2, &half, out, 1, 4);
	for (int i = 0; i < 4; i++) EXPECT(out[i] == want[i] / 2);
	vDSP_vfltsmu24(inu, 2, &half, out, 1, 4);
	for (int i = 0; i < 4; i++) EXPECT(out[i] == wantu[i] / 2);

	const float from[4] = { 0.5f, -1.25f, 4194303, -4194304 }, fromu[4] = { 0.5f, 1.25f, 4194304, 8388607 };
	static const unsigned char bytes[4][3] = { { 1, 0, 0 }, { 0xfe, 0xff, 0xff }, { 0xfe, 0xff, 0x7f }, { 0, 0, 0x80 } };
	static const unsigned char bytesu[4][3] = { { 1, 0, 0 }, { 2, 0, 0 }, { 0, 0, 0x80 }, { 0xfe, 0xff, 0xff } };
	vDSP_int24 to[8]; vDSP_uint24 tou[8];
	memset(to, 7, sizeof(to)); memset(tou, 7, sizeof(tou));
	vDSP_vsmfix24(from, 1, &twice, to, 2, 4);
	vDSP_vsmfixu24(fromu, 1, &twice, tou, 2, 4);
	for (int i = 0; i < 4; i++)
	{
		EXPECT(!memcmp(&to[2 * i], bytes[i], 3) && to[2 * i + 1].bytes[0] == 7);
		EXPECT(!memcmp(&tou[2 * i], bytesu[i], 3) && tou[2 * i + 1].bytes[0] == 7);
	}
#ifdef DARLING
	// Not mentioned by Apple, or a GUESS (the fraction of the unsigned routine is cut off).
	const float far[2] = { 1e9f, -1e9f }, fraction[1] = { 1.375f };
	vDSP_vsmfix24(far, 1, &twice, to, 1, 2);
	EXPECT(!memcmp(&to[0], "\xff\xff\x7f", 3) && !memcmp(&to[1], "\0\0\x80", 3));
	vDSP_vsmfixu24(far, 1, &twice, tou, 1, 2);
	EXPECT(!memcmp(&tou[0], "\xff\xff\xff", 3) && !memcmp(&tou[1], "\0\0\0", 3));
	vDSP_vsmfixu24(fraction, 1, &twice, tou, 1, 1);
	EXPECT(tou[0].bytes[0] == 2);
#endif
}

int main(void)
{
	TO_FLOAT(, float); TO_FLOAT(D, double);
	TO_INTEGER(, float); TO_INTEGER(D, double);
	bits24();
#ifdef DARLING
	OUT_OF_RANGE(, float); OUT_OF_RANGE(D, double);
#endif
	printf("accelerate_vdsp_formats: %s\n", failures ? "FAILED" : "OK");
	return failures != 0;
}
