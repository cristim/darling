// CFLAGS: -framework Accelerate -DDARLING=1
// vDSP's limit, threshold, clip, fraction and signed square routines, and its ramp generators and ramped
// multiplications. Every value is exact.
#include <Accelerate/Accelerate.h>
#include <math.h>
#include <stdio.h>

static int failures;

static void check(const char *what, double got, double want)
{
	if (got != want) {
		printf("FAIL %s: got %g, want %g\n", what, got, want);
		failures++;
	}
}

#ifdef DARLING
static void check_nan(const char *what, double got)
{
	if (!isnan(got)) {
		printf("FAIL %s: got %g, want NaN\n", what, got);
		failures++;
	}
}
#endif

#define GAP 99
#define SIZE 27

// The calls below also check the declared prototypes.
#define DEFINE_TESTS(T, S) \
static void clear##S(T *v) \
{ \
	for (int i = 0; i < SIZE; i++) \
		v[i] = GAP; \
} \
\
/* v holds n values at the given stride and GAP everywhere else */ \
static void expect##S(const char *what, const T *v, int stride, const T *want, int n) \
{ \
	for (int i = 0; i < SIZE; i++) \
		check(what, v[i], i % stride == 0 && i / stride < n ? want[i / stride] : GAP); \
} \
\
static void spread##S(T *v, int stride, const T *values, int n) \
{ \
	clear##S(v); \
	for (int i = 0; i < n; i++) \
		v[i * stride] = values[i]; \
} \
\
static void limits##S(void) \
{ \
	static const T values[6] = { -4, -2, -1, 0, 2, 8 }; \
	static const T signs[6] = { -3, -3, -3, -3, 3, 3 }; \
	static const T kept[6] = { 0, 0, -1, 0, 2, 8 }; \
	static const T outside[6] = { -4, -2, -2, 2, 2, 8 }; \
	static const T inside[6] = { -2, -2, -1, 0, 2, 2 }; \
	static const T squares[6] = { -16, -4, -1, 0, 4, 64 }; \
	static const T parts[6] = { -3.25, -2, -0.5, 0, 2.5, 7 }; \
	static const T fractions[6] = { -0.25, 0, -0.5, 0, 0.5, 0 }; \
	const T two = 2, minusTwo = -2, minusOne = -1, three = 3; \
	T a[SIZE], c[SIZE]; \
	vDSP_Length low = 7, high = 7; \
\
	spread##S(a, 2, values, 6); \
	clear##S(c); \
	vDSP_vlim##S(a, 2, &two, &three, c, 3, 6); \
	expect##S("vlim" #S, c, 3, signs, 6); \
	clear##S(c); \
	vDSP_vthrsc##S(a, 2, &two, &three, c, 3, 6); \
	expect##S("vthrsc" #S, c, 3, signs, 6); \
	clear##S(c); \
	vDSP_vthres##S(a, 2, &minusOne, c, 3, 6); \
	expect##S("vthres" #S, c, 3, kept, 6); \
	clear##S(c); \
	vDSP_viclip##S(a, 2, &minusTwo, &two, c, 3, 6); \
	expect##S("viclip" #S, c, 3, outside, 6); \
	clear##S(c); \
	vDSP_vclipc##S(a, 2, &minusTwo, &two, c, 3, 6, &low, &high); \
	expect##S("vclipc" #S, c, 3, inside, 6); \
	check("vclipc" #S " low count", low, 1); \
	check("vclipc" #S " high count", high, 1); \
	clear##S(c); \
	vDSP_vssq##S(a, 2, c, 3, 6); \
	expect##S("vssq" #S, c, 3, squares, 6); \
	spread##S(a, 2, parts, 6); \
	clear##S(c); \
	vDSP_vfrac##S(a, 2, c, 3, 6); \
	expect##S("vfrac" #S, c, 3, fractions, 6); \
\
	clear##S(c); \
	vDSP_vlim##S(a, 2, &two, &three, c, 3, 0); \
	vDSP_vthrsc##S(a, 2, &two, &three, c, 3, 0); \
	vDSP_vthres##S(a, 2, &two, c, 3, 0); \
	vDSP_viclip##S(a, 2, &minusTwo, &two, c, 3, 0); \
	low = high = 7; \
	vDSP_vclipc##S(a, 2, &minusTwo, &two, c, 3, 0, &low, &high); \
	vDSP_vssq##S(a, 2, c, 3, 0); \
	vDSP_vfrac##S(a, 2, c, 3, 0); \
	expect##S("length 0" #S, c, 3, signs, 0); \
	check("vclipc" #S " low count of length 0", low, 0); \
	check("vclipc" #S " high count of length 0", high, 0); \
} \
\
/* the examples of the pages */ \
static void examples##S(void) \
{ \
	static const T a[4] = { -2, -0.5, 0.5, 3 }; \
	static const T lim[4] = { -2, -2, 2, 2 }, thres[4] = { 0, 0, 0.5, 3 }, thrsc[4] = { -1, -1, 1, 1 }; \
	static const T iclip[4] = { -2, -1, 1, 3 }, clipc[4] = { -1, -0.5, 0.5, 1 }; \
	static const T frac[4] = { 0, -0.5, 0.5, 0 }, ssq[4] = { -4, -0.25, 0.25, 9 }; \
	const T zero = 0, one = 1, minusOne = -1, two = 2; \
	T c[SIZE]; \
	vDSP_Length low, high; \
\
	clear##S(c); \
	vDSP_vlim##S(a, 1, &zero, &two, c, 1, 4); \
	expect##S("vlim" #S " example", c, 1, lim, 4); \
	vDSP_vthres##S(a, 1, &zero, c, 1, 4); \
	expect##S("vthres" #S " example", c, 1, thres, 4); \
	vDSP_vthrsc##S(a, 1, &zero, &one, c, 1, 4); \
	expect##S("vthrsc" #S " example", c, 1, thrsc, 4); \
	vDSP_viclip##S(a, 1, &minusOne, &one, c, 1, 4); \
	expect##S("viclip" #S " example", c, 1, iclip, 4); \
	vDSP_vclipc##S(a, 1, &minusOne, &one, c, 1, 4, &low, &high); \
	expect##S("vclipc" #S " example", c, 1, clipc, 4); \
	check("vclipc" #S " example low count", low, 1); \
	check("vclipc" #S " example high count", high, 1); \
	vDSP_vfrac##S(a, 1, c, 1, 4); \
	expect##S("vfrac" #S " example", c, 1, frac, 4); \
	vDSP_vssq##S(a, 1, c, 1, 4); \
	expect##S("vssq" #S " example", c, 1, ssq, 4); \
} \
\
static void generators##S(void) \
{ \
	static const T values[3] = { -4, 4, -8 }, positions[3] = { 0, 2, 6 }; \
	static const T line[7] = { -4, 0, 4, 1, -2, -5, -8 }; \
	static const T ramp[6] = { -2, -1, 0, 1, 2, 3 }; \
	const T start = -2, end = 3; \
	T a[SIZE], b[SIZE], c[SIZE]; \
\
	clear##S(c); \
	vDSP_vgen##S(&start, &end, c, 3, 6); \
	expect##S("vgen" #S, c, 3, ramp, 6); \
	spread##S(a, 2, values, 3); \
	spread##S(b, 3, positions, 3); \
	clear##S(c); \
	vDSP_vgenp##S(a, 2, b, 3, c, 1, 7, 3); \
	expect##S("vgenp" #S, c, 1, line, 7); \
	clear##S(c); \
	vDSP_vgenp##S(a, 2, b, 3, c, 3, 0, 3); \
	expect##S("vgenp" #S " of length 0", c, 3, line, 0); \
\
	/* the examples of the pages */ \
	static const T count[8] = { 0, 1, 2, 3, 4, 5, 6, 7 }, ends[2] = { 0, 100 }, indices[2] = { 0, 4 }; \
	static const T quarters[5] = { 0, 25, 50, 75, 100 }; \
	const T zero = 0, seven = 7; \
	clear##S(c); \
	vDSP_vgen##S(&zero, &seven, c, 1, 8); \
	expect##S("vgen" #S " example", c, 1, count, 8); \
	clear##S(c); \
	vDSP_vgenp##S(ends, 1, indices, 1, c, 1, 5, 2); \
	expect##S("vgenp" #S " example", c, 1, quarters, 5); \
} \
\
static void ramps##S(void) \
{ \
	static const T in0[5] = { 1, -2, 3, 4, -5 }, in1[5] = { -1, -2, 4, 8, -16 }; \
	static const T mono[5] = { -2, 0, 6, 16, -30 }; \
	static const T added[5] = { 97, 99, 105, 115, 69 }; \
	static const T left[5] = { 1, 0, -3, -8, 15 }, right[5] = { -1, 0, -4, -16, 48 }; \
	static const T leftAdded[5] = { 100, 99, 96, 91, 114 }, rightAdded[5] = { 98, 99, 95, 83, 147 }; \
	const T two = 2, minusOne = -1; \
	T a[SIZE], b[SIZE], c[SIZE], d[SIZE], start; \
\
	spread##S(a, 2, in0, 5); \
	spread##S(b, 2, in1, 5); \
	clear##S(c); \
	start = -2; \
	vDSP_vrampmul##S(a, 2, &start, &two, c, 3, 5); \
	expect##S("vrampmul" #S, c, 3, mono, 5); \
	check("vrampmul" #S " start", start, 8); \
	clear##S(c); \
	start = -2; \
	vDSP_vrampmuladd##S(a, 2, &start, &two, c, 3, 5); \
	expect##S("vrampmuladd" #S, c, 3, added, 5); \
	check("vrampmuladd" #S " start", start, 8); \
	clear##S(c); \
	clear##S(d); \
	start = 1; \
	vDSP_vrampmul2##S(a, b, 2, &start, &minusOne, c, d, 3, 5); \
	expect##S("vrampmul2" #S " left", c, 3, left, 5); \
	expect##S("vrampmul2" #S " right", d, 3, right, 5); \
	check("vrampmul2" #S " start", start, -4); \
	clear##S(c); \
	clear##S(d); \
	start = 1; \
	vDSP_vrampmuladd2##S(a, b, 2, &start, &minusOne, c, d, 3, 5); \
	expect##S("vrampmuladd2" #S " left", c, 3, leftAdded, 5); \
	expect##S("vrampmuladd2" #S " right", d, 3, rightAdded, 5); \
	check("vrampmuladd2" #S " start", start, -4); \
\
	clear##S(c); \
	clear##S(d); \
	start = 5; \
	vDSP_vrampmul##S(a, 2, &start, &two, c, 3, 0); \
	vDSP_vrampmuladd##S(a, 2, &start, &two, c, 3, 0); \
	vDSP_vrampmul2##S(a, b, 2, &start, &two, c, d, 3, 0); \
	vDSP_vrampmuladd2##S(a, b, 2, &start, &two, c, d, 3, 0); \
	expect##S("ramps of length 0" #S, c, 3, mono, 0); \
	expect##S("ramps of length 0, second" #S, d, 3, mono, 0); \
	check("start after length 0" #S, start, 5); \
\
	/* the examples of the pages */ \
	static const T input[8] = { 10, 100, 10, 100, 10, 100, 10, 100 }; \
	static const T product[8] = { 0, 100, 20, 300, 40, 500, 60, 700 }; \
	static const T sum[8] = { 1000, 1100, 1020, 1300, 1040, 1500, 1060, 1700 }; \
	const T one = 1; \
	clear##S(c); \
	start = 0; \
	vDSP_vrampmul##S(input, 1, &start, &one, c, 1, 8); \
	expect##S("vrampmul" #S " example", c, 1, product, 8); \
	check("vrampmul" #S " example start", start, 8); \
	for (int i = 0; i < 8; i++) \
		c[i] = 1000; \
	start = 0; \
	vDSP_vrampmuladd##S(input, 1, &start, &one, c, 1, 8); \
	expect##S("vrampmuladd" #S " example", c, 1, sum, 8); \
	check("vrampmuladd" #S " example start", start, 8); \
}

#ifdef DARLING
// No element and one element.
#define DEFINE_VGEN_CHOICE(T, S) \
static void one_element##S(void) \
{ \
	const T start = 2, end = 3; \
	T c[2] = { GAP, GAP }; \
\
	vDSP_vgen##S(&start, &end, c, 1, 0); \
	check("vgen" #S " of length 0", c[0], GAP); \
	vDSP_vgen##S(&start, &end, c, 1, 1); \
	check("vgen" #S " of one element", c[0], 2); \
	check("vgen" #S " of one element, gap", c[1], GAP); \
}

// What the pages leave open.
#define DEFINE_CHOICES(T, S) \
static void choices##S(void) \
{ \
	static const T values[3] = { -4, 4, -8 }, positions[3] = { 1, 3, 7 }; \
	static const T held[9] = { -4, -4, 0, 4, 1, -2, -5, -8, -8 }; \
	static const T first[3] = { -4, -4, -4 }; \
	const T two = 2, minusTwo = -2, three = 3; \
	T a[SIZE], c[SIZE], x; \
	vDSP_Length low, high; \
\
	x = NAN; \
	vDSP_vlim##S(&x, 1, &two, &three, c, 1, 1); \
	check("vlim" #S " of NaN", c[0], -3); \
	vDSP_vthrsc##S(&x, 1, &two, &three, c, 1, 1); \
	check("vthrsc" #S " of NaN", c[0], -3); \
	vDSP_vthres##S(&x, 1, &two, c, 1, 1); \
	check("vthres" #S " of NaN", c[0], 0); \
	vDSP_viclip##S(&x, 1, &minusTwo, &two, c, 1, 1); \
	check("viclip" #S " of NaN", c[0], 2); \
	vDSP_vclipc##S(&x, 1, &minusTwo, &two, c, 1, 1, &low, &high); \
	check_nan("vclipc" #S " of NaN", c[0]); \
	check("vclipc" #S " low count of NaN", low, 0); \
	check("vclipc" #S " high count of NaN", high, 0); \
	x = 0; \
	vDSP_vclipc##S(&x, 1, &two, &minusTwo, c, 1, 1, &low, &high); \
	check("vclipc" #S " with crossed bounds", c[0], 2); \
	x = INFINITY; \
	vDSP_vfrac##S(&x, 1, c, 1, 1); \
	check_nan("vfrac" #S " of infinity", c[0]); \
	x = -3; \
	vDSP_vssq##S(&x, 1, &x, 1, 1); \
	check("vssq" #S " in place", x, -9); \
\
	/* a threshold inside the output is read before it is overwritten */ \
	static const T signs[3] = { 5, 5, -5 }, kept[3] = { 0, 0, 2 }; \
	static const T small[3] = { 0, 0.5, 2 }, below[3] = { -3, -2, 0.5 }, above[2] = { 3, 2.5 }; \
	static const T clippedLow[3] = { -3, -2, 2 }, clippedHigh[2] = { 3, 2.5 }; \
	const T five = 5; \
	T in[3] = { 1, 2, 0 }; \
	vDSP_vlim##S(in, 1, &in[0], &five, in, 1, 3); \
	for (int i = 0; i < 3; i++) \
		check("vlim" #S " over its limit", in[i], signs[i]); \
	T again[3] = { 1, 2, 0 }; \
	vDSP_vthrsc##S(again, 1, &again[0], &five, again, 1, 3); \
	for (int i = 0; i < 3; i++) \
		check("vthrsc" #S " over its threshold", again[i], signs[i]); \
	clear##S(c); \
	c[0] = 1; \
	vDSP_vthres##S(small, 1, &c[0], c, 1, 3); \
	expect##S("vthres" #S " over its threshold", c, 1, kept, 3); \
	clear##S(c); \
	c[0] = -1; \
	vDSP_viclip##S(below, 1, &c[0], &two, c, 1, 3); \
	expect##S("viclip" #S " over its low bound", c, 1, clippedLow, 3); \
	clear##S(c); \
	c[0] = 2; \
	vDSP_viclip##S(above, 1, &minusTwo, &c[0], c, 1, 2); \
	expect##S("viclip" #S " over its high bound", c, 1, clippedHigh, 2); \
\
	spread##S(a, 2, values, 3); \
	clear##S(c); \
	vDSP_vgenp##S(a, 2, positions, 1, c, 1, 9, 3); \
	expect##S("vgenp" #S " outside the positions", c, 1, held, 9); \
	clear##S(c); \
	vDSP_vgenp##S(a, 2, positions, 1, c, 3, 3, 1); \
	expect##S("vgenp" #S " of one point", c, 3, first, 3); \
	clear##S(c); \
	vDSP_vgenp##S(a, 2, positions, 1, c, 3, 3, 0); \
	expect##S("vgenp" #S " of no points", c, 3, first, 0); \
}

#endif

DEFINE_TESTS(float, )
DEFINE_TESTS(double, D)
#ifdef DARLING
DEFINE_CHOICES(float, )
DEFINE_CHOICES(double, D)
DEFINE_VGEN_CHOICE(float, )
DEFINE_VGEN_CHOICE(double, D)
#endif

int main(void)
{
	limits();
	limitsD();
	examples();
	examplesD();
	generators();
	generatorsD();
	ramps();
	rampsD();
#ifdef DARLING
	choices();
	choicesD();
	one_element();
	one_elementD();
#endif
	printf("accelerate_vdsp_clip_ramp: %s\n", failures ? "FAIL" : "OK");
	return failures != 0;
}
