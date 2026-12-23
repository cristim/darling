// CFLAGS: -framework Accelerate
// The Accelerate umbrella header declares CBLAS, so this builds with no
// declarations of its own.
#include <Accelerate/Accelerate.h>
#include <stdio.h>

int main(void)
{
	const float a[] = { 1, 2, 3, 4 }, x[] = { 5, 6 };
	float y[2] = { 0, 0 };

	cblas_sgemv(CblasRowMajor, CblasNoTrans, 2, 2, 1, a, 2, x, 1, 0, y, 1);
	const int ok = y[0] == 17 && y[1] == 39;
	printf("accelerate_blas_headers: %s\n", ok ? "OK" : "FAIL");
	return !ok;
}
