// CFLAGS: -framework Accelerate -DDARLING=1
// vDSP's magnitude extrema and means, sums and sums of squares, normalization and zero crossings. The values
// are small integers and every result is exact, except in the examples of the vDSP_normalize pages.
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

#ifdef DARLING
static void check_nan(const char *what, double got)
{
	if (!isnan(got)) {
		printf("FAIL %s: got %g, want NaN\n", what, got);
		failures++;
	}
}
#endif

// The calls below also check the declared prototypes.
#define DEFINE_TESTS(T, S) \
static void magnitudes##S(void) \
{ \
	static const T values[6] = { -3, 2, 6, -1, -8, 4 }; \
	T a[12], c; \
	vDSP_Length at; \
\
	/* the values at a stride of 2; the gaps hold a larger and a smaller magnitude than any of them */ \
	for (int i = 0; i < 12; i++) \
		a[i] = i % 2 ? (i % 4 == 1 ? 100 : 0) : values[i / 2]; \
\
	c = -99; at = 99; \
	vDSP_maxmgvi##S(values, 1, &c, &at, 6); \
	check("maxmgvi" #S, c, 8); \
	check("maxmgvi" #S " index", at, 4); \
	c = -99; at = 99; \
	vDSP_minmgvi##S(values, 1, &c, &at, 6); \
	check("minmgvi" #S, c, 1); \
	check("minmgvi" #S " index", at, 3); \
	c = -99; \
	vDSP_maxmgv##S(a, 2, &c, 6); \
	check("maxmgv" #S, c, 8); \
	vDSP_maxmgv##S(a, 2, &c, 1); \
	check("maxmgv" #S " of one element", c, 3); \
	vDSP_maxmgv##S(a, 2, &c, 0); \
	check("maxmgv" #S " of length 0", c, 0); \
	c = -99; \
	vDSP_minmgv##S(a, 2, &c, 6); \
	check("minmgv" #S, c, 1); \
	c = -99; \
	vDSP_meamgv##S(a, 2, &c, 6); \
	check("meamgv" #S, c, 4); \
	vDSP_maxmgvi##S(a, 2, &c, &at, 6); \
	check("strided maxmgvi" #S, c, 8); \
	vDSP_minmgvi##S(a, 2, &c, &at, 6); \
	check("strided minmgvi" #S, c, 1); \
\
	vDSP_maxmgvi##S(a, 2, &c, &at, 1); \
	check("maxmgvi" #S " of one element", c, 3); \
	check("maxmgvi" #S " index of one element", at, 0); \
	vDSP_minmgv##S(a, 2, &c, 1); \
	check("minmgv" #S " of one element", c, 3); \
	vDSP_minmgvi##S(a, 2, &c, &at, 1); \
	check("minmgvi" #S " of one element", c, 3); \
	check("minmgvi" #S " index of one element", at, 0); \
	vDSP_meamgv##S(a, 2, &c, 1); \
	check("meamgv" #S " of one element", c, 3); \
\
	at = 99; \
	vDSP_maxmgvi##S(a, 2, &c, &at, 0); \
	check("maxmgvi" #S " of length 0", c, 0); \
	check("maxmgvi" #S " index of length 0", at, 0); \
	vDSP_minmgv##S(a, 2, &c, 0); \
	check("minmgv" #S " of length 0", c, INFINITY); \
	c = -99; at = 99; \
	vDSP_minmgvi##S(a, 2, &c, &at, 0); \
	check("minmgvi" #S " of length 0", c, INFINITY); \
	check("minmgvi" #S " index of length 0", at, 0); \
} \
\
static void sums##S(void) \
{ \
	static const T a[10] = { -3, 100, 2, 100, 6, 100, -1, 100, -8, 100 }; \
	T sum = -99, squares = -99; \
\
	vDSP_sve_svesq##S(a, 2, &sum, &squares, 5); \
	check("sve_svesq" #S " sum", sum, -4); \
	check("sve_svesq" #S " squares", squares, 114); \
	squares = -99; \
	vDSP_svesq##S(a, 2, &squares, 5); \
	check("svesq" #S, squares, 114); \
	vDSP_svesq##S(a, 2, &squares, 1); \
	check("svesq" #S " of one element", squares, 9); \
	vDSP_svesq##S(a, 2, &squares, 0); \
	check("svesq" #S " of length 0", squares, 0); \
	vDSP_sve_svesq##S(a, 2, &sum, &squares, 1); \
	check("sve_svesq" #S " sum of one element", sum, -3); \
	check("sve_svesq" #S " square of one element", squares, 9); \
	vDSP_sve_svesq##S(a, 2, &sum, &squares, 0); \
	check("sve_svesq" #S " sum of length 0", sum, 0); \
	check("sve_svesq" #S " squares of length 0", squares, 0); \
} \
\
static void normalization##S(void) \
{ \
	/* mean 1 and, dividing by 4, a standard deviation of 2 */ \
	static const T a[8] = { -1, 100, 3, 100, -1, 100, 3, 100 }; \
	T c[12], mean = -99, deviation = -99; \
\
	for (int i = 0; i < 12; i++) \
		c[i] = -99; \
	vDSP_normalize##S(a, 2, c, 3, &mean, &deviation, 4); \
	check("normalize" #S " mean", mean, 1); \
	check("normalize" #S " deviation", deviation, 2); \
	for (int i = 0; i < 12; i++) \
		check("normalize" #S, c[i], i % 3 ? -99 : (i / 3 % 2 ? 1 : -1)); \
\
	mean = deviation = -99; \
	vDSP_normalize##S(a, 2, NULL, 3, &mean, &deviation, 4); \
	check("normalize" #S " mean without output", mean, 1); \
	check("normalize" #S " deviation without output", deviation, 2); \
\
	vDSP_normalize##S(a, 2, NULL, 1, &mean, &deviation, 1); \
	check("normalize" #S " mean of one element", mean, -1); \
	check("normalize" #S " deviation of one element", deviation, 0); \
} \
\
static void crossings##S(void) \
{ \
	/* the sign bit changes at 1, 3, 4, 5 and 7 */ \
	static const T values[8] = { 1, -1, -2, 3, -0.0, 0.0, 5, -4 }; \
	static const struct { vDSP_Length limit, index, count; } rows[4] = { \
		{ 1, 1, 1 }, { 3, 4, 3 }, { 5, 7, 5 }, { 6, 0, 5 } \
	}; \
	T a[16]; \
	vDSP_Length index, count; \
\
	for (int i = 0; i < 16; i++) \
		a[i] = i % 2 ? -7 : values[i / 2]; \
	for (int i = 0; i < 4; i++) { \
		index = count = 99; \
		vDSP_nzcros##S(values, 1, rows[i].limit, &index, &count, 8); \
		check("nzcros" #S " index", index, rows[i].index); \
		check("nzcros" #S " count", count, rows[i].count); \
		index = count = 99; \
		vDSP_nzcros##S(a, 2, rows[i].limit, &index, &count, 8); \
		check("strided nzcros" #S " index", index, 2 * rows[i].index); \
		check("strided nzcros" #S " count", count, rows[i].count); \
	} \
	for (vDSP_Length n = 0; n < 2; n++) { \
		index = count = 99; \
		vDSP_nzcros##S(values, 1, 1, &index, &count, n); \
		check("short nzcros" #S " index", index, 0); \
		check("short nzcros" #S " count", count, 0); \
	} \
}

DEFINE_TESTS(float, )
DEFINE_TESTS(double, D)

// What macOS printed for the examples on the two pages.
static void example(void)
{
	static const float a[5] = { 1, 2, 3, 4, 5 };
	static const float want[5] = { -1.4142134f, -0.7071067f, 5.9604645e-08f, 0.7071068f, 1.4142137f };
	float c[5], mean, deviation;

	vDSP_normalize(a, 1, c, 1, &mean, &deviation, 5);
	check("example normalize mean", mean, 3);
	check("example normalize deviation", deviation, 1.4142135f);
	for (int i = 0; i < 5; i++)
		check("example normalize", c[i], want[i]);
}

static void exampleD(void)
{
	static const double a[5] = { 1, 2, 3, 4, 5 };
	static const double want[5] = { -1.414213562373095, -0.7071067811865475, 0.0, 0.7071067811865475, 1.414213562373095 };
	double c[5], mean, deviation;

	vDSP_normalizeD(a, 1, c, 1, &mean, &deviation, 5);
	check("example normalizeD mean", mean, 3);
	check("example normalizeD deviation", deviation, 1.4142135623730951);
	for (int i = 0; i < 5; i++)
		check("example normalizeD", c[i], want[i]);
}

#ifdef DARLING
// Only our choices: the index as an offset, ties, NaN, length 0 of the mean, a deviation of 0 and in place.
#define DEFINE_OURS(T, S) \
static void ours##S(void) \
{ \
	static const T values[6] = { -3, 2, 8, -2, -8, 4 }; \
	static const T nans[3] = { NAN, -5, 2 }; \
	static const T flat[3] = { 4, 4, 4 }; \
	T a[12], c[3], mean, deviation; \
	vDSP_Length at, count; \
\
	for (int i = 0; i < 12; i++) \
		a[i] = i % 2 ? 1 : values[i / 2]; \
	vDSP_maxmgvi##S(a, 2, c, &at, 6); \
	check("maxmgvi" #S " offset of the first maximum", at, 4); \
	vDSP_minmgvi##S(a, 2, c, &at, 6); \
	check("minmgvi" #S " offset of the first minimum", at, 2); \
\
	vDSP_maxmgvi##S(nans, 1, c, &at, 3); \
	check("maxmgvi" #S " past a NaN", c[0], 5); \
	check("maxmgvi" #S " index past a NaN", at, 1); \
	vDSP_maxmgv##S(nans, 1, c, 3); \
	check("maxmgv" #S " past a NaN", c[0], 5); \
	vDSP_maxmgv##S(nans, 1, c, 1); \
	check("maxmgv" #S " of a NaN", c[0], -INFINITY); \
	vDSP_minmgv##S(nans, 1, c, 3); \
	check("minmgv" #S " past a NaN", c[0], 2); \
\
	vDSP_meamgv##S(a, 2, c, 0); \
	check_nan("meamgv" #S " of length 0", c[0]); \
\
	vDSP_normalize##S(flat, 1, c, 1, &mean, &deviation, 3); \
	check("normalize" #S " deviation of equal values", deviation, 0); \
	check_nan("normalize" #S " of equal values", c[2]); \
	vDSP_normalize##S(flat, 1, c, 1, &mean, &deviation, 0); \
	check_nan("normalize" #S " mean of length 0", mean); \
	check_nan("normalize" #S " deviation of length 0", deviation); \
\
	T same[4] = { -1, 3, -1, 3 }; \
	vDSP_normalize##S(same, 1, same, 1, &mean, &deviation, 4); \
	for (int i = 0; i < 4; i++) \
		check("normalize" #S " in place", same[i], i % 2 ? 1 : -1); \
\
	vDSP_nzcros##S(values, 1, 0, &at, &count, 6); \
	check("nzcros" #S " index with limit 0", at, 0); \
	check("nzcros" #S " count with limit 0", count, 3); \
}

DEFINE_OURS(float, )
DEFINE_OURS(double, D)
#endif

int main(void)
{
	magnitudes();
	magnitudesD();
	sums();
	sumsD();
	normalization();
	normalizationD();
	example();
	exampleD();
	crossings();
	crossingsD();
#ifdef DARLING
	ours();
	oursD();
#endif
	printf("accelerate_vdsp_statistics: %s\n", failures ? "FAIL" : "OK");
	return failures != 0;
}
