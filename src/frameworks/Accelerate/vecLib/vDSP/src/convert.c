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
#include <math.h>
#include <string.h>

// The stride of a DSPComplex or DSPDoubleComplex vector counts real numbers, so it is twice the number of elements
// stepped. Use memcpy so signaling/quiet NaN payloads and signed zeros are preserved bit-for-bit.

#define VDSP_CTOZ(NAME, COMPLEX, SPLIT, T) \
void NAME(const COMPLEX* __C, vDSP_Stride __IC, const SPLIT* __Z, vDSP_Stride __IZ, vDSP_Length __N) \
{ \
	const T* const src = (const T*) __C; \
	for (vDSP_Length n = 0; n < __N; n++) \
	{ \
		const long srcIdx = (long) n * __IC; \
		const long dstIdx = (long) n * __IZ; \
		memcpy(&__Z->realp[dstIdx], &src[srcIdx], sizeof(T)); \
		memcpy(&__Z->imagp[dstIdx], &src[srcIdx + 1], sizeof(T)); \
	} \
}

VDSP_CTOZ(vDSP_ctoz, DSPComplex, DSPSplitComplex, float)
VDSP_CTOZ(vDSP_ctozD, DSPDoubleComplex, DSPDoubleSplitComplex, double)

#define VDSP_ZTOC(NAME, COMPLEX, SPLIT, T) \
void NAME(const SPLIT* __Z, vDSP_Stride __IZ, COMPLEX* __C, vDSP_Stride __IC, vDSP_Length __N) \
{ \
	T* const dst = (T*) __C; \
	for (vDSP_Length n = 0; n < __N; n++) \
	{ \
		const long srcIdx = (long) n * __IZ; \
		const long dstIdx = (long) n * __IC; \
		memcpy(&dst[dstIdx], &__Z->realp[srcIdx], sizeof(T)); \
		memcpy(&dst[dstIdx + 1], &__Z->imagp[srcIdx], sizeof(T)); \
	} \
}

VDSP_ZTOC(vDSP_ztoc, DSPComplex, DSPSplitComplex, float)
VDSP_ZTOC(vDSP_ztocD, DSPDoubleComplex, DSPDoubleSplitComplex, double)

// __Conjugate >= 0 computes C = A * B; __Conjugate < 0 computes C = conj(A) * B.
// Explicit FMA ordering matches macOS ARM64 Accelerate to 0 ULP.
// GUESS: that was compared for float only; vDSP_zvmulD fuses the same products.
#define VDSP_ZVMUL(NAME, SPLIT, T, FMA) \
void NAME(const SPLIT* __A, vDSP_Stride __IA, const SPLIT* __B, vDSP_Stride __IB, const SPLIT* __C, vDSP_Stride __IC, vDSP_Length __N, int __Conjugate) \
{ \
	if (__Conjugate >= 0) \
	{ \
		for (vDSP_Length n = 0; n < __N; n++) \
		{ \
			const long ia = (long) n * __IA; \
			const long ib = (long) n * __IB; \
			const long ic = (long) n * __IC; \
			const T ar = __A->realp[ia], ai = __A->imagp[ia]; \
			const T br = __B->realp[ib], bi = __B->imagp[ib]; \
\
			__C->realp[ic] = FMA(-ai, bi, ar * br); \
			__C->imagp[ic] = FMA(ai, br, ar * bi); \
		} \
	} \
	else \
	{ \
		for (vDSP_Length n = 0; n < __N; n++) \
		{ \
			const long ia = (long) n * __IA; \
			const long ib = (long) n * __IB; \
			const long ic = (long) n * __IC; \
			const T ar = __A->realp[ia], ai = __A->imagp[ia]; \
			const T br = __B->realp[ib], bi = __B->imagp[ib]; \
\
			__C->realp[ic] = FMA(ar, br, ai * bi); \
			__C->imagp[ic] = FMA(ar, bi, -(ai * br)); \
		} \
	} \
}

VDSP_ZVMUL(vDSP_zvmul, DSPSplitComplex, float, fmaf)
VDSP_ZVMUL(vDSP_zvmulD, DSPDoubleSplitComplex, double, fma)

// Integers to floating point. A value that the result cannot hold exactly is rounded as by a C conversion.
#define VDSP_VFLT(NAME, I, T) \
void NAME(const I* __A, vDSP_Stride __IA, T* __C, vDSP_Stride __IC, vDSP_Length __N) \
{ \
	for (vDSP_Length n = 0; n < __N; n++) \
		__C[(long) n * __IC] = (T) __A[(long) n * __IA]; \
}

VDSP_VFLT(vDSP_vflt8, char, float)
VDSP_VFLT(vDSP_vflt16, short, float)
VDSP_VFLT(vDSP_vflt32, int, float)
VDSP_VFLT(vDSP_vfltu8, unsigned char, float)
VDSP_VFLT(vDSP_vfltu16, unsigned short, float)
VDSP_VFLT(vDSP_vfltu32, unsigned int, float)
VDSP_VFLT(vDSP_vflt8D, char, double)
VDSP_VFLT(vDSP_vflt16D, short, double)
VDSP_VFLT(vDSP_vflt32D, int, double)
VDSP_VFLT(vDSP_vfltu8D, unsigned char, double)
VDSP_VFLT(vDSP_vfltu16D, unsigned short, double)
VDSP_VFLT(vDSP_vfltu32D, unsigned int, double)

static int load_int24(const vDSP_int24* value)
{
	const int bits = value->bytes[0] | value->bytes[1] << 8 | value->bytes[2] << 16;
	return (bits ^ 0x800000) - 0x800000;
}

static int load_uint24(const vDSP_uint24* value)
{
	return value->bytes[0] | value->bytes[1] << 8 | value->bytes[2] << 16;
}

// Every 24-bit value is exact in a float, so the scaled result is rounded once.
#define VDSP_VFLT24(NAME, SCALED_NAME, I, LOAD) \
void NAME(const I* __A, vDSP_Stride __IA, float* __C, vDSP_Stride __IC, vDSP_Length __N) \
{ \
	for (vDSP_Length n = 0; n < __N; n++) \
		__C[(long) n * __IC] = LOAD(&__A[(long) n * __IA]); \
} \
\
void SCALED_NAME(const I* __A, vDSP_Stride __IA, const float* __B, float* __C, vDSP_Stride __IC, vDSP_Length __N) \
{ \
	if (__N == 0) \
		return; \
	const float scale = *__B; \
	for (vDSP_Length n = 0; n < __N; n++) \
		__C[(long) n * __IC] = (float) LOAD(&__A[(long) n * __IA]) * scale; \
}

VDSP_VFLT24(vDSP_vflt24, vDSP_vfltsm24, vDSP_int24, load_int24)
VDSP_VFLT24(vDSP_vfltu24, vDSP_vfltsmu24, vDSP_uint24, load_uint24)

// Floating point to integers. For a value that the integer cannot hold, Apple's pages of the 32-bit float routines
// call the behaviour undefined and the others say nothing. GUESS: it becomes the nearest value that the integer
// can hold, and a NaN becomes 0. PAST is one more than HIGH, which float cannot always hold.
// GUESS: the "r" routines round halves to even, in every rounding mode.
#define VDSP_VFIX(NAME, T, I, ROUND, LOW, HIGH, PAST) \
void NAME(const T* __A, vDSP_Stride __IA, I* __C, vDSP_Stride __IC, vDSP_Length __N) \
{ \
	typedef I __attribute__((may_alias)) result; /* the output may replace the input */ \
	result* const out = __C; \
	for (vDSP_Length n = 0; n < __N; n++) \
	{ \
		const T x = ROUND(__A[(long) n * __IA]); \
		out[(long) n * __IC] = x != x ? 0 : x <= (T) LOW ? LOW : x >= (T) PAST ? HIGH : (I) x; \
	} \
}

VDSP_VFIX(vDSP_vfix8, float, char, , SCHAR_MIN, SCHAR_MAX, 0x1p7)
VDSP_VFIX(vDSP_vfix16, float, short, , SHRT_MIN, SHRT_MAX, 0x1p15)
VDSP_VFIX(vDSP_vfix32, float, int, , INT_MIN, INT_MAX, 0x1p31)
VDSP_VFIX(vDSP_vfixu8, float, unsigned char, , 0, UCHAR_MAX, 0x1p8)
VDSP_VFIX(vDSP_vfixu16, float, unsigned short, , 0, USHRT_MAX, 0x1p16)
VDSP_VFIX(vDSP_vfixu32, float, unsigned int, , 0, UINT_MAX, 0x1p32)
VDSP_VFIX(vDSP_vfixr8, float, char, roundevenf, SCHAR_MIN, SCHAR_MAX, 0x1p7)
VDSP_VFIX(vDSP_vfixr16, float, short, roundevenf, SHRT_MIN, SHRT_MAX, 0x1p15)
VDSP_VFIX(vDSP_vfixr32, float, int, roundevenf, INT_MIN, INT_MAX, 0x1p31)
VDSP_VFIX(vDSP_vfixru8, float, unsigned char, roundevenf, 0, UCHAR_MAX, 0x1p8)
VDSP_VFIX(vDSP_vfixru16, float, unsigned short, roundevenf, 0, USHRT_MAX, 0x1p16)
VDSP_VFIX(vDSP_vfixru32, float, unsigned int, roundevenf, 0, UINT_MAX, 0x1p32)
VDSP_VFIX(vDSP_vfix8D, double, char, , SCHAR_MIN, SCHAR_MAX, 0x1p7)
VDSP_VFIX(vDSP_vfix16D, double, short, , SHRT_MIN, SHRT_MAX, 0x1p15)
VDSP_VFIX(vDSP_vfix32D, double, int, , INT_MIN, INT_MAX, 0x1p31)
VDSP_VFIX(vDSP_vfixu8D, double, unsigned char, , 0, UCHAR_MAX, 0x1p8)
VDSP_VFIX(vDSP_vfixu16D, double, unsigned short, , 0, USHRT_MAX, 0x1p16)
VDSP_VFIX(vDSP_vfixu32D, double, unsigned int, , 0, UINT_MAX, 0x1p32)
VDSP_VFIX(vDSP_vfixr8D, double, char, roundeven, SCHAR_MIN, SCHAR_MAX, 0x1p7)
VDSP_VFIX(vDSP_vfixr16D, double, short, roundeven, SHRT_MIN, SHRT_MAX, 0x1p15)
VDSP_VFIX(vDSP_vfixr32D, double, int, roundeven, INT_MIN, INT_MAX, 0x1p31)
VDSP_VFIX(vDSP_vfixru8D, double, unsigned char, roundeven, 0, UCHAR_MAX, 0x1p8)
VDSP_VFIX(vDSP_vfixru16D, double, unsigned short, roundeven, 0, USHRT_MAX, 0x1p16)
VDSP_VFIX(vDSP_vfixru32D, double, unsigned int, roundeven, 0, UINT_MAX, 0x1p32)

// GUESS: both cut off the fraction. The page of the unsigned one speaks of signed values and of rounding to the
// nearest, which its name does not suggest. Out of range as above.
#define VDSP_VSMFIX24(NAME, I, LOW, HIGH) \
void NAME(const float* __A, vDSP_Stride __IA, const float* __B, I* __C, vDSP_Stride __IC, vDSP_Length __N) \
{ \
	if (__N == 0) \
		return; \
	const float scale = *__B; \
	for (vDSP_Length n = 0; n < __N; n++) \
	{ \
		const float x = __A[(long) n * __IA] * scale; \
		const int value = x != x ? 0 : x <= LOW ? LOW : x >= HIGH ? HIGH : (int) x; \
		I* const out = &__C[(long) n * __IC]; \
		out->bytes[0] = value & 0xff; \
		out->bytes[1] = value >> 8 & 0xff; \
		out->bytes[2] = value >> 16 & 0xff; \
	} \
}

VDSP_VSMFIX24(vDSP_vsmfix24, vDSP_int24, -0x800000, 0x7fffff)
VDSP_VSMFIX24(vDSP_vsmfixu24, vDSP_uint24, 0, 0xffffff)
