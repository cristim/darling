// CFLAGS: -DDARLING=1 -framework Accelerate
// cblas_sgemm/dgemm, their $NEWLAPACK names and sgemm_/dgemm_ against a naive
// reference. All inputs are small integers, so results are exact.
#include <Accelerate/Accelerate.h>
#include <dlfcn.h>
#include <math.h>
#include <stdio.h>
#include <string.h>

#define N_BUF 256

static int failures;

static void check(int ok, const char* what, int line)
{
	if (!ok && failures++ < 20)
		printf("FAIL %s (line %d)\n", what, line);
}
#define CHECK(c, what) check((c), (what), __LINE__)

/* Index of element (r, c) of the matrix as stored. */
static int at(int order, int ld, int r, int c)
{
	return order == CblasColMajor ? r + c * ld : r * ld + c;
}

#define DEFINE_GEMM_TEST(T, P, GEMM) \
typedef void (*P##gemm_t)(enum CBLAS_ORDER, enum CBLAS_TRANSPOSE, enum CBLAS_TRANSPOSE, \
	int, int, int, T, const T*, int, const T*, int, T, T*, int); \
\
/* Stores an r x c matrix, its transpose if asked; returns ld. */ \
static int P##fill(T* x, int order, int trans, int r, int c, int seed) \
{ \
	int sr = trans ? c : r, sc = trans ? r : c; \
	int ld = (order == CblasColMajor ? sr : sc) + 3; \
	for (int i = 0; i < N_BUF; i++) \
		x[i] = NAN; \
	for (int i = 0; i < r; i++) \
		for (int j = 0; j < c; j++) \
			x[at(order, ld, trans ? j : i, trans ? i : j)] = (T)((i * 5 + j * 3 + seed) % 7 - 3); \
	return ld; \
} \
\
static void P##run(P##gemm_t fn, const char* name) \
{ \
	static const int sizes[][3] = { { 0, 2, 2 }, { 2, 0, 2 }, { 3, 2, 0 }, { 1, 1, 1 }, \
		{ 2, 3, 4 }, { 5, 4, 3 }, { 7, 7, 7 } }; \
	static const T scales[] = { 0, 1, 2, (T)-0.5 }; \
	static const int trans[] = { CblasNoTrans, CblasTrans, CblasConjTrans }; \
	for (int order = CblasRowMajor; order <= CblasColMajor; order++) \
	for (int ta = 0; ta < 3; ta++) \
	for (int tb = 0; tb < 3; tb++) \
	for (int s = 0; s < 7; s++) \
	for (int al = 0; al < 4; al++) \
	for (int be = 0; be < 4; be++) \
	{ \
		int m = sizes[s][0], n = sizes[s][1], k = sizes[s][2]; \
		T alpha = scales[al], beta = scales[be]; \
		T a[N_BUF], b[N_BUF], c[N_BUF], want[N_BUF]; \
		int lda = P##fill(a, order, ta != 0, m, k, 1); \
		int ldb = P##fill(b, order, tb != 0, k, n, 2); \
		int ldc = P##fill(c, order, 0, m, n, 4); \
		if (alpha == 0) /* A and B must not be read */ \
			for (int i = 0; i < N_BUF; i++) \
				a[i] = b[i] = NAN; \
		if (beta == 0) /* C is overwritten, not multiplied */ \
			for (int i = 0; i < m; i++) \
				for (int j = 0; j < n; j++) \
					c[at(order, ldc, i, j)] = NAN; \
		memcpy(want, c, sizeof(c)); \
		for (int i = 0; i < m; i++) \
			for (int j = 0; j < n; j++) \
			{ \
				T sum = 0; \
				if (alpha != 0) \
					for (int p = 0; p < k; p++) \
						sum += a[at(order, lda, ta ? p : i, ta ? i : p)] \
							* b[at(order, ldb, tb ? j : p, tb ? p : j)]; \
				T* w = &want[at(order, ldc, i, j)]; \
				*w = alpha * sum + (beta == 0 ? 0 : beta * *w); \
			} \
		fn((enum CBLAS_ORDER)order, (enum CBLAS_TRANSPOSE)trans[ta], \
			(enum CBLAS_TRANSPOSE)trans[tb], m, n, k, alpha, a, lda, b, ldb, beta, c, ldc); \
		for (int i = 0; i < N_BUF; i++) \
			CHECK((c[i] == want[i] || (isnan(c[i]) && isnan(want[i]))), name); \
	} \
} \
\
static void P##fixed(void) \
{ \
	const T a[] = { 1, 2, 3, 4 }, b[] = { 5, 6, 7, 8 }; \
	T c[4] = { NAN, NAN, NAN, NAN }; \
	GEMM(CblasRowMajor, CblasNoTrans, CblasNoTrans, 2, 2, 2, 1, a, 2, b, 2, 0, c, 2); \
	CHECK((c[0] == 19 && c[1] == 22 && c[2] == 43 && c[3] == 50), #P " fixed"); \
	/* NaN in row 0 of A and infinity in row 1 reach their rows of C. */ \
	const T s[] = { NAN, 1, INFINITY, 1 }; \
	GEMM(CblasRowMajor, CblasNoTrans, CblasNoTrans, 2, 2, 2, 1, s, 2, b, 2, 0, c, 2); \
	CHECK((isnan(c[0]) && isnan(c[1]) && isinf(c[2]) && isinf(c[3])), #P " special"); \
}

DEFINE_GEMM_TEST(float, s, cblas_sgemm)
DEFINE_GEMM_TEST(double, d, cblas_dgemm)

typedef void (*sf77_t)(const char*, const char*, const int*, const int*, const int*,
	const float*, const float*, const int*, const float*, const int*, const float*, float*,
	const int*);
typedef void (*df77_t)(const char*, const char*, const int*, const int*, const int*,
	const double*, const double*, const int*, const double*, const int*, const double*,
	double*, const int*);

int main(void)
{
	sgemm_t snew = (sgemm_t)dlsym(RTLD_DEFAULT, "cblas_sgemm$NEWLAPACK");
	dgemm_t dnew = (dgemm_t)dlsym(RTLD_DEFAULT, "cblas_dgemm$NEWLAPACK");

	srun(cblas_sgemm, "cblas_sgemm");
	drun(cblas_dgemm, "cblas_dgemm");
	sfixed();
	dfixed();
	CHECK((snew && dnew), "$NEWLAPACK symbols");
	if (snew && dnew)
	{
		srun(snew, "cblas_sgemm$NEWLAPACK");
		drun(dnew, "cblas_dgemm$NEWLAPACK");
	}

	/* Fortran names: column-major, A transposed. A = (1 3; 2 4) as stored. */
	static const char* const names[][2] = { { "sgemm_", "dgemm_" },
		{ "sgemm$NEWLAPACK", "dgemm$NEWLAPACK" } };
	for (int v = 0; v < 2; v++)
	{
		sf77_t sf = (sf77_t)dlsym(RTLD_DEFAULT, names[v][0]);
		df77_t df = (df77_t)dlsym(RTLD_DEFAULT, names[v][1]);
		const int two = 2;
		const float sa[] = { 1, 2, 3, 4 }, sb[] = { 5, 6, 7, 8 }, one = 1, zero = 0;
		const double da[] = { 1, 2, 3, 4 }, db[] = { 5, 6, 7, 8 }, done = 1, dzero = 0;
		float sc[4];
		double dc[4];

		CHECK((sf && df), "Fortran symbols");
		if (!sf || !df)
			continue;
		sf("t", "N", &two, &two, &two, &one, sa, &two, sb, &two, &zero, sc, &two);
		df("T", "n", &two, &two, &two, &done, da, &two, db, &two, &dzero, dc, &two);
		CHECK((sc[0] == 17 && sc[1] == 39 && sc[2] == 23 && sc[3] == 53), names[v][0]);
		CHECK((dc[0] == 17 && dc[1] == 39 && dc[2] == 23 && dc[3] == 53), names[v][1]);
	}

#ifdef DARLING
	/* Bad arguments leave C alone. Not run elsewhere: undocumented. */
	{
		float x[4] = { 1, 2, 3, 4 }, c[4] = { 9, 9, 9, 9 };
		cblas_sgemm(CblasRowMajor, CblasNoTrans, CblasNoTrans, -1, 2, 2, 1, x, 2, x, 2, 0, c, 2);
		cblas_sgemm(CblasRowMajor, CblasNoTrans, CblasNoTrans, 2, 2, 2, 1, x, 1, x, 2, 0, c, 2);
		cblas_sgemm(CblasRowMajor, CblasNoTrans, CblasNoTrans, 2, 2, 2, 1, x, 2, x, 2, 0, c, 1);
		CHECK((c[0] == 9 && c[1] == 9 && c[2] == 9 && c[3] == 9), "bad arguments");
	}
#endif

	printf("accelerate_blas_gemm: %s\n", failures ? "FAIL" : "OK");
	return failures != 0;
}
