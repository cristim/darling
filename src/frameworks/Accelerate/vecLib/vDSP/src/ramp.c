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

// GUESS: a negative stride walks backwards by the same index formula, and an output can be its input.

// GUESS: N equal to zero writes nothing, and one element is the start value, as vDSP_vgen does here.
void vDSP_vgenD(const double* __A, const double* __B, double* __C, vDSP_Stride __IC, vDSP_Length __N)
{
	if (__N == 0)
		return;
	const double start = *__A;
	const double step = __N == 1 ? 0 : (*__B - start) / (double) (__N - 1);
	vDSP_vrampD(&start, &step, __C, __IC, __N);
}

// GUESS (no formula on the page): linear between the points (B[m], A[m]) with B increasing, the end values
// outside them, and M equal to zero writes nothing.
#define VDSP_VGENP(NAME, T) \
void NAME(const T* __A, vDSP_Stride __IA, const T* __B, vDSP_Stride __IB, T* __C, vDSP_Stride __IC, vDSP_Length __N, vDSP_Length __M) \
{ \
	if (__M == 0) \
		return; \
	vDSP_Length m = 0; \
	for (vDSP_Length n = 0; n < __N; n++) \
	{ \
		const T at = (T) n; \
		while (m + 1 < __M && at >= __B[(long) (m + 1) * __IB]) \
			m++; \
		const T from = __B[(long) m * __IB]; \
		T value = __A[(long) m * __IA]; \
		if (m + 1 < __M && !(at <= from)) \
			value += (at - from) / (__B[(long) (m + 1) * __IB] - from) * (__A[(long) (m + 1) * __IA] - value); \
		__C[(long) n * __IC] = value; \
	} \
}

// The ramps follow the pseudocode of the pages: one addition of Step per element, and Start is left at the
// value for the next element. ADD is = to store the products and += to add them to the output.
#define VDSP_VRAMPMUL(NAME, T, ADD) \
void NAME(const T* __I, vDSP_Stride __IS, T* __Start, const T* __Step, T* __O, vDSP_Stride __OS, vDSP_Length __N) \
{ \
	T ramp = *__Start; \
	const T step = *__Step; \
	for (vDSP_Length n = 0; n < __N; n++) \
	{ \
		__O[(long) n * __OS] ADD ramp * __I[(long) n * __IS]; \
		ramp += step; \
	} \
	*__Start = ramp; \
}

#define VDSP_VRAMPMUL2(NAME, T, ADD) \
void NAME(const T* __I0, const T* __I1, vDSP_Stride __IS, T* __Start, const T* __Step, T* __O0, T* __O1, vDSP_Stride __OS, vDSP_Length __N) \
{ \
	T ramp = *__Start; \
	const T step = *__Step; \
	for (vDSP_Length n = 0; n < __N; n++) \
	{ \
		const T a = __I0[(long) n * __IS], b = __I1[(long) n * __IS]; \
		__O0[(long) n * __OS] ADD ramp * a; \
		__O1[(long) n * __OS] ADD ramp * b; \
		ramp += step; \
	} \
	*__Start = ramp; \
}

VDSP_VGENP(vDSP_vgenp, float)
VDSP_VGENP(vDSP_vgenpD, double)
VDSP_VRAMPMUL(vDSP_vrampmul, float, =)
VDSP_VRAMPMUL(vDSP_vrampmulD, double, =)
VDSP_VRAMPMUL(vDSP_vrampmuladd, float, +=)
VDSP_VRAMPMUL(vDSP_vrampmuladdD, double, +=)
// GUESS: the mono rounding. The float stereo forms in arith.c accumulate in lanes, and vrampmuladd2 also
// uses fmaf, so their last bits can differ from these.
VDSP_VRAMPMUL2(vDSP_vrampmul2D, double, =)
VDSP_VRAMPMUL2(vDSP_vrampmuladd2D, double, +=)
