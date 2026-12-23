// CFLAGS: -DDARLING=1 -framework Accelerate
// CBLAS nrm2, asum, i?amax, rot and rotg under the plain and $NEWLAPACK names.
#include <Accelerate/Accelerate.h>
#include <dlfcn.h>
#include <math.h>
#include <stdio.h>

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

static int near(double got, double want)
{
	return fabs(got - want) <= 1e-5 * fabs(want);
}

/* big and small are values whose squares leave the type's range. */
#define DEFINE_TEST(T, P, big, small) \
static void P##run(const char* suffix) \
{ \
	T (*nrm2)(int, const T*, int) = load("cblas_" #P "nrm2", suffix); \
	T (*asum)(int, const T*, int) = load("cblas_" #P "asum", suffix); \
	int (*iamax)(int, const T*, int) = load("cblas_i" #P "amax", suffix); \
	void (*rot)(int, T*, int, T*, int, T, T) = load("cblas_" #P "rot", suffix); \
	void (*rotg)(T*, T*, T*, T*) = load("cblas_" #P "rotg", suffix); \
	if (!nrm2 || !asum || !iamax || !rot || !rotg) \
		return; \
\
	const T v[] = { 3, 99, -4, 99 }, m[] = { 1, -5, 5, 2 }, zero[] = { 0, 0 }; \
	CHECK(near(nrm2(2, v, 2), 5), #P "nrm2"); \
	CHECK(asum(2, v, 2) == 7, #P "asum"); \
	CHECK(iamax(4, m, 1) == 1, #P "amax first of equals"); \
	CHECK(iamax(2, v, 2) == 1, #P "amax stride"); \
	CHECK(nrm2(0, v, 1) == 0 && asum(0, v, 1) == 0 && iamax(0, v, 1) == 0, #P "empty"); \
	CHECK(nrm2(2, zero, 1) == 0, #P "nrm2 zero"); \
	const T large[] = { 3 * (T)(big), 4 * (T)(big) }, tiny[] = { 3 * (T)(small), 4 * (T)(small) }; \
	CHECK(near(nrm2(2, large, 1), 5 * (T)(big)), #P "nrm2 overflow"); \
	CHECK(near(nrm2(2, tiny, 1), 5 * (T)(small)), #P "nrm2 underflow"); \
	const T inf[] = { INFINITY, 1 }, nan[] = { INFINITY, NAN }; \
	CHECK(isinf(nrm2(2, inf, 1)), #P "nrm2 infinity"); \
	CHECK(isnan(nrm2(2, nan, 1)) && isnan(asum(2, nan, 1)), #P "NaN"); \
\
	/* x' = c x + s y, y' = c y - s x, with y walked backwards. */ \
	T x[] = { 1, 99, 2 }, y[] = { 3, 4 }; \
	rot(2, x, 2, y, -1, 2, 3); \
	CHECK(x[0] == 14 && x[1] == 99 && x[2] == 13 && y[1] == 5 && y[0] == 0, #P "rot"); \
\
	/* { a, b, r, z, c, s } */ \
	static const double g[][6] = { \
		{ 3, 4, 5, 5.0 / 3, 0.6, 0.8 }, { 4, 3, 5, 0.6, 0.8, 0.6 }, \
		{ -4, 3, -5, -0.6, 0.8, -0.6 }, { 0, 2, 2, 1, 0, 1 }, \
		{ 2, 0, 2, 0, 1, 0 }, { 0, 0, 0, 0, 1, 0 } }; \
	for (int i = 0; i < 6; i++) \
	{ \
		T a = (T)g[i][0], b = (T)g[i][1], c = -9, s = -9; \
		rotg(&a, &b, &c, &s); \
		CHECK(near(a, g[i][2]) && near(b, g[i][3]) && near(c, g[i][4]) && near(s, g[i][5]), \
			#P "rotg"); \
	} \
	T a = 3 * (T)(big), b = 4 * (T)(big), c, s; \
	rotg(&a, &b, &c, &s); \
	CHECK(near(a, 5 * (T)(big)) && near(c, 0.6) && near(s, 0.8), #P "rotg overflow"); \
}

DEFINE_TEST(float, s, 1e30, 1e-30)
DEFINE_TEST(double, d, 1e200, 1e-200)

int main(void)
{
	static const char* const suffixes[] = { "", "$NEWLAPACK" };
	for (int i = 0; i < 2; i++)
	{
		srun(suffixes[i]);
		drun(suffixes[i]);
	}

	/* Through the headers, so the linker needs the names too. */
	const char* suffix = "";
	const double v[] = { 3, -4 };
	CHECK(near(cblas_dnrm2(2, v, 1), 5), "cblas_dnrm2 fixed");
	CHECK(cblas_idamax(2, v, 1) == 1, "cblas_idamax fixed");

#ifdef DARLING
	/* Non-positive increments; not checked on a Mac. */
	CHECK(cblas_dnrm2(2, v, -1) == 0 && cblas_dasum(2, v, 0) == 0, "increment <= 0");
#endif

	printf("accelerate_blas_norms: %s\n", failures ? "FAIL" : "OK");
	return failures != 0;
}
