// CFLAGS: -framework Accelerate
// cblas_dgemv, sger and dger against a naive reference, under the plain and
// $NEWLAPACK names. Small integer inputs; strides 2 and -3, lda with padding.
#include <Accelerate/Accelerate.h>
#include <dlfcn.h>
#include <math.h>
#include <stdio.h>
#include <string.h>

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

#define DEFINE_GER(T, P) \
static void P##ger_test(const char* suffix) \
{ \
	void (*ger)(enum CBLAS_ORDER, int, int, T, const T*, int, const T*, int, T*, int) = \
		load("cblas_" #P "ger", suffix); \
	const T x[] = { 1, 9, 2 }, y[] = { 5, 9, 9, 4, 9, 9, 3 }; /* (1 2), (3 4 5) */ \
	for (int order = CblasRowMajor; ger && order <= CblasColMajor; order++) \
	{ \
		T a[12], want[12]; \
		const int lda = order == CblasRowMajor ? 4 : 3; \
		for (int i = 0; i < 12; i++) \
			a[i] = want[i] = (T)i; \
		for (int i = 0; i < 2; i++) \
			for (int j = 0; j < 3; j++) \
				want[order == CblasRowMajor ? i * lda + j : i + j * lda] += 2 * (i + 1) * (j + 3); \
		ger(order, 2, 3, 2, x, 2, y, -3, a, lda); \
		check(memcmp(a, want, sizeof(a)) == 0, #P "ger", suffix); \
		ger(order, 2, 3, 0, x, 2, y, -3, a, lda); \
		ger(order, 0, 3, 2, x, 2, y, -3, a, lda); \
		check(memcmp(a, want, sizeof(a)) == 0, #P "ger quick return", suffix); \
	} \
}

DEFINE_GER(float, s)
DEFINE_GER(double, d)

static void gemv(const char* suffix)
{
	void (*fn)(enum CBLAS_ORDER, enum CBLAS_TRANSPOSE, int, int, double, const double*, int, const double*, int, double,
		double*, int) = load("cblas_dgemv", suffix);
	if (!fn)
		return;
	for (int order = CblasRowMajor; order <= CblasColMajor; order++)
	for (int trans = CblasNoTrans; trans <= CblasConjTrans; trans++)
	for (int beta = 0; beta <= 2; beta++)
	{
		/* A is 2 x 3: (1 2 3; 4 5 6). */
		double a[12], x[9], y[9], want[9];
		const int lda = order == CblasRowMajor ? 4 : 3;
		const int lenx = trans == CblasNoTrans ? 3 : 2, leny = 5 - lenx;
		for (int i = 0; i < 12; i++)
			a[i] = NAN;
		for (int i = 0; i < 2; i++)
			for (int j = 0; j < 3; j++)
				a[order == CblasRowMajor ? i * lda + j : i + j * lda] = 3 * i + j + 1;
		for (int i = 0; i < 9; i++)
		{
			x[i] = i + 1;
			y[i] = want[i] = beta == 0 ? NAN : i - 4;
		}
		for (int i = 0; i < leny; i++)
		{
			double sum = 0;
			for (int j = 0; j < lenx; j++)
				sum += (trans == CblasNoTrans ? 3 * i + j + 1 : 3 * j + i + 1) * x[j * 2];
			double* w = &want[(leny - 1 - i) * 3];
			*w = 2 * sum + (beta == 0 ? 0 : beta * *w);
		}
		fn(order, trans, 2, 3, 2, a, lda, x, 2, beta, y, -3);
		for (int i = 0; i < 9; i++)
			check(y[i] == want[i] || (isnan(y[i]) && isnan(want[i])), "dgemv", suffix);
	}
}

int main(void)
{
	static const char* const suffixes[] = { "", "$NEWLAPACK" };
	for (int i = 0; i < 2; i++)
	{
		sger_test(suffixes[i]);
		dger_test(suffixes[i]);
		gemv(suffixes[i]);
	}
	printf("accelerate_blas_gemv: %s\n", failures ? "FAIL" : "OK");
	return failures != 0;
}
