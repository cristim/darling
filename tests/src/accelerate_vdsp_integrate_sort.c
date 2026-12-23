// CFLAGS: -framework Accelerate -DDARLING=1
// vDSP's integrals, polynomial, polar and rectangular coordinates, sorts, element arithmetic, swaps, gathers,
// merge and submatrix copy. Values are exact except for angles and the coordinates made from them.
#include <Accelerate/Accelerate.h>
#include <math.h>
#include <stdio.h>

static int failures;

static void check(const char *what, double got, double want)
{
	if (got != want) {
		printf("FAIL %s: got %g, want %g\n", what, got, want);
		failures++;
	}
}

static void check_near(const char *what, double got, double want)
{
	if (!(fabs(got - want) <= 1e-5)) {
		printf("FAIL %s: got %.9g, want %.9g\n", what, got, want);
		failures++;
	}
}

#define GAP 99
#define SIZE 27
#define MANY 1000

// The calls below also check the declared prototypes.
#define DEFINE_HELPERS(T, S) \
static void clear##S(T *v) \
{ \
	for (int i = 0; i < SIZE; i++) \
		v[i] = GAP; \
} \
\
/* v holds n values at the given stride and GAP everywhere else */ \
static void expect##S(const char *what, const T *v, int stride, const T *want, int n) \
{ \
	for (int i = 0; i < SIZE; i++) \
		check(what, v[i], i % stride == 0 && i / stride < n ? want[i / stride] : GAP); \
} \
\
static void spread##S(T *v, int stride, const T *values, int n) \
{ \
	clear##S(v); \
	for (int i = 0; i < n; i++) \
		v[i * stride] = values[i]; \
}

#define DEFINE_MATH_TESTS(T, S) \
static void integrals##S(void) \
{ \
	static const T values[6] = { 1, -2, 3, 4, -5, 8 }; \
	static const T sums[6] = { 0, 4, -2, -10, 0, -16 }; \
	static const T simpson[6] = { 0, -1.5, -4, 12.5, 10, 4.5 }; \
	static const T trapezoid[6] = { 0, -1, 0, 7, 6, 9 }; \
	static const T ramp[5] = { 0, 1, 2, 3, 4 }, running[5] = { 0, 1, 3, 6, 10 }, area[4] = { 0, 0.5, 2, 4.5 }; \
	const T weight = -2, three = 3, two = 2, one = 1; \
	T a[SIZE], c[SIZE]; \
\
	spread##S(a, 2, values, 6); \
	for (int n = 1; n <= 6; n += n < 3 ? 1 : 3) { \
		clear##S(c); \
		vDSP_vrsum##S(a, 2, &weight, c, 3, n); \
		expect##S("vrsum" #S, c, 3, sums, n); \
		clear##S(c); \
		vDSP_vsimps##S(a, 2, &three, c, 3, n); \
		expect##S("vsimps" #S, c, 3, simpson, n); \
		clear##S(c); \
		vDSP_vtrapz##S(a, 2, &two, c, 3, n); \
		expect##S("vtrapz" #S, c, 3, trapezoid, n); \
	} \
	clear##S(c); \
	vDSP_vrsum##S(ramp, 1, &one, c, 1, 5); \
	expect##S("vrsum" #S " example", c, 1, running, 5); \
	clear##S(c); \
	vDSP_vtrapz##S(ramp, 1, &one, c, 1, 4); \
	expect##S("vtrapz" #S " example", c, 1, area, 4); \
} \
\
static void polynomials##S(void) \
{ \
	static const T coefficients[4] = { 2, -3, 0, 4 }, x[5] = { 0, 1, -1, 2, -2 }; \
	static const T y[5] = { 4, 3, -1, 8, -24 }, constant[5] = { 2, 2, 2, 2, 2 }; \
	static const T quadratic[3] = { 10, 20, 30 }, at[2] = { 7, 5 }, results[2] = { 660, 380 }; \
	T a[SIZE], b[SIZE], c[SIZE]; \
\
	spread##S(a, 2, coefficients, 4); \
	spread##S(b, 2, x, 5); \
	clear##S(c); \
	vDSP_vpoly##S(a, 2, b, 2, c, 3, 5, 3); \
	expect##S("vpoly" #S, c, 3, y, 5); \
	vDSP_vpoly##S(a, 2, b, 2, c, 3, 5, 0); \
	expect##S("vpoly" #S " of degree 0", c, 3, constant, 5); \
	clear##S(c); \
	vDSP_vpoly##S(a, 2, b, 2, c, 3, 0, 3); \
	expect##S("vpoly" #S " of length 0", c, 3, y, 0); \
	vDSP_vpoly##S(quadratic, 1, at, 1, c, 1, 2, 2); \
	expect##S("vpoly" #S " example", c, 1, results, 2); \
} \
\
static void coordinates##S(void) \
{ \
	static const T xy[8] = { 3, 4, -2, 0, 0, -7, 0, 0 }, radius[4] = { 5, 2, 7, 0 }; \
	static const T pairs[8] = { 5, 0, -2, 0, 4, (T) (M_PI / 3), 0, 1 }; \
	static const T x[4] = { 5, -2, 2, 0 }, y[4] = { 0, 0, (T) 3.4641016151377544, 0 }; \
	T c[SIZE]; \
\
	clear##S(c); \
	vDSP_polar##S(xy, 2, c, 4, 4); \
	for (int i = 0; i < 4; i++) { \
		check("polar" #S " radius", c[4 * i], radius[i]); \
		check_near("polar" #S " angle", c[4 * i + 1], atan2(xy[2 * i + 1], xy[2 * i])); \
		check("polar" #S " gap", c[4 * i + 2], GAP); \
		check("polar" #S " second gap", c[4 * i + 3], GAP); \
	} \
	clear##S(c); \
	vDSP_rect##S(pairs, 2, c, 4, 4); \
	for (int i = 0; i < 4; i++) { \
		check_near("rect" #S " x", c[4 * i], x[i]); \
		check_near("rect" #S " y", c[4 * i + 1], y[i]); \
		check("rect" #S " gap", c[4 * i + 2], GAP); \
		check("rect" #S " second gap", c[4 * i + 3], GAP); \
	} \
	clear##S(c); \
	vDSP_polar##S(xy, 2, c, 4, 0); \
	vDSP_rect##S(pairs, 2, c, 4, 0); \
	expect##S("coordinates of length 0" #S, c, 1, x, 0); \
} \
\
static void sorts##S(void) \
{ \
	static const T mixed[7] = { 4, -8, 3, 0, 4, -8, 9 }; \
	static const T up[7] = { -8, -8, 0, 3, 4, 4, 9 }, down[7] = { 9, 4, 4, 3, 0, -8, -8 }; \
	static T many[MANY]; \
	static vDSP_Length order[MANY]; \
	T c[SIZE]; \
\
	for (int sign = 1; sign >= -1; sign -= 2) { \
		const T *want = sign > 0 ? up : down; \
		spread##S(c, 1, mixed, 7); \
		vDSP_vsort##S(c, 7, sign); \
		expect##S("vsort" #S, c, 1, want, 7); \
\
		spread##S(c, 1, mixed, 7); \
		for (int i = 0; i < 7; i++) \
			order[i] = i; \
		order[7] = 123; \
		vDSP_vsorti##S(c, order, NULL, 7, sign); \
		expect##S("vsorti" #S " input", c, 1, mixed, 7); \
		int seen = 0; \
		for (int i = 0; i < 7; i++) { \
			check("vsorti" #S, mixed[order[i]], want[i]); \
			seen |= 1 << order[i]; \
		} \
		check("vsorti" #S " keeps every index", seen, 127); \
		check("vsorti" #S " length", order[7], 123); \
\
		/* 7919 is prime, so this is a permutation of -500 to 499 */ \
		for (int i = 0; i < MANY; i++) { \
			many[i] = (T) (i * 7919 % MANY - 500); \
			order[i] = i; \
		} \
		vDSP_vsorti##S(many, order, NULL, MANY, sign); \
		for (int i = 0; i < MANY; i++) \
			check("long vsorti" #S, many[order[i]], sign > 0 ? i - 500 : 499 - i); \
		vDSP_vsort##S(many, MANY, sign); \
		for (int i = 0; i < MANY; i++) \
			check("long vsort" #S, many[i], sign > 0 ? i - 500 : 499 - i); \
	} \
	spread##S(c, 1, mixed, 7); \
	vDSP_vsort##S(c, 1, 1); \
	vDSP_vsort##S(c, 0, -1); \
	expect##S("vsort" #S " of one or no element", c, 1, mixed, 7); \
}

#ifdef DARLING
// What the pages leave open.
#define DEFINE_MATH_CHOICES(T, S, BIG) \
static void math_choices##S(void) \
{ \
	static const T values[5] = { 1, -2, 3, 4, -5 }; \
	static const T sums[5] = { 0, 4, -2, -10, 0 }; \
	static const T simpson[5] = { 0, -1.5, -4, 12.5, 10 }; \
	static const T trapezoid[5] = { 0, -1, 0, 7, 6 }; \
	const T weight = -2, three = 3, two = 2; \
	T c[SIZE]; \
\
	clear##S(c); \
	vDSP_vrsum##S(values, 1, &weight, c, 1, 0); \
	vDSP_vsimps##S(values, 1, &three, c, 1, 0); \
	vDSP_vtrapz##S(values, 1, &two, c, 1, 0); \
	expect##S("integrals" #S " of length 0", c, 1, sums, 0); \
\
	spread##S(c, 1, values, 5); \
	vDSP_vrsum##S(c, 1, &weight, c, 1, 5); \
	expect##S("vrsum" #S " in place", c, 1, sums, 5); \
	spread##S(c, 1, values, 5); \
	vDSP_vsimps##S(c, 1, &three, c, 1, 5); \
	expect##S("vsimps" #S " in place", c, 1, simpson, 5); \
	spread##S(c, 1, values, 5); \
	vDSP_vtrapz##S(c, 1, &two, c, 1, 5); \
	expect##S("vtrapz" #S " in place", c, 1, trapezoid, 5); \
\
	c[0] = 3; \
	c[1] = 4; \
	vDSP_polar##S(c, 2, c, 2, 1); \
	check("polar" #S " in place, radius", c[0], 5); \
	check_near("polar" #S " in place, angle", c[1], atan2(4.0, 3.0)); \
	vDSP_rect##S(c, 2, c, 2, 1); \
	check_near("rect" #S " in place, x", c[0], 3); \
	check_near("rect" #S " in place, y", c[1], 4); \
	c[0] = 3 * BIG; \
	c[1] = 4 * BIG; \
	vDSP_polar##S(c, 2, c, 2, 1); \
	check_near("polar" #S " of large values", c[0] / BIG, 5); \
\
	/* NaN is the greatest value, and only a negative order sorts downwards */ \
	static const int orders[4] = { 0, 7, -1, -3 }; \
	static const T sorted[3] = { -1, 2, 5 }; \
	for (int k = 0; k < 4; k++) { \
		const int down = orders[k] < 0; \
		T v[4] = { 2, NAN, -1, 5 }; \
		vDSP_Length order[4] = { 0, 1, 2, 3 }; \
		vDSP_vsorti##S(v, order, NULL, 4, orders[k]); \
		check("vsorti" #S " puts NaN", order[down ? 0 : 3], 1); \
		vDSP_vsort##S(v, 4, orders[k]); \
		check("vsort" #S " puts NaN", isnan(v[down ? 0 : 3]) != 0, 1); \
		for (int i = 0; i < 3; i++) \
			check("vsort" #S " beside NaN", v[down ? 3 - i : i], sorted[i]); \
	} \
}
#endif

#define DEFINE_VECTOR_TESTS(T, S) \
static void arithmetic##S(void) \
{ \
	static const T a[3] = { 1, -2, 3 }, b[3] = { 10, 20, -30 }; \
	static const T total[3] = { 11, 18, -27 }, difference[3] = { 9, 22, -33 }; \
	static const T p[3] = { 4, 5, -6 }, q[3] = { 7, -8, 9 }, r[3] = { 2, 3, -4 }; \
	static const T asbm[3] = { 25, -33, -39 }, sbsbm[3] = { -15, 77, 117 }; \
	static const T divisors[4] = { 1, -2, 4, -8 }, quotients[4] = { -8, 4, -2, 1 }; \
	static const T m[4] = { -4, 2, -3, 0 }, n[4] = { 3, -5, -3, -1 }; \
	static const T larger[4] = { 4, 5, 3, 1 }, smaller[4] = { 3, 2, 3, 0 }; \
	static const T high[4] = { 2, 2, 2, 2 }, low[4] = { -2, -2, -2, -2 }, signal[4] = { -3, -2, 2, 3 }; \
	static const T outside[4] = { -3, 0, 0, 3 }; \
	const T scalar = -8; \
	T x[SIZE], y[SIZE], z[SIZE], w[SIZE], c[SIZE], e[SIZE]; \
\
	spread##S(x, 2, a, 3); \
	spread##S(y, 1, b, 3); \
	clear##S(c); \
	clear##S(e); \
	vDSP_vaddsub##S(x, 2, y, 1, c, 3, e, 4, 3); \
	expect##S("vaddsub" #S " sum", c, 3, total, 3); \
	expect##S("vaddsub" #S " difference", e, 4, difference, 3); \
	spread##S(y, 1, p, 3); \
	spread##S(z, 3, q, 3); \
	spread##S(w, 4, r, 3); \
	clear##S(c); \
	vDSP_vasbm##S(x, 2, y, 1, z, 3, w, 4, c, 5, 3); \
	expect##S("vasbm" #S, c, 5, asbm, 3); \
	clear##S(c); \
	vDSP_vsbsbm##S(x, 2, y, 1, z, 3, w, 4, c, 5, 3); \
	expect##S("vsbsbm" #S, c, 5, sbsbm, 3); \
	spread##S(x, 2, divisors, 4); \
	clear##S(c); \
	vDSP_svdiv##S(&scalar, x, 2, c, 3, 4); \
	expect##S("svdiv" #S, c, 3, quotients, 4); \
	spread##S(x, 2, m, 4); \
	spread##S(y, 1, n, 4); \
	clear##S(c); \
	vDSP_vmaxmg##S(x, 2, y, 1, c, 3, 4); \
	expect##S("vmaxmg" #S, c, 3, larger, 4); \
	clear##S(c); \
	vDSP_vminmg##S(x, 2, y, 1, c, 3, 4); \
	expect##S("vminmg" #S, c, 3, smaller, 4); \
	spread##S(x, 2, high, 4); \
	spread##S(y, 1, low, 4); \
	spread##S(z, 3, signal, 4); \
	clear##S(c); \
	vDSP_venvlp##S(x, 2, y, 1, z, 3, c, 4, 4); \
	expect##S("venvlp" #S, c, 4, outside, 4); \
\
	clear##S(c); \
	clear##S(e); \
	vDSP_vaddsub##S(x, 2, y, 1, c, 3, e, 4, 0); \
	vDSP_vasbm##S(x, 2, y, 1, z, 3, w, 4, c, 5, 0); \
	vDSP_vsbsbm##S(x, 2, y, 1, z, 3, w, 4, c, 5, 0); \
	vDSP_svdiv##S(&scalar, x, 2, c, 3, 0); \
	vDSP_vmaxmg##S(x, 2, y, 1, c, 3, 0); \
	vDSP_vminmg##S(x, 2, y, 1, c, 3, 0); \
	vDSP_venvlp##S(x, 2, y, 1, z, 3, c, 4, 0); \
	expect##S("arithmetic of length 0" #S, c, 3, total, 0); \
	expect##S("arithmetic of length 0, second" #S, e, 4, total, 0); \
} \
\
static void moves##S(void) \
{ \
	static const T source[8] = { 10, -20, 30, -40, 50, 60, 70, 80 }; \
	static const T picked[4] = { -40, 10, 10, 30 }, odd[4] = { 10, 30, 50, 70 }; \
	static const vDSP_Length ones[4] = { 4, 1, 1, 3 }; \
	static const T zeros[4] = { 3, 0, 0, 2 }; \
	static const T left[3] = { 1, -3, 5 }, right[3] = { 2, 4, -6 }; \
	static const T counting[8] = { 1, 2, 3, 4, 5, 6, 7, 8 }, gates[8] = { -1, 0, 1, 0, 0.5, 0, 10, 0 }; \
	static const T matrix[12] = { 1, 2, 3, 4, 5, 6, 7, 8, 9, 10, 11, 12 }; \
	static const T part[6] = { 2, 3, GAP, 6, 7, GAP }; \
	const T *pointers[8]; \
	vDSP_Length at[SIZE] = { 0 }; \
	T x[SIZE], y[SIZE], c[SIZE]; \
\
	spread##S(x, 2, left, 3); \
	spread##S(y, 3, right, 3); \
	vDSP_vswap##S(x, 2, y, 3, 3); \
	expect##S("vswap" #S " first", x, 2, right, 3); \
	expect##S("vswap" #S " second", y, 3, left, 3); \
	vDSP_vswap##S(x, 2, y, 3, 0); \
	expect##S("vswap" #S " of length 0", x, 2, right, 3); \
\
	for (int i = 0; i < 4; i++) \
		at[2 * i] = ones[i]; \
	clear##S(c); \
	vDSP_vgathr##S(source, at, 2, c, 3, 4); \
	expect##S("vgathr" #S, c, 3, picked, 4); \
	spread##S(x, 2, zeros, 4); \
	clear##S(c); \
	vDSP_vindex##S(source, x, 2, c, 3, 4); \
	expect##S("vindex" #S, c, 3, picked, 4); \
	for (int i = 0; i < 4; i++) { \
		pointers[2 * i] = &source[2 * i]; \
		pointers[2 * i + 1] = NULL; \
	} \
	clear##S(c); \
	vDSP_vgathra##S(pointers, 2, c, 3, 4); \
	expect##S("vgathra" #S, c, 3, odd, 4); \
\
	/* the examples of the pages */ \
	static const vDSP_Length every[4] = { 1, 3, 5, 7 }; \
	static const T positions[4] = { 0, 2, 4, 6 }; \
	clear##S(c); \
	vDSP_vgathr##S(source, every, 1, c, 1, 4); \
	expect##S("vgathr" #S " example", c, 1, odd, 4); \
	clear##S(c); \
	vDSP_vindex##S(source, positions, 1, c, 1, 4); \
	expect##S("vindex" #S " example", c, 1, odd, 4); \
	clear##S(c); \
	vDSP_vgathr##S(source, at, 2, c, 3, 0); \
	vDSP_vindex##S(source, x, 2, c, 3, 0); \
	vDSP_vgathra##S(pointers, 2, c, 3, 0); \
	expect##S("gathers of length 0" #S, c, 3, odd, 0); \
\
	/* the gates of the vDSP_vcmprs example, with 0.5 for its 0.001 */ \
	spread##S(x, 2, counting, 8); \
	spread##S(y, 1, gates, 8); \
	clear##S(c); \
	vDSP_vcmprs##S(x, 2, y, 1, c, 3, 8); \
	static const T kept[4] = { 1, 3, 5, 7 }; \
	expect##S("vcmprs" #S, c, 3, kept, 4); \
	clear##S(c); \
	vDSP_vcmprs##S(x, 2, y, 1, c, 3, 0); \
	vDSP_vtmerg##S(x, 2, y, 1, c, 3, 0); \
	expect##S("vcmprs and vtmerg" #S " of length 0", c, 3, kept, 0); \
\
	/* columns 1 and 2 of the first two rows of a matrix 4 wide, into one 3 wide */ \
	clear##S(c); \
	vDSP_mmov##S(matrix + 1, c, 2, 2, 4, 3); \
	for (int i = 0; i < SIZE; i++) \
		check("mmov" #S, c[i], i < 6 ? part[i] : GAP); \
	clear##S(c); \
	vDSP_mmov##S(matrix, c, 0, 2, 4, 3); \
	vDSP_mmov##S(matrix, c, 2, 0, 4, 3); \
	expect##S("mmov" #S " of no element", c, 1, part, 0); \
}

/* the examples of the pages that the tests above do not already hold */
#define DEFINE_PAGE_EXAMPLES(T, S) \
static void page_examples##S(void) \
{ \
	static const T a[5] = { 1, 2, 3, 4, 5 }, b[5] = { 10, 20, 30, 40, 50 }; \
	static const T c[5] = { 5, 4, 3, 2, 1 }, d[5] = { 50, 40, 30, 20, 10 }; \
	static const T total[5] = { 11, 22, 33, 44, 55 }, difference[5] = { 9, 18, 27, 36, 45 }; \
	static const T asbm[5] = { -495, -792, -891, -792, -495 }, sbsbm[5] = { 405, 648, 729, 648, 405 }; \
	static const T quotients[5] = { 100, 50, (T) 100 / 3, 25, 20 }; \
	static const T m[4] = { -2, -0.5, 0.5, 3 }, ones[4] = { 1, 1, 1, 1 }; \
	static const T larger[4] = { 2, 1, 1, 3 }, smaller[4] = { 1, 0.5, 0.5, 1 }; \
	static const T high[4] = { 2, 2, 2, 2 }, low[4] = { -2, -2, -2, -2 }; \
	static const T signal[4] = { -3, -1, 1, 3 }, outside[4] = { -3, 0, 0, 3 }; \
	static const T odd[4] = { 1, 3, 5, 7 }, even[4] = { 2, 4, 6, 8 }; \
	static const T unsorted[10] = { 4, 8, 3, 0, 7, 5, 9, 2, 6, 1 }; \
	static const T square[25] = { 10, 11, 12, 13, 14, 20, 21, 22, 23, 24, 30, 31, 32, 33, 34, \
		40, 41, 42, 43, 44, 50, 51, 52, 53, 54 }; \
	static const T inner[9] = { 22, 23, 24, 32, 33, 34, 42, 43, 44 }; \
	const T hundred = 100; \
	T x[SIZE], y[SIZE]; \
\
	vDSP_vaddsub##S(a, 1, b, 1, x, 1, y, 1, 5); \
	for (int i = 0; i < 5; i++) { \
		check("vaddsub" #S " example sum", x[i], total[i]); \
		check("vaddsub" #S " example difference", y[i], difference[i]); \
	} \
	clear##S(x); \
	vDSP_vasbm##S(a, 1, b, 1, c, 1, d, 1, x, 1, 5); \
	expect##S("vasbm" #S " example", x, 1, asbm, 5); \
	vDSP_vsbsbm##S(a, 1, b, 1, c, 1, d, 1, x, 1, 5); \
	expect##S("vsbsbm" #S " example", x, 1, sbsbm, 5); \
	vDSP_svdiv##S(&hundred, a, 1, x, 1, 5); \
	expect##S("svdiv" #S " example", x, 1, quotients, 5); \
	clear##S(x); \
	vDSP_vmaxmg##S(m, 1, ones, 1, x, 1, 4); \
	expect##S("vmaxmg" #S " example", x, 1, larger, 4); \
	vDSP_vminmg##S(m, 1, ones, 1, x, 1, 4); \
	expect##S("vminmg" #S " example", x, 1, smaller, 4); \
	vDSP_venvlp##S(high, 1, low, 1, signal, 1, x, 1, 4); \
	expect##S("venvlp" #S " example", x, 1, outside, 4); \
	spread##S(x, 1, odd, 4); \
	spread##S(y, 1, even, 4); \
	vDSP_vswap##S(x, 1, y, 1, 4); \
	expect##S("vswap" #S " example first", x, 1, even, 4); \
	expect##S("vswap" #S " example second", y, 1, odd, 4); \
	clear##S(x); \
	vDSP_mmov##S(square + 7, x, 3, 3, 5, 3); \
	expect##S("mmov" #S " example", x, 1, inner, 9); \
\
	vDSP_Length order[10]; \
	for (int sign = 1; sign >= -1; sign -= 2) { \
		spread##S(x, 1, unsorted, 10); \
		for (int i = 0; i < 10; i++) \
			order[i] = i; \
		vDSP_vsorti##S(x, order, NULL, 10, sign); \
		for (int i = 0; i < 10; i++) \
			check("vsorti" #S " example", x[order[i]], sign > 0 ? i : 9 - i); \
		vDSP_vsort##S(x, 10, sign); \
		for (int i = 0; i < 10; i++) \
			check("vsort" #S " example", x[i], sign > 0 ? i : 9 - i); \
	} \
\
	const T fives[2] = { 5, 5 }; \
	T pair[2], back[2]; \
	vDSP_polar##S(fives, 2, pair, 2, 1); \
	check_near("polar" #S " example radius", pair[0], 7.07107); \
	check_near("polar" #S " example angle", pair[1], M_PI / 4); \
	vDSP_rect##S(pair, 2, back, 2, 1); \
	check_near("rect" #S " example x", back[0], 5); \
	check_near("rect" #S " example y", back[1], 5); \
}

#ifdef DARLING
// What the pages leave open.
#define DEFINE_VECTOR_CHOICES(T, S) \
static void vector_choices##S(void) \
{ \
	static const T source[3] = { 10, -20, 30 }; \
	static const T far[8] = { 8, 8, 8, 8, 8, 8, 8, 8 }, merged[5] = { 8, 6, 4, 2, 0 }; \
	const vDSP_Length none = 0; \
	T x = NAN, two = 2, c[SIZE], e[SIZE]; \
\
	vDSP_vmaxmg##S(&x, 1, &two, 1, c, 1, 1); \
	check("vmaxmg" #S " of NaN and 2", c[0], 2); \
	vDSP_vminmg##S(&x, 1, &two, 1, c, 1, 1); \
	check("vminmg" #S " of NaN and 2", c[0], 2); \
	vDSP_venvlp##S(&two, 1, &two, 1, &x, 1, c, 1, 1); \
	check("venvlp" #S " of NaN", c[0], 0); \
\
	vDSP_vgathr##S(source, &none, 1, c, 1, 1); \
	check("vgathr" #S " of index 0", c[0], 10); \
	static const T indices[4] = { 1.75, -1, NAN, INFINITY }, read[4] = { -20, 10, 10, 10 }; \
	clear##S(c); \
	vDSP_vindex##S(source, indices, 1, c, 1, 4); \
	expect##S("vindex" #S " of odd indices", c, 1, read, 4); \
	clear##S(c); \
	vDSP_vcmprs##S(source, 1, &x, 1, c, 1, 1); \
	check("vcmprs" #S " of a NaN gate", c[0], 10); \
\
	clear##S(e); \
	clear##S(c); \
	vDSP_vtmerg##S(far, 1, &two, 1, c, 1, 1); \
	check("vtmerg" #S " of one element", c[0], 8); \
	for (int i = 0; i < 5; i++) \
		e[i] = 0; \
	vDSP_vtmerg##S(far, 1, e, 1, c, 1, 5); \
	expect##S("vtmerg" #S, c, 1, merged, 5); \
}
#endif

DEFINE_HELPERS(float, )
DEFINE_HELPERS(double, D)
DEFINE_MATH_TESTS(float, )
DEFINE_MATH_TESTS(double, D)
DEFINE_VECTOR_TESTS(float, )
DEFINE_VECTOR_TESTS(double, D)
DEFINE_PAGE_EXAMPLES(float, )
DEFINE_PAGE_EXAMPLES(double, D)
#ifdef DARLING
DEFINE_MATH_CHOICES(float, , 0x1p100f)
DEFINE_MATH_CHOICES(double, D, 0x1p600)
DEFINE_VECTOR_CHOICES(float, )
DEFINE_VECTOR_CHOICES(double, D)
#endif

int main(void)
{
	integrals();
	integralsD();
	polynomials();
	polynomialsD();
	coordinates();
	coordinatesD();
	sorts();
	sortsD();
	arithmetic();
	arithmeticD();
	moves();
	movesD();
	page_examples();
	page_examplesD();
#ifdef DARLING
	math_choices();
	math_choicesD();
	vector_choices();
	vector_choicesD();
#endif
	printf("accelerate_vdsp_integrate_sort: %s\n", failures ? "FAIL" : "OK");
	return failures != 0;
}
