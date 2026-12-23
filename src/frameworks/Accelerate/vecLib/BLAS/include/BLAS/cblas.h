/*
 This file is part of Darling.

 Copyright (C) 2019 Lubos Dolezel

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

/* The public CBLAS declarations: only functions that are implemented. BLAS.h
 * also declares the stubs and stays private to the library. */

#ifndef _CBLAS_H_
#define _CBLAS_H_

#ifdef __APPLE__
#include <Availability.h>
#define _BLAS_THREADING_AVAILABLE __API_AVAILABLE(macos(15.0), ios(18.0), watchos(11.0), tvos(18.0))
#else
#define _BLAS_THREADING_AVAILABLE
#endif

#ifndef CBLAS_ENUM_DEFINED_H
#define CBLAS_ENUM_DEFINED_H
enum CBLAS_ORDER { CblasRowMajor = 101, CblasColMajor = 102 };
enum CBLAS_TRANSPOSE { CblasNoTrans = 111, CblasTrans = 112, CblasConjTrans = 113, AtlasConj = 114 };
enum CBLAS_UPLO { CblasUpper = 121, CblasLower = 122 };
enum CBLAS_DIAG { CblasNonUnit = 131, CblasUnit = 132 };
enum CBLAS_SIDE { CblasLeft = 141, CblasRight = 142 };
#endif

/* With ACCELERATE_NEW_LAPACK calls go to sym$NEWLAPACK, and with
 * ACCELERATE_LAPACK_ILP64 as well to sym$NEWLAPACK$ILP64, whose integer
 * arguments are 64-bit. */
#if defined(ACCELERATE_NEW_LAPACK) && defined(ACCELERATE_LAPACK_ILP64)
#ifndef __LP64__
/* GUESS: there is no 32-bit ILP64 interface. */
#error "ACCELERATE_LAPACK_ILP64 needs a 64-bit build"
#endif
typedef long __LAPACK_int;
#define _CBLAS_SUFFIX "$NEWLAPACK$ILP64"
#else
typedef int __LAPACK_int;
#ifdef ACCELERATE_NEW_LAPACK
#define _CBLAS_SUFFIX "$NEWLAPACK"
#endif
#endif

#if !defined(_CBLAS_SUFFIX)
#define _CBLAS_NAME(name)
#elif defined(__APPLE__)
#define _CBLAS_NAME(name) __asm__("_" #name _CBLAS_SUFFIX)
#else
#define _CBLAS_NAME(name) __asm__(#name _CBLAS_SUFFIX)
#endif

#ifdef __cplusplus
extern "C" {
#endif

void cblas_sgemv(const enum CBLAS_ORDER Order, const enum CBLAS_TRANSPOSE TransA,
                 const __LAPACK_int M, const __LAPACK_int N, const float alpha, const float* A,
                 const __LAPACK_int lda, const float* X, const __LAPACK_int incX, const float beta,
                 float* Y, const __LAPACK_int incY) _CBLAS_NAME(cblas_sgemv);
void cblas_ssyrk(const enum CBLAS_ORDER Order, const enum CBLAS_UPLO Uplo,
                 const enum CBLAS_TRANSPOSE Trans, const __LAPACK_int N, const __LAPACK_int K,
                 const float alpha, const float* A, const __LAPACK_int lda, const float beta,
                 float* C, const __LAPACK_int ldc) _CBLAS_NAME(cblas_ssyrk);
void cblas_dgemm(const enum CBLAS_ORDER Order, const enum CBLAS_TRANSPOSE TransA,
                 const enum CBLAS_TRANSPOSE TransB, const __LAPACK_int M, const __LAPACK_int N, const __LAPACK_int K,
                 const double alpha, const double *A, const __LAPACK_int lda, const double *B,
                 const __LAPACK_int ldb, const double beta, double *C, const __LAPACK_int ldc)
	_CBLAS_NAME(cblas_dgemm);
void cblas_sgemm(const enum CBLAS_ORDER Order, const enum CBLAS_TRANSPOSE TransA,
                 const enum CBLAS_TRANSPOSE TransB, const __LAPACK_int M, const __LAPACK_int N, const __LAPACK_int K,
                 const float alpha, const float *A, const __LAPACK_int lda, const float *B,
                 const __LAPACK_int ldb, const float beta, float *C, const __LAPACK_int ldc)
	_CBLAS_NAME(cblas_sgemm);
void cblas_daxpy(const __LAPACK_int N, const double alpha, const double *X,
                 const __LAPACK_int incX, double *Y, const __LAPACK_int incY)
	_CBLAS_NAME(cblas_daxpy);
void cblas_dcopy(const __LAPACK_int N, const double *X, const __LAPACK_int incX,
                 double *Y, const __LAPACK_int incY) _CBLAS_NAME(cblas_dcopy);
double cblas_ddot(const __LAPACK_int N, const double *X, const __LAPACK_int incX,
                  const double *Y, const __LAPACK_int incY) _CBLAS_NAME(cblas_ddot);
void cblas_dscal(const __LAPACK_int N, const double alpha, double *X,
                 const __LAPACK_int incX) _CBLAS_NAME(cblas_dscal);
double cblas_dsdot(const __LAPACK_int N, const float *X, const __LAPACK_int incX,
                   const float *Y, const __LAPACK_int incY) _CBLAS_NAME(cblas_dsdot);
void cblas_dswap(const __LAPACK_int N, double *X, const __LAPACK_int incX,
                 double *Y, const __LAPACK_int incY) _CBLAS_NAME(cblas_dswap);
void cblas_saxpy(const __LAPACK_int N, const float alpha, const float *X,
                 const __LAPACK_int incX, float *Y, const __LAPACK_int incY)
	_CBLAS_NAME(cblas_saxpy);
void cblas_scopy(const __LAPACK_int N, const float *X, const __LAPACK_int incX,
                 float *Y, const __LAPACK_int incY) _CBLAS_NAME(cblas_scopy);
float cblas_sdot(const __LAPACK_int N, const float *X, const __LAPACK_int incX,
                 const float *Y, const __LAPACK_int incY) _CBLAS_NAME(cblas_sdot);
float cblas_sdsdot(const __LAPACK_int N, const float alpha, const float *X,
                   const __LAPACK_int incX, const float *Y, const __LAPACK_int incY)
	_CBLAS_NAME(cblas_sdsdot);
void cblas_sscal(const __LAPACK_int N, const float alpha, float *X,
                 const __LAPACK_int incX) _CBLAS_NAME(cblas_sscal);
void cblas_sswap(const __LAPACK_int N, float *X, const __LAPACK_int incX,
                 float *Y, const __LAPACK_int incY) _CBLAS_NAME(cblas_sswap);
double cblas_dasum(const __LAPACK_int N, const double *X, const __LAPACK_int incX)
	_CBLAS_NAME(cblas_dasum);
double cblas_dnrm2(const __LAPACK_int N, const double *X, const __LAPACK_int incX)
	_CBLAS_NAME(cblas_dnrm2);
void cblas_drot(const __LAPACK_int N, double *X, const __LAPACK_int incX, double *Y,
                const __LAPACK_int incY, const double c, const double s) _CBLAS_NAME(cblas_drot);
void cblas_drotg(double *a, double *b, double *c, double *s) _CBLAS_NAME(cblas_drotg);
__LAPACK_int cblas_idamax(const __LAPACK_int N, const double *X, const __LAPACK_int incX)
	_CBLAS_NAME(cblas_idamax);
__LAPACK_int cblas_isamax(const __LAPACK_int N, const float *X, const __LAPACK_int incX)
	_CBLAS_NAME(cblas_isamax);
float cblas_sasum(const __LAPACK_int N, const float *X, const __LAPACK_int incX)
	_CBLAS_NAME(cblas_sasum);
float cblas_snrm2(const __LAPACK_int N, const float *X, const __LAPACK_int incX)
	_CBLAS_NAME(cblas_snrm2);
void cblas_srot(const __LAPACK_int N, float *X, const __LAPACK_int incX, float *Y,
                const __LAPACK_int incY, const float c, const float s) _CBLAS_NAME(cblas_srot);
void cblas_srotg(float *a, float *b, float *c, float *s) _CBLAS_NAME(cblas_srotg);
void cblas_dgemv(const enum CBLAS_ORDER Order, const enum CBLAS_TRANSPOSE TransA,
                 const __LAPACK_int M, const __LAPACK_int N, const double alpha, const double *A,
                 const __LAPACK_int lda, const double *X, const __LAPACK_int incX, const double beta,
                 double *Y, const __LAPACK_int incY) _CBLAS_NAME(cblas_dgemv);
void cblas_dger(const enum CBLAS_ORDER Order, const __LAPACK_int M, const __LAPACK_int N,
                const double alpha, const double *X, const __LAPACK_int incX, const double *Y,
                const __LAPACK_int incY, double *A, const __LAPACK_int lda) _CBLAS_NAME(cblas_dger);
void cblas_sger(const enum CBLAS_ORDER Order, const __LAPACK_int M, const __LAPACK_int N,
                const float alpha, const float *X, const __LAPACK_int incX, const float *Y,
                const __LAPACK_int incY, float *A, const __LAPACK_int lda) _CBLAS_NAME(cblas_sger);
void cblas_dsymm(const enum CBLAS_ORDER Order, const enum CBLAS_SIDE Side,
                 const enum CBLAS_UPLO Uplo, const __LAPACK_int M, const __LAPACK_int N,
                 const double alpha, const double *A, const __LAPACK_int lda,
                 const double *B, const __LAPACK_int ldb, const double beta, double *C,
                 const __LAPACK_int ldc) _CBLAS_NAME(cblas_dsymm);
void cblas_dsyrk(const enum CBLAS_ORDER Order, const enum CBLAS_UPLO Uplo,
                 const enum CBLAS_TRANSPOSE Trans, const __LAPACK_int N, const __LAPACK_int K,
                 const double alpha, const double *A, const __LAPACK_int lda,
                 const double beta, double *C, const __LAPACK_int ldc) _CBLAS_NAME(cblas_dsyrk);
void cblas_ssymm(const enum CBLAS_ORDER Order, const enum CBLAS_SIDE Side,
                 const enum CBLAS_UPLO Uplo, const __LAPACK_int M, const __LAPACK_int N,
                 const float alpha, const float *A, const __LAPACK_int lda,
                 const float *B, const __LAPACK_int ldb, const float beta, float *C,
                 const __LAPACK_int ldc) _CBLAS_NAME(cblas_ssymm);
void cblas_dtrsm(const enum CBLAS_ORDER Order, const enum CBLAS_SIDE Side,
                 const enum CBLAS_UPLO Uplo, const enum CBLAS_TRANSPOSE TransA,
                 const enum CBLAS_DIAG Diag, const __LAPACK_int M, const __LAPACK_int N,
                 const double alpha, const double *A, const __LAPACK_int lda, double *B,
                 const __LAPACK_int ldb) _CBLAS_NAME(cblas_dtrsm);
void cblas_dtrsv(const enum CBLAS_ORDER Order, const enum CBLAS_UPLO Uplo,
                 const enum CBLAS_TRANSPOSE TransA, const enum CBLAS_DIAG Diag,
                 const __LAPACK_int N, const double *A, const __LAPACK_int lda, double *X,
                 const __LAPACK_int incX) _CBLAS_NAME(cblas_dtrsv);
void cblas_strsm(const enum CBLAS_ORDER Order, const enum CBLAS_SIDE Side,
                 const enum CBLAS_UPLO Uplo, const enum CBLAS_TRANSPOSE TransA,
                 const enum CBLAS_DIAG Diag, const __LAPACK_int M, const __LAPACK_int N,
                 const float alpha, const float *A, const __LAPACK_int lda, float *B,
                 const __LAPACK_int ldb) _CBLAS_NAME(cblas_strsm);
void cblas_strsv(const enum CBLAS_ORDER Order, const enum CBLAS_UPLO Uplo,
                 const enum CBLAS_TRANSPOSE TransA, const enum CBLAS_DIAG Diag,
                 const __LAPACK_int N, const float *A, const __LAPACK_int lda, float *X,
                 const __LAPACK_int incX) _CBLAS_NAME(cblas_strsv);
void cblas_dtrmm(const enum CBLAS_ORDER Order, const enum CBLAS_SIDE Side,
                 const enum CBLAS_UPLO Uplo, const enum CBLAS_TRANSPOSE TransA,
                 const enum CBLAS_DIAG Diag, const __LAPACK_int M, const __LAPACK_int N,
                 const double alpha, const double *A, const __LAPACK_int lda, double *B,
                 const __LAPACK_int ldb) _CBLAS_NAME(cblas_dtrmm);
void cblas_strmm(const enum CBLAS_ORDER Order, const enum CBLAS_SIDE Side,
                 const enum CBLAS_UPLO Uplo, const enum CBLAS_TRANSPOSE TransA,
                 const enum CBLAS_DIAG Diag, const __LAPACK_int M, const __LAPACK_int N,
                 const float alpha, const float *A, const __LAPACK_int lda, float *B,
                 const __LAPACK_int ldb) _CBLAS_NAME(cblas_strmm);

/* GUESS: these have one symbol each under every interface; Apple's pages name no
 * $NEWLAPACK form. */
enum BLAS_THREADING {
	BLAS_THREADING_MULTI_THREADED = 0,
	BLAS_THREADING_SINGLE_THREADED = 1,
	BLAS_THREADING_MAX_OPTIONS = 2
};
int BLASSetThreading(const enum BLAS_THREADING threading) _BLAS_THREADING_AVAILABLE;
enum BLAS_THREADING BLASGetThreading(void) _BLAS_THREADING_AVAILABLE;

#ifdef __cplusplus
}
#endif

#endif
