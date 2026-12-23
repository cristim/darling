/*
 * This file is part of Darling.
 *
 * Copyright (C) 2026 Darling Developers
 *
 * Darling is free software: you can redistribute it and/or modify
 * it under the terms of the GNU General Public License as published by
 * the Free Software Foundation, either version 3 of the License, or
 * (at your option) any later version.
 *
 * Darling is distributed in the hope that it will be useful,
 * but WITHOUT ANY WARRANTY; without even the implied warranty of
 * MERCHANTABILITY or FITNESS FOR A PARTICULAR PURPOSE.  See the
 * GNU General Public License for more details.
 *
 * You should have received a copy of the GNU General Public License
 * along with Darling.  If not, see <http://www.gnu.org/licenses/>.
 */

/*
 * Written from the published BLAS definition: CBLAS implementations
 * exporting both the standard and the $NEWLAPACK symbols.
 */

#ifdef ACCELERATE_LAPACK_ILP64
/* Second compilation, from cblas_ilp64.c: cblas.h binds each definition to its
 * $ILP64 symbol. BLAS.h, with its int prototypes, stays out. */
#include <BLAS/cblas.h>
#define BLAS_INT __LAPACK_int
#else
#include <BLAS/BLAS.h>
#define BLAS_INT int
#endif

#include <math.h>
#include <stddef.h>
#include <stdio.h>

#if defined(__APPLE__)
#define BLAS_NEWLAPACK_ASM(sym) __asm__("_" #sym "$NEWLAPACK")
#else
#define BLAS_NEWLAPACK_ASM(sym) __asm__(#sym "$NEWLAPACK")
#endif

/* Callers built with ACCELERATE_NEW_LAPACK import sym$NEWLAPACK. */
#ifdef ACCELERATE_LAPACK_ILP64
#define BLAS_ALIAS(ret, fn, sym, params, args)
#else
#define BLAS_ALIAS(ret, fn, sym, params, args) BLAS_ALIAS_(ret, fn, sym, params, args)
#define BLAS_ALIAS_(ret, fn, sym, params, args) \
	ret fn##_newlapack params BLAS_NEWLAPACK_ASM(sym); \
	ret fn##_newlapack params { return fn args; }
#endif

/* Names for the files that are included once per precision. */
#define BLAS_JOIN_(a, b) a##b
#define BLAS_JOIN(a, b) BLAS_JOIN_(a, b)
#define BLAS_CBLAS(op) BLAS_JOIN(BLAS_JOIN(cblas_, BLAS_P), op)
#define BLAS_F77(op) BLAS_JOIN(BLAS_P, op)
#define BLAS_STR_(x) #x
#define BLAS_STR(x) BLAS_STR_(x)

/* GUESS: report and return; Apple's error handler is not implemented. */
#define BLAS_CHECK(fn, cond, arg) \
	do { if (!(cond)) { blas_report_param_error(fn, #arg, (long)(arg)); return; } } while (0)

static void blas_report_param_error(const char* func, const char* param, long value)
{
	fprintf(stderr, "vecLib BLAS: %s invalid parameter %s (%ld)\n", func, param, value);
}

static void blas_report_null_error(const char* func, const char* param)
{
	fprintf(stderr, "vecLib BLAS: %s unexpected NULL pointer for %s\n", func, param);
}

static inline BLAS_INT blas_max1(BLAS_INT n)
{
	return n > 1 ? n : 1;
}

static inline int blas_valid_order(enum CBLAS_ORDER order)
{
	return order == CblasRowMajor || order == CblasColMajor;
}

static inline int blas_valid_trans(enum CBLAS_TRANSPOSE trans)
{
	return trans == CblasNoTrans || trans == CblasTrans || trans == CblasConjTrans;
}

static inline int blas_valid_side(enum CBLAS_SIDE side)
{
	return side == CblasLeft || side == CblasRight;
}

static inline int blas_valid_diag(enum CBLAS_DIAG diag)
{
	return diag == CblasNonUnit || diag == CblasUnit;
}

static inline int blas_valid_uplo(enum CBLAS_UPLO uplo)
{
	return uplo == CblasUpper || uplo == CblasLower;
}

/* Whether consecutive rows of op(X) are adjacent in memory. */
static inline int blas_unit_rows(enum CBLAS_ORDER order, enum CBLAS_TRANSPOSE trans)
{
	return (order == CblasColMajor) == (trans == CblasNoTrans);
}

/* op(X)(i, j) is X[i * rs + j * cs]. */
static inline void blas_strides(enum CBLAS_ORDER order, enum CBLAS_TRANSPOSE trans,
                                BLAS_INT ld, ptrdiff_t* rs, ptrdiff_t* cs)
{
	*rs = blas_unit_rows(order, trans) ? 1 : ld;
	*cs = blas_unit_rows(order, trans) ? ld : 1;
}

static inline enum CBLAS_TRANSPOSE blas_trans_char(char c)
{
	if (c == 'N' || c == 'n')
		return CblasNoTrans;
	if (c == 'T' || c == 't')
		return CblasTrans;
	if (c == 'C' || c == 'c')
		return CblasConjTrans;
	return (enum CBLAS_TRANSPOSE)0;
}

static inline ptrdiff_t blas_vec_start(BLAS_INT len, BLAS_INT inc)
{
	if (inc > 0)
		return 0;
	return (1 - (ptrdiff_t)len) * inc;
}

#define BLAS_REAL float
#define BLAS_P s
#include "cblas_gemm.h"
#include "cblas_level1.h"
#include "cblas_level23.h"
#undef BLAS_REAL
#undef BLAS_P

#define BLAS_REAL double
#define BLAS_P d
#include "cblas_gemm.h"
#include "cblas_level1.h"
#include "cblas_level23.h"
#undef BLAS_REAL
#undef BLAS_P

/* Single-precision inputs, accumulated in double precision. */
static double blas_dsdot(BLAS_INT N, const float* X, BLAS_INT incX, const float* Y, BLAS_INT incY)
{
	double sum = 0;

	if (N <= 0)
		return 0;
	X += blas_vec_start(N, incX);
	Y += blas_vec_start(N, incY);
	for (BLAS_INT i = 0; i < N; i++)
		sum += (double)X[(ptrdiff_t)i * incX] * (double)Y[(ptrdiff_t)i * incY];
	return sum;
}

double cblas_dsdot(const BLAS_INT N, const float* X, const BLAS_INT incX, const float* Y, const BLAS_INT incY)
{
	return blas_dsdot(N, X, incX, Y, incY);
}

float cblas_sdsdot(const BLAS_INT N, const float alpha, const float* X, const BLAS_INT incX,
                   const float* Y, const BLAS_INT incY)
{
	return (float)((double)alpha + blas_dsdot(N, X, incX, Y, incY));
}

BLAS_ALIAS(double, cblas_dsdot, cblas_dsdot,
           (const BLAS_INT N, const float* X, const BLAS_INT incX, const float* Y, const BLAS_INT incY),
           (N, X, incX, Y, incY))

BLAS_ALIAS(float, cblas_sdsdot, cblas_sdsdot,
           (const BLAS_INT N, const float alpha, const float* X, const BLAS_INT incX,
            const float* Y, const BLAS_INT incY),
           (N, alpha, X, incX, Y, incY))
