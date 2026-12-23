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

BLAS_REAL BLAS_CBLAS(dot)(const BLAS_INT N, const BLAS_REAL* X, const BLAS_INT incX,
                          const BLAS_REAL* Y, const BLAS_INT incY)
{
	double sum = 0;

	if (N <= 0)
		return 0;
	X += blas_vec_start(N, incX);
	Y += blas_vec_start(N, incY);
	for (BLAS_INT i = 0; i < N; i++)
		sum += (double)X[(ptrdiff_t)i * incX] * (double)Y[(ptrdiff_t)i * incY];
	return (BLAS_REAL)sum;
}

BLAS_ALIAS(BLAS_REAL, BLAS_CBLAS(dot), BLAS_CBLAS(dot),
           (const BLAS_INT N, const BLAS_REAL* X, const BLAS_INT incX, const BLAS_REAL* Y, const BLAS_INT incY),
           (N, X, incX, Y, incY))

void BLAS_CBLAS(axpy)(const BLAS_INT N, const BLAS_REAL alpha, const BLAS_REAL* X,
                      const BLAS_INT incX, BLAS_REAL* Y, const BLAS_INT incY)
{
	if (N <= 0 || alpha == 0)
		return;
	X += blas_vec_start(N, incX);
	Y += blas_vec_start(N, incY);
	for (BLAS_INT i = 0; i < N; i++)
		Y[(ptrdiff_t)i * incY] += alpha * X[(ptrdiff_t)i * incX];
}

BLAS_ALIAS(void, BLAS_CBLAS(axpy), BLAS_CBLAS(axpy),
           (const BLAS_INT N, const BLAS_REAL alpha, const BLAS_REAL* X, const BLAS_INT incX,
            BLAS_REAL* Y, const BLAS_INT incY),
           (N, alpha, X, incX, Y, incY))

void BLAS_CBLAS(copy)(const BLAS_INT N, const BLAS_REAL* X, const BLAS_INT incX,
                      BLAS_REAL* Y, const BLAS_INT incY)
{
	if (N <= 0)
		return;
	X += blas_vec_start(N, incX);
	Y += blas_vec_start(N, incY);
	for (BLAS_INT i = 0; i < N; i++)
		Y[(ptrdiff_t)i * incY] = X[(ptrdiff_t)i * incX];
}

BLAS_ALIAS(void, BLAS_CBLAS(copy), BLAS_CBLAS(copy),
           (const BLAS_INT N, const BLAS_REAL* X, const BLAS_INT incX, BLAS_REAL* Y, const BLAS_INT incY),
           (N, X, incX, Y, incY))

void BLAS_CBLAS(swap)(const BLAS_INT N, BLAS_REAL* X, const BLAS_INT incX,
                      BLAS_REAL* Y, const BLAS_INT incY)
{
	if (N <= 0)
		return;
	X += blas_vec_start(N, incX);
	Y += blas_vec_start(N, incY);
	for (BLAS_INT i = 0; i < N; i++)
	{
		const BLAS_REAL t = X[(ptrdiff_t)i * incX];
		X[(ptrdiff_t)i * incX] = Y[(ptrdiff_t)i * incY];
		Y[(ptrdiff_t)i * incY] = t;
	}
}

BLAS_ALIAS(void, BLAS_CBLAS(swap), BLAS_CBLAS(swap),
           (const BLAS_INT N, BLAS_REAL* X, const BLAS_INT incX, BLAS_REAL* Y, const BLAS_INT incY),
           (N, X, incX, Y, incY))

/* Does nothing for incX <= 0, as the reference definition says. */
void BLAS_CBLAS(scal)(const BLAS_INT N, const BLAS_REAL alpha, BLAS_REAL* X, const BLAS_INT incX)
{
	if (N <= 0 || incX <= 0)
		return;
	for (BLAS_INT i = 0; i < N; i++)
		X[(ptrdiff_t)i * incX] *= alpha;
}

BLAS_ALIAS(void, BLAS_CBLAS(scal), BLAS_CBLAS(scal),
           (const BLAS_INT N, const BLAS_REAL alpha, BLAS_REAL* X, const BLAS_INT incX),
           (N, alpha, X, incX))

/* GUESS: the next three return 0 for incX <= 0, as the classic definition
 * does; newer reference nrm2 also takes a negative incX. */

BLAS_REAL BLAS_CBLAS(nrm2)(const BLAS_INT N, const BLAS_REAL* X, const BLAS_INT incX)
{
	double max = 0, sum = 0;

	if (N <= 0 || incX <= 0)
		return 0;
	for (BLAS_INT i = 0; i < N; i++)
	{
		const double a = fabs((double)X[(ptrdiff_t)i * incX]);
		if (isnan(a))
			return (BLAS_REAL)a;
		if (a > max)
			max = a;
	}
	if (max == 0 || isinf(max))
		return (BLAS_REAL)max;
	/* Scaled by the largest element, so no square overflows or vanishes. */
	for (BLAS_INT i = 0; i < N; i++)
	{
		const double r = (double)X[(ptrdiff_t)i * incX] / max;
		sum += r * r;
	}
	return (BLAS_REAL)(max * sqrt(sum));
}

BLAS_ALIAS(BLAS_REAL, BLAS_CBLAS(nrm2), BLAS_CBLAS(nrm2),
           (const BLAS_INT N, const BLAS_REAL* X, const BLAS_INT incX), (N, X, incX))

BLAS_REAL BLAS_CBLAS(asum)(const BLAS_INT N, const BLAS_REAL* X, const BLAS_INT incX)
{
	double sum = 0;

	if (N <= 0 || incX <= 0)
		return 0;
	for (BLAS_INT i = 0; i < N; i++)
		sum += fabs((double)X[(ptrdiff_t)i * incX]);
	return (BLAS_REAL)sum;
}

BLAS_ALIAS(BLAS_REAL, BLAS_CBLAS(asum), BLAS_CBLAS(asum),
           (const BLAS_INT N, const BLAS_REAL* X, const BLAS_INT incX), (N, X, incX))

/* Zero-based index of the first element of largest magnitude. GUESS: a NaN
 * never replaces the current maximum, as in the reference definition. */
BLAS_INT BLAS_JOIN(BLAS_JOIN(cblas_i, BLAS_P), amax)(const BLAS_INT N, const BLAS_REAL* X, const BLAS_INT incX)
{
	BLAS_INT best = 0;
	double max;

	if (N <= 0 || incX <= 0)
		return 0;
	max = fabs((double)X[0]);
	for (BLAS_INT i = 1; i < N; i++)
	{
		const double a = fabs((double)X[(ptrdiff_t)i * incX]);
		if (a > max)
		{
			max = a;
			best = i;
		}
	}
	return best;
}

BLAS_ALIAS(BLAS_INT, BLAS_JOIN(BLAS_JOIN(cblas_i, BLAS_P), amax),
           BLAS_JOIN(BLAS_JOIN(cblas_i, BLAS_P), amax),
           (const BLAS_INT N, const BLAS_REAL* X, const BLAS_INT incX), (N, X, incX))

void BLAS_CBLAS(rot)(const BLAS_INT N, BLAS_REAL* X, const BLAS_INT incX, BLAS_REAL* Y,
                     const BLAS_INT incY, const BLAS_REAL c, const BLAS_REAL s)
{
	if (N <= 0)
		return;
	X += blas_vec_start(N, incX);
	Y += blas_vec_start(N, incY);
	for (BLAS_INT i = 0; i < N; i++)
	{
		const BLAS_REAL x = X[(ptrdiff_t)i * incX], y = Y[(ptrdiff_t)i * incY];
		X[(ptrdiff_t)i * incX] = c * x + s * y;
		Y[(ptrdiff_t)i * incY] = c * y - s * x;
	}
}

BLAS_ALIAS(void, BLAS_CBLAS(rot), BLAS_CBLAS(rot),
           (const BLAS_INT N, BLAS_REAL* X, const BLAS_INT incX, BLAS_REAL* Y, const BLAS_INT incY,
            const BLAS_REAL c, const BLAS_REAL s),
           (N, X, incX, Y, incY, c, s))

/* Givens rotation: r replaces a, the reconstruction value z replaces b. */
void BLAS_CBLAS(rotg)(BLAS_REAL* a, BLAS_REAL* b, BLAS_REAL* c, BLAS_REAL* s)
{
	const double x = *a, y = *b;
	const int a_larger = fabs(x) > fabs(y);
	const double r = copysign(hypot(x, y), a_larger ? x : y);
	BLAS_REAL z;

	if (r == 0)
	{
		*c = 1;
		*s = 0;
		*a = *b = 0;
		return;
	}
	*c = (BLAS_REAL)(x / r);
	*s = (BLAS_REAL)(y / r);
	if (a_larger)
		z = *s;
	else if (*c != 0)
		z = 1 / *c;
	else
		z = 1;
	*a = (BLAS_REAL)r;
	*b = z;
}

BLAS_ALIAS(void, BLAS_CBLAS(rotg), BLAS_CBLAS(rotg),
           (BLAS_REAL* a, BLAS_REAL* b, BLAS_REAL* c, BLAS_REAL* s), (a, b, c, s))
