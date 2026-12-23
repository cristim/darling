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

/* Level 2 and 3. Included once per precision by cblas_ops.c. */

/* dst = t + beta dst, where beta == 0 overwrites NaN and infinity. */
static inline void BLAS_JOIN(blas_update_, BLAS_P)(BLAS_REAL* dst, double t, BLAS_REAL beta)
{
	*dst = (BLAS_REAL)(beta == 0 ? t : t + (double)beta * *dst);
}

void BLAS_CBLAS(gemv)(const enum CBLAS_ORDER Order, const enum CBLAS_TRANSPOSE TransA,
                      const int M, const int N, const BLAS_REAL alpha, const BLAS_REAL* A,
                      const int lda, const BLAS_REAL* X, const int incX,
                      const BLAS_REAL beta, BLAS_REAL* Y, const int incY)
{
	const char* fn = BLAS_STR(BLAS_CBLAS(gemv));
	const int lenX = TransA == CblasNoTrans ? N : M;
	const int lenY = TransA == CblasNoTrans ? M : N;
	ptrdiff_t rs, cs;

	BLAS_CHECK(fn, blas_valid_order(Order), Order);
	BLAS_CHECK(fn, blas_valid_trans(TransA), TransA);
	BLAS_CHECK(fn, M >= 0, M);
	BLAS_CHECK(fn, N >= 0, N);
	BLAS_CHECK(fn, incX != 0, incX);
	BLAS_CHECK(fn, incY != 0, incY);
	BLAS_CHECK(fn, lda >= blas_max1(Order == CblasColMajor ? M : N), lda);

	if (M == 0 || N == 0 || (alpha == 0 && beta == 1))
		return;
	if (Y == NULL || (alpha != 0 && (A == NULL || X == NULL)))
	{
		blas_report_null_error(fn, "A, X or Y");
		return;
	}

	blas_strides(Order, TransA, lda, &rs, &cs);
	for (int i = 0; i < lenY; i++)
	{
		double sum = 0;
		if (alpha != 0)
		{
			const BLAS_REAL* x = X + blas_vec_start(lenX, incX);
			for (int j = 0; j < lenX; j++)
				sum += (double)A[i * rs + j * cs] * (double)x[(ptrdiff_t)j * incX];
			sum *= alpha;
		}
		BLAS_JOIN(blas_update_, BLAS_P)(&Y[blas_vec_start(lenY, incY) + (ptrdiff_t)i * incY],
		                               sum, beta);
	}
}

BLAS_ALIAS(void, BLAS_CBLAS(gemv), BLAS_CBLAS(gemv),
           (const enum CBLAS_ORDER Order, const enum CBLAS_TRANSPOSE TransA, const int M,
            const int N, const BLAS_REAL alpha, const BLAS_REAL* A, const int lda,
            const BLAS_REAL* X, const int incX, const BLAS_REAL beta, BLAS_REAL* Y,
            const int incY),
           (Order, TransA, M, N, alpha, A, lda, X, incX, beta, Y, incY))

/* A += alpha x y' */
void BLAS_CBLAS(ger)(const enum CBLAS_ORDER Order, const int M, const int N,
                     const BLAS_REAL alpha, const BLAS_REAL* X, const int incX,
                     const BLAS_REAL* Y, const int incY, BLAS_REAL* A, const int lda)
{
	const char* fn = BLAS_STR(BLAS_CBLAS(ger));
	ptrdiff_t rs, cs;

	BLAS_CHECK(fn, blas_valid_order(Order), Order);
	BLAS_CHECK(fn, M >= 0, M);
	BLAS_CHECK(fn, N >= 0, N);
	BLAS_CHECK(fn, incX != 0, incX);
	BLAS_CHECK(fn, incY != 0, incY);
	BLAS_CHECK(fn, lda >= blas_max1(Order == CblasColMajor ? M : N), lda);

	if (M == 0 || N == 0 || alpha == 0)
		return;
	if (X == NULL || Y == NULL || A == NULL)
	{
		blas_report_null_error(fn, "X, Y or A");
		return;
	}

	X += blas_vec_start(M, incX);
	Y += blas_vec_start(N, incY);
	blas_strides(Order, CblasNoTrans, lda, &rs, &cs);
	for (int i = 0; i < M; i++)
	{
		const BLAS_REAL t = alpha * X[(ptrdiff_t)i * incX];
		BLAS_REAL* row = A + i * rs;
		for (int j = 0; j < N; j++)
			row[j * cs] += t * Y[(ptrdiff_t)j * incY];
	}
}

BLAS_ALIAS(void, BLAS_CBLAS(ger), BLAS_CBLAS(ger),
           (const enum CBLAS_ORDER Order, const int M, const int N, const BLAS_REAL alpha,
            const BLAS_REAL* X, const int incX, const BLAS_REAL* Y, const int incY,
            BLAS_REAL* A, const int lda),
           (Order, M, N, alpha, X, incX, Y, incY, A, lda))
