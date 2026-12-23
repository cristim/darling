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
                      const BLAS_INT M, const BLAS_INT N, const BLAS_REAL alpha, const BLAS_REAL* A,
                      const BLAS_INT lda, const BLAS_REAL* X, const BLAS_INT incX,
                      const BLAS_REAL beta, BLAS_REAL* Y, const BLAS_INT incY)
{
	const char* fn = BLAS_STR(BLAS_CBLAS(gemv));
	const BLAS_INT lenX = TransA == CblasNoTrans ? N : M;
	const BLAS_INT lenY = TransA == CblasNoTrans ? M : N;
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
	for (BLAS_INT i = 0; i < lenY; i++)
	{
		double sum = 0;
		if (alpha != 0)
		{
			const BLAS_REAL* x = X + blas_vec_start(lenX, incX);
			for (BLAS_INT j = 0; j < lenX; j++)
				sum += (double)A[i * rs + j * cs] * (double)x[(ptrdiff_t)j * incX];
			sum *= alpha;
		}
		BLAS_JOIN(blas_update_, BLAS_P)(&Y[blas_vec_start(lenY, incY) + (ptrdiff_t)i * incY],
		                               sum, beta);
	}
}

BLAS_ALIAS(void, BLAS_CBLAS(gemv), BLAS_CBLAS(gemv),
           (const enum CBLAS_ORDER Order, const enum CBLAS_TRANSPOSE TransA, const BLAS_INT M,
            const BLAS_INT N, const BLAS_REAL alpha, const BLAS_REAL* A, const BLAS_INT lda,
            const BLAS_REAL* X, const BLAS_INT incX, const BLAS_REAL beta, BLAS_REAL* Y,
            const BLAS_INT incY),
           (Order, TransA, M, N, alpha, A, lda, X, incX, beta, Y, incY))

/* A += alpha x y' */
void BLAS_CBLAS(ger)(const enum CBLAS_ORDER Order, const BLAS_INT M, const BLAS_INT N,
                     const BLAS_REAL alpha, const BLAS_REAL* X, const BLAS_INT incX,
                     const BLAS_REAL* Y, const BLAS_INT incY, BLAS_REAL* A, const BLAS_INT lda)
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
	for (BLAS_INT i = 0; i < M; i++)
	{
		const BLAS_REAL t = alpha * X[(ptrdiff_t)i * incX];
		BLAS_REAL* row = A + i * rs;
		for (BLAS_INT j = 0; j < N; j++)
			row[j * cs] += t * Y[(ptrdiff_t)j * incY];
	}
}

BLAS_ALIAS(void, BLAS_CBLAS(ger), BLAS_CBLAS(ger),
           (const enum CBLAS_ORDER Order, const BLAS_INT M, const BLAS_INT N, const BLAS_REAL alpha,
            const BLAS_REAL* X, const BLAS_INT incX, const BLAS_REAL* Y, const BLAS_INT incY,
            BLAS_REAL* A, const BLAS_INT lda),
           (Order, M, N, alpha, X, incX, Y, incY, A, lda))

/* C = alpha op(A) op(A)' + beta C, on one triangle of C. */
void BLAS_CBLAS(syrk)(const enum CBLAS_ORDER Order, const enum CBLAS_UPLO Uplo,
                      const enum CBLAS_TRANSPOSE Trans, const BLAS_INT N, const BLAS_INT K,
                      const BLAS_REAL alpha, const BLAS_REAL* A, const BLAS_INT lda,
                      const BLAS_REAL beta, BLAS_REAL* C, const BLAS_INT ldc)
{
	const char* fn = BLAS_STR(BLAS_CBLAS(syrk));
	ptrdiff_t rs, cs, crs, ccs;

	BLAS_CHECK(fn, blas_valid_order(Order), Order);
	BLAS_CHECK(fn, blas_valid_uplo(Uplo), Uplo);
	BLAS_CHECK(fn, blas_valid_trans(Trans), Trans);
	BLAS_CHECK(fn, N >= 0, N);
	BLAS_CHECK(fn, K >= 0, K);
	BLAS_CHECK(fn, lda >= blas_max1(blas_unit_rows(Order, Trans) ? N : K), lda);
	BLAS_CHECK(fn, ldc >= blas_max1(N), ldc);

	if (N == 0 || ((alpha == 0 || K == 0) && beta == 1))
		return;
	if (C == NULL || (alpha != 0 && K != 0 && A == NULL))
	{
		blas_report_null_error(fn, "A or C");
		return;
	}

	blas_strides(Order, Trans, lda, &rs, &cs);
	blas_strides(Order, CblasNoTrans, ldc, &crs, &ccs);
	for (BLAS_INT i = 0; i < N; i++)
	{
		const BLAS_INT end = Uplo == CblasUpper ? N : i + 1;
		for (BLAS_INT j = Uplo == CblasUpper ? i : 0; j < end; j++)
		{
			double sum = 0;
			if (alpha != 0)
			{
				for (BLAS_INT p = 0; p < K; p++)
					sum += (double)A[i * rs + p * cs] * (double)A[j * rs + p * cs];
				sum *= alpha;
			}
			BLAS_JOIN(blas_update_, BLAS_P)(&C[i * crs + j * ccs], sum, beta);
		}
	}
}

BLAS_ALIAS(void, BLAS_CBLAS(syrk), BLAS_CBLAS(syrk),
           (const enum CBLAS_ORDER Order, const enum CBLAS_UPLO Uplo,
            const enum CBLAS_TRANSPOSE Trans, const BLAS_INT N, const BLAS_INT K, const BLAS_REAL alpha,
            const BLAS_REAL* A, const BLAS_INT lda, const BLAS_REAL beta, BLAS_REAL* C,
            const BLAS_INT ldc),
           (Order, Uplo, Trans, N, K, alpha, A, lda, beta, C, ldc))

/* C = alpha A B + beta C (left) or alpha B A + beta C (right), A symmetric with
 * only the Uplo triangle stored. */
void BLAS_CBLAS(symm)(const enum CBLAS_ORDER Order, const enum CBLAS_SIDE Side,
                      const enum CBLAS_UPLO Uplo, const BLAS_INT M, const BLAS_INT N,
                      const BLAS_REAL alpha, const BLAS_REAL* A, const BLAS_INT lda,
                      const BLAS_REAL* B, const BLAS_INT ldb, const BLAS_REAL beta,
                      BLAS_REAL* C, const BLAS_INT ldc)
{
	const char* fn = BLAS_STR(BLAS_CBLAS(symm));
	const int left = Side == CblasLeft;
	const BLAS_INT order_of_A = left ? M : N;
	ptrdiff_t ars, acs, brs, bcs, crs, ccs;

	BLAS_CHECK(fn, blas_valid_order(Order), Order);
	BLAS_CHECK(fn, blas_valid_side(Side), Side);
	BLAS_CHECK(fn, blas_valid_uplo(Uplo), Uplo);
	BLAS_CHECK(fn, M >= 0, M);
	BLAS_CHECK(fn, N >= 0, N);
	BLAS_CHECK(fn, lda >= blas_max1(order_of_A), lda);
	BLAS_CHECK(fn, ldb >= blas_max1(Order == CblasColMajor ? M : N), ldb);
	BLAS_CHECK(fn, ldc >= blas_max1(Order == CblasColMajor ? M : N), ldc);

	if (M == 0 || N == 0 || (alpha == 0 && beta == 1))
		return;
	if (C == NULL || (alpha != 0 && (A == NULL || B == NULL)))
	{
		blas_report_null_error(fn, "A, B or C");
		return;
	}

	blas_strides(Order, CblasNoTrans, lda, &ars, &acs);
	blas_strides(Order, CblasNoTrans, ldb, &brs, &bcs);
	blas_strides(Order, CblasNoTrans, ldc, &crs, &ccs);
	for (BLAS_INT i = 0; i < M; i++)
	{
		for (BLAS_INT j = 0; j < N; j++)
		{
			double sum = 0;
			if (alpha != 0)
			{
				for (BLAS_INT k = 0; k < order_of_A; k++)
				{
					const BLAS_INT r = left ? i : k, c = left ? k : j;
					const int stored = Uplo == CblasUpper ? r <= c : r >= c;
					const double a = A[(stored ? r : c) * ars + (stored ? c : r) * acs];
					sum += a * (double)B[left ? k * brs + j * bcs : i * brs + k * bcs];
				}
				sum *= alpha;
			}
			BLAS_JOIN(blas_update_, BLAS_P)(&C[i * crs + j * ccs], sum, beta);
		}
	}
}

BLAS_ALIAS(void, BLAS_CBLAS(symm), BLAS_CBLAS(symm),
           (const enum CBLAS_ORDER Order, const enum CBLAS_SIDE Side,
            const enum CBLAS_UPLO Uplo, const BLAS_INT M, const BLAS_INT N, const BLAS_REAL alpha,
            const BLAS_REAL* A, const BLAS_INT lda, const BLAS_REAL* B, const BLAS_INT ldb,
            const BLAS_REAL beta, BLAS_REAL* C, const BLAS_INT ldc),
           (Order, Side, Uplo, M, N, alpha, A, lda, B, ldb, beta, C, ldc))

/* x = alpha T^-1 x for the triangular T(i, j) = A[i * rs + j * cs]. */
static void BLAS_JOIN(blas_solve_, BLAS_P)(BLAS_INT n, const BLAS_REAL* A, ptrdiff_t rs,
                                          ptrdiff_t cs, int lower, int unit,
                                          BLAS_REAL alpha, BLAS_REAL* x, ptrdiff_t incx)
{
	for (BLAS_INT k = 0; k < n; k++)
	{
		const BLAS_INT i = lower ? k : n - 1 - k;
		double sum = (double)alpha * x[i * incx];
		for (BLAS_INT j = lower ? 0 : i + 1; j < (lower ? i : n); j++)
			sum -= (double)A[i * rs + j * cs] * (double)x[j * incx];
		if (!unit)
			sum /= A[i * rs + i * cs];
		x[i * incx] = (BLAS_REAL)sum;
	}
}

void BLAS_CBLAS(trsv)(const enum CBLAS_ORDER Order, const enum CBLAS_UPLO Uplo,
                      const enum CBLAS_TRANSPOSE TransA, const enum CBLAS_DIAG Diag,
                      const BLAS_INT N, const BLAS_REAL* A, const BLAS_INT lda, BLAS_REAL* X,
                      const BLAS_INT incX)
{
	const char* fn = BLAS_STR(BLAS_CBLAS(trsv));
	ptrdiff_t rs, cs;

	BLAS_CHECK(fn, blas_valid_order(Order), Order);
	BLAS_CHECK(fn, blas_valid_uplo(Uplo), Uplo);
	BLAS_CHECK(fn, blas_valid_trans(TransA), TransA);
	BLAS_CHECK(fn, blas_valid_diag(Diag), Diag);
	BLAS_CHECK(fn, N >= 0, N);
	BLAS_CHECK(fn, lda >= blas_max1(N), lda);
	BLAS_CHECK(fn, incX != 0, incX);

	if (N == 0)
		return;
	if (A == NULL || X == NULL)
	{
		blas_report_null_error(fn, "A or X");
		return;
	}

	blas_strides(Order, TransA, lda, &rs, &cs);
	/* Transposing turns the stored triangle into the other one. */
	BLAS_JOIN(blas_solve_, BLAS_P)(N, A, rs, cs, (Uplo == CblasLower) == (TransA == CblasNoTrans),
	                              Diag == CblasUnit, 1, X + blas_vec_start(N, incX), incX);
}

BLAS_ALIAS(void, BLAS_CBLAS(trsv), BLAS_CBLAS(trsv),
           (const enum CBLAS_ORDER Order, const enum CBLAS_UPLO Uplo,
            const enum CBLAS_TRANSPOSE TransA, const enum CBLAS_DIAG Diag, const BLAS_INT N,
            const BLAS_REAL* A, const BLAS_INT lda, BLAS_REAL* X, const BLAS_INT incX),
           (Order, Uplo, TransA, Diag, N, A, lda, X, incX))

/* op(A) X = alpha B (left) or X op(A) = alpha B (right); X replaces B. */
void BLAS_CBLAS(trsm)(const enum CBLAS_ORDER Order, const enum CBLAS_SIDE Side,
                      const enum CBLAS_UPLO Uplo, const enum CBLAS_TRANSPOSE TransA,
                      const enum CBLAS_DIAG Diag, const BLAS_INT M, const BLAS_INT N,
                      const BLAS_REAL alpha, const BLAS_REAL* A, const BLAS_INT lda,
                      BLAS_REAL* B, const BLAS_INT ldb)
{
	const char* fn = BLAS_STR(BLAS_CBLAS(trsm));
	const int left = Side == CblasLeft;
	const BLAS_INT order_of_A = left ? M : N;
	ptrdiff_t ars, acs, brs, bcs;
	int lower;

	BLAS_CHECK(fn, blas_valid_order(Order), Order);
	BLAS_CHECK(fn, blas_valid_side(Side), Side);
	BLAS_CHECK(fn, blas_valid_uplo(Uplo), Uplo);
	BLAS_CHECK(fn, blas_valid_trans(TransA), TransA);
	BLAS_CHECK(fn, blas_valid_diag(Diag), Diag);
	BLAS_CHECK(fn, M >= 0, M);
	BLAS_CHECK(fn, N >= 0, N);
	BLAS_CHECK(fn, lda >= blas_max1(order_of_A), lda);
	BLAS_CHECK(fn, ldb >= blas_max1(Order == CblasColMajor ? M : N), ldb);

	if (M == 0 || N == 0)
		return;
	if (B == NULL || (alpha != 0 && A == NULL))
	{
		blas_report_null_error(fn, "A or B");
		return;
	}

	blas_strides(Order, TransA, lda, &ars, &acs);
	blas_strides(Order, CblasNoTrans, ldb, &brs, &bcs);
	lower = (Uplo == CblasLower) == (TransA == CblasNoTrans);
	if (alpha == 0)
	{
		for (BLAS_INT i = 0; i < M; i++)
			for (BLAS_INT j = 0; j < N; j++)
				B[i * brs + j * bcs] = 0;
	}
	else if (left)
	{
		for (BLAS_INT j = 0; j < N; j++)
			BLAS_JOIN(blas_solve_, BLAS_P)(M, A, ars, acs, lower, Diag == CblasUnit, alpha,
			                              B + j * bcs, brs);
	}
	else
	{
		/* Each row of X solves the transposed system. */
		for (BLAS_INT i = 0; i < M; i++)
			BLAS_JOIN(blas_solve_, BLAS_P)(N, A, acs, ars, !lower, Diag == CblasUnit, alpha,
			                              B + i * brs, bcs);
	}
}

BLAS_ALIAS(void, BLAS_CBLAS(trsm), BLAS_CBLAS(trsm),
           (const enum CBLAS_ORDER Order, const enum CBLAS_SIDE Side,
            const enum CBLAS_UPLO Uplo, const enum CBLAS_TRANSPOSE TransA,
            const enum CBLAS_DIAG Diag, const BLAS_INT M, const BLAS_INT N, const BLAS_REAL alpha,
            const BLAS_REAL* A, const BLAS_INT lda, BLAS_REAL* B, const BLAS_INT ldb),
           (Order, Side, Uplo, TransA, Diag, M, N, alpha, A, lda, B, ldb))

/* B = alpha op(A) B (left) or alpha B op(A) (right), A triangular. */
void BLAS_CBLAS(trmm)(const enum CBLAS_ORDER Order, const enum CBLAS_SIDE Side,
                      const enum CBLAS_UPLO Uplo, const enum CBLAS_TRANSPOSE TransA,
                      const enum CBLAS_DIAG Diag, const BLAS_INT M, const BLAS_INT N,
                      const BLAS_REAL alpha, const BLAS_REAL* A, const BLAS_INT lda,
                      BLAS_REAL* B, const BLAS_INT ldb)
{
	const char* fn = BLAS_STR(BLAS_CBLAS(trmm));
	const int left = Side == CblasLeft;
	const BLAS_INT n = left ? M : N, vectors = left ? N : M;
	ptrdiff_t rs, cs, brs, bcs, step, next;
	int lower;

	BLAS_CHECK(fn, blas_valid_order(Order), Order);
	BLAS_CHECK(fn, blas_valid_side(Side), Side);
	BLAS_CHECK(fn, blas_valid_uplo(Uplo), Uplo);
	BLAS_CHECK(fn, blas_valid_trans(TransA), TransA);
	BLAS_CHECK(fn, blas_valid_diag(Diag), Diag);
	BLAS_CHECK(fn, M >= 0, M);
	BLAS_CHECK(fn, N >= 0, N);
	BLAS_CHECK(fn, lda >= blas_max1(n), lda);
	BLAS_CHECK(fn, ldb >= blas_max1(Order == CblasColMajor ? M : N), ldb);

	if (M == 0 || N == 0)
		return;
	if (B == NULL || (alpha != 0 && A == NULL))
	{
		blas_report_null_error(fn, "A or B");
		return;
	}

	blas_strides(Order, TransA, lda, &rs, &cs);
	blas_strides(Order, CblasNoTrans, ldb, &brs, &bcs);
	lower = (Uplo == CblasLower) == (TransA == CblasNoTrans);
	/* On the right, each row of B is multiplied by the transpose of op(A). */
	if (!left)
	{
		const ptrdiff_t t = rs;
		rs = cs;
		cs = t;
		lower = !lower;
	}
	step = left ? brs : bcs;
	next = left ? bcs : brs;

	for (BLAS_INT v = 0; v < vectors; v++)
	{
		BLAS_REAL* x = B + v * next;
		/* Ordered so that x[j] is still the input when it is read. */
		for (BLAS_INT k = 0; k < n; k++)
		{
			const BLAS_INT i = lower ? n - 1 - k : k;
			double sum = 0;
			if (alpha != 0)
			{
				sum = Diag == CblasUnit ? x[i * step] : (double)A[i * rs + i * cs] * x[i * step];
				for (BLAS_INT j = lower ? 0 : i + 1; j < (lower ? i : n); j++)
					sum += (double)A[i * rs + j * cs] * (double)x[j * step];
				sum *= alpha;
			}
			x[i * step] = (BLAS_REAL)sum;
		}
	}
}

BLAS_ALIAS(void, BLAS_CBLAS(trmm), BLAS_CBLAS(trmm),
           (const enum CBLAS_ORDER Order, const enum CBLAS_SIDE Side,
            const enum CBLAS_UPLO Uplo, const enum CBLAS_TRANSPOSE TransA,
            const enum CBLAS_DIAG Diag, const BLAS_INT M, const BLAS_INT N, const BLAS_REAL alpha,
            const BLAS_REAL* A, const BLAS_INT lda, BLAS_REAL* B, const BLAS_INT ldb),
           (Order, Side, Uplo, TransA, Diag, M, N, alpha, A, lda, B, ldb))
