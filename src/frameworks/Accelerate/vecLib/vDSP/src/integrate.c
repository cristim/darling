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

// The integrals keep the values they still need in locals, so a vector can be its own output. The first output
// is 0 and an empty vector writes nothing.
// GUESS: the sums run front to back in the data's precision, and a negative stride walks backwards.

// C[0] = 0, C[n] = C[n - 1] + S * A[n]
#define VDSP_VRSUM(NAME, T) \
void NAME(const T* __A, vDSP_Stride __IA, const T* __S, T* __C, vDSP_Stride __IC, vDSP_Length __N) \
{ \
	const T weight = *__S; \
	T sum = 0; \
	for (vDSP_Length n = 0; n < __N; n++) \
	{ \
		if (n > 0) \
			sum += weight * __A[(long) n * __IA]; \
		__C[(long) n * __IC] = sum; \
	} \
}

// Simpson's rule over two steps from C[n - 2]; C[1] is one trapezoid.
#define VDSP_VSIMPS(NAME, T) \
void NAME(const T* __A, vDSP_Stride __IA, const T* __B, T* __C, vDSP_Stride __IC, vDSP_Length __N) \
{ \
	const T step = *__B; \
	T a2 = 0, a1 = 0, c2 = 0, c1 = 0; \
	for (vDSP_Length n = 0; n < __N; n++) \
	{ \
		const T a = __A[(long) n * __IA]; \
		T c = 0; \
		if (n == 1) \
			c = (a1 + a) * step / 2; \
		else if (n > 1) \
			c = c2 + (a2 + 4 * a1 + a) * step / 3; \
		__C[(long) n * __IC] = c; \
		a2 = a1; \
		a1 = a; \
		c2 = c1; \
		c1 = c; \
	} \
}

#define VDSP_VTRAPZ(NAME, T) \
void NAME(const T* __A, vDSP_Stride __IA, const T* __B, T* __C, vDSP_Stride __IC, vDSP_Length __N) \
{ \
	const T step = *__B; \
	T before = 0, sum = 0; \
	for (vDSP_Length n = 0; n < __N; n++) \
	{ \
		const T a = __A[(long) n * __IA]; \
		if (n > 0) \
			sum += step * (before + a) / 2; \
		__C[(long) n * __IC] = sum; \
		before = a; \
	} \
}

// Both elements of a pair are read before either is written, for use in place.
// GUESS: hypot, where the page's sqrt(x**2 + y**2) would overflow or underflow in the data's precision.
#define VDSP_POLAR(NAME, T, HYPOT, ATAN2) \
void NAME(const T* __A, vDSP_Stride __IA, T* __C, vDSP_Stride __IC, vDSP_Length __N) \
{ \
	for (vDSP_Length n = 0; n < __N; n++) \
	{ \
		const T x = __A[(long) n * __IA], y = __A[(long) n * __IA + 1]; \
		__C[(long) n * __IC] = HYPOT(x, y); \
		__C[(long) n * __IC + 1] = ATAN2(y, x); \
	} \
}

#define VDSP_RECT(NAME, T, COS, SIN) \
void NAME(const T* __A, vDSP_Stride __IA, T* __C, vDSP_Stride __IC, vDSP_Length __N) \
{ \
	for (vDSP_Length n = 0; n < __N; n++) \
	{ \
		const T radius = __A[(long) n * __IA], angle = __A[(long) n * __IA + 1]; \
		__C[(long) n * __IC] = radius * COS(angle); \
		__C[(long) n * __IC + 1] = radius * SIN(angle); \
	} \
}

VDSP_VRSUM(vDSP_vrsum, float)
VDSP_VRSUM(vDSP_vrsumD, double)
VDSP_VSIMPS(vDSP_vsimps, float)
VDSP_VSIMPS(vDSP_vsimpsD, double)
VDSP_VTRAPZ(vDSP_vtrapz, float)
VDSP_VTRAPZ(vDSP_vtrapzD, double)
VDSP_POLAR(vDSP_polar, float, hypotf, atan2f)
VDSP_POLAR(vDSP_polarD, double, hypot, atan2)
VDSP_RECT(vDSP_rect, float, cosf, sinf)
VDSP_RECT(vDSP_rectD, double, cos, sin)
