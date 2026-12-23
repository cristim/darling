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

/* Level 1. Included once per precision by cblas_ops.c. A negative increment
 * walks the vector from its last element. */

BLAS_REAL BLAS_CBLAS(dot)(const int N, const BLAS_REAL* X, const int incX,
                          const BLAS_REAL* Y, const int incY)
{
	double sum = 0;

	if (N <= 0)
		return 0;
	X += blas_vec_start(N, incX);
	Y += blas_vec_start(N, incY);
	for (int i = 0; i < N; i++)
		sum += (double)X[(ptrdiff_t)i * incX] * (double)Y[(ptrdiff_t)i * incY];
	return (BLAS_REAL)sum;
}

BLAS_ALIAS(BLAS_REAL, BLAS_CBLAS(dot), BLAS_CBLAS(dot),
           (const int N, const BLAS_REAL* X, const int incX, const BLAS_REAL* Y, const int incY),
           (N, X, incX, Y, incY))

void BLAS_CBLAS(axpy)(const int N, const BLAS_REAL alpha, const BLAS_REAL* X,
                      const int incX, BLAS_REAL* Y, const int incY)
{
	if (N <= 0 || alpha == 0)
		return;
	X += blas_vec_start(N, incX);
	Y += blas_vec_start(N, incY);
	for (int i = 0; i < N; i++)
		Y[(ptrdiff_t)i * incY] += alpha * X[(ptrdiff_t)i * incX];
}

BLAS_ALIAS(void, BLAS_CBLAS(axpy), BLAS_CBLAS(axpy),
           (const int N, const BLAS_REAL alpha, const BLAS_REAL* X, const int incX,
            BLAS_REAL* Y, const int incY),
           (N, alpha, X, incX, Y, incY))

void BLAS_CBLAS(copy)(const int N, const BLAS_REAL* X, const int incX,
                      BLAS_REAL* Y, const int incY)
{
	if (N <= 0)
		return;
	X += blas_vec_start(N, incX);
	Y += blas_vec_start(N, incY);
	for (int i = 0; i < N; i++)
		Y[(ptrdiff_t)i * incY] = X[(ptrdiff_t)i * incX];
}

BLAS_ALIAS(void, BLAS_CBLAS(copy), BLAS_CBLAS(copy),
           (const int N, const BLAS_REAL* X, const int incX, BLAS_REAL* Y, const int incY),
           (N, X, incX, Y, incY))

void BLAS_CBLAS(swap)(const int N, BLAS_REAL* X, const int incX,
                      BLAS_REAL* Y, const int incY)
{
	if (N <= 0)
		return;
	X += blas_vec_start(N, incX);
	Y += blas_vec_start(N, incY);
	for (int i = 0; i < N; i++)
	{
		const BLAS_REAL t = X[(ptrdiff_t)i * incX];
		X[(ptrdiff_t)i * incX] = Y[(ptrdiff_t)i * incY];
		Y[(ptrdiff_t)i * incY] = t;
	}
}

BLAS_ALIAS(void, BLAS_CBLAS(swap), BLAS_CBLAS(swap),
           (const int N, BLAS_REAL* X, const int incX, BLAS_REAL* Y, const int incY),
           (N, X, incX, Y, incY))

/* Does nothing for incX <= 0, as the reference definition says. */
void BLAS_CBLAS(scal)(const int N, const BLAS_REAL alpha, BLAS_REAL* X, const int incX)
{
	if (N <= 0 || incX <= 0)
		return;
	for (int i = 0; i < N; i++)
		X[(ptrdiff_t)i * incX] *= alpha;
}

BLAS_ALIAS(void, BLAS_CBLAS(scal), BLAS_CBLAS(scal),
           (const int N, const BLAS_REAL alpha, BLAS_REAL* X, const int incX),
           (N, alpha, X, incX))
