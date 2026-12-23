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

DEFINE_HELPERS(float, )
DEFINE_HELPERS(double, D)
DEFINE_MATH_TESTS(float, )
DEFINE_MATH_TESTS(double, D)
#ifdef DARLING
DEFINE_MATH_CHOICES(float, , 0x1p100f)
DEFINE_MATH_CHOICES(double, D, 0x1p600)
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
#ifdef DARLING
	math_choices();
	math_choicesD();
#endif
	printf("accelerate_vdsp_integrate_sort: %s\n", failures ? "FAIL" : "OK");
	return failures != 0;
}
