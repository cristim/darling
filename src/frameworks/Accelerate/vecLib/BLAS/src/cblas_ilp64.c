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

/* The $NEWLAPACK$ILP64 interface: the routines of cblas_ops.c with 64-bit
 * integer arguments. GUESS: 64-bit slices only. */

#ifdef __LP64__

#define ACCELERATE_NEW_LAPACK 1
#define ACCELERATE_LAPACK_ILP64 1

#ifdef __APPLE__
#define BLAS_ILP64_SYMBOL(sym) __asm__("_" #sym "$NEWLAPACK$ILP64")
#else
#define BLAS_ILP64_SYMBOL(sym) __asm__(#sym "$NEWLAPACK$ILP64")
#endif

/* The Fortran names have no public header here. */
void sgemm_(const char* transa, const char* transb, const long* m, const long* n,
            const long* k, const float* alpha, const float* a, const long* lda,
            const float* b, const long* ldb, const float* beta, float* c,
            const long* ldc) BLAS_ILP64_SYMBOL(sgemm);
void dgemm_(const char* transa, const char* transb, const long* m, const long* n,
            const long* k, const double* alpha, const double* a, const long* lda,
            const double* b, const long* ldb, const double* beta, double* c,
            const long* ldc) BLAS_ILP64_SYMBOL(dgemm);

#include "cblas_ops.c"

#endif
