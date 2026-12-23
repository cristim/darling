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
#include <limits.h>
#include <string.h>

// GUESS: a negative stride walks backwards by the same index formula.
#define VDSP_VSWAP(NAME, T) \
void NAME(T* __A, vDSP_Stride __IA, T* __B, vDSP_Stride __IB, vDSP_Length __N) \
{ \
	for (vDSP_Length n = 0; n < __N; n++) \
	{ \
		const T a = __A[(long) n * __IA]; \
		__A[(long) n * __IA] = __B[(long) n * __IB]; \
		__B[(long) n * __IB] = a; \
	} \
}

// The indices of vDSP_vgathr count from 1.
// GUESS: an index of 0 reads the first element, not the one before the vector.
#define VDSP_VGATHR(NAME, T) \
void NAME(const T* __A, const vDSP_Length* __B, vDSP_Stride __IB, T* __C, vDSP_Stride __IC, vDSP_Length __N) \
{ \
	for (vDSP_Length n = 0; n < __N; n++) \
	{ \
		const vDSP_Length index = __B[(long) n * __IB]; \
		__C[(long) n * __IC] = __A[index > 0 ? index - 1 : 0]; \
	} \
}

#define VDSP_VGATHRA(NAME, T) \
void NAME(const T* const* __A, vDSP_Stride __IA, T* __C, vDSP_Stride __IC, vDSP_Length __N) \
{ \
	for (vDSP_Length n = 0; n < __N; n++) \
		__C[(long) n * __IC] = *__A[(long) n * __IA]; \
}

// The indices of vDSP_vindex count from 0.
// GUESS: a fraction is cut off, and a negative, NaN or unrepresentably large index reads the first element.
#define VDSP_VINDEX(NAME, T) \
void NAME(const T* __A, const T* __B, vDSP_Stride __IB, T* __C, vDSP_Stride __IC, vDSP_Length __N) \
{ \
	for (vDSP_Length n = 0; n < __N; n++) \
	{ \
		const T at = __B[(long) n * __IB]; \
		__C[(long) n * __IC] = __A[at > 0 && at < (T) LONG_MAX ? (long) at : 0]; \
	} \
}

// N counts the elements of the inputs, as the page's example does; C gets one for each gate that is not 0.
// GUESS: a NaN gate is not 0, so its element is kept.
#define VDSP_VCMPRS(NAME, T) \
void NAME(const T* __A, vDSP_Stride __IA, const T* __B, vDSP_Stride __IB, T* __C, vDSP_Stride __IC, vDSP_Length __N) \
{ \
	long kept = 0; \
	for (vDSP_Length n = 0; n < __N; n++) \
		if (__B[(long) n * __IB] != 0) \
			__C[kept++ * __IC] = __A[(long) n * __IA]; \
}

// GUESS: the weight of B rises evenly from 0 at the first element to 1 at the last, and one element is A. The
// page gives no formula, only a plot that starts as A and ends as B.
#define VDSP_VTMERG(NAME, T) \
void NAME(const T* __A, vDSP_Stride __IA, const T* __B, vDSP_Stride __IB, T* __C, vDSP_Stride __IC, vDSP_Length __N) \
{ \
	for (vDSP_Length n = 0; n < __N; n++) \
	{ \
		const T weight = n == 0 ? 0 : (T) n / (T) (__N - 1); \
		const T a = __A[(long) n * __IA]; \
		__C[(long) n * __IC] = a + weight * (__B[(long) n * __IB] - a); \
	} \
}

// M columns and N rows of a row-major matrix that is TA wide, into one that is TC wide. Rows are copied first
// to last.
#define VDSP_MMOV(NAME, T) \
void NAME(const T* __A, T* __C, vDSP_Length __M, vDSP_Length __N, vDSP_Length __TA, vDSP_Length __TC) \
{ \
	for (vDSP_Length row = 0; row < __N; row++) \
		memmove(__C + row * __TC, __A + row * __TA, __M * sizeof(T)); \
}

VDSP_VSWAP(vDSP_vswap, float)
VDSP_VSWAP(vDSP_vswapD, double)
VDSP_VGATHR(vDSP_vgathr, float)
VDSP_VGATHR(vDSP_vgathrD, double)
VDSP_VGATHRA(vDSP_vgathra, float)
VDSP_VGATHRA(vDSP_vgathraD, double)
VDSP_VINDEX(vDSP_vindex, float)
VDSP_VINDEX(vDSP_vindexD, double)
VDSP_VCMPRS(vDSP_vcmprs, float)
VDSP_VCMPRS(vDSP_vcmprsD, double)
VDSP_VTMERG(vDSP_vtmerg, float)
VDSP_VTMERG(vDSP_vtmergD, double)
VDSP_MMOV(vDSP_mmov, float)
VDSP_MMOV(vDSP_mmovD, double)
