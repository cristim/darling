// CFLAGS: -framework Accelerate -DDARLING=1
// The vDSP routines on split complex vectors, checked against the formulas on their documentation pages, with
// positive strides and in place. The inputs are small integers and every divisor has a squared magnitude that
// is a power of two, so every result is exact however it is rounded, fused or divided.
#include <Accelerate/Accelerate.h>
#include <stdio.h>

enum { ZVADD, ZVSUB, ZVCMUL, ZVDIV, ZVMUL, ZVMULCONJ, ZRVADD, ZRVSUB, ZRVMUL, ZRVDIV, ZVCONJ, ZVMOV, ZVNEG,
	ZVFILL, ZVZSML, ZVMA, ZVCMA, ZVSMA, ZVMMAA, ZVMGSA, ZDOTPR, ZIDOTPR, ZRDOTPR, OPS };

static const char *const names[OPS] = { "zvadd", "zvsub", "zvcmul", "zvdiv", "zvmul", "zvmul conjugate",
	"zrvadd", "zrvsub", "zrvmul", "zrvdiv", "zvconj", "zvmov", "zvneg", "zvfill", "zvzsml", "zvma", "zvcma",
	"zvsma", "zvmmaa", "zvmgsa", "zdotpr", "zidotpr", "zrdotpr" };

// V complex inputs, A to E; N elements in LEN places.
enum { V = 5, N = 4, LEN = 24 };

static int failures;

typedef struct { double re, im; } Z;

static Z add(Z a, Z b) { return (Z) { a.re + b.re, a.im + b.im }; }
static Z mul(Z a, Z b) { return (Z) { a.re * b.re - a.im * b.im, a.re * b.im + a.im * b.re }; }
static Z conjugate(Z a) { return (Z) { a.re, -a.im }; }

static int is_dot(int op) { return op >= ZDOTPR; }

// Is complex input k of this routine a single value: that of zvfill, B of zvzsml and zvsma?
static int is_scalar(int op, int k) { return op == ZVFILL ? k == 0 : (op == ZVZSML || op == ZVSMA) && k == 1; }

// The result for one element, from the elements of the complex inputs in v and of the real input r.
static Z formula(int op, const Z *v, double r)
{
	const Z a = v[0], b = v[1], c = v[2], d = v[3], e = v[4];
	const double norm = b.re * b.re + b.im * b.im;
	Z q;

	switch (op) {
	case ZVADD: return add(a, b);
	case ZVSUB: return (Z) { a.re - b.re, a.im - b.im };
	case ZVCMUL: case ZVMULCONJ: case ZIDOTPR: return mul(conjugate(a), b);
	case ZVDIV:
		q = mul(a, conjugate(b));
		return (Z) { q.re / norm, q.im / norm };
	case ZVMUL: case ZVZSML: case ZDOTPR: return mul(a, b);
	case ZRVADD: return (Z) { a.re + r, a.im };
	case ZRVSUB: return (Z) { a.re - r, a.im };
	case ZRVMUL: case ZRDOTPR: return (Z) { a.re * r, a.im * r };
	case ZRVDIV: return (Z) { a.re / r, a.im / r };
	case ZVCONJ: return conjugate(a);
	case ZVNEG: return (Z) { -a.re, -a.im };
	case ZVMA: case ZVSMA: return add(mul(a, b), c);
	case ZVCMA: return add(mul(conjugate(a), b), c);
	case ZVMMAA: return add(add(mul(a, b), mul(c, d)), e);
	default: return a; /* ZVMOV, ZVFILL; ZVMGSA is real and handled by the caller */
	}
}

// The calls below also check the declared prototypes.
#define DEFINE_TESTS(T, S, SPLIT) \
static void run_##S(int op, const SPLIT *v, const vDSP_Stride *s, const T *r, vDSP_Stride ir, const SPLIT *o, \
	vDSP_Stride io, vDSP_Length n) \
{ \
	const SPLIT *const a = &v[0], *const b = &v[1], *const c = &v[2], *const d = &v[3], *const e = &v[4]; \
	switch (op) { \
	case ZVADD: vDSP_zvadd##S(a, s[0], b, s[1], o, io, n); break; \
	case ZVSUB: vDSP_zvsub##S(a, s[0], b, s[1], o, io, n); break; \
	case ZVCMUL: vDSP_zvcmul##S(a, s[0], b, s[1], o, io, n); break; \
	case ZVDIV: vDSP_zvdiv##S(b, s[1], a, s[0], o, io, n); break; /* the divisor comes first */ \
	case ZVMUL: vDSP_zvmul##S(a, s[0], b, s[1], o, io, n, 1); break; \
	case ZVMULCONJ: vDSP_zvmul##S(a, s[0], b, s[1], o, io, n, -1); break; \
	case ZRVADD: vDSP_zrvadd##S(a, s[0], r, ir, o, io, n); break; \
	case ZRVSUB: vDSP_zrvsub##S(a, s[0], r, ir, o, io, n); break; \
	case ZRVMUL: vDSP_zrvmul##S(a, s[0], r, ir, o, io, n); break; \
	case ZRVDIV: vDSP_zrvdiv##S(a, s[0], r, ir, o, io, n); break; \
	case ZVCONJ: vDSP_zvconj##S(a, s[0], o, io, n); break; \
	case ZVMOV: vDSP_zvmov##S(a, s[0], o, io, n); break; \
	case ZVNEG: vDSP_zvneg##S(a, s[0], o, io, n); break; \
	case ZVFILL: vDSP_zvfill##S(a, o, io, n); break; \
	case ZVZSML: vDSP_zvzsml##S(a, s[0], b, o, io, n); break; \
	case ZVMA: vDSP_zvma##S(a, s[0], b, s[1], c, s[2], o, io, n); break; \
	case ZVCMA: vDSP_zvcma##S(a, s[0], b, s[1], c, s[2], o, io, n); break; \
	case ZVSMA: vDSP_zvsma##S(a, s[0], b, c, s[2], o, io, n); break; \
	case ZVMMAA: vDSP_zvmmaa##S(a, s[0], b, s[1], c, s[2], d, s[3], e, s[4], o, io, n); break; \
	case ZVMGSA: vDSP_zvmgsa##S(a, s[0], r, ir, o->realp, io, n); break; \
	case ZDOTPR: vDSP_zdotpr##S(a, s[0], b, s[1], o, n); break; \
	case ZIDOTPR: vDSP_zidotpr##S(a, s[0], b, s[1], o, n); break; \
	default: vDSP_zrdotpr##S(a, s[0], r, ir, o, n); break; \
	} \
} \
\
/* What run_##S() has to leave in wre and wim, computed before it runs. */ \
static void expect_##S(int op, const SPLIT *v, const vDSP_Stride *s, const T *r, vDSP_Stride ir, T *wre, T *wim, \
	vDSP_Stride io, int n) \
{ \
	Z sum = { 0, 0 }; \
	for (int i = 0; i < n; i++) { \
		Z x[V]; \
		for (int k = 0; k < V; k++) { \
			const long at = is_scalar(op, k) ? 0 : (long) i * s[k]; \
			x[k] = (Z) { v[k].realp[at], v[k].imagp[at] }; \
		} \
		const Z y = formula(op, x, r[i * ir]); \
		if (is_dot(op)) \
			sum = add(sum, y); \
		else if (op == ZVMGSA) \
			wre[i * io] = (T) (x[0].re * x[0].re + x[0].im * x[0].im + r[i * ir]); \
		else { \
			wre[i * io] = (T) y.re; \
			wim[i * io] = (T) y.im; \
		} \
	} \
	if (is_dot(op)) { \
		wre[0] = (T) sum.re; \
		wim[0] = (T) sum.im; \
	} \
} \
\
static void check_##S(int op, const char *what, const T *re, const T *im, const T *wre, const T *wim) \
{ \
	for (int i = 0; i < LEN; i++) \
		if (re[i] != wre[i] || im[i] != wim[i]) { \
			printf("FAIL %s%s %s at %d: got (%g, %g), want (%g, %g)\n", names[op], #S, what, i, (double) re[i], \
				(double) im[i], (double) wre[i], (double) wim[i]); \
			failures++; \
			return; \
		} \
} \
\
static void test_##S(int op) \
{ \
	static const T divisors[4][2] = { { 2, -2 }, { 1, 1 }, { 0, -4 }, { 2, 0 } }; \
	static const T reals[4] = { 2, -4, 1, 8 }; \
	static const vDSP_Stride strides[V] = { 2, 3, 1, 4, 2 }, ones[V] = { 1, 1, 1, 1, 1 }; \
	T re[V][LEN], im[V][LEN], r[LEN], gre[LEN], gim[LEN], wre[LEN], wim[LEN]; \
	SPLIT v[V], got = { gre, gim }; \
\
	for (int i = 0; i < LEN; i++) { \
		for (int k = 0; k < V; k++) { \
			re[k][i] = (i * (k + 2) + k) % 7 - 3; \
			im[k][i] = (i * (k + 3) + 1) % 5 - 2; \
		} \
		re[1][i] = divisors[(i + i / 4) % 4][0]; \
		im[1][i] = divisors[(i + i / 4) % 4][1]; \
		r[i] = reals[(i + i / 4) % 4]; \
		gre[i] = wre[i] = -99; \
		gim[i] = wim[i] = -77; \
	} \
	for (int k = 0; k < V; k++) \
		v[k] = (SPLIT) { re[k], im[k] }; \
\
	/* unequal strides; the gaps of the output must stay untouched */ \
	expect_##S(op, v, strides, r, 3, wre, wim, 5, N); \
	run_##S(op, v, strides, r, 3, &got, 5, N); \
	check_##S(op, "strided", gre, gim, wre, wim); \
\
	if (is_dot(op)) { \
		/* the pages' sum over no elements; what macOS writes was not checked */ \
		if (DARLING_ONLY) { \
			wre[0] = wim[0] = 0; \
			run_##S(op, v, strides, r, 3, &got, 5, 0); \
			check_##S(op, "length 0", gre, gim, wre, wim); \
		} \
		return; \
	} \
\
	run_##S(op, v, strides, r, 3, &got, 5, 0); \
	check_##S(op, "length 0", gre, gim, wre, wim); \
\
	/* GUESS: the output may be one of the inputs, A to E; that it may be a scalar argument is our choice */ \
	for (int k = 0; k < V; k++) { \
		if (is_scalar(op, k) && !DARLING_ONLY) \
			continue; \
		T sre[LEN], sim[LEN]; \
		for (int i = 0; i < LEN; i++) { \
			sre[i] = wre[i] = re[k][i]; \
			sim[i] = wim[i] = im[k][i]; \
		} \
		expect_##S(op, v, ones, r, 1, wre, wim, 1, N); \
		run_##S(op, v, ones, r, 1, &v[k], 1, N); \
		check_##S(op, "in place", re[k], im[k], wre, wim); \
		for (int i = 0; i < LEN; i++) { \
			re[k][i] = sre[i]; \
			im[k][i] = sim[i]; \
		} \
	} \
\
	/* our choice: a part of the output is the real input */ \
	for (int part = 0; part < 2; part++) { \
		const int zrv = op >= ZRVADD && op <= ZRVDIV; \
		if (!DARLING_ONLY || !(zrv || (op == ZVMGSA && part == 0))) \
			continue; \
		T real[LEN]; \
		const SPLIT over = { part ? gre : real, part ? real : gim }; \
		for (int i = 0; i < LEN; i++) { \
			real[i] = r[i]; \
			gre[i] = gim[i] = -99; \
			wre[i] = over.realp[i]; \
			wim[i] = over.imagp[i]; \
		} \
		expect_##S(op, v, ones, r, 1, wre, wim, 1, N); \
		run_##S(op, v, ones, real, 1, &over, 1, N); \
		check_##S(op, "over the real input", over.realp, over.imagp, wre, wim); \
	} \
\
	/* our choice: the output's parts are A's parts the other way round */ \
	if (DARLING_ONLY && op != ZVMGSA) { \
		const SPLIT swapped = { im[0], re[0] }; \
		for (int i = 0; i < LEN; i++) { \
			wre[i] = re[0][i]; \
			wim[i] = im[0][i]; \
		} \
		expect_##S(op, v, ones, r, 1, wim, wre, 1, N); \
		run_##S(op, v, ones, r, 1, &swapped, 1, N); \
		check_##S(op, "swapped parts", re[0], im[0], wre, wim); \
	} \
}

#ifdef DARLING
enum { DARLING_ONLY = 1 };
#else
enum { DARLING_ONLY = 0 };
#endif

DEFINE_TESTS(float, , DSPSplitComplex)
DEFINE_TESTS(double, D, DSPDoubleSplitComplex)

// vDSP_ctozD() and vDSP_ztocD(); the stride of the interleaved vector counts doubles.
static void test_conversions(void)
{
	DSPDoubleComplex in[8], out[8];
	double re[12], im[12];
	const DSPDoubleSplitComplex split = { re, im };

	for (int i = 0; i < 8; i++) {
		in[i] = (DSPDoubleComplex) { i + 1, -i - 1 };
		out[i] = (DSPDoubleComplex) { -99, -99 };
	}
	for (int i = 0; i < 12; i++)
		re[i] = im[i] = -99;

	vDSP_ctozD(in, 4, &split, 3, N);
	vDSP_ctozD(in, 4, &split, 1, 0);
	for (int i = 0; i < 12; i++) {
		const double want_re = i % 3 == 0 ? 2 * (i / 3) + 1 : -99;
		const double want_im = i % 3 == 0 ? -want_re : -99;
		if (re[i] != want_re || im[i] != want_im) {
			printf("FAIL ctozD at %d: got (%g, %g)\n", i, re[i], im[i]);
			failures++;
		}
	}

	vDSP_ztocD(&split, 3, out, 4, N);
	vDSP_ztocD(&split, 1, out, 2, 0);
	for (int i = 0; i < 8; i++) {
		const double want_re = i % 2 == 0 ? i + 1 : -99;
		const double want_im = i % 2 == 0 ? -i - 1 : -99;
		if (out[i].real != want_re || out[i].imag != want_im) {
			printf("FAIL ztocD at %d: got (%g, %g)\n", i, out[i].real, out[i].imag);
			failures++;
		}
	}
}

int main(void)
{
	for (int op = 0; op < OPS; op++) {
		test_(op);
		test_D(op);
	}
	test_conversions();
	printf("accelerate_vdsp_complex: %s\n", failures ? "FAIL" : "OK");
	return failures != 0;
}
