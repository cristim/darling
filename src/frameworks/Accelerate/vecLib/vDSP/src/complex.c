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

// GUESS for the multiply-add routines and dot products below: every product and sum is rounded on its own, in the
// order written (FP_CONTRACT is off above). The pages give formulas only, so macOS may fuse or reorder them.

// D = A * B + C. RE and IM give the parts of the product from ar, ai, br and bi.
#define VDSP_ZVMA(NAME, SPLIT, T, RE, IM) \
void NAME(const SPLIT* __A, vDSP_Stride __IA, const SPLIT* __B, vDSP_Stride __IB, const SPLIT* __C, vDSP_Stride __IC, const SPLIT* __D, vDSP_Stride __ID, vDSP_Length __N) \
{ \
	for (vDSP_Length n = 0; n < __N; n++) \
	{ \
		const T ar = __A->realp[(long) n * __IA], ai = __A->imagp[(long) n * __IA]; \
		const T br = __B->realp[(long) n * __IB], bi = __B->imagp[(long) n * __IB]; \
		const T cr = __C->realp[(long) n * __IC], ci = __C->imagp[(long) n * __IC]; \
		__D->realp[(long) n * __ID] = (RE) + cr; \
		__D->imagp[(long) n * __ID] = (IM) + ci; \
	} \
}

VDSP_ZVMA(vDSP_zvma, DSPSplitComplex, float, ar * br - ai * bi, ar * bi + ai * br)
VDSP_ZVMA(vDSP_zvmaD, DSPDoubleSplitComplex, double, ar * br - ai * bi, ar * bi + ai * br)
VDSP_ZVMA(vDSP_zvcma, DSPSplitComplex, float, ar * br + ai * bi, ar * bi - ai * br)
VDSP_ZVMA(vDSP_zvcmaD, DSPDoubleSplitComplex, double, ar * br + ai * bi, ar * bi - ai * br)

// F = A * B + C * D + E.
#define VDSP_ZVMMAA(NAME, SPLIT, T) \
void NAME(const SPLIT* __A, vDSP_Stride __IA, const SPLIT* __B, vDSP_Stride __IB, const SPLIT* __C, vDSP_Stride __IC, const SPLIT* __D, vDSP_Stride __ID, const SPLIT* __E, vDSP_Stride __IE, const SPLIT* __F, vDSP_Stride __IF, vDSP_Length __N) \
{ \
	for (vDSP_Length n = 0; n < __N; n++) \
	{ \
		const T ar = __A->realp[(long) n * __IA], ai = __A->imagp[(long) n * __IA]; \
		const T br = __B->realp[(long) n * __IB], bi = __B->imagp[(long) n * __IB]; \
		const T cr = __C->realp[(long) n * __IC], ci = __C->imagp[(long) n * __IC]; \
		const T dr = __D->realp[(long) n * __ID], di = __D->imagp[(long) n * __ID]; \
		const T er = __E->realp[(long) n * __IE], ei = __E->imagp[(long) n * __IE]; \
		__F->realp[(long) n * __IF] = (ar * br - ai * bi) + (cr * dr - ci * di) + er; \
		__F->imagp[(long) n * __IF] = (ar * bi + ai * br) + (cr * di + ci * dr) + ei; \
	} \
}

VDSP_ZVMMAA(vDSP_zvmmaa, DSPSplitComplex, float)
VDSP_ZVMMAA(vDSP_zvmmaaD, DSPDoubleSplitComplex, double)

// C = A * B, with a complex scalar B.
#define VDSP_ZVZSML(NAME, SPLIT, T) \
void NAME(const SPLIT* __A, vDSP_Stride __IA, const SPLIT* __B, const SPLIT* __C, vDSP_Stride __IC, vDSP_Length __N) \
{ \
	if (__N == 0) \
		return; \
	const T br = __B->realp[0], bi = __B->imagp[0]; \
	for (vDSP_Length n = 0; n < __N; n++) \
	{ \
		const T ar = __A->realp[(long) n * __IA], ai = __A->imagp[(long) n * __IA]; \
		__C->realp[(long) n * __IC] = ar * br - ai * bi; \
		__C->imagp[(long) n * __IC] = ar * bi + ai * br; \
	} \
}

VDSP_ZVZSML(vDSP_zvzsml, DSPSplitComplex, float)
VDSP_ZVZSML(vDSP_zvzsmlD, DSPDoubleSplitComplex, double)

// D = A * B + C, with a complex scalar B.
#define VDSP_ZVSMA(NAME, SPLIT, T) \
void NAME(const SPLIT* __A, vDSP_Stride __IA, const SPLIT* __B, const SPLIT* __C, vDSP_Stride __IC, const SPLIT* __D, vDSP_Stride __ID, vDSP_Length __N) \
{ \
	if (__N == 0) \
		return; \
	const T br = __B->realp[0], bi = __B->imagp[0]; \
	for (vDSP_Length n = 0; n < __N; n++) \
	{ \
		const T ar = __A->realp[(long) n * __IA], ai = __A->imagp[(long) n * __IA]; \
		const T cr = __C->realp[(long) n * __IC], ci = __C->imagp[(long) n * __IC]; \
		__D->realp[(long) n * __ID] = (ar * br - ai * bi) + cr; \
		__D->imagp[(long) n * __ID] = (ar * bi + ai * br) + ci; \
	} \
}

VDSP_ZVSMA(vDSP_zvsma, DSPSplitComplex, float)
VDSP_ZVSMA(vDSP_zvsmaD, DSPDoubleSplitComplex, double)

// C = |A| squared + B, with real B and C.
#define VDSP_ZVMGSA(NAME, SPLIT, T) \
void NAME(const SPLIT* __A, vDSP_Stride __IA, const T* __B, vDSP_Stride __IB, T* __C, vDSP_Stride __IC, vDSP_Length __N) \
{ \
	for (vDSP_Length n = 0; n < __N; n++) \
	{ \
		const T re = __A->realp[(long) n * __IA], im = __A->imagp[(long) n * __IA]; \
		__C[(long) n * __IC] = re * re + im * im + __B[(long) n * __IB]; \
	} \
}

VDSP_ZVMGSA(vDSP_zvmgsa, DSPSplitComplex, float)
VDSP_ZVMGSA(vDSP_zvmgsaD, DSPDoubleSplitComplex, double)

// Dot products write one complex element. Each sum starts at +0, so __N equal to 0 gives zero.
#define VDSP_ZDOTPR(NAME, SPLIT, T, RE, IM) \
void NAME(const SPLIT* __A, vDSP_Stride __IA, const SPLIT* __B, vDSP_Stride __IB, const SPLIT* __C, vDSP_Length __N) \
{ \
	T re = 0, im = 0; \
	for (vDSP_Length n = 0; n < __N; n++) \
	{ \
		const T ar = __A->realp[(long) n * __IA], ai = __A->imagp[(long) n * __IA]; \
		const T br = __B->realp[(long) n * __IB], bi = __B->imagp[(long) n * __IB]; \
		re += (RE); \
		im += (IM); \
	} \
	__C->realp[0] = re; \
	__C->imagp[0] = im; \
}

VDSP_ZDOTPR(vDSP_zdotpr, DSPSplitComplex, float, ar * br - ai * bi, ar * bi + ai * br)
VDSP_ZDOTPR(vDSP_zdotprD, DSPDoubleSplitComplex, double, ar * br - ai * bi, ar * bi + ai * br)
VDSP_ZDOTPR(vDSP_zidotpr, DSPSplitComplex, float, ar * br + ai * bi, ar * bi - ai * br)
VDSP_ZDOTPR(vDSP_zidotprD, DSPDoubleSplitComplex, double, ar * br + ai * bi, ar * bi - ai * br)

#define VDSP_ZRDOTPR(NAME, SPLIT, T) \
void NAME(const SPLIT* __A, vDSP_Stride __IA, const T* __B, vDSP_Stride __IB, const SPLIT* __C, vDSP_Length __N) \
{ \
	T re = 0, im = 0; \
	for (vDSP_Length n = 0; n < __N; n++) \
	{ \
		const T b = __B[(long) n * __IB]; \
		re += __A->realp[(long) n * __IA] * b; \
		im += __A->imagp[(long) n * __IA] * b; \
	} \
	__C->realp[0] = re; \
	__C->imagp[0] = im; \
}

VDSP_ZRDOTPR(vDSP_zrdotpr, DSPSplitComplex, float)
VDSP_ZRDOTPR(vDSP_zrdotprD, DSPDoubleSplitComplex, double)
