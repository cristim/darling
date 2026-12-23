// CFLAGS: -framework Accelerate
// vDSP matrix multiply and transpose, checked against fixed values and a naive reference. The matrices
// are stored row by row. Neither works in place on macOS by its documentation, so that is not tested.
#include <Accelerate/Accelerate.h>
#include <stdio.h>

static int failures;

// The three dimensions and the three strides all differ, so that a swap of two of them fails.
enum { M = 2, N = 3, P = 4, IA = 2, IB = 3, IC = 5, LEN = 40 };

// The typed pointers below also check the declared prototypes.
#define DEFINE_TESTS(T, S) \
static void check_##S(const char *what, const T *got, const T *want, int count) \
{ \
	for (int i = 0; i < count; i++) \
		if (got[i] != want[i]) { \
			printf("FAIL %s%s at %d: got %g, want %g\n", what, #S, i, (double) got[i], (double) want[i]); \
			failures++; \
			return; \
		} \
} \
\
static void test_##S(void) \
{ \
	void (*const mmul)(const T *, vDSP_Stride, const T *, vDSP_Stride, T *, vDSP_Stride, \
		vDSP_Length, vDSP_Length, vDSP_Length) = vDSP_mmul##S; \
	void (*const mtrans)(const T *, vDSP_Stride, T *, vDSP_Stride, vDSP_Length, vDSP_Length) = vDSP_mtrans##S; \
\
	static const T fa[] = { 1, 2, 3, 4, 5, 6 }, fb[] = { 7, 8, 9, 10, 11, 12 }; \
	static const T product[] = { 58, 64, 139, 154 }, transposed[] = { 1, 4, 2, 5, 3, 6 }; \
	T a[LEN], b[LEN], got[LEN], want[LEN]; \
	mmul(fa, 1, fb, 1, got, 1, 2, 2, 3); \
	check_##S("mmul fixed", got, product, 4); \
	mtrans(fa, 1, got, 1, 3, 2); \
	check_##S("mtrans fixed", got, transposed, 6); \
\
	/* the last two pairs have a stride of 1 on one side only */ \
	static const vDSP_Stride pairs[][2] = { { IB, IC }, { 1, IC }, { IB, 1 } }; \
	for (int k = 0; k < 3; k++) { \
		const vDSP_Stride ib = pairs[k][0], ic = pairs[k][1]; \
		for (int i = 0; i < LEN; i++) { \
			a[i] = i + 1; \
			b[i] = 20 - i; \
			got[i] = want[i] = -99; \
		} \
		for (int m = 0; m < M; m++) \
			for (int n = 0; n < N; n++) { \
				T sum = 0; \
				for (int p = 0; p < P; p++) \
					sum += a[(m * P + p) * IA] * b[(p * N + n) * ib]; \
				want[(m * N + n) * ic] = sum; \
			} \
		mmul(a, IA, b, ib, got, ic, M, N, P); \
		check_##S("mmul strided", got, want, LEN); \
		/* no rows or no columns write nothing */ \
		mmul(a, IA, b, ib, got, ic, 0, N, P); \
		mmul(a, IA, b, ib, got, ic, M, 0, P); \
		check_##S("mmul empty", got, want, LEN); \
	} \
\
	for (int i = 0; i < LEN; i++) \
		got[i] = want[i] = -99; \
	for (int m = 0; m < M; m++) \
		for (int n = 0; n < N; n++) \
			want[(m * N + n) * IC] = a[(n * M + m) * IA]; \
	mtrans(a, IA, got, IC, M, N); \
	check_##S("mtrans strided", got, want, LEN); \
	mtrans(a, IA, got, IC, 0, N); \
	mtrans(a, IA, got, IC, M, 0); \
	check_##S("mtrans empty", got, want, LEN); \
}

DEFINE_TESTS(float, )
DEFINE_TESTS(double, D)

int main(void)
{
	test_();
	test_D();
	printf("accelerate_vdsp_matrix: %s\n", failures ? "FAIL" : "OK");
	return failures != 0;
}
