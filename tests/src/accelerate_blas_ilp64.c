// CFLAGS: -framework Accelerate
// The $NEWLAPACK$ILP64 interface. Arguments whose upper 32 bits matter are
// used with sizes of 1, so no memory is needed: cut to 32 bits, they would be
// rejected, ignored or change the result.
#define ACCELERATE_NEW_LAPACK 1
#define ACCELERATE_LAPACK_ILP64 1
#include <Accelerate/Accelerate.h>
#include <dlfcn.h>
#include <stdio.h>

static int failures;

static void check(int ok, const char* what)
{
	if (!ok && failures++ < 20)
		printf("FAIL %s\n", what);
}
#define CHECK(c) check((c), #c)

int main(void)
{
	static const char* const names[] = {
		"cblas_sgemm", "cblas_dgemm", "cblas_sdot", "cblas_ddot", "cblas_sdsdot",
		"cblas_dsdot", "cblas_saxpy", "cblas_daxpy", "cblas_sscal", "cblas_dscal",
		"cblas_scopy", "cblas_dcopy", "cblas_sswap", "cblas_dswap", "cblas_snrm2",
		"cblas_dnrm2", "cblas_sasum", "cblas_dasum", "cblas_isamax", "cblas_idamax",
		"cblas_srot", "cblas_drot", "cblas_srotg", "cblas_drotg", "cblas_sgemv",
		"cblas_dgemv", "cblas_sger", "cblas_dger", "cblas_ssyrk", "cblas_dsyrk",
		"cblas_ssymm", "cblas_dsymm", "cblas_strsv", "cblas_dtrsv", "cblas_strsm",
		"cblas_dtrsm", "cblas_strmm", "cblas_dtrmm", "sgemm", "dgemm",
	};
	for (int i = 0; i < (int)(sizeof(names) / sizeof(names[0])); i++)
	{
		char buf[64];
		snprintf(buf, sizeof(buf), "%s$NEWLAPACK$ILP64", names[i]);
		check(dlsym(RTLD_DEFAULT, buf) != NULL, names[i]);
	}

	const __LAPACK_int big = (__LAPACK_int)1 << 32, negative = 1 - big;
	CHECK(sizeof(__LAPACK_int) == 8);

	float x = 3, y = 4;
	cblas_sscal(1, 2, &x, big);
	CHECK(x == 6);
	cblas_sscal(negative, 2, &x, 1); /* a negative size, not 1 */
	CHECK(x == 6);
	CHECK(cblas_sasum(1, &x, big) == 6);
	CHECK(cblas_snrm2(1, &x, big) == 6);

	double a = 2, b = 5, c = 1;
	cblas_dgemm(CblasRowMajor, CblasNoTrans, CblasTrans, 1, 1, 1, 1, &a, big, &b, big, 1,
		&c, big);
	CHECK(c == 11);
	cblas_dgemv(CblasColMajor, CblasNoTrans, 1, 1, 1, &a, big, &b, big, 0, &c, -big);
	CHECK(c == 10);
	cblas_dger(CblasColMajor, 1, 1, 1, &a, big, &b, big, &c, big);
	CHECK(c == 20);
	cblas_dsyrk(CblasColMajor, CblasUpper, CblasNoTrans, 1, 1, 1, &a, big, 0, &c, big);
	CHECK(c == 4);
	cblas_dsymm(CblasColMajor, CblasLeft, CblasUpper, 1, 1, 1, &a, big, &b, big, 0, &c, big);
	CHECK(c == 10);
	cblas_dtrsv(CblasColMajor, CblasUpper, CblasNoTrans, CblasNonUnit, 1, &a, big, &c, big);
	CHECK(c == 5);
	cblas_dtrmm(CblasColMajor, CblasLeft, CblasUpper, CblasNoTrans, CblasNonUnit, 1, 1, 1,
		&a, big, &c, big);
	CHECK(c == 10);
	cblas_dtrsm(CblasColMajor, CblasRight, CblasUpper, CblasNoTrans, CblasNonUnit, 1, 1, 1,
		&a, big, &c, big);
	CHECK(c == 5);

	/* Fortran arguments are 64-bit too. */
	void (*gemm)(const char*, const char*, const __LAPACK_int*, const __LAPACK_int*,
		const __LAPACK_int*, const float*, const float*, const __LAPACK_int*, const float*,
		const __LAPACK_int*, const float*, float*, const __LAPACK_int*) =
		dlsym(RTLD_DEFAULT, "sgemm$NEWLAPACK$ILP64");
	const __LAPACK_int one = 1;
	const float alpha = 1, beta = 0;
	float product = 0;
	if (gemm)
		gemm("N", "N", &one, &one, &one, &alpha, &x, &big, &y, &big, &beta, &product, &big);
	CHECK(product == 24);

	printf("accelerate_blas_ilp64: %s\n", failures ? "FAIL" : "OK");
	return failures != 0;
}
