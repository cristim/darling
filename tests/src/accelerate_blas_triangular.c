// CFLAGS: -framework Accelerate
// CBLAS trsv, trsm and trmm under the plain and $NEWLAPACK names. Solves start
// from a known solution; diagonals are powers of two, so results are exact.
// Unused parts of A hold NaN.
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

/* Element (i, j) of a matrix with leading dimension 4. */
#define AT(order, i, j) ((order) == CblasRowMajor ? (i) * 4 + (j) : (i) + (j) * 4)

/* Element (i, j) of op(A) for the triangular test matrix. */
static int tri(int uplo, int trans, int diag, int i, int j)
{
	int r = trans == CblasNoTrans ? i : j, c = trans == CblasNoTrans ? j : i;
	if (r == c)
		return diag == CblasUnit ? 1 : 2 << r % 2;
	if ((uplo == CblasUpper) != (r < c))
		return 0;
	return r + 2 * c - 2;
}

#define DEFINE_TEST(T, P) \
static void P##fill(T* a, int order, int uplo, int diag) \
{ \
	for (int i = 0; i < 16; i++) \
		a[i] = NAN; \
	for (int r = 0; r < 3; r++) \
		for (int c = 0; c < 3; c++) \
			if (r == c ? diag != CblasUnit : (uplo == CblasUpper) == (r < c)) \
				a[AT(order, r, c)] = tri(uplo, CblasNoTrans, diag, r, c); \
} \
\
static void P##run(const char* suffix) \
{ \
	void (*trsv)(enum CBLAS_ORDER, enum CBLAS_UPLO, \
		enum CBLAS_TRANSPOSE, enum CBLAS_DIAG, int, const T*, int, T*, int) = \
		load("cblas_" #P "trsv", suffix); \
	void (*trsm)(enum CBLAS_ORDER, enum CBLAS_SIDE, enum CBLAS_UPLO, \
		enum CBLAS_TRANSPOSE, enum CBLAS_DIAG, int, int, T, const T*, int, T*, int) = \
		load("cblas_" #P "trsm", suffix); \
	void (*trmm)(enum CBLAS_ORDER, enum CBLAS_SIDE, enum CBLAS_UPLO, \
		enum CBLAS_TRANSPOSE, enum CBLAS_DIAG, int, int, T, const T*, int, T*, int) = \
		load("cblas_" #P "trmm", suffix); \
	if (!trsv || !trsm || !trmm) \
		return; \
	for (int order = CblasRowMajor; order <= CblasColMajor; order++) \
	for (int uplo = CblasUpper; uplo <= CblasLower; uplo++) \
	for (int trans = CblasNoTrans; trans <= CblasConjTrans; trans++) \
	for (int diag = CblasNonUnit; diag <= CblasUnit; diag++) \
	{ \
		T a[16], b[16]; \
		P##fill(a, order, uplo, diag); \
\
		/* x = (1, -2, 3), stored with increment -2. */ \
		const T x[] = { 1, -2, 3 }; \
		T v[5] = { 0, 99, 0, 99, 0 }; \
		for (int i = 0; i < 3; i++) \
			for (int j = 0; j < 3; j++) \
				v[(2 - i) * 2] += tri(uplo, trans, diag, i, j) * x[j]; \
		trsv(order, uplo, trans, diag, 3, a, 4, v, -2); \
		check(v[4] == 1 && v[2] == -2 && v[0] == 3 && v[1] == 99, #P "trsv", suffix); \
\
		/* X is 3 x 2 (left) or 2 x 3 (right), so A has order 3 either way. */ \
		for (int side = CblasLeft; side <= CblasRight; side++) \
		{ \
			const int m = side == CblasLeft ? 3 : 2, n = 5 - m; \
			T known[3][3] = { { 1, -2, 3 }, { 4, 5, -6 }, { -7, 8, 9 } }; \
			for (int i = 0; i < 16; i++) \
				b[i] = 99; \
			for (int i = 0; i < m; i++) \
				for (int j = 0; j < n; j++) \
				{ \
					T sum = 0; \
					for (int k = 0; k < 3; k++) \
						sum += side == CblasLeft ? tri(uplo, trans, diag, i, k) * known[k][j] \
							: known[i][k] * tri(uplo, trans, diag, k, j); \
					b[AT(order, i, j)] = sum / 2; \
				} \
			trsm(order, side, uplo, trans, diag, m, n, 2, a, 4, b, 4); \
			for (int i = 0; i < m; i++) \
				for (int j = 0; j < n; j++) \
					check(b[AT(order, i, j)] == known[i][j], #P "trsm", suffix); \
			check(b[15] == 99, #P "trsm padding", suffix); \
\
			/* B is now X, so 2 op(A) X or 2 X op(A) comes back. */ \
			trmm(order, side, uplo, trans, diag, m, n, 2, a, 4, b, 4); \
			for (int i = 0; i < m; i++) \
				for (int j = 0; j < n; j++) \
				{ \
					T sum = 0; \
					for (int k = 0; k < 3; k++) \
						sum += side == CblasLeft ? tri(uplo, trans, diag, i, k) * known[k][j] \
							: known[i][k] * tri(uplo, trans, diag, k, j); \
					check(b[AT(order, i, j)] == 2 * sum, #P "trmm", suffix); \
				} \
			check(b[15] == 99, #P "trmm padding", suffix); \
\
			/* alpha 0 clears B without reading it or A. */ \
			for (int i = 0; i < m; i++) \
				for (int j = 0; j < n; j++) \
					b[AT(order, i, j)] = NAN; \
			trsm(order, side, uplo, trans, diag, m, n, 0, a, 4, b, 4); \
			check(b[0] == 0 && b[AT(order, m - 1, n - 1)] == 0, #P "trsm alpha 0", suffix); \
		} \
	} \
}

DEFINE_TEST(float, s)
DEFINE_TEST(double, d)

int main(void)
{
	static const char* const suffixes[] = { "", "$NEWLAPACK" };
	for (int i = 0; i < 2; i++)
	{
		srun(suffixes[i]);
		drun(suffixes[i]);
	}
	printf("accelerate_blas_triangular: %s\n", failures ? "FAIL" : "OK");
	return failures != 0;
}
