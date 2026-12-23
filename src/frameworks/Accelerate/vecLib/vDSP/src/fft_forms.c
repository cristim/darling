/*
 This file is part of Darling.

 Copyright (C) 2026 Darling Developers

 Darling is free software: you can redistribute it and/or modify
 it under the terms of the GNU General Public License as published by
 the Free Software Foundation, either version 3 of the License, or
 (at your option) any later version.

 Darling is distributed in the hope that it will be useful,
 but WITHOUT ANY WARRANTY; without even the implied warranty of
 MERCHANTABILITY or FITNESS FOR A PARTICULAR PURPOSE.  See the
 GNU General Public License for more details.

 You should have received a copy of the GNU General Public License
 along with Darling.  If not, see <http://www.gnu.org/licenses/>.
*/

// The other forms of the FFT, all made from the in-place 1D ones so that they give the same results.
#include <vDSP/vDSP.h>

// Both setup structures begin with their log2n. Checked before anything is written.
static int allows(const void* setup, vDSP_Length log2n)
{
	return setup && log2n <= *(const vDSP_Length*) setup;
}

// The temporary buffers go unused: the in-place transforms need no memory from the caller.
#define DEFINE_FFT_COPIES(S, SPLIT, SETUP) \
static void copy##S(const SPLIT* a, vDSP_Stride ia, const SPLIT* c, vDSP_Stride ic, vDSP_Length n) \
{ \
	for (vDSP_Length i = 0; i < n; i++) \
	{ \
		c->realp[(vDSP_Stride) i * ic] = a->realp[(vDSP_Stride) i * ia]; \
		c->imagp[(vDSP_Stride) i * ic] = a->imagp[(vDSP_Stride) i * ia]; \
	} \
} \
\
void vDSP_fft_zop##S(SETUP setup, const SPLIT* a, vDSP_Stride ia, const SPLIT* c, vDSP_Stride ic, \
                     vDSP_Length log2n, FFTDirection direction) \
{ \
	if (!a || !c || !allows(setup, log2n)) \
		return; \
	copy##S(a, ia, c, ic, (vDSP_Length) 1 << log2n); \
	vDSP_fft_zip##S(setup, c, ic, log2n, direction); \
} \
\
void vDSP_fft_zrop##S(SETUP setup, const SPLIT* a, vDSP_Stride ia, const SPLIT* c, vDSP_Stride ic, \
                      vDSP_Length log2n, FFTDirection direction) \
{ \
	if (!a || !c || log2n == 0 || !allows(setup, log2n)) \
		return; \
	copy##S(a, ia, c, ic, (vDSP_Length) 1 << (log2n - 1)); \
	vDSP_fft_zrip##S(setup, c, ic, log2n, direction); \
} \
\
void vDSP_fft_zipt##S(SETUP setup, const SPLIT* c, vDSP_Stride ic, const SPLIT* buffer, \
                      vDSP_Length log2n, FFTDirection direction) \
{ \
	(void) buffer; \
	vDSP_fft_zip##S(setup, c, ic, log2n, direction); \
} \
\
void vDSP_fft_zript##S(SETUP setup, const SPLIT* c, vDSP_Stride ic, const SPLIT* buffer, \
                       vDSP_Length log2n, FFTDirection direction) \
{ \
	(void) buffer; \
	vDSP_fft_zrip##S(setup, c, ic, log2n, direction); \
} \
\
void vDSP_fft_zopt##S(SETUP setup, const SPLIT* a, vDSP_Stride ia, const SPLIT* c, vDSP_Stride ic, \
                      const SPLIT* buffer, vDSP_Length log2n, FFTDirection direction) \
{ \
	(void) buffer; \
	vDSP_fft_zop##S(setup, a, ia, c, ic, log2n, direction); \
} \
\
void vDSP_fft_zropt##S(SETUP setup, const SPLIT* a, vDSP_Stride ia, const SPLIT* c, vDSP_Stride ic, \
                       const SPLIT* buffer, vDSP_Length log2n, FFTDirection direction) \
{ \
	(void) buffer; \
	vDSP_fft_zrop##S(setup, a, ia, c, ic, log2n, direction); \
}

// M signals, IM elements apart.
#define DEFINE_FFT_MULTIPLE(S, SPLIT, SETUP) \
static SPLIT at##S(const SPLIT* v, vDSP_Stride offset) \
{ \
	const SPLIT moved = { v->realp + offset, v->imagp + offset }; \
	return moved; \
} \
\
void vDSP_fftm_zip##S(SETUP setup, const SPLIT* c, vDSP_Stride ic, vDSP_Stride im, \
                      vDSP_Length log2n, vDSP_Length m, FFTDirection direction) \
{ \
	if (!c) \
		return; \
	for (vDSP_Length i = 0; i < m; i++) \
	{ \
		const SPLIT signal = at##S(c, (vDSP_Stride) i * im); \
		vDSP_fft_zip##S(setup, &signal, ic, log2n, direction); \
	} \
} \
\
void vDSP_fftm_zop##S(SETUP setup, const SPLIT* a, vDSP_Stride ia, vDSP_Stride ima, \
                      const SPLIT* c, vDSP_Stride ic, vDSP_Stride imc, \
                      vDSP_Length log2n, vDSP_Length m, FFTDirection direction) \
{ \
	if (!a || !c) \
		return; \
	for (vDSP_Length i = 0; i < m; i++) \
	{ \
		const SPLIT input = at##S(a, (vDSP_Stride) i * ima), output = at##S(c, (vDSP_Stride) i * imc); \
		vDSP_fft_zop##S(setup, &input, ia, &output, ic, log2n, direction); \
	} \
} \
\
void vDSP_fftm_zipt##S(SETUP setup, const SPLIT* c, vDSP_Stride ic, vDSP_Stride im, const SPLIT* buffer, \
                       vDSP_Length log2n, vDSP_Length m, FFTDirection direction) \
{ \
	(void) buffer; \
	vDSP_fftm_zip##S(setup, c, ic, im, log2n, m, direction); \
} \
\
void vDSP_fftm_zopt##S(SETUP setup, const SPLIT* a, vDSP_Stride ia, vDSP_Stride ima, \
                       const SPLIT* c, vDSP_Stride ic, vDSP_Stride imc, const SPLIT* buffer, \
                       vDSP_Length log2n, vDSP_Length m, FFTDirection direction) \
{ \
	(void) buffer; \
	vDSP_fftm_zop##S(setup, a, ia, ima, c, ic, imc, log2n, m, direction); \
}

// The real forms: each signal is 2^(log2n - 1) split complex elements.
#define DEFINE_FFT_MULTIPLE_REAL(S, SPLIT, SETUP) \
void vDSP_fftm_zrip##S(SETUP setup, const SPLIT* c, vDSP_Stride ic, vDSP_Stride im, \
                       vDSP_Length log2n, vDSP_Length m, FFTDirection direction) \
{ \
	if (!c) \
		return; \
	for (vDSP_Length i = 0; i < m; i++) \
	{ \
		const SPLIT signal = at##S(c, (vDSP_Stride) i * im); \
		vDSP_fft_zrip##S(setup, &signal, ic, log2n, direction); \
	} \
} \
\
void vDSP_fftm_zrop##S(SETUP setup, const SPLIT* a, vDSP_Stride ia, vDSP_Stride ima, \
                       const SPLIT* c, vDSP_Stride ic, vDSP_Stride imc, \
                       vDSP_Length log2n, vDSP_Length m, FFTDirection direction) \
{ \
	if (!a || !c) \
		return; \
	for (vDSP_Length i = 0; i < m; i++) \
	{ \
		const SPLIT input = at##S(a, (vDSP_Stride) i * ima), output = at##S(c, (vDSP_Stride) i * imc); \
		vDSP_fft_zrop##S(setup, &input, ia, &output, ic, log2n, direction); \
	} \
} \
\
void vDSP_fftm_zript##S(SETUP setup, const SPLIT* c, vDSP_Stride ic, vDSP_Stride im, const SPLIT* buffer, \
                        vDSP_Length log2n, vDSP_Length m, FFTDirection direction) \
{ \
	(void) buffer; \
	vDSP_fftm_zrip##S(setup, c, ic, im, log2n, m, direction); \
} \
\
void vDSP_fftm_zropt##S(SETUP setup, const SPLIT* a, vDSP_Stride ia, vDSP_Stride ima, \
                        const SPLIT* c, vDSP_Stride ic, vDSP_Stride imc, const SPLIT* buffer, \
                        vDSP_Length log2n, vDSP_Length m, FFTDirection direction) \
{ \
	(void) buffer; \
	vDSP_fftm_zrop##S(setup, a, ia, ima, c, ic, imc, log2n, m, direction); \
}

// A matrix has 2^log2n0 columns, ic0 apart, and 2^log2n1 rows, ic1 apart.
// GUESS: a column stride of 0 means ic0 times the columns, for the output matrix too (the pages name ia0 there).
// GUESS: the float zipt page names its two strides ic1, ic0; they are taken in the order of all the other forms.
#define DEFINE_FFT_2D(S, SPLIT, SETUP) \
void vDSP_fft2d_zip##S(SETUP setup, const SPLIT* c, vDSP_Stride ic0, vDSP_Stride ic1, \
                       vDSP_Length log2n0, vDSP_Length log2n1, FFTDirection direction) \
{ \
	if (!c || !allows(setup, log2n0) || !allows(setup, log2n1)) \
		return; \
	const vDSP_Length columns = (vDSP_Length) 1 << log2n0, rows = (vDSP_Length) 1 << log2n1; \
	if (ic1 == 0) \
		ic1 = ic0 * (vDSP_Stride) columns; \
	vDSP_fftm_zip##S(setup, c, ic0, ic1, log2n0, rows, direction); \
	vDSP_fftm_zip##S(setup, c, ic1, ic0, log2n1, columns, direction); \
} \
\
void vDSP_fft2d_zop##S(SETUP setup, const SPLIT* a, vDSP_Stride ia0, vDSP_Stride ia1, \
                       const SPLIT* c, vDSP_Stride ic0, vDSP_Stride ic1, \
                       vDSP_Length log2n0, vDSP_Length log2n1, FFTDirection direction) \
{ \
	if (!a || !c || !allows(setup, log2n0) || !allows(setup, log2n1)) \
		return; \
	const vDSP_Length columns = (vDSP_Length) 1 << log2n0, rows = (vDSP_Length) 1 << log2n1; \
	if (ia1 == 0) \
		ia1 = ia0 * (vDSP_Stride) columns; \
	if (ic1 == 0) \
		ic1 = ic0 * (vDSP_Stride) columns; \
	for (vDSP_Length r = 0; r < rows; r++) \
	{ \
		const SPLIT input = at##S(a, (vDSP_Stride) r * ia1), output = at##S(c, (vDSP_Stride) r * ic1); \
		copy##S(&input, ia0, &output, ic0, columns); \
	} \
	vDSP_fft2d_zip##S(setup, c, ic0, ic1, log2n0, log2n1, direction); \
} \
\
void vDSP_fft2d_zipt##S(SETUP setup, const SPLIT* c, vDSP_Stride ic0, vDSP_Stride ic1, const SPLIT* buffer, \
                        vDSP_Length log2n0, vDSP_Length log2n1, FFTDirection direction) \
{ \
	(void) buffer; \
	vDSP_fft2d_zip##S(setup, c, ic0, ic1, log2n0, log2n1, direction); \
} \
\
void vDSP_fft2d_zopt##S(SETUP setup, const SPLIT* a, vDSP_Stride ia0, vDSP_Stride ia1, \
                        const SPLIT* c, vDSP_Stride ic0, vDSP_Stride ic1, const SPLIT* buffer, \
                        vDSP_Length log2n0, vDSP_Length log2n1, FFTDirection direction) \
{ \
	(void) buffer; \
	vDSP_fft2d_zop##S(setup, a, ia0, ia1, c, ic0, ic1, log2n0, log2n1, direction); \
}

// Real data: a row of 2^log2n0 values is half as many split complex elements, packed as vDSP_fft_zrip does.
// Down the columns, element 0 (DC in realp, Nyquist in imagp) is real and packed the same way, alternating
// real and imaginary parts from row to row; the other columns are complex.
// GUESS: the columns a default stride multiplies are the split complex ones, half of 2^log2n0.
#define DEFINE_FFT_2D_REAL(S, T, SPLIT, SETUP) \
static void realColumn##S(SETUP setup, T* v, vDSP_Stride stride, vDSP_Length log2n, FFTDirection direction) \
{ \
	if (log2n == 0) \
		return; \
	const SPLIT column = { v, v + stride }; \
	vDSP_fft_zrip##S(setup, &column, 2 * stride, log2n, direction); \
	/* The rows already doubled the values, and the 2D forward scale is 2, not 4. */ \
	if (direction == kFFTDirection_Forward) \
		for (vDSP_Length r = 0; r < (vDSP_Length) 1 << log2n; r++) \
			v[(vDSP_Stride) r * stride] *= (T) 0.5; \
} \
\
void vDSP_fft2d_zrip##S(SETUP setup, const SPLIT* c, vDSP_Stride ic0, vDSP_Stride ic1, \
                        vDSP_Length log2n0, vDSP_Length log2n1, FFTDirection direction) \
{ \
	if (!c || log2n0 == 0 || !allows(setup, log2n0) || !allows(setup, log2n1)) \
		return; \
	const vDSP_Length half = (vDSP_Length) 1 << (log2n0 - 1), rows = (vDSP_Length) 1 << log2n1; \
	if (ic1 == 0) \
		ic1 = ic0 * (vDSP_Stride) half; \
	const SPLIT others = at##S(c, ic0); \
	if (direction == kFFTDirection_Forward) \
		vDSP_fftm_zrip##S(setup, c, ic0, ic1, log2n0, rows, direction); \
	realColumn##S(setup, c->realp, ic1, log2n1, direction); \
	realColumn##S(setup, c->imagp, ic1, log2n1, direction); \
	vDSP_fftm_zip##S(setup, &others, ic1, ic0, log2n1, half - 1, direction); \
	if (direction != kFFTDirection_Forward) \
		vDSP_fftm_zrip##S(setup, c, ic0, ic1, log2n0, rows, direction); \
} \
\
void vDSP_fft2d_zrop##S(SETUP setup, const SPLIT* a, vDSP_Stride ia0, vDSP_Stride ia1, \
                        const SPLIT* c, vDSP_Stride ic0, vDSP_Stride ic1, \
                        vDSP_Length log2n0, vDSP_Length log2n1, FFTDirection direction) \
{ \
	if (!a || !c || log2n0 == 0 || !allows(setup, log2n0) || !allows(setup, log2n1)) \
		return; \
	const vDSP_Length half = (vDSP_Length) 1 << (log2n0 - 1), rows = (vDSP_Length) 1 << log2n1; \
	if (ia1 == 0) \
		ia1 = ia0 * (vDSP_Stride) half; \
	if (ic1 == 0) \
		ic1 = ic0 * (vDSP_Stride) half; \
	for (vDSP_Length r = 0; r < rows; r++) \
	{ \
		const SPLIT input = at##S(a, (vDSP_Stride) r * ia1), output = at##S(c, (vDSP_Stride) r * ic1); \
		copy##S(&input, ia0, &output, ic0, half); \
	} \
	vDSP_fft2d_zrip##S(setup, c, ic0, ic1, log2n0, log2n1, direction); \
} \
\
void vDSP_fft2d_zript##S(SETUP setup, const SPLIT* c, vDSP_Stride ic0, vDSP_Stride ic1, const SPLIT* buffer, \
                         vDSP_Length log2n0, vDSP_Length log2n1, FFTDirection direction) \
{ \
	(void) buffer; \
	vDSP_fft2d_zrip##S(setup, c, ic0, ic1, log2n0, log2n1, direction); \
} \
\
void vDSP_fft2d_zropt##S(SETUP setup, const SPLIT* a, vDSP_Stride ia0, vDSP_Stride ia1, \
                         const SPLIT* c, vDSP_Stride ic0, vDSP_Stride ic1, const SPLIT* buffer, \
                         vDSP_Length log2n0, vDSP_Length log2n1, FFTDirection direction) \
{ \
	(void) buffer; \
	vDSP_fft2d_zrop##S(setup, a, ia0, ia1, c, ic0, ic1, log2n0, log2n1, direction); \
}

DEFINE_FFT_COPIES(, DSPSplitComplex, FFTSetup)
DEFINE_FFT_COPIES(D, DSPDoubleSplitComplex, FFTSetupD)
DEFINE_FFT_MULTIPLE(, DSPSplitComplex, FFTSetup)
DEFINE_FFT_MULTIPLE(D, DSPDoubleSplitComplex, FFTSetupD)
DEFINE_FFT_MULTIPLE_REAL(, DSPSplitComplex, FFTSetup)
DEFINE_FFT_MULTIPLE_REAL(D, DSPDoubleSplitComplex, FFTSetupD)
DEFINE_FFT_2D(, DSPSplitComplex, FFTSetup)
DEFINE_FFT_2D(D, DSPDoubleSplitComplex, FFTSetupD)
DEFINE_FFT_2D_REAL(, float, DSPSplitComplex, FFTSetup)
DEFINE_FFT_2D_REAL(D, double, DSPDoubleSplitComplex, FFTSetupD)
