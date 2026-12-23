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

#include <vDSP/vDSP.h>
#include <math.h>
#include <stddef.h>

// Heapsort: N log N at worst, no recursion or allocation; unstable, as the vDSP_vsorti page allows.
// GUESS: NaN is greater than every number; a negative order is descending, any other ascending.
#define VDSP_HEAPSORT(NAME, E, T, KEY) \
static int NAME##_later(const T* keys, E left, E right, int down) \
{ \
	(void) keys; \
	const T x = down ? KEY(right) : KEY(left), y = down ? KEY(left) : KEY(right); \
	return isnan(x) ? !isnan(y) : x > y; \
} \
\
static void NAME##_sift(E* heap, const T* keys, vDSP_Length root, vDSP_Length end, int down) \
{ \
	for (vDSP_Length child = 2 * root + 1; child < end; child = 2 * root + 1) \
	{ \
		if (child + 1 < end && NAME##_later(keys, heap[child + 1], heap[child], down)) \
			child++; \
		if (!NAME##_later(keys, heap[child], heap[root], down)) \
			return; \
		const E moved = heap[root]; \
		heap[root] = heap[child]; \
		heap[child] = moved; \
		root = child; \
	} \
} \
\
static void NAME(E* heap, const T* keys, vDSP_Length count, int down) \
{ \
	for (vDSP_Length root = count / 2; root-- > 0;) \
		NAME##_sift(heap, keys, root, count, down); \
	for (vDSP_Length end = count; end > 1;) \
	{ \
		const E last = heap[--end]; \
		heap[end] = heap[0]; \
		heap[0] = last; \
		NAME##_sift(heap, keys, 0, end, down); \
	} \
}

#define VALUE_KEY(element) (element)
#define INDEXED_KEY(element) keys[element]

VDSP_HEAPSORT(sortValues, float, float, VALUE_KEY)
VDSP_HEAPSORT(sortValuesD, double, double, VALUE_KEY)
VDSP_HEAPSORT(sortIndices, vDSP_Length, float, INDEXED_KEY)
VDSP_HEAPSORT(sortIndicesD, vDSP_Length, double, INDEXED_KEY)

void vDSP_vsort(float* __C, vDSP_Length __N, int __Order)
{
	sortValues(__C, NULL, __N, __Order < 0);
}

void vDSP_vsortD(double* __C, vDSP_Length __N, int __Order)
{
	sortValuesD(__C, NULL, __N, __Order < 0);
}

// The page says the temporary vector is not used.
void vDSP_vsorti(const float* __C, vDSP_Length* __I, vDSP_Length* __Temporary, vDSP_Length __N, int __Order)
{
	sortIndices(__I, __C, __N, __Order < 0);
}

void vDSP_vsortiD(const double* __C, vDSP_Length* __I, vDSP_Length* __Temporary, vDSP_Length __N, int __Order)
{
	sortIndicesD(__I, __C, __N, __Order < 0);
}
