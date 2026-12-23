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

/* C = alpha op(A) op(B) + beta C. Included once per precision by cblas_ops.c. */

void BLAS_CBLAS(gemm)(const enum CBLAS_ORDER Order, const enum CBLAS_TRANSPOSE TransA,
                      const enum CBLAS_TRANSPOSE TransB, const BLAS_INT M, const BLAS_INT N,
                      const BLAS_INT K, const BLAS_REAL alpha, const BLAS_REAL* A,
                      const BLAS_INT lda, const BLAS_REAL* B, const BLAS_INT ldb,
                      const BLAS_REAL beta, BLAS_REAL* C, const BLAS_INT ldc)
{
	const char* fn = BLAS_STR(BLAS_CBLAS(gemm));
	const BLAS_REAL *a = A, *b = B;
	ptrdiff_t ars, acs, brs, bcs;
	BLAS_INT m = M, n = N;

	BLAS_CHECK(fn, blas_valid_order(Order), Order);
	BLAS_CHECK(fn, blas_valid_trans(TransA), TransA);
	BLAS_CHECK(fn, blas_valid_trans(TransB), TransB);
	BLAS_CHECK(fn, M >= 0, M);
	BLAS_CHECK(fn, N >= 0, N);
	BLAS_CHECK(fn, K >= 0, K);
	BLAS_CHECK(fn, lda >= blas_max1(blas_unit_rows(Order, TransA) ? M : K), lda);
	BLAS_CHECK(fn, ldb >= blas_max1(blas_unit_rows(Order, TransB) ? K : N), ldb);
	BLAS_CHECK(fn, ldc >= blas_max1(Order == CblasColMajor ? M : N), ldc);

	if (M == 0 || N == 0 || ((alpha == 0 || K == 0) && beta == 1))
		return;
	if (C == NULL || (alpha != 0 && K != 0 && (A == NULL || B == NULL)))
	{
		blas_report_null_error(fn, "A, B or C");
		return;
	}

	blas_strides(Order, TransA, lda, &ars, &acs);
	blas_strides(Order, TransB, ldb, &brs, &bcs);
	if (Order == CblasRowMajor)
	{
		/* Solve the transposed equation, whose C is column-major. */
		ptrdiff_t rs = ars, cs = acs;
		m = N;
		n = M;
		a = B;
		b = A;
		ars = bcs;
		acs = brs;
		brs = cs;
		bcs = rs;
	}

	/* Not blocked: large matrices are limited by memory bandwidth. */
	for (BLAS_INT j = 0; j < n; j++)
	{
		BLAS_REAL* cj = C + (ptrdiff_t)j * ldc;

		if (beta == 0)
			for (BLAS_INT i = 0; i < m; i++)
				cj[i] = 0;
		else if (beta != 1)
			for (BLAS_INT i = 0; i < m; i++)
				cj[i] *= beta;
		if (alpha == 0 || K == 0)
			continue;

		if (ars == 1)
		{
			for (BLAS_INT p = 0; p < K; p++)
			{
				const BLAS_REAL t = alpha * b[p * brs + j * bcs];
				const BLAS_REAL* ap = a + p * acs;
				for (BLAS_INT i = 0; i < m; i++)
					cj[i] += t * ap[i];
			}
		}
		else
		{
			for (BLAS_INT i = 0; i < m; i++)
			{
				const BLAS_REAL* ai = a + i * ars;
				double sum = 0;
				for (BLAS_INT p = 0; p < K; p++)
					sum += (double)ai[p * acs] * (double)b[p * brs + j * bcs];
				cj[i] += (BLAS_REAL)((double)alpha * sum);
			}
		}
	}
}

BLAS_ALIAS(void, BLAS_CBLAS(gemm), BLAS_CBLAS(gemm),
           (const enum CBLAS_ORDER Order, const enum CBLAS_TRANSPOSE TransA,
            const enum CBLAS_TRANSPOSE TransB, const BLAS_INT M, const BLAS_INT N, const BLAS_INT K,
            const BLAS_REAL alpha, const BLAS_REAL* A, const BLAS_INT lda, const BLAS_REAL* B,
            const BLAS_INT ldb, const BLAS_REAL beta, BLAS_REAL* C, const BLAS_INT ldc),
           (Order, TransA, TransB, M, N, K, alpha, A, lda, B, ldb, beta, C, ldc))

void BLAS_JOIN(BLAS_F77(gemm), _)(const char* transa, const char* transb, const BLAS_INT* m,
                                  const BLAS_INT* n, const BLAS_INT* k, const BLAS_REAL* alpha,
                                  const BLAS_REAL* a, const BLAS_INT* lda, const BLAS_REAL* b,
                                  const BLAS_INT* ldb, const BLAS_REAL* beta, BLAS_REAL* c,
                                  const BLAS_INT* ldc)
{
	BLAS_CBLAS(gemm)(CblasColMajor, blas_trans_char(*transa), blas_trans_char(*transb),
	                 *m, *n, *k, *alpha, a, *lda, b, *ldb, *beta, c, *ldc);
}

BLAS_ALIAS(void, BLAS_JOIN(BLAS_F77(gemm), _), BLAS_F77(gemm),
           (const char* transa, const char* transb, const BLAS_INT* m, const BLAS_INT* n, const BLAS_INT* k,
            const BLAS_REAL* alpha, const BLAS_REAL* a, const BLAS_INT* lda, const BLAS_REAL* b,
            const BLAS_INT* ldb, const BLAS_REAL* beta, BLAS_REAL* c, const BLAS_INT* ldc),
           (transa, transb, m, n, k, alpha, a, lda, b, ldb, beta, c, ldc))
