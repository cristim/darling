// CFLAGS: -framework Accelerate
// The vDSP routines that combine two, three or four operands, checked against the formulas on their
// documentation pages, with positive strides and in place. The inputs are small integers, so every
// result is exact whether or not the product and the sum are fused.
#include <Accelerate/Accelerate.h>
#include <stdio.h>

enum { VSMSA, VSMSB, VASM, VSBSM, VAM, VSBM, VMSB, VMMA, VMMSB, VAAM, OPS };

static const char *const names[OPS] = { "vsmsa", "vsmsb", "vasm", "vsbsm", "vam", "vsbm", "vmsb", "vmma", "vmmsb", "vaam" };

enum { N = 4, LEN = 24 };

static int failures;

static double formula(int op, double a, double b, double c, double d)
{
	switch (op) {
	case VSMSA: return a * b + c;
	case VSMSB: return a * b - c;
	case VASM: case VAM: return (a + b) * c;
	case VSBSM: case VSBM: return (a - b) * c;
	case VMSB: return a * b - c; /* the page's formula; its text says C minus the product */
	case VMMA: return a * b + c * d;
	case VMMSB: return a * b - c * d;
	default: return (a + b) * (c + d);
	}
}

static int scalar_b(int op) { return op == VSMSA || op == VSMSB; }
static int scalar_c(int op) { return op == VSMSA || op == VASM || op == VSBSM; }

// The typed pointers below also check the declared prototypes.
#define DEFINE_TESTS(T, S) \
typedef void (*smsa_##S)(const T *, vDSP_Stride, const T *, const T *, T *, vDSP_Stride, vDSP_Length); \
typedef void (*smsb_##S)(const T *, vDSP_Stride, const T *, const T *, vDSP_Stride, T *, vDSP_Stride, vDSP_Length); \
typedef void (*vvs_##S)(const T *, vDSP_Stride, const T *, vDSP_Stride, const T *, T *, vDSP_Stride, vDSP_Length); \
typedef void (*vvv_##S)(const T *, vDSP_Stride, const T *, vDSP_Stride, const T *, vDSP_Stride, T *, vDSP_Stride, vDSP_Length); \
typedef void (*vvvv_##S)(const T *, vDSP_Stride, const T *, vDSP_Stride, const T *, vDSP_Stride, const T *, vDSP_Stride, T *, vDSP_Stride, vDSP_Length); \
\
static void run_##S(int op, const T *a, vDSP_Stride ia, const T *b, vDSP_Stride ib, const T *c, vDSP_Stride ic, \
	const T *d, vDSP_Stride id, T *e, vDSP_Stride ie, vDSP_Length n) \
{ \
	const smsa_##S smsa = vDSP_vsmsa##S; \
	const smsb_##S smsb = vDSP_vsmsb##S; \
	const vvs_##S vvs = op == VASM ? vDSP_vasm##S : vDSP_vsbsm##S; \
	const vvv_##S vvv = op == VAM ? vDSP_vam##S : op == VSBM ? vDSP_vsbm##S : vDSP_vmsb##S; \
	const vvvv_##S vvvv = op == VMMA ? vDSP_vmma##S : op == VMMSB ? vDSP_vmmsb##S : vDSP_vaam##S; \
	switch (op) { \
	case VSMSA: smsa(a, ia, b, c, e, ie, n); break; \
	case VSMSB: smsb(a, ia, b, c, ic, e, ie, n); break; \
	case VASM: case VSBSM: vvs(a, ia, b, ib, c, e, ie, n); break; \
	case VAM: case VSBM: case VMSB: vvv(a, ia, b, ib, c, ic, e, ie, n); break; \
	default: vvvv(a, ia, b, ib, c, ic, d, id, e, ie, n); break; \
	} \
} \
\
static void check_##S(int op, const char *what, const T *got, const T *want, int count) \
{ \
	for (int i = 0; i < count; i++) \
		if (got[i] != want[i]) { \
			printf("FAIL %s%s %s at %d: got %g, want %g\n", names[op], #S, what, i, (double) got[i], (double) want[i]); \
			failures++; \
			return; \
		} \
} \
\
static void test_##S(int op) \
{ \
	static const T fa[] = { 1, 2 }, fb[] = { 5, 7 }, fc[] = { 2, 3 }, fd[] = { 4, 2 }; \
	static const T fixed[OPS][2] = { { 7, 12 }, { 3, 7 }, { 12, 18 }, { -8, -10 }, { 12, 27 }, \
		{ -8, -15 }, { 3, 11 }, { 13, 20 }, { -3, 8 }, { 36, 45 } }; \
	T a[LEN], b[LEN], c[LEN], d[LEN], got[LEN], want[LEN]; \
\
	run_##S(op, fa, 1, fb, 1, fc, 1, fd, 1, got, 1, 2); \
	check_##S(op, "fixed", got, fixed[op], 2); \
\
	for (int i = 0; i < LEN; i++) { \
		a[i] = i + 1; \
		b[i] = 2 * i + 3; \
		c[i] = 30 - i; \
		d[i] = i % 5 - 2; \
	} \
	/* strides 2, 3, 1, 4 in, 5 out, all different; the gaps of the output must stay untouched */ \
	for (int i = 0; i < LEN; i++) \
		got[i] = want[i] = -99; \
	for (int n = 0; n < N; n++) \
		want[n * 5] = (T) formula(op, a[n * 2], b[scalar_b(op) ? 0 : n * 3], c[scalar_c(op) ? 0 : n], d[n * 4]); \
	run_##S(op, a, 2, b, 3, c, 1, d, 4, got, 5, N); \
	check_##S(op, "strided", got, want, LEN); \
\
	/* a length of zero writes nothing */ \
	run_##S(op, a, 2, b, 3, c, 1, d, 4, got, 5, 0); \
	check_##S(op, "length 0", got, want, LEN); \
\
	for (int i = 0; i < LEN; i++) \
		got[i] = want[i] = a[i]; \
	for (int n = 0; n < N; n++) \
		want[n] = (T) formula(op, a[n], b[scalar_b(op) ? 0 : n], c[scalar_c(op) ? 0 : n], d[n]); \
	run_##S(op, got, 1, b, 1, c, 1, d, 1, got, 1, N); \
	check_##S(op, "in place", got, want, LEN); \
}

DEFINE_TESTS(float, )
DEFINE_TESTS(double, D)

int main(void)
{
	for (int op = 0; op < OPS; op++) {
		test_(op);
		test_D(op);
	}
	printf("accelerate_vdsp_arithmetic: %s\n", failures ? "FAIL" : "OK");
	return failures != 0;
}
