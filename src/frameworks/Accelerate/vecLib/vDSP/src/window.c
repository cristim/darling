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

#pragma STDC FP_CONTRACT OFF

#include <vDSP/vDSP.h>
#include <math.h>

// Decimating FIR filters and sliding windows. Output n reads no input element before n * stride, so it can be written
// over the input with the same positive stride. The pages say that the filters run in place; GUESS for the windows.
// GUESS: a negative stride walks backwards from the pointer by the same index formula.
// GUESS: sums are in the precision of the data, as in reduce.c. The filters add front to back, vswsum by blocks.

// C[n] = sum(A[n * DF + p] * F[p])
#define VDSP_DESAMP(NAME, T) \
void NAME(const T* __A, vDSP_Stride __DF, const T* __F, T* __C, vDSP_Length __N, vDSP_Length __P) \
{ \
	for (vDSP_Length n = 0; n < __N; n++) \
	{ \
		T sum = 0; \
		for (vDSP_Length p = 0; p < __P; p++) \
			sum += __A[(long) n * __DF + (long) p] * __F[p]; \
		__C[n] = sum; \
	} \
}

// The same with one real filter over both parts. Both sums are read before either part is written.
#define VDSP_ZRDESAMP(NAME, SPLIT, T) \
void NAME(const SPLIT* __A, vDSP_Stride __DF, const T* __F, const SPLIT* __C, vDSP_Length __N, vDSP_Length __P) \
{ \
	for (vDSP_Length n = 0; n < __N; n++) \
	{ \
		T re = 0, im = 0; \
		for (vDSP_Length p = 0; p < __P; p++) \
		{ \
			re += __A->realp[(long) n * __DF + (long) p] * __F[p]; \
			im += __A->imagp[(long) n * __DF + (long) p] * __F[p]; \
		} \
		__C->realp[n] = re; \
		__C->imagp[n] = im; \
	} \
}

// Each block of P window starts gets its suffix results, written backwards into C, and then a running prefix of the
// next block. A few steps per output plus P, no scratch memory, and unlike a running sum no drift or carried NaN.
#define VDSP_SLIDING(NAME, T, EMPTY, COMBINE) \
void NAME(const T* __A, vDSP_Stride __IA, T* __C, vDSP_Stride __IC, vDSP_Length __N, vDSP_Length __P) \
{ \
	if (__P == 0) \
	{ \
		for (vDSP_Length n = 0; n < __N; n++) \
			__C[(long) n * __IC] = EMPTY; \
		return; \
	} \
	for (vDSP_Length first = 0; first < __N; first += __P) \
	{ \
		const vDSP_Length count = __N - first < __P ? __N - first : __P; \
		T run = EMPTY; \
		for (vDSP_Length k = __P; k-- > 0;) \
		{ \
			COMBINE(run, __A[(long) (first + k) * __IA]); \
			if (k < count) \
				__C[(long) (first + k) * __IC] = run; \
		} \
		run = EMPTY; \
		for (vDSP_Length k = 1; k < count; k++) \
		{ \
			COMBINE(run, __A[(long) (first + __P + k - 1) * __IA]); \
			COMBINE(__C[(long) (first + k) * __IC], run); \
		} \
	} \
}

#define VDSP_ADD(into, value) ((into) += (value))
// GUESS: a NaN is skipped as in vDSP_maxv, so a window of only NaNs gives -infinity.
#define VDSP_KEEP_MAX(into, value) ((into) = (value) > (into) ? (value) : (into))

VDSP_DESAMP(vDSP_desamp, float)
VDSP_DESAMP(vDSP_desampD, double)
VDSP_ZRDESAMP(vDSP_zrdesamp, DSPSplitComplex, float)
VDSP_ZRDESAMP(vDSP_zrdesampD, DSPDoubleSplitComplex, double)
VDSP_SLIDING(vDSP_vswsum, float, 0, VDSP_ADD)
VDSP_SLIDING(vDSP_vswsumD, double, 0, VDSP_ADD)
VDSP_SLIDING(vDSP_vswmax, float, -INFINITY, VDSP_KEEP_MAX)
VDSP_SLIDING(vDSP_vswmaxD, double, -INFINITY, VDSP_KEEP_MAX)
