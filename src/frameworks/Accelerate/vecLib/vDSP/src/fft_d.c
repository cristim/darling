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
#include <stdlib.h>

#define VDSP_PI 3.14159265358979323846264338327950288

struct OpaqueFFTSetupD {
	vDSP_Length log2n; // first member: fft_forms.c reads it
	DSPDoubleComplex* twiddle; // exp(-2 pi i k / 2^log2n), k up to half the length
};

FFTSetupD vDSP_create_fftsetupD(vDSP_Length __Log2n, FFTRadix __Radix)
{
	// The same limits as vDSP_create_fftsetup.
	if (__Radix != kFFTRadix2 || __Log2n >= 31)
		return NULL;

	const size_t size = (size_t) 1 << __Log2n;
	const size_t count = size / 2 + 1;

	FFTSetupD setup = malloc(sizeof(*setup));
	if (!setup)
		return NULL;

	setup->log2n = __Log2n;
	// calloc, because the byte count can overflow a 32-bit size_t.
	setup->twiddle = calloc(count, sizeof(*setup->twiddle));
	if (!setup->twiddle)
	{
		free(setup);
		return NULL;
	}

	for (size_t k = 0; k < count; k++)
	{
		const double angle = -2.0 * VDSP_PI * (double) k / (double) size;
		setup->twiddle[k].real = cos(angle);
		setup->twiddle[k].imag = sin(angle);
	}
	return setup;
}

void vDSP_destroy_fftsetupD(FFTSetupD __setup)
{
	if (!__setup)
		return;
	free(__setup->twiddle);
	free(__setup);
}

// In-place unscaled radix 2 transform of 2^log2m complex values.
static void complexFFTD(FFTSetupD setup, double* re, double* im, vDSP_Stride stride,
                        vDSP_Length log2m, FFTDirection direction)
{
	const size_t m = (size_t) 1 << log2m;

	for (size_t i = 1, j = 0; i < m; i++)
	{
		size_t bit = m >> 1;
		for (; j & bit; bit >>= 1)
			j ^= bit;
		j ^= bit;

		if (i < j)
		{
			const vDSP_Stride a = (vDSP_Stride) i * stride, b = (vDSP_Stride) j * stride;
			const double tr = re[a], ti = im[a];
			re[a] = re[b];
			im[a] = im[b];
			re[b] = tr;
			im[b] = ti;
		}
	}

	const double sign = direction == kFFTDirection_Forward ? 1.0 : -1.0;

	for (vDSP_Length stage = 1; stage <= log2m; stage++)
	{
		const size_t span = (size_t) 1 << stage;
		const size_t half = span / 2;
		const size_t step = ((size_t) 1 << setup->log2n) >> stage;

		for (size_t start = 0; start < m; start += span)
		{
			for (size_t k = 0; k < half; k++)
			{
				const double wr = setup->twiddle[k * step].real, wi = sign * setup->twiddle[k * step].imag;
				const vDSP_Stride a = (vDSP_Stride) (start + k) * stride;
				const vDSP_Stride b = (vDSP_Stride) (start + k + half) * stride;
				const double tr = re[b] * wr - im[b] * wi;
				const double ti = re[b] * wi + im[b] * wr;

				re[b] = re[a] - tr;
				im[b] = im[a] - ti;
				re[a] += tr;
				im[a] += ti;
			}
		}
	}
}

void vDSP_fft_zipD(FFTSetupD __Setup, const DSPDoubleSplitComplex* __C, vDSP_Stride __IC, vDSP_Length __Log2N, FFTDirection __Direction)
{
	if (!__Setup || !__C || __Log2N > __Setup->log2n)
		return;
	complexFFTD(__Setup, __C->realp, __C->imagp, __IC, __Log2N, __Direction);
}

// A real transform of N values is a complex one of N / 2, then split into even and odd samples' spectra.
void vDSP_fft_zripD(FFTSetupD __Setup, const DSPDoubleSplitComplex* __C, vDSP_Stride __IC, vDSP_Length __Log2N, FFTDirection __Direction)
{
	if (!__Setup || !__C || __Log2N == 0 || __Log2N > __Setup->log2n)
		return;

	double* const re = __C->realp;
	double* const im = __C->imagp;
	const size_t m = (size_t) 1 << (__Log2N - 1);
	const size_t step = ((size_t) 1 << __Setup->log2n) >> __Log2N;
	const int forward = __Direction == kFFTDirection_Forward;
	const double sign = forward ? 1.0 : -1.0;

	if (forward)
		complexFFTD(__Setup, re, im, __IC, __Log2N - 1, kFFTDirection_Forward);

	// DC and Nyquist share element 0.
	const double first = re[0], second = im[0];
	re[0] = (forward ? 2.0 : 1.0) * (first + second);
	im[0] = (forward ? 2.0 : 1.0) * (first - second);

	for (size_t k = 1; k <= m / 2; k++)
	{
		const vDSP_Stride a = (vDSP_Stride) k * __IC, b = (vDSP_Stride) (m - k) * __IC;
		const double sumR = re[a] + re[b], sumI = im[a] - im[b];
		const double difR = re[a] - re[b], difI = im[a] + im[b];
		const double wr = __Setup->twiddle[k * step].real, wi = sign * __Setup->twiddle[k * step].imag;

		const double tr = sign * (wr * difI + wi * difR);
		const double ti = sign * (wi * difI - wr * difR);

		re[a] = sumR + tr;
		im[a] = sumI + ti;
		if (a != b)
		{
			re[b] = sumR - tr;
			im[b] = ti - sumI;
		}
	}

	if (!forward)
		complexFFTD(__Setup, re, im, __IC, __Log2N - 1, kFFTDirection_Inverse);
}
