// CFLAGS: -DDARLING=1 -framework Accelerate
// CBLAS dot, sdsdot, dsdot, axpy, copy, swap and scal, under the plain and the
// $NEWLAPACK names, against a naive reference. Inputs are small integers.
#include <Accelerate/Accelerate.h>
#include <dlfcn.h>
#include <math.h>
#include <stdio.h>
#include <string.h>

#define LEN 32

static int failures;

static void check(int ok, const char* what, const char* suffix)
{
	if (!ok && failures++ < 20)
		printf("FAIL %s%s\n", what, suffix);
}
#define CHECK(c, what) check((c), (what), suffix)

static void* load(const char* name, const char* suffix)
{
	char buf[64];
	snprintf(buf, sizeof(buf), "%s%s", name, suffix);
	void* fn = dlsym(RTLD_DEFAULT, buf);
	check(fn != NULL, name, suffix);
	return fn;
}

/* Storage index of logical element i. */
static int at(int i, int n, int inc)
{
	return inc > 0 ? i * inc : (n - 1 - i) * -inc;
}

#define DEFINE_TEST(T, P) \
static void P##run(const char* suffix) \
{ \
	T (*dot)(int, const T*, int, const T*, int) = load("cblas_" #P "dot", suffix); \
	void (*axpy)(int, T, const T*, int, T*, int) = load("cblas_" #P "axpy", suffix); \
	void (*copy)(int, const T*, int, T*, int) = load("cblas_" #P "copy", suffix); \
	void (*swap)(int, T*, int, T*, int) = load("cblas_" #P "swap", suffix); \
	void (*scal)(int, T, T*, int) = load("cblas_" #P "scal", suffix); \
	static const int sizes[] = { -1, 0, 1, 7 }, incs[] = { -3, -1, 1, 2 }; \
	if (!dot || !axpy || !copy || !swap || !scal) \
		return; \
	for (int s = 0; s < 4; s++) \
	for (int ix = 0; ix < 4; ix++) \
	for (int iy = 0; iy < 4; iy++) \
	{ \
		int n = sizes[s], incx = incs[ix], incy = incs[iy]; \
		T x[LEN], y[LEN], a[LEN], b[LEN], wx[LEN], wy[LEN], sum = 0; \
		for (int i = 0; i < LEN; i++) \
		{ \
			x[i] = (T)(i % 7 - 3); \
			y[i] = (T)(i % 5 - 1); \
		} \
		for (int i = 0; i < n; i++) \
			sum += x[at(i, n, incx)] * y[at(i, n, incy)]; \
		CHECK(dot(n, x, incx, y, incy) == sum, #P "dot"); \
\
		memcpy(a, x, sizeof(x)); memcpy(b, y, sizeof(y)); memcpy(wy, y, sizeof(y)); \
		for (int i = 0; i < n; i++) \
			wy[at(i, n, incy)] += 2 * x[at(i, n, incx)]; \
		axpy(n, 2, a, incx, b, incy); \
		CHECK(memcmp(b, wy, sizeof(b)) == 0, #P "axpy"); \
		memcpy(b, y, sizeof(y)); \
		axpy(n, 0, a, incx, b, incy); \
		CHECK(memcmp(b, y, sizeof(b)) == 0, #P "axpy alpha 0"); \
\
		memcpy(wy, y, sizeof(y)); \
		for (int i = 0; i < n; i++) \
			wy[at(i, n, incy)] = x[at(i, n, incx)]; \
		copy(n, a, incx, b, incy); \
		CHECK(memcmp(b, wy, sizeof(b)) == 0, #P "copy"); \
\
		memcpy(a, x, sizeof(x)); memcpy(b, y, sizeof(y)); \
		memcpy(wx, x, sizeof(x)); memcpy(wy, y, sizeof(y)); \
		for (int i = 0; i < n; i++) \
		{ \
			wx[at(i, n, incx)] = y[at(i, n, incy)]; \
			wy[at(i, n, incy)] = x[at(i, n, incx)]; \
		} \
		swap(n, a, incx, b, incy); \
		CHECK(memcmp(a, wx, sizeof(a)) == 0 && memcmp(b, wy, sizeof(b)) == 0, #P "swap"); \
\
		/* scal ignores non-positive increments. */ \
		memcpy(a, x, sizeof(x)); memcpy(wx, x, sizeof(x)); \
		if (incx > 0) \
			for (int i = 0; i < n; i++) \
				wx[i * incx] *= -3; \
		scal(n, -3, a, incx); \
		CHECK(memcmp(a, wx, sizeof(a)) == 0, #P "scal"); \
	} \
	T special[3] = { NAN, INFINITY, 1 }, ones[3] = { 1, 1, 1 }; \
	CHECK(isnan(dot(3, special, 1, ones, 1)), #P "dot NaN"); \
	CHECK(isinf(dot(2, special + 1, 1, ones, 1)), #P "dot infinity"); \
}

DEFINE_TEST(float, s)
DEFINE_TEST(double, d)

static void mixed(const char* suffix)
{
	double (*dsdot)(int, const float*, int, const float*, int) = load("cblas_dsdot", suffix);
	float (*sdsdot)(int, float, const float*, int, const float*, int) =
		load("cblas_sdsdot", suffix);
	/* 1e8 + 1 - 1e8 is 0 if summed in single precision. */
	const float x[] = { 1e8f, 1, -1e8f }, y[] = { 1, 1, 1 };

	if (!dsdot || !sdsdot)
		return;
	CHECK(dsdot(3, x, 1, y, 1) == 1, "dsdot");
	CHECK(sdsdot(3, 2, x, -1, y, 1) == 3, "sdsdot");
	CHECK(sdsdot(0, 2, x, 1, y, 1) == 2, "sdsdot empty");
}

int main(void)
{
	static const char* const suffixes[] = { "", "$NEWLAPACK" };
	for (int i = 0; i < 2; i++)
	{
		srun(suffixes[i]);
		drun(suffixes[i]);
		mixed(suffixes[i]);
	}

	/* Through the headers, so the linker needs the names too. */
	const float x[] = { 1, 2, 3 }, y[] = { 4, 5, 6 };
	const char* suffix = "";
	CHECK(cblas_sdot(3, x, 1, y, 1) == 32, "cblas_sdot fixed");
	CHECK(cblas_sdot(3, x, -1, y, 1) == 28, "cblas_sdot fixed reversed");

#ifdef DARLING
	/* A zero increment repeats one element; not checked on a Mac. */
	CHECK(cblas_sdot(3, x, 0, y, 1) == 15, "cblas_sdot zero increment");

	/* Scaling by zero multiplies, as the reference does: NaN stays. */
	float v[3] = { NAN, INFINITY, 1 };
	cblas_sscal(3, 0, v, 1);
	CHECK(isnan(v[0]) && isnan(v[1]) && v[2] == 0, "cblas_sscal by 0");
#endif

	printf("accelerate_blas_level1: %s\n", failures ? "FAIL" : "OK");
	return failures != 0;
}
