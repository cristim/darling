// CFLAGS: -framework Accelerate -DDARLING=1
// vDSP's 1D FFTs: double precision, out-of-place, buffered and multiple-signal forms, checked against a direct
// DFT computed here, with the documented scaling and packing.
#include <Accelerate/Accelerate.h>
#include <math.h>
#include <stdio.h>

#define LOG2MAX 11
#define MAXN 2048
#define BUF 8192
#define SIGNALS 3
#define GAP 99

static int failures;

static double inRe[BUF], inIm[BUF], wantRe[BUF], wantIm[BUF];
static char used[BUF];
static double refRe[SIGNALS][MAXN], refIm[SIGNALS][MAXN];

// Exact in float, so that both precisions have the same input.
static double value(int i)
{
	return ((i * 37 + 11) % 101 - 50) / 64.0;
}

static void dft(int n, const double *xr, const double *xi, double *yr, double *yi, int direction)
{
	static double c[MAXN], s[MAXN];
	for (int i = 0; i < n; i++) {
		c[i] = cos(2 * M_PI * i / n);
		s[i] = -direction * sin(2 * M_PI * i / n);
	}
	for (int k = 0; k < n; k++) {
		double re = 0, im = 0;
		for (int j = 0, t = 0; j < n; j++, t = (t + k) % n) {
			re += xr[j] * c[t] - xi[j] * s[t];
			im += xr[j] * s[t] + xi[j] * c[t];
		}
		yr[k] = re;
		yi[k] = im;
	}
}

// Split element j of signal m starts as (value(5000 m + 2j), value(5000 m + 2j + 1)) in every case.
static void reference(int real, int n, int m, int direction)
{
	static double xr[MAXN], xi[MAXN], yr[MAXN], yi[MAXN];
	const int base = 5000 * m;

	if (!real) {
		for (int j = 0; j < n; j++) {
			xr[j] = value(base + 2 * j);
			xi[j] = value(base + 2 * j + 1);
		}
		dft(n, xr, xi, refRe[m], refIm[m], direction);
	} else if (direction == kFFTDirection_Forward) {
		for (int i = 0; i < n; i++) {
			xr[i] = value(base + i);
			xi[i] = 0;
		}
		dft(n, xr, xi, yr, yi, direction);
		// DC and Nyquist are real and share element 0.
		refRe[m][0] = 2 * yr[0];
		refIm[m][0] = 2 * yr[n / 2];
		for (int k = 1; k < n / 2; k++) {
			refRe[m][k] = 2 * yr[k];
			refIm[m][k] = 2 * yi[k];
		}
	} else {
		xr[0] = value(base);
		xr[n / 2] = value(base + 1);
		xi[0] = xi[n / 2] = 0;
		for (int k = 1; k < n / 2; k++) {
			xr[k] = xr[n - k] = value(base + 2 * k);
			xi[k] = value(base + 2 * k + 1);
			xi[n - k] = -xi[k];
		}
		dft(n, xr, xi, yr, yi, direction);
		for (int j = 0; j < n / 2; j++) {
			refRe[m][j] = yr[2 * j];
			refIm[m][j] = yr[2 * j + 1];
		}
	}
}

static void prepare(int len, int signals, int ia, int ima, int ic, int imc)
{
	for (int i = 0; i < BUF; i++) {
		inRe[i] = inIm[i] = wantRe[i] = wantIm[i] = GAP;
		used[i] = 0;
	}
	for (int m = 0; m < signals; m++) {
		for (int j = 0; j < len; j++) {
			inRe[m * ima + j * ia] = value(5000 * m + 2 * j);
			inIm[m * ima + j * ia] = value(5000 * m + 2 * j + 1);
			wantRe[m * imc + j * ic] = refRe[m][j];
			wantIm[m * imc + j * ic] = refIm[m][j];
			used[m * imc + j * ic] = 1;
		}
	}
}

static void compare(const char *what, int n, int i, double re, double im, double tolerance)
{
	const double limit = used[i] ? tolerance : 0;
	if (!(fabs(re - wantRe[i]) <= limit && fabs(im - wantIm[i]) <= limit)) {
		if (failures++ < 20)
			printf("FAIL %s, n %d, index %d: got (%.9g, %.9g), want (%.9g, %.9g)\n",
			       what, n, i, re, im, wantRe[i], wantIm[i]);
	}
}

static void require(const char *what, int n, int ok)
{
	if (!ok && failures++ < 20)
		printf("FAIL %s, n %d\n", what, n);
}

// form: bit 0 temporary buffer, bit 1 out of place, bit 2 multiple signals.
// Rounding grows with log2 n and the values with n, so the tolerance is EPS times n.
#define DEFINE_TESTS(T, S, SPLIT, SETUP, EPS) \
static T ar##S[BUF], ai##S[BUF], cr##S[BUF], ci##S[BUF], tr##S[MAXN], ti##S[MAXN]; \
\
static void forms##S(SETUP setup, int real, int log2n, int direction, int signals) \
{ \
	const int n = 1 << log2n, len = real ? n / 2 : n; \
	SPLIT a = { ar##S, ai##S }, c = { cr##S, ci##S }, t = { tr##S, ti##S }; \
\
	for (int form = 0; form < 8; form++) { \
		const int buffered = form & 1, out = form & 2, multiple = form & 4; \
		/* The pages give 4 points as the least for these. */ \
		if (multiple && n < 4 && (real || buffered)) \
			continue; \
		for (int stride = 1; stride <= 3; stride += 2) { \
			const int ia = stride, ic = out ? (stride == 1 ? 1 : 2) : stride; \
			const int ima = len * ia + 2, imc = out ? len * ic + 3 : ima; \
			const int m = multiple ? signals : 1; \
			char what[64]; \
			snprintf(what, sizeof(what), "%s form %d%s stride %d dir %d", \
			         real ? "real" : "complex", form, #S, stride, direction); \
			prepare(len, m, ia, ima, ic, imc); \
			for (int i = 0; i < BUF; i++) { \
				ar##S[i] = (T) inRe[i]; \
				ai##S[i] = (T) inIm[i]; \
				cr##S[i] = ci##S[i] = GAP; \
			} \
			if (!real) { \
				switch (form) { \
				case 0: vDSP_fft_zip##S(setup, &a, ia, log2n, direction); break; \
				case 1: vDSP_fft_zipt##S(setup, &a, ia, &t, log2n, direction); break; \
				case 2: vDSP_fft_zop##S(setup, &a, ia, &c, ic, log2n, direction); break; \
				case 3: vDSP_fft_zopt##S(setup, &a, ia, &c, ic, &t, log2n, direction); break; \
				case 4: vDSP_fftm_zip##S(setup, &a, ia, ima, log2n, m, direction); break; \
				case 5: vDSP_fftm_zipt##S(setup, &a, ia, ima, &t, log2n, m, direction); break; \
				case 6: vDSP_fftm_zop##S(setup, &a, ia, ima, &c, ic, imc, log2n, m, direction); break; \
				case 7: vDSP_fftm_zopt##S(setup, &a, ia, ima, &c, ic, imc, &t, log2n, m, direction); break; \
				} \
			} else { \
				switch (form) { \
				case 0: vDSP_fft_zrip##S(setup, &a, ia, log2n, direction); break; \
				case 1: vDSP_fft_zript##S(setup, &a, ia, &t, log2n, direction); break; \
				case 2: vDSP_fft_zrop##S(setup, &a, ia, &c, ic, log2n, direction); break; \
				case 3: vDSP_fft_zropt##S(setup, &a, ia, &c, ic, &t, log2n, direction); break; \
				case 4: vDSP_fftm_zrip##S(setup, &a, ia, ima, log2n, m, direction); break; \
				case 5: vDSP_fftm_zript##S(setup, &a, ia, ima, &t, log2n, m, direction); break; \
				case 6: vDSP_fftm_zrop##S(setup, &a, ia, ima, &c, ic, imc, log2n, m, direction); break; \
				case 7: vDSP_fftm_zropt##S(setup, &a, ia, ima, &c, ic, imc, &t, log2n, m, direction); break; \
				} \
			} \
			for (int i = 0; i < BUF; i++) { \
				compare(what, n, i, out ? cr##S[i] : ar##S[i], out ? ci##S[i] : ai##S[i], EPS * n); \
				if (out) \
					require(what, n, ar##S[i] == (T) inRe[i] && ai##S[i] == (T) inIm[i]); \
			} \
		} \
	} \
} \
\
static void exact##S(SETUP setup, int log2n) \
{ \
	const int n = 1 << log2n; \
	SPLIT a = { ar##S, ai##S }; \
\
	for (int direction = -1; direction <= 1; direction += 2) { \
		for (int i = 0; i < n; i++) { \
			ar##S[i] = i == 0; \
			ai##S[i] = 0; \
		} \
		vDSP_fft_zip##S(setup, &a, 1, log2n, direction); \
		for (int i = 0; i < n; i++) \
			require("impulse" #S, n, ar##S[i] == 1 && ai##S[i] == 0); \
		for (int i = 0; i < n; i++) { \
			ar##S[i] = 1; \
			ai##S[i] = 0; \
		} \
		vDSP_fft_zip##S(setup, &a, 1, log2n, direction); \
		for (int i = 0; i < n; i++) \
			require("constant" #S, n, ar##S[i] == (i == 0 ? n : 0) && ai##S[i] == 0); \
	} \
	/* real input: an impulse, a constant (DC only) and an alternating one (Nyquist only) */ \
	for (int kind = 0; kind < 3; kind++) { \
		for (int i = 0; i < n / 2; i++) { \
			ar##S[i] = kind == 0 ? i == 0 : 1; \
			ai##S[i] = kind == 0 ? 0 : kind == 1 ? 1 : -1; \
		} \
		vDSP_fft_zrip##S(setup, &a, 1, log2n, kFFTDirection_Forward); \
		for (int i = 0; i < n / 2; i++) { \
			const T re = kind == 0 ? 2 : kind == 1 && i == 0 ? 2 * n : 0; \
			const T im = i != 0 ? 0 : kind == 0 ? 2 : kind == 2 ? 2 * n : 0; \
			require("real packing" #S, n, ar##S[i] == re && ai##S[i] == im); \
		} \
	} \
} \
\
static void roundTrip##S(SETUP setup, int log2n, int stride) \
{ \
	const int n = 1 << log2n; \
	SPLIT a = { ar##S, ai##S }; \
\
	for (int real = 0; real < 2; real++) { \
		const int len = real ? n / 2 : n, scale = real ? 2 * n : n; \
		for (int i = 0; i < len; i++) { \
			ar##S[i * stride] = (T) value(2 * i); \
			ai##S[i * stride] = (T) value(2 * i + 1); \
		} \
		if (real) { \
			vDSP_fft_zrip##S(setup, &a, stride, log2n, kFFTDirection_Forward); \
			vDSP_fft_zrip##S(setup, &a, stride, log2n, kFFTDirection_Inverse); \
		} else { \
			vDSP_fft_zip##S(setup, &a, stride, log2n, kFFTDirection_Forward); \
			vDSP_fft_zip##S(setup, &a, stride, log2n, kFFTDirection_Inverse); \
		} \
		for (int i = 0; i < len; i++) \
			require("round trip" #S, n, \
			        fabs(ar##S[i * stride] - scale * value(2 * i)) <= EPS * n * n && \
			        fabs(ai##S[i * stride] - scale * value(2 * i + 1)) <= EPS * n * n); \
	} \
}

DEFINE_TESTS(float, , DSPSplitComplex, FFTSetup, 2e-6)
DEFINE_TESTS(double, D, DSPDoubleSplitComplex, FFTSetupD, 1e-12)

#ifdef DARLING
// Our choices for arguments the pages say nothing about.
#define DEFINE_CHOICES(T, S, SPLIT, SETUP) \
static void choices##S(SETUP setup) \
{ \
	T re[4] = { 1, 2, 3, 4 }, im[4] = { 5, 6, 7, 8 }, outRe[4] = { GAP, GAP, GAP, GAP }, outIm[4] = { GAP, GAP, GAP, GAP }; \
	SPLIT a = { re, im }, c = { outRe, outIm }; \
\
	vDSP_fft_zop##S(setup, &a, 1, &c, 1, LOG2MAX + 1, kFFTDirection_Forward); \
	vDSP_fft_zrop##S(setup, &a, 1, &c, 1, LOG2MAX + 1, kFFTDirection_Forward); \
	vDSP_fft_zrop##S(setup, &a, 1, &c, 1, 0, kFFTDirection_Forward); \
	vDSP_fftm_zop##S(setup, &a, 1, 2, &c, 1, 2, LOG2MAX + 1, 2, kFFTDirection_Forward); \
	vDSP_fft_zip##S(setup, &a, 1, LOG2MAX + 1, kFFTDirection_Forward); \
	vDSP_fft_zrip##S(setup, &a, 1, 0, kFFTDirection_Forward); \
	for (int i = 0; i < 4; i++) \
		require("refused Log2N" #S, i, outRe[i] == GAP && outIm[i] == GAP && re[i] == i + 1 && im[i] == i + 5); \
	vDSP_fft_zop##S(setup, &a, 1, &c, 1, 0, kFFTDirection_Forward); \
	require("zop of one value" #S, 1, outRe[0] == 1 && outIm[0] == 5 && outRe[1] == GAP); \
	/* the same vector for input and output: 1 2 3 4 + i 5 6 7 8 */ \
	vDSP_fft_zop##S(setup, &a, 1, &a, 1, 2, kFFTDirection_Forward); \
	require("zop in place" #S, 4, re[0] == 10 && im[0] == 26 && re[2] == -2 && im[2] == -2); \
}

DEFINE_CHOICES(float, , DSPSplitComplex, FFTSetup)
DEFINE_CHOICES(double, D, DSPDoubleSplitComplex, FFTSetupD)
#endif

int main(void)
{
	FFTSetup setup = vDSP_create_fftsetup(LOG2MAX, kFFTRadix2);
	FFTSetupD setupD = vDSP_create_fftsetupD(LOG2MAX, kFFTRadix2);
	if (!setup || !setupD) {
		printf("FAIL: no FFT setup\n");
		return 1;
	}

	for (int log2n = 1; log2n <= LOG2MAX; log2n++) {
		const int n = 1 << log2n, signals = n <= 256 ? SIGNALS : 1;
		for (int real = 0; real < 2; real++) {
			for (int direction = -1; direction <= 1; direction += 2) {
				for (int m = 0; m < signals; m++)
					reference(real, n, m, direction);
				forms(setup, real, log2n, direction, signals);
				formsD(setupD, real, log2n, direction, signals);
			}
		}
		exact(setup, log2n);
		exactD(setupD, log2n);
		for (int stride = 1; stride <= 3; stride += 2) {
			roundTrip(setup, log2n, stride);
			roundTripD(setupD, log2n, stride);
		}
	}

#ifdef DARLING
	choices(setup);
	choicesD(setupD);
	require("radix 3 setup", 0, vDSP_create_fftsetupD(4, kFFTRadix3) == NULL);
	require("setup too large", 31, vDSP_create_fftsetupD(31, kFFTRadix2) == NULL);
	vDSP_destroy_fftsetupD(NULL);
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
