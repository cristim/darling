// CFLAGS: -framework Accelerate -DDARLING=1
// vDSP's 2D FFTs in both precisions, checked against a direct DFT computed here, with the documented scaling and
// the packing of real data that the vDSP Programming Guide draws.
#include <Accelerate/Accelerate.h>
#include <math.h>
#include <stdio.h>

#define LOG2MAX 11
#define MAXN 2048
#define MAXVALUES 8192
#define BUF 20000
#define GAP 99

static int failures;

static double inRe[BUF], inIm[BUF], wantRe[BUF], wantIm[BUF];
static char used[BUF];
// The reference result, one split complex element per entry, row after row.
static double refRe[MAXVALUES], refIm[MAXVALUES];

// Exact in float, so that both precisions have the same input.
static double value(int i)
{
	return ((i * 37 + 11) % 101 - 50) / 64.0;
}

static void dft(int n, const double *xr, const double *xi, double *yr, double *yi, int stride, int direction)
{
	static double c[MAXN], s[MAXN];
	for (int i = 0; i < n; i++) {
		c[i] = cos(2 * M_PI * i / n);
		s[i] = -direction * sin(2 * M_PI * i / n);
	}
	for (int k = 0; k < n; k++) {
		double re = 0, im = 0;
		for (int j = 0, t = 0; j < n; j++, t = (t + k) % n) {
			re += xr[j * stride] * c[t] - xi[j * stride] * s[t];
			im += xr[j * stride] * s[t] + xi[j * stride] * c[t];
		}
		yr[k * stride] = re;
		yi[k * stride] = im;
	}
}

// Split element e of the input is (value(2e), value(2e + 1)), so a real image holds value(i) at its pixel i.
static void reference(int real, int columns, int rows, int direction)
{
	static double xr[MAXVALUES], xi[MAXVALUES], tr[MAXVALUES], ti[MAXVALUES], yr[MAXVALUES], yi[MAXVALUES];
	const int half = columns / 2, len = real ? half : columns;

	for (int e = 0; e < rows * columns; e++) {
		xr[e] = !real ? value(2 * e) : direction == kFFTDirection_Forward ? value(e) : 0;
		xi[e] = !real ? value(2 * e + 1) : 0;
	}
	if (real && direction == kFFTDirection_Inverse) {
		// Unpack into the whole spectrum of a real image.
		for (int r = 0; r < rows; r++) {
			for (int j = 1; j < half; j++) {
				const int at = r * columns + j, mirror = (rows - r) % rows * columns + columns - j;
				xr[at] = xr[mirror] = value(2 * (r * half + j));
				xi[at] = value(2 * (r * half + j) + 1);
				xi[mirror] = -xi[at];
			}
		}
		for (int side = 0; side < 2; side++) {
			const int column = side * half;
			xr[column] = value(side);
			if (rows > 1)
				xr[rows / 2 * columns + column] = value(2 * half + side);
			for (int k = 1; k < rows / 2; k++) {
				const int at = k * columns + column, mirror = (rows - k) * columns + column;
				xr[at] = xr[mirror] = value(2 * (2 * k * half) + side);
				xi[at] = value(2 * ((2 * k + 1) * half) + side);
				xi[mirror] = -xi[at];
			}
		}
	}

	for (int r = 0; r < rows; r++)
		dft(columns, xr + r * columns, xi + r * columns, tr + r * columns, ti + r * columns, 1, direction);
	for (int j = 0; j < columns; j++)
		dft(rows, tr + j, ti + j, yr + j, yi + j, columns, direction);

	for (int r = 0; r < rows; r++) {
		for (int j = 0; j < len; j++) {
			const int at = r * len + j, from = r * columns + j;
			if (!real) {
				refRe[at] = yr[from];
				refIm[at] = yi[from];
			} else if (direction == kFFTDirection_Inverse) {
				refRe[at] = yr[r * columns + 2 * j];
				refIm[at] = yr[r * columns + 2 * j + 1];
			} else if (j > 0) {
				refRe[at] = 2 * yr[from];
				refIm[at] = 2 * yi[from];
			} else {
				// Columns 0 and columns / 2 are packed down the rows: element 0, rows / 2, then pairs.
				const int k = r < 2 ? r * (rows / 2) : r / 2;
				const double *part = r >= 2 && r % 2 ? yi : yr;
				refRe[at] = 2 * part[k * columns];
				refIm[at] = 2 * part[k * columns + half];
			}
		}
	}
}

static void prepare(int len, int rows, int ia0, int ia1, int ic0, int ic1)
{
	for (int i = 0; i < BUF; i++) {
		inRe[i] = inIm[i] = wantRe[i] = wantIm[i] = GAP;
		used[i] = 0;
	}
	for (int r = 0; r < rows; r++) {
		for (int j = 0; j < len; j++) {
			inRe[r * ia1 + j * ia0] = value(2 * (r * len + j));
			inIm[r * ia1 + j * ia0] = value(2 * (r * len + j) + 1);
			wantRe[r * ic1 + j * ic0] = refRe[r * len + j];
			wantIm[r * ic1 + j * ic0] = refIm[r * len + j];
			used[r * ic1 + j * ic0] = 1;
		}
	}
}

static void require(const char *what, int n, int ok)
{
	if (!ok && failures++ < 20)
		printf("FAIL %s, size %d\n", what, n);
}

#ifdef DARLING
#define OURS 1
#else
#define OURS 0
#endif

// form: bit 0 temporary buffer, bit 1 out of place.
#define DEFINE_TESTS(T, S, SPLIT, SETUP, EPS) \
static T ar##S[BUF], ai##S[BUF], cr##S[BUF], ci##S[BUF], tr##S[MAXVALUES], ti##S[MAXVALUES]; \
\
static void forms##S(SETUP setup, int real, int log2n0, int log2n1, int direction) \
{ \
	const int columns = 1 << log2n0, rows = 1 << log2n1, len = real ? columns / 2 : columns; \
	SPLIT a = { ar##S, ai##S }, c = { cr##S, ci##S }, t = { tr##S, ti##S }; \
\
	for (int form = 0; form < 4; form++) { \
		/* The float zipt page names its strides the other way round; our reading is only checked here. */ \
		if (!OURS && !real && form == 1 && sizeof(T) == sizeof(float)) \
			continue; \
		for (int layout = 0; layout < 3; layout++) { \
			const int out = form & 2; \
			const int ia0 = layout + 1, ia1 = layout == 1 ? len * ia0 + 3 : len * ia0; \
			const int ic0 = out && layout == 1 ? 1 : ia0, ic1 = out && layout == 1 ? len + 1 : ia1; \
			/* A column stride of 0 asks for the default; for real data that default is our reading. */ \
			const int zero = layout != 1 && (!real || OURS); \
			const int pa1 = zero ? 0 : ia1, pc1 = zero ? 0 : ic1; \
			char what[64]; \
			snprintf(what, sizeof(what), "%s%s form %d layout %d dir %d rows %d", \
			         real ? "real" : "complex", #S, form, layout, direction, rows); \
			prepare(len, rows, ia0, ia1, ic0, ic1); \
			for (int i = 0; i < BUF; i++) { \
				ar##S[i] = (T) inRe[i]; \
				ai##S[i] = (T) inIm[i]; \
				cr##S[i] = ci##S[i] = GAP; \
			} \
			if (!real) { \
				switch (form) { \
				case 0: vDSP_fft2d_zip##S(setup, &a, ia0, pa1, log2n0, log2n1, direction); break; \
				case 1: vDSP_fft2d_zipt##S(setup, &a, ia0, pa1, &t, log2n0, log2n1, direction); break; \
				case 2: vDSP_fft2d_zop##S(setup, &a, ia0, pa1, &c, ic0, pc1, log2n0, log2n1, direction); break; \
				case 3: vDSP_fft2d_zopt##S(setup, &a, ia0, pa1, &c, ic0, pc1, &t, log2n0, log2n1, direction); break; \
				} \
			} else { \
				switch (form) { \
				case 0: vDSP_fft2d_zrip##S(setup, &a, ia0, pa1, log2n0, log2n1, direction); break; \
				case 1: vDSP_fft2d_zript##S(setup, &a, ia0, pa1, &t, log2n0, log2n1, direction); break; \
				case 2: vDSP_fft2d_zrop##S(setup, &a, ia0, pa1, &c, ic0, pc1, log2n0, log2n1, direction); break; \
				case 3: vDSP_fft2d_zropt##S(setup, &a, ia0, pa1, &c, ic0, pc1, &t, log2n0, log2n1, direction); break; \
				} \
			} \
			for (int i = 0; i < BUF; i++) { \
				const double re = out ? cr##S[i] : ar##S[i], im = out ? ci##S[i] : ai##S[i]; \
				const double limit = used[i] ? EPS * rows * columns : 0; \
				require(what, columns, fabs(re - wantRe[i]) <= limit && fabs(im - wantIm[i]) <= limit); \
				if (out) \
					require(what, columns, ar##S[i] == (T) inRe[i] && ai##S[i] == (T) inIm[i]); \
			} \
		} \
	} \
} \
\
static void exact##S(SETUP setup, int log2n0, int log2n1) \
{ \
	const int columns = 1 << log2n0, rows = 1 << log2n1; \
	SPLIT a = { ar##S, ai##S }; \
\
	for (int real = 0; real < 2; real++) { \
		const int len = real ? columns / 2 : columns; \
		for (int constant = 0; constant < 2; constant++) { \
			for (int e = 0; e < rows * len; e++) { \
				ar##S[e] = constant || e == 0; \
				ai##S[e] = constant && real; \
			} \
			if (real) \
				vDSP_fft2d_zrip##S(setup, &a, 1, len, log2n0, log2n1, kFFTDirection_Forward); \
			else \
				vDSP_fft2d_zip##S(setup, &a, 1, len, log2n0, log2n1, kFFTDirection_Forward); \
			for (int r = 0; r < rows; r++) { \
				for (int j = 0; j < len; j++) { \
					const int e = r * len + j; \
					T re = real ? 2 : 1, im = 0; \
					if (constant) \
						re = e == 0 ? (real ? 2 : 1) * rows * columns : 0; \
					else if (real && j == 0) \
						re = im = r < 2 || r % 2 == 0 ? 2 : 0; \
					require(constant ? "constant" #S : "impulse" #S, columns, ar##S[e] == re && ai##S[e] == im); \
				} \
			} \
		} \
\
		/* forward then inverse */ \
		const int scale = (real ? 2 : 1) * rows * columns; \
		for (int e = 0; e < rows * len; e++) { \
			ar##S[e] = (T) value(2 * e); \
			ai##S[e] = (T) value(2 * e + 1); \
		} \
		for (int direction = 1; direction >= -1; direction -= 2) { \
			if (real) \
				vDSP_fft2d_zrip##S(setup, &a, 1, len, log2n0, log2n1, direction); \
			else \
				vDSP_fft2d_zip##S(setup, &a, 1, len, log2n0, log2n1, direction); \
		} \
		for (int e = 0; e < rows * len; e++) \
			require("round trip" #S, columns, \
			        fabs(ar##S[e] - scale * value(2 * e)) <= EPS * scale * rows * columns && \
			        fabs(ai##S[e] - scale * value(2 * e + 1)) <= EPS * scale * rows * columns); \
	} \
}

DEFINE_TESTS(float, , DSPSplitComplex, FFTSetup, 2e-6)
DEFINE_TESTS(double, D, DSPDoubleSplitComplex, FFTSetupD, 1e-12)

#ifdef DARLING
// A size the setup was not made for leaves the data alone: our choice.
#define DEFINE_CHOICES(T, S, SPLIT, SETUP) \
static void choices##S(SETUP setup) \
{ \
	T re[4] = { 1, 2, 3, 4 }, im[4] = { 5, 6, 7, 8 }, outRe[4] = { GAP, GAP, GAP, GAP }, outIm[4] = { GAP, GAP, GAP, GAP }; \
	SPLIT a = { re, im }, c = { outRe, outIm }; \
\
	vDSP_fft2d_zip##S(setup, &a, 1, 0, 1, LOG2MAX + 1, kFFTDirection_Forward); \
	vDSP_fft2d_zrip##S(setup, &a, 1, 0, LOG2MAX + 1, 1, kFFTDirection_Forward); \
	vDSP_fft2d_zop##S(setup, &a, 1, 0, &c, 1, 0, LOG2MAX + 1, 1, kFFTDirection_Forward); \
	vDSP_fft2d_zrop##S(setup, &a, 1, 0, &c, 1, 0, 1, LOG2MAX + 1, kFFTDirection_Forward); \
	for (int i = 0; i < 4; i++) \
		require("refused size" #S, i, outRe[i] == GAP && outIm[i] == GAP && re[i] == i + 1 && im[i] == i + 5); \
}

DEFINE_CHOICES(float, , DSPSplitComplex, FFTSetup)
DEFINE_CHOICES(double, D, DSPDoubleSplitComplex, FFTSetupD)
#endif

static void sizes(FFTSetup setup, FFTSetupD setupD, int log2n0, int log2n1)
{
	for (int real = 0; real < 2; real++) {
		for (int direction = -1; direction <= 1; direction += 2) {
			reference(real, 1 << log2n0, 1 << log2n1, direction);
			forms(setup, real, log2n0, log2n1, direction);
			formsD(setupD, real, log2n0, log2n1, direction);
		}
	}
	exact(setup, log2n0, log2n1);
	exactD(setupD, log2n0, log2n1);
}

int main(void)
{
	FFTSetup setup = vDSP_create_fftsetup(LOG2MAX, kFFTRadix2);
	FFTSetupD setupD = vDSP_create_fftsetupD(LOG2MAX, kFFTRadix2);
	if (!setup || !setupD) {
		printf("FAIL: no FFT setup\n");
		return 1;
	}

	for (int log2n0 = 1; log2n0 <= 5; log2n0++)
		for (int log2n1 = 1; log2n1 <= 5; log2n1++)
			sizes(setup, setupD, log2n0, log2n1);
	sizes(setup, setupD, LOG2MAX, 1);
	sizes(setup, setupD, 1, LOG2MAX);

#ifdef DARLING
	choices(setup);
	choicesD(setupD);
#endif

	vDSP_destroy_fftsetup(setup);
	vDSP_destroy_fftsetupD(setupD);

	if (failures) {
		printf("%d failures\n", failures);
		return 1;
	}
	printf("OK\n");
	return 0;
}
