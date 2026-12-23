// CFLAGS: -framework Accelerate
// cblas_dsyrk, ssymm and dsymm, fixed values, plain and $NEWLAPACK names.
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

static void* load(const char* name, const char* suffix)
{
	char buf[64];
	snprintf(buf, sizeof(buf), "%s%s", name, suffix);
	void* fn = dlsym(RTLD_DEFAULT, buf);
	check(fn != NULL, name, suffix);
	return fn;
}

/* Element (i, j) of a matrix with leading dimension 3. */
#define AT(order, i, j) ((order) == CblasRowMajor ? (i) * 3 + (j) : (i) + (j) * 3)

#define DEFINE_SYMM(T, P) \
static void P##symm_test(const char* suffix) \
{ \
	void (*fn)(enum CBLAS_ORDER, enum CBLAS_SIDE, enum CBLAS_UPLO, int, int, T, const T*, int, const T*, int, T, T*, int) = \
		load("cblas_" #P "symm", suffix); \
	for (int order = CblasRowMajor; fn && order <= CblasColMajor; order++) \
	for (int side = CblasLeft; side <= CblasRight; side++) \
	for (int uplo = CblasUpper; uplo <= CblasLower; uplo++) \
	{ \
		/* A = (1 2; 2 3) with only one triangle stored; B = (1 2; 3 4). */ \
		T a[9], b[9], c[9]; \
		for (int i = 0; i < 9; i++) \
			a[i] = b[i] = c[i] = NAN; \
		a[AT(order, 0, 0)] = 1; \
		a[AT(order, 1, 1)] = 3; \
		a[uplo == CblasUpper ? AT(order, 0, 1) : AT(order, 1, 0)] = 2; \
		for (int i = 0; i < 4; i++) \
			b[AT(order, i / 2, i % 2)] = i + 1; \
		fn(order, side, uplo, 2, 2, 2, a, 3, b, 3, 0, c, 3); \
		/* 2AB = (14 20; 22 32), 2BA = (10 16; 22 36). */ \
		const T want[2][4] = { { 14, 20, 22, 32 }, { 10, 16, 22, 36 } }; \
		for (int i = 0; i < 4; i++) \
			check(c[AT(order, i / 2, i % 2)] == want[side - CblasLeft][i], #P "symm", suffix); \
		check(isnan(c[8]), #P "symm padding", suffix); \
	} \
}

DEFINE_SYMM(float, s)
DEFINE_SYMM(double, d)

static void syrk(const char* suffix)
{
	void (*fn)(enum CBLAS_ORDER, enum CBLAS_UPLO, enum CBLAS_TRANSPOSE, int, int, double, const double*, int, double, double*, int) =
		load("cblas_dsyrk", suffix);
	for (int order = CblasRowMajor; fn && order <= CblasColMajor; order++)
	for (int uplo = CblasUpper; uplo <= CblasLower; uplo++)
	for (int trans = CblasNoTrans; trans <= CblasConjTrans; trans++)
	{
		/* op(A) = (1 2; 3 4), so op(A) op(A)' = (5 11; 11 25). */
		double a[9], c[9];
		for (int i = 0; i < 9; i++)
			a[i] = c[i] = NAN;
		for (int i = 0; i < 4; i++)
			a[trans == CblasNoTrans ? AT(order, i / 2, i % 2) : AT(order, i % 2, i / 2)] = i + 1;
		fn(order, uplo, trans, 2, 2, 2, a, 3, 0, c, 3);
		check(c[AT(order, 0, 0)] == 10 && c[AT(order, 1, 1)] == 50, "dsyrk diagonal", suffix);
		check(c[AT(order, uplo != CblasUpper, uplo == CblasUpper)] == 22, "dsyrk", suffix);
		check(isnan(c[AT(order, uplo == CblasUpper, uplo != CblasUpper)]), "dsyrk other", suffix);
	}
}

int main(void)
{
	static const char* const suffixes[] = { "", "$NEWLAPACK" };
	for (int i = 0; i < 2; i++)
	{
		ssymm_test(suffixes[i]);
		dsymm_test(suffixes[i]);
		syrk(suffixes[i]);
	}
	printf("accelerate_blas_symm: %s\n", failures ? "FAIL" : "OK");
	return failures != 0;
}
