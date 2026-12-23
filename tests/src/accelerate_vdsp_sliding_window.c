// CFLAGS: -framework Accelerate -DDARLING=1
// vDSP's decimating filters and sliding windows. The values are small integers, so every sum is exact.
#include <Accelerate/Accelerate.h>
#include <math.h>
#include <stdio.h>

static int failures;

#ifdef DARLING
enum { DARLING_ONLY = 1 };
#else
enum { DARLING_ONLY = 0 };
#endif

static void check(const char *what, int i, double got, double want)
{
	if (got != want) {
		printf("FAIL %s at %d: got %g, want %g\n", what, i, got, want);
		failures++;
	}
}

// The input of the filters; the second part of the complex one counts from 1 to 9.
static const double samples[9] = { 3, -1, 4, 1, -5, 9, 2, -6, 5 };

// The calls below also check the declared prototypes.
#define DEFINE_TESTS(T, S, SPLIT) \
static void filters##S(void) \
{ \
	static const T taps[3] = { 1, -2, 4 }, one[1] = { -2 }; \
	static const T want_re[4] = { 21, -18, -15, 34 }, want_im[4] = { 9, 15, 21, 27 }, next[4] = { 21, -5, -18, 47 }; \
	T a[9], b[9], c[6], d[6]; \
	const SPLIT in = { a, b }, out = { c, d }; \
\
	for (int i = 0; i < 9; i++) { \
		a[i] = samples[i]; \
		b[i] = i + 1; \
	} \
	for (int i = 0; i < 6; i++) \
		c[i] = d[i] = -99; \
\
	vDSP_desamp##S(a, 2, taps, c, 0, 3); \
	vDSP_zrdesamp##S(&in, 2, taps, &out, 0, 3); \
	for (int i = 0; i < 6; i++) { \
		check("desamp" #S " of length 0", i, c[i], -99); \
		check("zrdesamp" #S " of length 0", i, d[i], -99); \
	} \
\
	vDSP_desamp##S(a, 2, taps, c, 4, 3); \
	for (int i = 0; i < 6; i++) \
		check("desamp" #S, i, c[i], i < 4 ? want_re[i] : -99); \
\
	for (int i = 0; i < 6; i++) \
		c[i] = -99; \
	vDSP_zrdesamp##S(&in, 2, taps, &out, 4, 3); \
	for (int i = 0; i < 6; i++) { \
		check("zrdesamp" #S " real part", i, c[i], i < 4 ? want_re[i] : -99); \
		check("zrdesamp" #S " imaginary part", i, d[i], i < 4 ? want_im[i] : -99); \
	} \
\
	vDSP_desamp##S(a, 2, one, c, 4, 1); \
	for (int i = 0; i < 4; i++) \
		check("desamp" #S " with one tap", i, c[i], -2 * samples[2 * i]); \
\
	/* in place, which the pages allow */ \
	vDSP_desamp##S(a, 1, taps, a, 4, 3); \
	for (int i = 0; i < 4; i++) \
		check("desamp" #S " in place", i, a[i], next[i]); \
\
	for (int i = 0; i < 9; i++) \
		a[i] = samples[i]; \
	vDSP_zrdesamp##S(&in, 2, taps, &in, 4, 3); \
	for (int i = 0; i < 4; i++) { \
		check("zrdesamp" #S " real part in place", i, a[i], want_re[i]); \
		check("zrdesamp" #S " imaginary part in place", i, b[i], want_im[i]); \
	} \
} \
\
static void windows##S(void) \
{ \
	static const T values[6] = { 7, -1, -4, -2, -5, -9 }; \
	static const T sums[4] = { 2, -7, -11, -16 }, maxima[4] = { 7, -1, -2, -2 }; \
	/* the output of a sliding window holds as many elements as its input, here 6 at a stride of 3 */ \
	T a[12], c[18], d[18]; \
\
	for (int i = 0; i < 12; i++) \
		a[i] = i % 2 ? 100 : values[i / 2]; \
	for (int i = 0; i < 18; i++) \
		c[i] = d[i] = -99; \
\
	vDSP_vswsum##S(a, 2, c, 3, 0, 3); \
	vDSP_vswmax##S(a, 2, d, 3, 0, 3); \
	for (int i = 0; i < 18; i++) { \
		check("vswsum" #S " of length 0", i, c[i], -99); \
		check("vswmax" #S " of length 0", i, d[i], -99); \
	} \
\
	vDSP_vswsum##S(a, 2, c, 3, 4, 3); \
	vDSP_vswmax##S(a, 2, d, 3, 4, 3); \
	/* up to the last result; the pages allow the elements after it to be used for the computation */ \
	for (int i = 0; i < 10; i++) { \
		check("vswsum" #S, i, c[i], i % 3 ? -99 : sums[i / 3]); \
		check("vswmax" #S, i, d[i], i % 3 ? -99 : maxima[i / 3]); \
	} \
\
	vDSP_vswsum##S(a, 2, c, 3, 6, 1); \
	vDSP_vswmax##S(a, 2, d, 3, 6, 1); \
	for (int i = 0; i < 16; i++) { \
		if (i % 3) \
			continue; \
		check("vswsum" #S " of one element", i, c[i], values[i / 3]); \
		check("vswmax" #S " of one element", i, d[i], values[i / 3]); \
	} \
}

// Every small output count and window length against a direct loop.
#define DEFINE_SIZES(T, S) \
static void sizes##S(void) \
{ \
	for (int n = 1; n <= 12; n++) \
		for (int p = 1; p <= 6; p++) { \
			const int before = failures; \
			T a[34], b[34], c[51], d[51], sum[12], max[12]; \
\
			for (int i = 0; i < 34; i++) \
				a[i] = i % 2 ? 100 : (i / 2 * 7 + 3) % 11 - 5; \
			for (int i = 0; i < n; i++) { \
				sum[i] = 0; \
				max[i] = a[2 * i]; \
				for (int k = 0; k < p; k++) { \
					sum[i] += a[2 * (i + k)]; \
					if (a[2 * (i + k)] > max[i]) \
						max[i] = a[2 * (i + k)]; \
				} \
			} \
\
			for (int i = 0; i < 51; i++) \
				c[i] = d[i] = -99; \
			vDSP_vswsum##S(a, 2, c, 3, n, p); \
			vDSP_vswmax##S(a, 2, d, 3, n, p); \
			for (int i = 0; i <= 3 * (n - 1); i++) { \
				check("vswsum" #S, i, c[i], i % 3 ? -99 : sum[i / 3]); \
				check("vswmax" #S, i, d[i], i % 3 ? -99 : max[i / 3]); \
			} \
\
			/* our choice: over the input, with the same stride */ \
			if (DARLING_ONLY) { \
				for (int i = 0; i < 34; i++) \
					b[i] = a[i]; \
				vDSP_vswsum##S(b, 2, b, 2, n, p); \
				for (int i = 0; i < 34; i++) \
					check("vswsum" #S " in place", i, b[i], i % 2 == 0 && i / 2 < n ? sum[i / 2] : a[i]); \
				for (int i = 0; i < 34; i++) \
					b[i] = a[i]; \
				vDSP_vswmax##S(b, 2, b, 2, n, p); \
				for (int i = 0; i < 34; i++) \
					check("vswmax" #S " in place", i, b[i], i % 2 == 0 && i / 2 < n ? max[i / 2] : a[i]); \
			} \
\
			if (failures != before) { \
				printf("FAIL above: %d outputs, window %d\n", n, p); \
				return; \
			} \
		} \
}

DEFINE_SIZES(float, )
DEFINE_SIZES(double, D)

DEFINE_TESTS(float, , DSPSplitComplex)
DEFINE_TESTS(double, D, DSPDoubleSplitComplex)

#ifdef DARLING
// Only our choices: the output over the input, a NaN or an infinity, an empty window and nothing past the results.
#define DEFINE_OURS(T, S) \
static void ours##S(void) \
{ \
	static const T values[6] = { 7, -1, -4, -2, -5, -9 }; \
	static const T sums[4] = { 2, -7, -11, -16 }, maxima[4] = { 7, -1, -2, -2 }; \
	const T bad[2] = { NAN, INFINITY }; \
	T a[6], b[6], c[6]; \
\
	for (int i = 0; i < 6; i++) \
		a[i] = b[i] = values[i]; \
	vDSP_vswsum##S(a, 1, a, 1, 4, 3); \
	vDSP_vswmax##S(b, 1, b, 1, 4, 3); \
	for (int i = 0; i < 6; i++) { \
		check("vswsum" #S " in place", i, a[i], i < 4 ? sums[i] : values[i]); \
		check("vswmax" #S " in place", i, b[i], i < 4 ? maxima[i] : values[i]); \
	} \
\
	/* a NaN or infinity at any position reaches only the two windows that hold it */ \
	for (int k = 0; k < 12; k++) { \
		for (int i = 0; i < 6; i++) { \
			a[i] = i + 1; \
			c[i] = -99; \
		} \
		a[k / 2] = bad[k % 2]; \
		vDSP_vswsum##S(a, 1, c, 1, 5, 2); \
		for (int i = 0; i < 6; i++) \
			if (i != k / 2 && i + 1 != k / 2) \
				check("vswsum" #S " beside a NaN or infinity", i, c[i], i < 5 ? 2 * i + 3 : -99); \
	} \
\
	for (int i = 0; i < 6; i++) \
		c[i] = -99; \
	vDSP_vswsum##S(a, 1, c, 1, 2, 0); \
	vDSP_vswmax##S(a, 1, c + 3, 1, 2, 0); \
	for (int i = 0; i < 6; i++) \
		check("empty window" #S, i, c[i], i % 3 == 2 ? -99 : i < 3 ? 0 : -INFINITY); \
\
	a[0] = a[1] = NAN; \
	a[2] = -3; \
	vDSP_vswmax##S(a, 1, c, 1, 2, 2); \
	check("vswmax" #S " of NaNs", 0, c[0], -INFINITY); \
	check("vswmax" #S " past a NaN", 1, c[1], -3); \
}

DEFINE_OURS(float, )
DEFINE_OURS(double, D)
#endif

int main(void)
{
	filters();
	filtersD();
	windows();
	windowsD();
	sizes();
	sizesD();
#ifdef DARLING
	ours();
	oursD();
#endif
	printf("accelerate_vdsp_sliding_window: %s\n", failures ? "FAIL" : "OK");
	return failures != 0;
}
