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

// GUESS: a vector can be its own output, a negative stride walks backwards by the same index formula, and
// a scalar is read once, before anything is written.
// A NaN fails every comparison, so it takes whichever branch of the page's pseudocode that leads to.

// vDSP_vlim and vDSP_vthrsc are one operation: D[n] = A[n] >= B ? C : -C.
#define VDSP_VSIGNED(NAME, T) \
void NAME(const T* __A, vDSP_Stride __IA, const T* __B, const T* __C, T* __D, vDSP_Stride __ID, vDSP_Length __N) \
{ \
	const T limit = *__B, value = *__C; \
	for (vDSP_Length n = 0; n < __N; n++) \
		__D[(long) n * __ID] = __A[(long) n * __IA] >= limit ? value : -value; \
}

#define VDSP_VTHRES(NAME, T) \
void NAME(const T* __A, vDSP_Stride __IA, const T* __B, T* __C, vDSP_Stride __IC, vDSP_Length __N) \
{ \
	const T threshold = *__B; \
	for (vDSP_Length n = 0; n < __N; n++) \
	{ \
		const T a = __A[(long) n * __IA]; \
		__C[(long) n * __IC] = a >= threshold ? a : 0; \
	} \
}

#define VDSP_VICLIP(NAME, T) \
void NAME(const T* __A, vDSP_Stride __IA, const T* __B, const T* __C, T* __D, vDSP_Stride __ID, vDSP_Length __N) \
{ \
	const T low = *__B, high = *__C; \
	for (vDSP_Length n = 0; n < __N; n++) \
	{ \
		const T a = __A[(long) n * __IA]; \
		__D[(long) n * __ID] = (a <= low || a >= high) ? a : a < 0 ? low : high; \
	} \
}

// The page leaves a low threshold above the high one undefined; the low one is tested first.
#define VDSP_VCLIPC(NAME, T) \
void NAME(const T* __A, vDSP_Stride __IA, const T* __B, const T* __C, T* __D, vDSP_Stride __ID, vDSP_Length __N, vDSP_Length* __NLow, vDSP_Length* __NHigh) \
{ \
	const T low = *__B, high = *__C; \
	vDSP_Length below = 0, above = 0; \
	for (vDSP_Length n = 0; n < __N; n++) \
	{ \
		T a = __A[(long) n * __IA]; \
		if (a < low) \
		{ \
			a = low; \
			below++; \
		} \
		else if (a > high) \
		{ \
			a = high; \
			above++; \
		} \
		__D[(long) n * __ID] = a; \
	} \
	*__NLow = below; \
	*__NHigh = above; \
}

// A - truncate(A), so a whole number gives +0 and an infinity gives NaN.
#define VDSP_VFRAC(NAME, T, TRUNC) \
void NAME(const T* __A, vDSP_Stride __IA, T* __C, vDSP_Stride __IC, vDSP_Length __N) \
{ \
	for (vDSP_Length n = 0; n < __N; n++) \
	{ \
		const T a = __A[(long) n * __IA]; \
		__C[(long) n * __IC] = a - TRUNC(a); \
	} \
}

#define VDSP_VSSQ(NAME, T, ABS) \
void NAME(const T* __A, vDSP_Stride __IA, T* __C, vDSP_Stride __IC, vDSP_Length __N) \
{ \
	for (vDSP_Length n = 0; n < __N; n++) \
	{ \
		const T a = __A[(long) n * __IA]; \
		__C[(long) n * __IC] = a * ABS(a); \
	} \
}

VDSP_VSIGNED(vDSP_vlim, float)
VDSP_VSIGNED(vDSP_vlimD, double)
VDSP_VSIGNED(vDSP_vthrsc, float)
VDSP_VSIGNED(vDSP_vthrscD, double)
VDSP_VTHRES(vDSP_vthres, float)
VDSP_VTHRES(vDSP_vthresD, double)
VDSP_VICLIP(vDSP_viclip, float)
VDSP_VICLIP(vDSP_viclipD, double)
VDSP_VCLIPC(vDSP_vclipc, float)
VDSP_VCLIPC(vDSP_vclipcD, double)
VDSP_VFRAC(vDSP_vfrac, float, truncf)
VDSP_VFRAC(vDSP_vfracD, double, trunc)
VDSP_VSSQ(vDSP_vssq, float, fabsf)
VDSP_VSSQ(vDSP_vssqD, double, fabs)
