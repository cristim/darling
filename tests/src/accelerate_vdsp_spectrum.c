// CFLAGS: -DDARLING=1 -framework Accelerate
// The Hamming and Blackman windows and the squared magnitude, magnitude and phase of split complex
// vectors, checked against the formulas on their documentation pages.
#include <Accelerate/Accelerate.h>
#include <math.h>
#include <stdio.h>

// The pages name vDSP_HALF_WINDOW and give no value.
#ifdef DARLING
#define HALF_WINDOW 1 /* GUESS: vDSP.h has no name for the flag, and any non-zero value gives half */
#else
#define HALF_WINDOW vDSP_HALF_WINDOW
#endif

static int failures;

static void expect(const char *what, int i, double got, double want, double tolerance)
{
	if (!(fabs(got - want) <= tolerance)) {
		printf("FAIL %s at %d: got %.17g, want %.17g\n", what, i, got, want);
		failures++;
	}
}

enum { N = 8, LEN = 24 };

// The typed pointers below also check the declared prototypes.
#define DEFINE_TESTS(T, S, SPLIT, TOL) \
static void test_windows_##S(void) \
{ \
	void (*const hamm)(T *, vDSP_Length, int) = vDSP_hamm_window##S; \
	void (*const blkman)(T *, vDSP_Length, int) = vDSP_blkman_window##S; \
	/* 0.54 - 0.46 cos(2 pi n / 4) and 0.42 - 0.5 cos(2 pi n / 4) + 0.08 cos(4 pi n / 4) */ \
	static const double fixed_hamm[4] = { 0.08, 0.54, 1.0, 0.54 }, fixed_blkman[4] = { 0.0, 0.34, 1.0, 0.34 }; \
	T c[N]; \
	hamm(c, 4, 0); \
	for (int i = 0; i < 4; i++) \
		expect("hamm" #S, i, c[i], fixed_hamm[i], TOL); \
	blkman(c, 4, 0); \
	for (int i = 0; i < 4; i++) \
		expect("blkman" #S, i, c[i], fixed_blkman[i], TOL); \
	for (int length = 7; length <= N; length++) { \
		for (int i = 0; i < N; i++) \
			c[i] = -99; \
		hamm(c, length, 0); \
		for (int i = 0; i < N; i++) \
			expect("hamm" #S " full", i, c[i], i < length ? 0.54 - 0.46 * cos(2 * M_PI * i / length) : -99, TOL); \
		blkman(c, length, 0); \
		for (int i = 0; i < length; i++) \
			expect("blkman" #S " full", i, c[i], \
				0.42 - 0.5 * cos(2 * M_PI * i / length) + 0.08 * cos(4 * M_PI * i / length), TOL); \
		/* a half window is the first (N + 1) / 2 points of the full one */ \
		const int half = (length + 1) / 2; \
		for (int i = 0; i < N; i++) \
			c[i] = -99; \
		hamm(c, length, HALF_WINDOW); \
		for (int i = 0; i < N; i++) \
			expect("hamm" #S " half", i, c[i], i < half ? 0.54 - 0.46 * cos(2 * M_PI * i / length) : -99, TOL); \
		for (int i = 0; i < N; i++) \
			c[i] = -99; \
		blkman(c, length, HALF_WINDOW); \
		for (int i = 0; i < N; i++) \
			expect("blkman" #S " half", i, c[i], i < half ? \
				0.42 - 0.5 * cos(2 * M_PI * i / length) + 0.08 * cos(4 * M_PI * i / length) : -99, TOL); \
	} \
} \
\
static void test_complex_##S(void) \
{ \
	typedef void (*zv_t)(const SPLIT *, vDSP_Stride, T *, vDSP_Stride, vDSP_Length); \
	const zv_t mags = vDSP_zvmags##S, absolute = vDSP_zvabs##S, phase = vDSP_zvphas##S; \
	const zv_t all[3] = { mags, absolute, phase }; \
	static const char *const names[3] = { "zvmags" #S, "zvabs" #S, "zvphas" #S }; \
	T re[LEN], im[LEN], got[LEN]; \
	for (int i = 0; i < LEN; i++) { \
		re[i] = (i % 7) - 3; \
		im[i] = (i % 5) - 2 + (T) 0.5; /* never zero, so every phase is defined */ \
	} \
	const SPLIT a = { re, im }; \
	for (int op = 0; op < 3; op++) { \
		/* stride 2 in, 3 out; the gaps of the output must stay untouched, and a length of 0 writes nothing */ \
		for (int i = 0; i < LEN; i++) \
			got[i] = -99; \
		all[op](&a, 2, got, 3, N); \
		all[op](&a, 1, got, 1, 0); \
		for (int i = 0; i < LEN; i++) { \
			double want = -99; \
			if (i % 3 == 0) { \
				const double x = re[i / 3 * 2], y = im[i / 3 * 2]; \
				want = op == 0 ? x * x + y * y : op == 1 ? sqrt(x * x + y * y) : atan2(y, x); \
			} \
			expect(names[op], i, got[i], want, TOL); \
		} \
		/* in place over the real parts */ \
		T work[LEN]; \
		for (int i = 0; i < LEN; i++) \
			work[i] = re[i]; \
		const SPLIT in_place = { work, im }; \
		all[op](&in_place, 1, work, 1, LEN); \
		for (int i = 0; i < LEN; i++) { \
			const double x = re[i], y = im[i]; \
			expect(names[op], i, work[i], op == 0 ? x * x + y * y : op == 1 ? sqrt(x * x + y * y) : atan2(y, x), TOL); \
		} \
	} \
}

DEFINE_TESTS(float, , DSPSplitComplex, 1e-5)
DEFINE_TESTS(double, D, DSPDoubleSplitComplex, 1e-12)

int main(void)
{
	test_windows_();
	test_windows_D();
	test_complex_();
	test_complex_D();
	printf("accelerate_vdsp_spectrum: %s\n", failures ? "FAIL" : "OK");
	return failures != 0;
}
