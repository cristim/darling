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

#include <BLAS/cblas.h>

// This BLAS never starts threads: every call runs single threaded, and
// BLAS_THREADING_MULTI_THREADED is a permission it does not use.
static __thread enum BLAS_THREADING current = BLAS_THREADING_MULTI_THREADED;

int BLASSetThreading(const enum BLAS_THREADING threading)
{
	if (threading != BLAS_THREADING_MULTI_THREADED && threading != BLAS_THREADING_SINGLE_THREADED)
		return -1;
	current = threading;
	return 0;
}

enum BLAS_THREADING BLASGetThreading(void)
{
	return current;
}
