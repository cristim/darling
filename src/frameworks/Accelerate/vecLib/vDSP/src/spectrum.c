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

// Window functions and the magnitude and phase of split complex vectors, as used around an FFT.

#pragma STDC FP_CONTRACT OFF

#include <vDSP/vDSP.h>
#include <math.h>

// The pages document one flag for these two windows, vDSP_HALF_WINDOW, which keeps the first (N + 1) / 2
// points, and 0 for a full window. They do not publish its value, so any non-zero flag means half.
// GUESS: flags the pages do not list for these functions are not told apart from vDSP_HALF_WINDOW.
// GUESS: the float variants evaluate the formula in double precision and round once, so they can differ
// from macOS in the last bits.
#define VDSP_WINDOW(NAME, T, EXPR) \
void NAME(T* __C, vDSP_Length __N, int __Flag) \
{ \
	const vDSP_Length length = __Flag ? (__N + 1) / 2 : __N; \
	for (vDSP_Length n = 0; n < length; n++) \
	{ \
		const double x = 2.0 * M_PI * (double) n / (double) __N; \
		__C[n] = (T) (EXPR); \
	} \
}

VDSP_WINDOW(vDSP_hamm_window, float, 0.54 - 0.46 * cos(x))
VDSP_WINDOW(vDSP_hamm_windowD, double, 0.54 - 0.46 * cos(x))
VDSP_WINDOW(vDSP_blkman_window, float, 0.42 - 0.5 * cos(x) + 0.08 * cos(2.0 * x))
VDSP_WINDOW(vDSP_blkman_windowD, double, 0.42 - 0.5 * cos(x) + 0.08 * cos(2.0 * x))

// One real result for each complex element.
// GUESS: a negative stride walks backwards from the pointer by the same index formula; the pages define a stride
// only as the distance between elements.
// GUESS: the squares are taken and added as they are, so they overflow or underflow where hypot() would not.
#define VDSP_ZV_REAL(NAME, SPLIT, T, EXPR) \
void NAME(const SPLIT* __A, vDSP_Stride __IA, T* __C, vDSP_Stride __IC, vDSP_Length __N) \
{ \
	for (vDSP_Length n = 0; n < __N; n++) \
	{ \
		const T re = __A->realp[(long) n * __IA], im = __A->imagp[(long) n * __IA]; \
		__C[(long) n * __IC] = (EXPR); \
	} \
}

VDSP_ZV_REAL(vDSP_zvmags, DSPSplitComplex, float, re * re + im * im)
VDSP_ZV_REAL(vDSP_zvmagsD, DSPDoubleSplitComplex, double, re * re + im * im)
VDSP_ZV_REAL(vDSP_zvabs, DSPSplitComplex, float, sqrtf(re * re + im * im))
VDSP_ZV_REAL(vDSP_zvabsD, DSPDoubleSplitComplex, double, sqrt(re * re + im * im))
VDSP_ZV_REAL(vDSP_zvphas, DSPSplitComplex, float, atan2f(im, re))
VDSP_ZV_REAL(vDSP_zvphasD, DSPDoubleSplitComplex, double, atan2(im, re))
