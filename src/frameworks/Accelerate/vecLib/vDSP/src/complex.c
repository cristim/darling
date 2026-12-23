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

// Routines on split complex vectors. GUESS: an output may be an input with the same stride; the pages do not say,
// but programs do it. So both parts of each element are read before either part is written, and the loops run
// strictly front to back. That an output may also be a scalar argument, an input with its parts exchanged, or
// have the real input as one of its parts, is our choice.
// GUESS: a negative stride walks backwards from the pointer by the same index formula; the pages define a stride
// only as the distance between elements.

// C = A op B. RE and IM give the parts of C from ar, ai, br and bi.
#define VDSP_ZVV(NAME, SPLIT, T, RE, IM) \
void NAME(const SPLIT* __A, vDSP_Stride __IA, const SPLIT* __B, vDSP_Stride __IB, const SPLIT* __C, vDSP_Stride __IC, vDSP_Length __N) \
{ \
	for (vDSP_Length n = 0; n < __N; n++) \
	{ \
		const T ar = __A->realp[(long) n * __IA], ai = __A->imagp[(long) n * __IA]; \
		const T br = __B->realp[(long) n * __IB], bi = __B->imagp[(long) n * __IB]; \
		__C->realp[(long) n * __IC] = (RE); \
		__C->imagp[(long) n * __IC] = (IM); \
	} \
}

VDSP_ZVV(vDSP_zvadd, DSPSplitComplex, float, ar + br, ai + bi)
VDSP_ZVV(vDSP_zvaddD, DSPDoubleSplitComplex, double, ar + br, ai + bi)
VDSP_ZVV(vDSP_zvsub, DSPSplitComplex, float, ar - br, ai - bi)
VDSP_ZVV(vDSP_zvsubD, DSPDoubleSplitComplex, double, ar - br, ai - bi)

// C = conj(A) * B.
// GUESS: it rounds like vDSP_zvmul with __Conjugate -1, whose formula it shares.
void vDSP_zvcmul(const DSPSplitComplex* __A, vDSP_Stride __IA, const DSPSplitComplex* __B, vDSP_Stride __IB, const DSPSplitComplex* __C, vDSP_Stride __IC, vDSP_Length __N)
{
	vDSP_zvmul(__A, __IA, __B, __IB, __C, __IC, __N, -1);
}

void vDSP_zvcmulD(const DSPDoubleSplitComplex* __A, vDSP_Stride __IA, const DSPDoubleSplitComplex* __B, vDSP_Stride __IB, const DSPDoubleSplitComplex* __C, vDSP_Stride __IC, vDSP_Length __N)
{
	vDSP_zvmulD(__A, __IA, __B, __IB, __C, __IC, __N, -1);
}

// C = A / B, with B first as documented.
// GUESS: the textbook formula with separate roundings. |B| squared overflows or underflows although the quotient
// may be representable, and a zero B gives NaN or infinity.
#define VDSP_ZVDIV(NAME, SPLIT, T) \
void NAME(const SPLIT* __B, vDSP_Stride __IB, const SPLIT* __A, vDSP_Stride __IA, const SPLIT* __C, vDSP_Stride __IC, vDSP_Length __N) \
{ \
	for (vDSP_Length n = 0; n < __N; n++) \
	{ \
		const T ar = __A->realp[(long) n * __IA], ai = __A->imagp[(long) n * __IA]; \
		const T br = __B->realp[(long) n * __IB], bi = __B->imagp[(long) n * __IB]; \
		const T d = br * br + bi * bi; \
		__C->realp[(long) n * __IC] = (ar * br + ai * bi) / d; \
		__C->imagp[(long) n * __IC] = (ai * br - ar * bi) / d; \
	} \
}

VDSP_ZVDIV(vDSP_zvdiv, DSPSplitComplex, float)
VDSP_ZVDIV(vDSP_zvdivD, DSPDoubleSplitComplex, double)

// C = A op B with a real B. RE and IM give the parts of C from ar, ai and b.
#define VDSP_ZRV(NAME, SPLIT, T, RE, IM) \
void NAME(const SPLIT* __A, vDSP_Stride __IA, const T* __B, vDSP_Stride __IB, const SPLIT* __C, vDSP_Stride __IC, vDSP_Length __N) \
{ \
	for (vDSP_Length n = 0; n < __N; n++) \
	{ \
		const T ar = __A->realp[(long) n * __IA], ai = __A->imagp[(long) n * __IA]; \
		const T b = __B[(long) n * __IB]; \
		__C->realp[(long) n * __IC] = (RE); \
		__C->imagp[(long) n * __IC] = (IM); \
	} \
}

VDSP_ZRV(vDSP_zrvadd, DSPSplitComplex, float, ar + b, ai)
VDSP_ZRV(vDSP_zrvaddD, DSPDoubleSplitComplex, double, ar + b, ai)
VDSP_ZRV(vDSP_zrvsub, DSPSplitComplex, float, ar - b, ai)
VDSP_ZRV(vDSP_zrvsubD, DSPDoubleSplitComplex, double, ar - b, ai)
VDSP_ZRV(vDSP_zrvmul, DSPSplitComplex, float, ar * b, ai * b)
VDSP_ZRV(vDSP_zrvmulD, DSPDoubleSplitComplex, double, ar * b, ai * b)
VDSP_ZRV(vDSP_zrvdiv, DSPSplitComplex, float, ar / b, ai / b)
VDSP_ZRV(vDSP_zrvdivD, DSPDoubleSplitComplex, double, ar / b, ai / b)

// C = f(A). RE and IM give the parts of C from re and im.
#define VDSP_ZV(NAME, SPLIT, T, RE, IM) \
void NAME(const SPLIT* __A, vDSP_Stride __IA, const SPLIT* __C, vDSP_Stride __IC, vDSP_Length __N) \
{ \
	for (vDSP_Length n = 0; n < __N; n++) \
	{ \
		const T re = __A->realp[(long) n * __IA], im = __A->imagp[(long) n * __IA]; \
		__C->realp[(long) n * __IC] = (RE); \
		__C->imagp[(long) n * __IC] = (IM); \
	} \
}

VDSP_ZV(vDSP_zvconj, DSPSplitComplex, float, re, -im)
VDSP_ZV(vDSP_zvconjD, DSPDoubleSplitComplex, double, re, -im)
VDSP_ZV(vDSP_zvmov, DSPSplitComplex, float, re, im)
VDSP_ZV(vDSP_zvmovD, DSPDoubleSplitComplex, double, re, im)
VDSP_ZV(vDSP_zvneg, DSPSplitComplex, float, -re, -im)
VDSP_ZV(vDSP_zvnegD, DSPDoubleSplitComplex, double, -re, -im)

#define VDSP_ZVFILL(NAME, SPLIT, T) \
void NAME(const SPLIT* __A, const SPLIT* __C, vDSP_Stride __IC, vDSP_Length __N) \
{ \
	if (__N == 0) \
		return; \
	const T re = __A->realp[0], im = __A->imagp[0]; \
	for (vDSP_Length n = 0; n < __N; n++) \
	{ \
		__C->realp[(long) n * __IC] = re; \
		__C->imagp[(long) n * __IC] = im; \
	} \
}

VDSP_ZVFILL(vDSP_zvfill, DSPSplitComplex, float)
VDSP_ZVFILL(vDSP_zvfillD, DSPDoubleSplitComplex, double)
