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

/*
 The 122 legacy (un-prefixed) vDSP names that Apple's libvDSP exports only in its
 i386 slice, because vecLib/vDSP.h includes <vecLib/vDSP_translate.h> for 32-bit
 builds and that header renames vDSP_fft3_zop to fft3_zop and so on.  A 32-bit
 program built against an SDK older than 10.11 therefore imports these names, so
 the i386 slice must export them exactly like Apple's does.

 The declarations are in include/vDSP/vDSP.h; this file holds the definitions.
 Mechanically derived; regenerate with the i386 export block of the SDK's libvDSP.tbd
 and the legacy prototypes in Apple's vecLib/vDSP.h, never by hand.
*/

#include <vDSP/vDSP.h>
#include <stdlib.h>
#include <stdio.h>

#if defined(__i386__)

static int verbose = 0;

__attribute__((constructor))
static void initme(void) {
	verbose = getenv("STUB_VERBOSE") != NULL;
}

/**  32-bit-era name of vDSP_conv(); see Apple's vecLib/vDSP_translate.h. */
void conv(const float *__A, vDSP_Stride __IA, const float *__F, vDSP_Stride __IF, float *__C, vDSP_Stride __IC, vDSP_Length __N, vDSP_Length __P)
{
	vDSP_conv(__A, __IA, __F, __IF, __C, __IC, __N, __P);
}

/**  32-bit-era name of vDSP_convD(); see Apple's vecLib/vDSP_translate.h. */
void convD(const double *__A, vDSP_Stride __IA, const double *__F, vDSP_Stride __IF, double *__C, vDSP_Stride __IC, vDSP_Length __N, vDSP_Length __P)
{
	vDSP_convD(__A, __IA, __F, __IF, __C, __IC, __N, __P);
}

/**  32-bit-era name of vDSP_create_fftsetup(); see Apple's vecLib/vDSP_translate.h. */
FFTSetup create_fftsetup(vDSP_Length __Log2n, FFTRadix __Radix)
{
	return vDSP_create_fftsetup(__Log2n, __Radix);
}

/**  32-bit-era name of vDSP_create_fftsetupD(); see Apple's vecLib/vDSP_translate.h. */
FFTSetupD create_fftsetupD(vDSP_Length __Log2n, FFTRadix __Radix)
{
	return vDSP_create_fftsetupD(__Log2n, __Radix);
}

/**  32-bit-era name of vDSP_ctoz(); see Apple's vecLib/vDSP_translate.h. */
void ctoz(const DSPComplex *__C, vDSP_Stride __IC, const DSPSplitComplex *__Z, vDSP_Stride __IZ, vDSP_Length __N)
{
	vDSP_ctoz(__C, __IC, __Z, __IZ, __N);
}

/**  32-bit-era name of vDSP_ctozD(). */
void ctozD(const DSPDoubleComplex *__C, vDSP_Stride __IC, const DSPDoubleSplitComplex *__Z, vDSP_Stride __IZ, vDSP_Length __N)
{
	vDSP_ctozD(__C, __IC, __Z, __IZ, __N);
}

/**  32-bit-era name of vDSP_destroy_fftsetup(); see Apple's vecLib/vDSP_translate.h. */
void destroy_fftsetup(FFTSetup __setup)
{
	vDSP_destroy_fftsetup(__setup);
}

/**  32-bit-era name of vDSP_destroy_fftsetupD(); see Apple's vecLib/vDSP_translate.h. */
void destroy_fftsetupD(FFTSetupD __setup)
{
	vDSP_destroy_fftsetupD(__setup);
}

/**  32-bit-era name of vDSP_dotpr(); see Apple's vecLib/vDSP_translate.h. */
void dotpr(const float *__A, vDSP_Stride __IA, const float *__B, vDSP_Stride __IB, float *__C, vDSP_Length __N)
{
	vDSP_dotpr(__A, __IA, __B, __IB, __C, __N);
}

/**  32-bit-era name of vDSP_dotprD(); see Apple's vecLib/vDSP_translate.h. */
void dotprD(const double *__A, vDSP_Stride __IA, const double *__B, vDSP_Stride __IB, double *__C, vDSP_Length __N)
{
	vDSP_dotprD(__A, __IA, __B, __IB, __C, __N);
}

/*  vDSP_f3x3 - the vDSP_f3x3 is still a stub.  Stub, like its counterpart; forward to it once implemented. */
void* f3x3(void)
{
	if (verbose) puts("STUB: f3x3 called");
	return NULL;
}

/*  vDSP_f3x3D - the vDSP_f3x3D is still a stub.  Stub, like its counterpart; forward to it once implemented. */
void* f3x3D(void)
{
	if (verbose) puts("STUB: f3x3D called");
	return NULL;
}

/*  vDSP_f5x5 - the vDSP_f5x5 is still a stub.  Stub, like its counterpart; forward to it once implemented. */
void* f5x5(void)
{
	if (verbose) puts("STUB: f5x5 called");
	return NULL;
}

/*  vDSP_f5x5D - the vDSP_f5x5D is still a stub.  Stub, like its counterpart; forward to it once implemented. */
void* f5x5D(void)
{
	if (verbose) puts("STUB: f5x5D called");
	return NULL;
}

/**  32-bit-era name of vDSP_fft2d_zip(); see Apple's vecLib/vDSP_translate.h. */
void fft2d_zip(FFTSetup __Setup, const DSPSplitComplex *__C, vDSP_Stride __IC0, vDSP_Stride __IC1, vDSP_Length __Log2N0, vDSP_Length __Log2N1, FFTDirection __Direction)
{
	vDSP_fft2d_zip(__Setup, __C, __IC0, __IC1, __Log2N0, __Log2N1, __Direction);
}

/**  32-bit-era name of vDSP_fft2d_zipD(); see Apple's vecLib/vDSP_translate.h. */
void fft2d_zipD(FFTSetupD __Setup, const DSPDoubleSplitComplex *__C, vDSP_Stride __IC0, vDSP_Stride __IC1, vDSP_Length __Log2N0, vDSP_Length __Log2N1, FFTDirection __Direction)
{
	vDSP_fft2d_zipD(__Setup, __C, __IC0, __IC1, __Log2N0, __Log2N1, __Direction);
}

/**  32-bit-era name of vDSP_fft2d_zipt(); see Apple's vecLib/vDSP_translate.h. */
void fft2d_zipt(FFTSetup __Setup, const DSPSplitComplex *__C, vDSP_Stride __IC1, vDSP_Stride __IC0, const DSPSplitComplex *__Buffer, vDSP_Length __Log2N0, vDSP_Length __Log2N1, FFTDirection __Direction)
{
	vDSP_fft2d_zipt(__Setup, __C, __IC1, __IC0, __Buffer, __Log2N0, __Log2N1, __Direction);
}

/**  32-bit-era name of vDSP_fft2d_ziptD(); see Apple's vecLib/vDSP_translate.h. */
void fft2d_ziptD(FFTSetupD __Setup, const DSPDoubleSplitComplex *__C, vDSP_Stride __IC0, vDSP_Stride __IC1, const DSPDoubleSplitComplex *__Buffer, vDSP_Length __Log2N0, vDSP_Length __Log2N1, FFTDirection __Direction)
{
	vDSP_fft2d_ziptD(__Setup, __C, __IC0, __IC1, __Buffer, __Log2N0, __Log2N1, __Direction);
}

/**  32-bit-era name of vDSP_fft2d_zop(); see Apple's vecLib/vDSP_translate.h. */
void fft2d_zop(FFTSetup __Setup, const DSPSplitComplex *__A, vDSP_Stride __IA0, vDSP_Stride __IA1, const DSPSplitComplex *__C, vDSP_Stride __IC0, vDSP_Stride __IC1, vDSP_Length __Log2N0, vDSP_Length __Log2N1, FFTDirection __Direction)
{
	vDSP_fft2d_zop(__Setup, __A, __IA0, __IA1, __C, __IC0, __IC1, __Log2N0, __Log2N1, __Direction);
}

/**  32-bit-era name of vDSP_fft2d_zopD(); see Apple's vecLib/vDSP_translate.h. */
void fft2d_zopD(FFTSetupD __Setup, const DSPDoubleSplitComplex *__A, vDSP_Stride __IA0, vDSP_Stride __IA1, const DSPDoubleSplitComplex *__C, vDSP_Stride __IC0, vDSP_Stride __IC1, vDSP_Length __Log2N0, vDSP_Length __Log2N1, FFTDirection __Direction)
{
	vDSP_fft2d_zopD(__Setup, __A, __IA0, __IA1, __C, __IC0, __IC1, __Log2N0, __Log2N1, __Direction);
}

/**  32-bit-era name of vDSP_fft2d_zopt(); see Apple's vecLib/vDSP_translate.h. */
void fft2d_zopt(FFTSetup __Setup, const DSPSplitComplex *__A, vDSP_Stride __IA0, vDSP_Stride __IA1, const DSPSplitComplex *__C, vDSP_Stride __IC0, vDSP_Stride __IC1, const DSPSplitComplex *__Buffer, vDSP_Length __Log2N0, vDSP_Length __Log2N1, FFTDirection __Direction)
{
	vDSP_fft2d_zopt(__Setup, __A, __IA0, __IA1, __C, __IC0, __IC1, __Buffer, __Log2N0, __Log2N1, __Direction);
}

/**  32-bit-era name of vDSP_fft2d_zoptD(); see Apple's vecLib/vDSP_translate.h. */
void fft2d_zoptD(FFTSetupD __Setup, const DSPDoubleSplitComplex *__A, vDSP_Stride __IA0, vDSP_Stride __IA1, const DSPDoubleSplitComplex *__C, vDSP_Stride __IC0, vDSP_Stride __IC1, const DSPDoubleSplitComplex *__Buffer, vDSP_Length __Log2N0, vDSP_Length __Log2N1, FFTDirection __Direction)
{
	vDSP_fft2d_zoptD(__Setup, __A, __IA0, __IA1, __C, __IC0, __IC1, __Buffer, __Log2N0, __Log2N1, __Direction);
}

/**  32-bit-era name of vDSP_fft2d_zrip(); see Apple's vecLib/vDSP_translate.h. */
void fft2d_zrip(FFTSetup __Setup, const DSPSplitComplex *__C, vDSP_Stride __IC0, vDSP_Stride __IC1, vDSP_Length __Log2N0, vDSP_Length __Log2N1, FFTDirection __Direction)
{
	vDSP_fft2d_zrip(__Setup, __C, __IC0, __IC1, __Log2N0, __Log2N1, __Direction);
}

/**  32-bit-era name of vDSP_fft2d_zripD(); see Apple's vecLib/vDSP_translate.h. */
void fft2d_zripD(FFTSetupD __Setup, const DSPDoubleSplitComplex *__C, vDSP_Stride __IC0, vDSP_Stride __IC1, vDSP_Length __Log2N0, vDSP_Length __Log2N1, FFTDirection __flag)
{
	vDSP_fft2d_zripD(__Setup, __C, __IC0, __IC1, __Log2N0, __Log2N1, __flag);
}

/**  32-bit-era name of vDSP_fft2d_zript(); see Apple's vecLib/vDSP_translate.h. */
void fft2d_zript(FFTSetup __Setup, const DSPSplitComplex *__C, vDSP_Stride __IC0, vDSP_Stride __IC1, const DSPSplitComplex *__Buffer, vDSP_Length __Log2N0, vDSP_Length __Log2N1, FFTDirection __Direction)
{
	vDSP_fft2d_zript(__Setup, __C, __IC0, __IC1, __Buffer, __Log2N0, __Log2N1, __Direction);
}

/**  32-bit-era name of vDSP_fft2d_zriptD(); see Apple's vecLib/vDSP_translate.h. */
void fft2d_zriptD(FFTSetupD __Setup, const DSPDoubleSplitComplex *__C, vDSP_Stride __IC0, vDSP_Stride __IC1, const DSPDoubleSplitComplex *__Buffer, vDSP_Length __Log2N0, vDSP_Length __Log2N1, FFTDirection __flag)
{
	vDSP_fft2d_zriptD(__Setup, __C, __IC0, __IC1, __Buffer, __Log2N0, __Log2N1, __flag);
}

/**  32-bit-era name of vDSP_fft2d_zrop(); see Apple's vecLib/vDSP_translate.h. */
void fft2d_zrop(FFTSetup __Setup, const DSPSplitComplex *__A, vDSP_Stride __IA0, vDSP_Stride __IA1, const DSPSplitComplex *__C, vDSP_Stride __IC0, vDSP_Stride __IC1, vDSP_Length __Log2N0, vDSP_Length __Log2N1, FFTDirection __Direction)
{
	vDSP_fft2d_zrop(__Setup, __A, __IA0, __IA1, __C, __IC0, __IC1, __Log2N0, __Log2N1, __Direction);
}

/**  32-bit-era name of vDSP_fft2d_zropD(); see Apple's vecLib/vDSP_translate.h. */
void fft2d_zropD(FFTSetupD __Setup, const DSPDoubleSplitComplex *__A, vDSP_Stride __IA0, vDSP_Stride __IA1, const DSPDoubleSplitComplex *__C, vDSP_Stride __IC0, vDSP_Stride __IC1, vDSP_Length __Log2N0, vDSP_Length __Log2N1, FFTDirection __Direction)
{
	vDSP_fft2d_zropD(__Setup, __A, __IA0, __IA1, __C, __IC0, __IC1, __Log2N0, __Log2N1, __Direction);
}

/**  32-bit-era name of vDSP_fft2d_zropt(); see Apple's vecLib/vDSP_translate.h. */
void fft2d_zropt(FFTSetup __Setup, const DSPSplitComplex *__A, vDSP_Stride __IA0, vDSP_Stride __IA1, const DSPSplitComplex *__C, vDSP_Stride __IC0, vDSP_Stride __IC1, const DSPSplitComplex *__Buffer, vDSP_Length __Log2N0, vDSP_Length __Log2N1, FFTDirection __Direction)
{
	vDSP_fft2d_zropt(__Setup, __A, __IA0, __IA1, __C, __IC0, __IC1, __Buffer, __Log2N0, __Log2N1, __Direction);
}

/**  32-bit-era name of vDSP_fft2d_zroptD(); see Apple's vecLib/vDSP_translate.h. */
void fft2d_zroptD(FFTSetupD __Setup, const DSPDoubleSplitComplex *__A, vDSP_Stride __IA0, vDSP_Stride __IA1, const DSPDoubleSplitComplex *__C, vDSP_Stride __IC0, vDSP_Stride __IC1, const DSPDoubleSplitComplex *__Buffer, vDSP_Length __Log2N0, vDSP_Length __Log2N1, FFTDirection __Direction)
{
	vDSP_fft2d_zroptD(__Setup, __A, __IA0, __IA1, __C, __IC0, __IC1, __Buffer, __Log2N0, __Log2N1, __Direction);
}

/*  vDSP_fft3_zop - the vDSP_fft3_zop is still a stub.  Stub, like its counterpart; forward to it once implemented. */
void* fft3_zop(void)
{
	if (verbose) puts("STUB: fft3_zop called");
	return NULL;
}

/*  vDSP_fft3_zopD - the vDSP_fft3_zopD is still a stub.  Stub, like its counterpart; forward to it once implemented. */
void* fft3_zopD(void)
{
	if (verbose) puts("STUB: fft3_zopD called");
	return NULL;
}

/*  vDSP_fft5_zop - the vDSP_fft5_zop is still a stub.  Stub, like its counterpart; forward to it once implemented. */
void* fft5_zop(void)
{
	if (verbose) puts("STUB: fft5_zop called");
	return NULL;
}

/*  vDSP_fft5_zopD - the vDSP_fft5_zopD is still a stub.  Stub, like its counterpart; forward to it once implemented. */
void* fft5_zopD(void)
{
	if (verbose) puts("STUB: fft5_zopD called");
	return NULL;
}

/*  vDSP_fft_cip - the Apple declared no prototype and there is no vDSP_ counterpart.  Stub, like its counterpart; forward to it once implemented. */
void* fft_cip(void)
{
	if (verbose) puts("STUB: fft_cip called");
	return NULL;
}

/*  vDSP_fft_cipt - the Apple declared no prototype and there is no vDSP_ counterpart.  Stub, like its counterpart; forward to it once implemented. */
void* fft_cipt(void)
{
	if (verbose) puts("STUB: fft_cipt called");
	return NULL;
}

/*  vDSP_fft_cop - the Apple declared no prototype and there is no vDSP_ counterpart.  Stub, like its counterpart; forward to it once implemented. */
void* fft_cop(void)
{
	if (verbose) puts("STUB: fft_cop called");
	return NULL;
}

/*  vDSP_fft_copt - the Apple declared no prototype and there is no vDSP_ counterpart.  Stub, like its counterpart; forward to it once implemented. */
void* fft_copt(void)
{
	if (verbose) puts("STUB: fft_copt called");
	return NULL;
}

/**  32-bit-era name of vDSP_fft_zip(); see Apple's vecLib/vDSP_translate.h. */
void fft_zip(FFTSetup __Setup, const DSPSplitComplex *__C, vDSP_Stride __IC, vDSP_Length __Log2N, FFTDirection __Direction)
{
	vDSP_fft_zip(__Setup, __C, __IC, __Log2N, __Direction);
}

/**  32-bit-era name of vDSP_fft_zipD(); see Apple's vecLib/vDSP_translate.h. */
void fft_zipD(FFTSetupD __Setup, const DSPDoubleSplitComplex *__C, vDSP_Stride __IC, vDSP_Length __Log2N, FFTDirection __Direction)
{
	vDSP_fft_zipD(__Setup, __C, __IC, __Log2N, __Direction);
}

/**  32-bit-era name of vDSP_fft_zipt(); see Apple's vecLib/vDSP_translate.h. */
void fft_zipt(FFTSetup __Setup, const DSPSplitComplex *__C, vDSP_Stride __IC, const DSPSplitComplex *__Buffer, vDSP_Length __Log2N, FFTDirection __Direction)
{
	vDSP_fft_zipt(__Setup, __C, __IC, __Buffer, __Log2N, __Direction);
}

/**  32-bit-era name of vDSP_fft_ziptD(); see Apple's vecLib/vDSP_translate.h. */
void fft_ziptD(FFTSetupD __Setup, const DSPDoubleSplitComplex *__C, vDSP_Stride __IC, const DSPDoubleSplitComplex *__Buffer, vDSP_Length __Log2N, FFTDirection __Direction)
{
	vDSP_fft_ziptD(__Setup, __C, __IC, __Buffer, __Log2N, __Direction);
}

/**  32-bit-era name of vDSP_fft_zop(); see Apple's vecLib/vDSP_translate.h. */
void fft_zop(FFTSetup __Setup, const DSPSplitComplex *__A, vDSP_Stride __IA, const DSPSplitComplex *__C, vDSP_Stride __IC, vDSP_Length __Log2N, FFTDirection __Direction)
{
	vDSP_fft_zop(__Setup, __A, __IA, __C, __IC, __Log2N, __Direction);
}

/**  32-bit-era name of vDSP_fft_zopD(); see Apple's vecLib/vDSP_translate.h. */
void fft_zopD(FFTSetupD __Setup, const DSPDoubleSplitComplex *__A, vDSP_Stride __IA, const DSPDoubleSplitComplex *__C, vDSP_Stride __IC, vDSP_Length __Log2N, FFTDirection __Direction)
{
	vDSP_fft_zopD(__Setup, __A, __IA, __C, __IC, __Log2N, __Direction);
}

/**  32-bit-era name of vDSP_fft_zopt(); see Apple's vecLib/vDSP_translate.h. */
void fft_zopt(FFTSetup __Setup, const DSPSplitComplex *__A, vDSP_Stride __IA, const DSPSplitComplex *__C, vDSP_Stride __IC, const DSPSplitComplex *__Buffer, vDSP_Length __Log2N, FFTDirection __Direction)
{
	vDSP_fft_zopt(__Setup, __A, __IA, __C, __IC, __Buffer, __Log2N, __Direction);
}

/**  32-bit-era name of vDSP_fft_zoptD(); see Apple's vecLib/vDSP_translate.h. */
void fft_zoptD(FFTSetupD __Setup, const DSPDoubleSplitComplex *__A, vDSP_Stride __IA, const DSPDoubleSplitComplex *__C, vDSP_Stride __IC, const DSPDoubleSplitComplex *__Buffer, vDSP_Length __Log2N, FFTDirection __Direction)
{
	vDSP_fft_zoptD(__Setup, __A, __IA, __C, __IC, __Buffer, __Log2N, __Direction);
}

/**  32-bit-era name of vDSP_fft_zrip(); see Apple's vecLib/vDSP_translate.h. */
void fft_zrip(FFTSetup __Setup, const DSPSplitComplex *__C, vDSP_Stride __IC, vDSP_Length __Log2N, FFTDirection __Direction)
{
	vDSP_fft_zrip(__Setup, __C, __IC, __Log2N, __Direction);
}

/**  32-bit-era name of vDSP_fft_zripD(); see Apple's vecLib/vDSP_translate.h. */
void fft_zripD(FFTSetupD __Setup, const DSPDoubleSplitComplex *__C, vDSP_Stride __IC, vDSP_Length __Log2N, FFTDirection __Direction)
{
	vDSP_fft_zripD(__Setup, __C, __IC, __Log2N, __Direction);
}

/**  32-bit-era name of vDSP_fft_zript(); see Apple's vecLib/vDSP_translate.h. */
void fft_zript(FFTSetup __Setup, const DSPSplitComplex *__C, vDSP_Stride __IC, const DSPSplitComplex *__Buffer, vDSP_Length __Log2N, FFTDirection __Direction)
{
	vDSP_fft_zript(__Setup, __C, __IC, __Buffer, __Log2N, __Direction);
}

/**  32-bit-era name of vDSP_fft_zriptD(); see Apple's vecLib/vDSP_translate.h. */
void fft_zriptD(FFTSetupD __Setup, const DSPDoubleSplitComplex *__C, vDSP_Stride __IC, const DSPDoubleSplitComplex *__Buffer, vDSP_Length __Log2N, FFTDirection __Direction)
{
	vDSP_fft_zriptD(__Setup, __C, __IC, __Buffer, __Log2N, __Direction);
}

/**  32-bit-era name of vDSP_fft_zrop(); see Apple's vecLib/vDSP_translate.h. */
void fft_zrop(FFTSetup __Setup, const DSPSplitComplex *__A, vDSP_Stride __IA, const DSPSplitComplex *__C, vDSP_Stride __IC, vDSP_Length __Log2N, FFTDirection __Direction)
{
	vDSP_fft_zrop(__Setup, __A, __IA, __C, __IC, __Log2N, __Direction);
}

/**  32-bit-era name of vDSP_fft_zropD(); see Apple's vecLib/vDSP_translate.h. */
void fft_zropD(FFTSetupD __Setup, const DSPDoubleSplitComplex *__A, vDSP_Stride __IA, const DSPDoubleSplitComplex *__C, vDSP_Stride __IC, vDSP_Length __Log2N, FFTDirection __Direction)
{
	vDSP_fft_zropD(__Setup, __A, __IA, __C, __IC, __Log2N, __Direction);
}

/**  32-bit-era name of vDSP_fft_zropt(); see Apple's vecLib/vDSP_translate.h. */
void fft_zropt(FFTSetup __Setup, const DSPSplitComplex *__A, vDSP_Stride __IA, const DSPSplitComplex *__C, vDSP_Stride __IC, const DSPSplitComplex *__Buffer, vDSP_Length __Log2N, FFTDirection __Direction)
{
	vDSP_fft_zropt(__Setup, __A, __IA, __C, __IC, __Buffer, __Log2N, __Direction);
}

/**  32-bit-era name of vDSP_fft_zroptD(); see Apple's vecLib/vDSP_translate.h. */
void fft_zroptD(FFTSetupD __Setup, const DSPDoubleSplitComplex *__A, vDSP_Stride __IA, const DSPDoubleSplitComplex *__C, vDSP_Stride __IC, const DSPDoubleSplitComplex *__Buffer, vDSP_Length __Log2N, FFTDirection __Direction)
{
	vDSP_fft_zroptD(__Setup, __A, __IA, __C, __IC, __Buffer, __Log2N, __Direction);
}

/**  32-bit-era name of vDSP_fftm_zip(); see Apple's vecLib/vDSP_translate.h. */
void fftm_zip(FFTSetup __Setup, const DSPSplitComplex *__C, vDSP_Stride __IC, vDSP_Stride __IM, vDSP_Length __Log2N, vDSP_Length __M, FFTDirection __Direction)
{
	vDSP_fftm_zip(__Setup, __C, __IC, __IM, __Log2N, __M, __Direction);
}

/**  32-bit-era name of vDSP_fftm_zipD(); see Apple's vecLib/vDSP_translate.h. */
void fftm_zipD(FFTSetupD __Setup, const DSPDoubleSplitComplex *__C, vDSP_Stride __IC, vDSP_Stride __IM, vDSP_Length __Log2N, vDSP_Length __M, FFTDirection __Direction)
{
	vDSP_fftm_zipD(__Setup, __C, __IC, __IM, __Log2N, __M, __Direction);
}

/**  32-bit-era name of vDSP_fftm_zipt(); see Apple's vecLib/vDSP_translate.h. */
void fftm_zipt(FFTSetup __Setup, const DSPSplitComplex *__C, vDSP_Stride __IC, vDSP_Stride __IM, const DSPSplitComplex *__Buffer, vDSP_Length __Log2N, vDSP_Length __M, FFTDirection __Direction)
{
	vDSP_fftm_zipt(__Setup, __C, __IC, __IM, __Buffer, __Log2N, __M, __Direction);
}

/**  32-bit-era name of vDSP_fftm_ziptD(); see Apple's vecLib/vDSP_translate.h. */
void fftm_ziptD(FFTSetupD __Setup, const DSPDoubleSplitComplex *__C, vDSP_Stride __IC, vDSP_Stride __IM, const DSPDoubleSplitComplex *__Buffer, vDSP_Length __Log2N, vDSP_Length __M, FFTDirection __Direction)
{
	vDSP_fftm_ziptD(__Setup, __C, __IC, __IM, __Buffer, __Log2N, __M, __Direction);
}

/**  32-bit-era name of vDSP_fftm_zop(); see Apple's vecLib/vDSP_translate.h. */
void fftm_zop(FFTSetup __Setup, const DSPSplitComplex *__A, vDSP_Stride __IA, vDSP_Stride __IMA, const DSPSplitComplex *__C, vDSP_Stride __IC, vDSP_Stride __IMC, vDSP_Length __Log2N, vDSP_Length __M, FFTDirection __Direction)
{
	vDSP_fftm_zop(__Setup, __A, __IA, __IMA, __C, __IC, __IMC, __Log2N, __M, __Direction);
}

/**  32-bit-era name of vDSP_fftm_zopD(); see Apple's vecLib/vDSP_translate.h. */
void fftm_zopD(FFTSetupD __Setup, const DSPDoubleSplitComplex *__A, vDSP_Stride __IA, vDSP_Stride __IMA, const DSPDoubleSplitComplex *__C, vDSP_Stride __IC, vDSP_Stride __IMC, vDSP_Length __Log2N, vDSP_Length __M, FFTDirection __Direction)
{
	vDSP_fftm_zopD(__Setup, __A, __IA, __IMA, __C, __IC, __IMC, __Log2N, __M, __Direction);
}

/**  32-bit-era name of vDSP_fftm_zopt(); see Apple's vecLib/vDSP_translate.h. */
void fftm_zopt(FFTSetup __Setup, const DSPSplitComplex *__A, vDSP_Stride __IA, vDSP_Stride __IMA, const DSPSplitComplex *__C, vDSP_Stride __IC, vDSP_Stride __IMC, const DSPSplitComplex *__Buffer, vDSP_Length __Log2N, vDSP_Length __M, FFTDirection __Direction)
{
	vDSP_fftm_zopt(__Setup, __A, __IA, __IMA, __C, __IC, __IMC, __Buffer, __Log2N, __M, __Direction);
}

/**  32-bit-era name of vDSP_fftm_zoptD(); see Apple's vecLib/vDSP_translate.h. */
void fftm_zoptD(FFTSetupD __Setup, const DSPDoubleSplitComplex *__A, vDSP_Stride __IA, vDSP_Stride __IMA, const DSPDoubleSplitComplex *__C, vDSP_Stride __IC, vDSP_Stride __IMC, const DSPDoubleSplitComplex *__Buffer, vDSP_Length __Log2N, vDSP_Length __M, FFTDirection __Direction)
{
	vDSP_fftm_zoptD(__Setup, __A, __IA, __IMA, __C, __IC, __IMC, __Buffer, __Log2N, __M, __Direction);
}

/**  32-bit-era name of vDSP_fftm_zrip(); see Apple's vecLib/vDSP_translate.h. */
void fftm_zrip(FFTSetup __Setup, const DSPSplitComplex *__C, vDSP_Stride __IC, vDSP_Stride __IM, vDSP_Length __Log2N, vDSP_Length __M, FFTDirection __Direction)
{
	vDSP_fftm_zrip(__Setup, __C, __IC, __IM, __Log2N, __M, __Direction);
}

/**  32-bit-era name of vDSP_fftm_zripD(); see Apple's vecLib/vDSP_translate.h. */
void fftm_zripD(FFTSetupD __Setup, const DSPDoubleSplitComplex *__C, vDSP_Stride __IC, vDSP_Stride __IM, vDSP_Length __Log2N, vDSP_Length __M, FFTDirection __Direction)
{
	vDSP_fftm_zripD(__Setup, __C, __IC, __IM, __Log2N, __M, __Direction);
}

/**  32-bit-era name of vDSP_fftm_zript(); see Apple's vecLib/vDSP_translate.h. */
void fftm_zript(FFTSetup __Setup, const DSPSplitComplex *__C, vDSP_Stride __IC, vDSP_Stride __IM, const DSPSplitComplex *__Buffer, vDSP_Length __Log2N, vDSP_Length __M, FFTDirection __Direction)
{
	vDSP_fftm_zript(__Setup, __C, __IC, __IM, __Buffer, __Log2N, __M, __Direction);
}

/**  32-bit-era name of vDSP_fftm_zriptD(); see Apple's vecLib/vDSP_translate.h. */
void fftm_zriptD(FFTSetupD __Setup, const DSPDoubleSplitComplex *__C, vDSP_Stride __IC, vDSP_Stride __IM, const DSPDoubleSplitComplex *__Buffer, vDSP_Length __Log2N, vDSP_Length __M, FFTDirection __Direction)
{
	vDSP_fftm_zriptD(__Setup, __C, __IC, __IM, __Buffer, __Log2N, __M, __Direction);
}

/**  32-bit-era name of vDSP_fftm_zrop(); see Apple's vecLib/vDSP_translate.h. */
void fftm_zrop(FFTSetup __Setup, const DSPSplitComplex *__A, vDSP_Stride __IA, vDSP_Stride __IMA, const DSPSplitComplex *__C, vDSP_Stride __IC, vDSP_Stride __IMC, vDSP_Length __Log2N, vDSP_Length __M, FFTDirection __Direction)
{
	vDSP_fftm_zrop(__Setup, __A, __IA, __IMA, __C, __IC, __IMC, __Log2N, __M, __Direction);
}

/**  32-bit-era name of vDSP_fftm_zropD(); see Apple's vecLib/vDSP_translate.h. */
void fftm_zropD(FFTSetupD __Setup, const DSPDoubleSplitComplex *__A, vDSP_Stride __IA, vDSP_Stride __IMA, const DSPDoubleSplitComplex *__C, vDSP_Stride __IC, vDSP_Stride __IMC, vDSP_Length __Log2N, vDSP_Length __M, FFTDirection __Direction)
{
	vDSP_fftm_zropD(__Setup, __A, __IA, __IMA, __C, __IC, __IMC, __Log2N, __M, __Direction);
}

/**  32-bit-era name of vDSP_fftm_zropt(); see Apple's vecLib/vDSP_translate.h. */
void fftm_zropt(FFTSetup __Setup, const DSPSplitComplex *__A, vDSP_Stride __IA, vDSP_Stride __IMA, const DSPSplitComplex *__C, vDSP_Stride __IC, vDSP_Stride __IMC, const DSPSplitComplex *__Buffer, vDSP_Length __Log2N, vDSP_Length __M, FFTDirection __Direction)
{
	vDSP_fftm_zropt(__Setup, __A, __IA, __IMA, __C, __IC, __IMC, __Buffer, __Log2N, __M, __Direction);
}

/**  32-bit-era name of vDSP_fftm_zroptD(); see Apple's vecLib/vDSP_translate.h. */
void fftm_zroptD(FFTSetupD __Setup, const DSPDoubleSplitComplex *__A, vDSP_Stride __IA, vDSP_Stride __IMA, const DSPDoubleSplitComplex *__C, vDSP_Stride __IC, vDSP_Stride __IMC, const DSPDoubleSplitComplex *__Buffer, vDSP_Length __Log2N, vDSP_Length __M, FFTDirection __Direction)
{
	vDSP_fftm_zroptD(__Setup, __A, __IA, __IMA, __C, __IC, __IMC, __Buffer, __Log2N, __M, __Direction);
}

/*  vDSP_imgfir - the vDSP_imgfir is still a stub.  Stub, like its counterpart; forward to it once implemented. */
void* imgfir(void)
{
	if (verbose) puts("STUB: imgfir called");
	return NULL;
}

/*  vDSP_imgfirD - the vDSP_imgfirD is still a stub.  Stub, like its counterpart; forward to it once implemented. */
void* imgfirD(void)
{
	if (verbose) puts("STUB: imgfirD called");
	return NULL;
}

/**  32-bit-era name of vDSP_mmul(). */
void mmul(const float *__A, vDSP_Stride __IA, const float *__B, vDSP_Stride __IB, float *__C, vDSP_Stride __IC, vDSP_Length __M, vDSP_Length __N, vDSP_Length __P)
{
	vDSP_mmul(__A, __IA, __B, __IB, __C, __IC, __M, __N, __P);
}

/**  32-bit-era name of vDSP_mmulD(). */
void mmulD(const double *__A, vDSP_Stride __IA, const double *__B, vDSP_Stride __IB, double *__C, vDSP_Stride __IC, vDSP_Length __M, vDSP_Length __N, vDSP_Length __P)
{
	vDSP_mmulD(__A, __IA, __B, __IB, __C, __IC, __M, __N, __P);
}

/**  32-bit-era name of vDSP_mtrans(). */
void mtrans(const float *__A, vDSP_Stride __IA, float *__C, vDSP_Stride __IC, vDSP_Length __M, vDSP_Length __N)
{
	vDSP_mtrans(__A, __IA, __C, __IC, __M, __N);
}

/**  32-bit-era name of vDSP_mtransD(). */
void mtransD(const double *__A, vDSP_Stride __IA, double *__C, vDSP_Stride __IC, vDSP_Length __M, vDSP_Length __N)
{
	vDSP_mtransD(__A, __IA, __C, __IC, __M, __N);
}

/**  32-bit-era name of vDSP_vadd(); see Apple's vecLib/vDSP_translate.h. */
void vadd(const float *__A, vDSP_Stride __IA, const float *__B, vDSP_Stride __IB, float *__C, vDSP_Stride __IC, vDSP_Length __N)
{
	vDSP_vadd(__A, __IA, __B, __IB, __C, __IC, __N);
}

/**  32-bit-era name of vDSP_vaddD(); see Apple's vecLib/vDSP_translate.h. */
void vaddD(const double *__A, vDSP_Stride __IA, const double *__B, vDSP_Stride __IB, double *__C, vDSP_Stride __IC, vDSP_Length __N)
{
	vDSP_vaddD(__A, __IA, __B, __IB, __C, __IC, __N);
}

/**  32-bit-era name of vDSP_vam(). */
void vam(const float *__A, vDSP_Stride __IA, const float *__B, vDSP_Stride __IB, const float *__C, vDSP_Stride __IC, float *__D, vDSP_Stride __ID, vDSP_Length __N)
{
	vDSP_vam(__A, __IA, __B, __IB, __C, __IC, __D, __ID, __N);
}

/**  32-bit-era name of vDSP_vamD(). */
void vamD(const double *__A, vDSP_Stride __IA, const double *__B, vDSP_Stride __IB, const double *__C, vDSP_Stride __IC, double *__D, vDSP_Stride __ID, vDSP_Length __N)
{
	vDSP_vamD(__A, __IA, __B, __IB, __C, __IC, __D, __ID, __N);
}

/**  32-bit-era name of vDSP_vmul(); see Apple's vecLib/vDSP_translate.h. */
void vmul(const float *__A, vDSP_Stride __IA, const float *__B, vDSP_Stride __IB, float *__C, vDSP_Stride __IC, vDSP_Length __N)
{
	vDSP_vmul(__A, __IA, __B, __IB, __C, __IC, __N);
}

/**  32-bit-era name of vDSP_vmulD(); see Apple's vecLib/vDSP_translate.h. */
void vmulD(const double *__A, vDSP_Stride __IA, const double *__B, vDSP_Stride __IB, double *__C, vDSP_Stride __IC, vDSP_Length __N)
{
	vDSP_vmulD(__A, __IA, __B, __IB, __C, __IC, __N);
}

/**  32-bit-era name of vDSP_vsmul(); see Apple's vecLib/vDSP_translate.h. */
void vsmul(const float *__A, vDSP_Stride __IA, const float *__B, float *__C, vDSP_Stride __IC, vDSP_Length __N)
{
	vDSP_vsmul(__A, __IA, __B, __C, __IC, __N);
}

/**  32-bit-era name of vDSP_vsmulD(); see Apple's vecLib/vDSP_translate.h. */
void vsmulD(const double *__A, vDSP_Stride __IA, const double *__B, double *__C, vDSP_Stride __IC, vDSP_Length __N)
{
	vDSP_vsmulD(__A, __IA, __B, __C, __IC, __N);
}

/**  32-bit-era name of vDSP_vsq(); see Apple's vecLib/vDSP_translate.h. */
void vsq(const float *__A, vDSP_Stride __IA, float *__C, vDSP_Stride __IC, vDSP_Length __N)
{
	vDSP_vsq(__A, __IA, __C, __IC, __N);
}

/**  32-bit-era name of vDSP_vsqD(); see Apple's vecLib/vDSP_translate.h. */
void vsqD(const double *__A, vDSP_Stride __IA, double *__C, vDSP_Stride __IC, vDSP_Length __N)
{
	vDSP_vsqD(__A, __IA, __C, __IC, __N);
}

/**  32-bit-era name of vDSP_vssq(). */
void vssq(const float *__A, vDSP_Stride __IA, float *__C, vDSP_Stride __IC, vDSP_Length __N)
{
	vDSP_vssq(__A, __IA, __C, __IC, __N);
}

/**  32-bit-era name of vDSP_vssqD(). */
void vssqD(const double *__A, vDSP_Stride __IA, double *__C, vDSP_Stride __IC, vDSP_Length __N)
{
	vDSP_vssqD(__A, __IA, __C, __IC, __N);
}

/**  32-bit-era name of vDSP_vsub(); see Apple's vecLib/vDSP_translate.h. */
void vsub(const float *__B, vDSP_Stride __IB, const float *__A, vDSP_Stride __IA, float *__C, vDSP_Stride __IC, vDSP_Length __N)
{
	vDSP_vsub(__B, __IB, __A, __IA, __C, __IC, __N);
}

/**  32-bit-era name of vDSP_vsubD(); see Apple's vecLib/vDSP_translate.h. */
void vsubD(const double *__B, vDSP_Stride __IB, const double *__A, vDSP_Stride __IA, double *__C, vDSP_Stride __IC, vDSP_Length __N)
{
	vDSP_vsubD(__B, __IB, __A, __IA, __C, __IC, __N);
}

/*  vDSP_zconv - the vDSP_zconv is still a stub.  Stub, like its counterpart; forward to it once implemented. */
void* zconv(void)
{
	if (verbose) puts("STUB: zconv called");
	return NULL;
}

/*  vDSP_zconvD - the vDSP_zconvD is still a stub.  Stub, like its counterpart; forward to it once implemented. */
void* zconvD(void)
{
	if (verbose) puts("STUB: zconvD called");
	return NULL;
}

/**  32-bit-era name of vDSP_zdotpr(). */
void zdotpr(const DSPSplitComplex *__A, vDSP_Stride __IA, const DSPSplitComplex *__B, vDSP_Stride __IB, const DSPSplitComplex *__C, vDSP_Length __N)
{
	vDSP_zdotpr(__A, __IA, __B, __IB, __C, __N);
}

/**  32-bit-era name of vDSP_zdotprD(). */
void zdotprD(const DSPDoubleSplitComplex *__A, vDSP_Stride __IA, const DSPDoubleSplitComplex *__B, vDSP_Stride __IB, const DSPDoubleSplitComplex *__C, vDSP_Length __N)
{
	vDSP_zdotprD(__A, __IA, __B, __IB, __C, __N);
}

/**  32-bit-era name of vDSP_zidotpr(). */
void zidotpr(const DSPSplitComplex *__A, vDSP_Stride __IA, const DSPSplitComplex *__B, vDSP_Stride __IB, const DSPSplitComplex *__C, vDSP_Length __N)
{
	vDSP_zidotpr(__A, __IA, __B, __IB, __C, __N);
}

/**  32-bit-era name of vDSP_zidotprD(). */
void zidotprD(const DSPDoubleSplitComplex *__A, vDSP_Stride __IA, const DSPDoubleSplitComplex *__B, vDSP_Stride __IB, const DSPDoubleSplitComplex *__C, vDSP_Length __N)
{
	vDSP_zidotprD(__A, __IA, __B, __IB, __C, __N);
}

/*  vDSP_zmma - the vDSP_zmma is still a stub.  Stub, like its counterpart; forward to it once implemented. */
void* zmma(void)
{
	if (verbose) puts("STUB: zmma called");
	return NULL;
}

/*  vDSP_zmmaD - the vDSP_zmmaD is still a stub.  Stub, like its counterpart; forward to it once implemented. */
void* zmmaD(void)
{
	if (verbose) puts("STUB: zmmaD called");
	return NULL;
}

/*  vDSP_zmms - the vDSP_zmms is still a stub.  Stub, like its counterpart; forward to it once implemented. */
void* zmms(void)
{
	if (verbose) puts("STUB: zmms called");
	return NULL;
}

/*  vDSP_zmmsD - the vDSP_zmmsD is still a stub.  Stub, like its counterpart; forward to it once implemented. */
void* zmmsD(void)
{
	if (verbose) puts("STUB: zmmsD called");
	return NULL;
}

/*  vDSP_zmmul - the vDSP_zmmul is still a stub.  Stub, like its counterpart; forward to it once implemented. */
void* zmmul(void)
{
	if (verbose) puts("STUB: zmmul called");
	return NULL;
}

/*  vDSP_zmmulD - the vDSP_zmmulD is still a stub.  Stub, like its counterpart; forward to it once implemented. */
void* zmmulD(void)
{
	if (verbose) puts("STUB: zmmulD called");
	return NULL;
}

/*  vDSP_zmsm - the vDSP_zmsm is still a stub.  Stub, like its counterpart; forward to it once implemented. */
void* zmsm(void)
{
	if (verbose) puts("STUB: zmsm called");
	return NULL;
}

/*  vDSP_zmsmD - the vDSP_zmsmD is still a stub.  Stub, like its counterpart; forward to it once implemented. */
void* zmsmD(void)
{
	if (verbose) puts("STUB: zmsmD called");
	return NULL;
}

/**  32-bit-era name of vDSP_zrdotpr(). */
void zrdotpr(const DSPSplitComplex *__A, vDSP_Stride __IA, const float *__B, vDSP_Stride __IB, const DSPSplitComplex *__C, vDSP_Length __N)
{
	vDSP_zrdotpr(__A, __IA, __B, __IB, __C, __N);
}

/**  32-bit-era name of vDSP_zrdotprD(). */
void zrdotprD(const DSPDoubleSplitComplex *__A, vDSP_Stride __IA, const double *__B, vDSP_Stride __IB, const DSPDoubleSplitComplex *__C, vDSP_Length __N)
{
	vDSP_zrdotprD(__A, __IA, __B, __IB, __C, __N);
}

/**  32-bit-era name of vDSP_zrvadd(). */
void zrvadd(const DSPSplitComplex *__A, vDSP_Stride __IA, const float *__B, vDSP_Stride __IB, const DSPSplitComplex *__C, vDSP_Stride __IC, vDSP_Length __N)
{
	vDSP_zrvadd(__A, __IA, __B, __IB, __C, __IC, __N);
}

/**  32-bit-era name of vDSP_zrvaddD(). */
void zrvaddD(const DSPDoubleSplitComplex *__A, vDSP_Stride __IA, const double *__B, vDSP_Stride __IB, const DSPDoubleSplitComplex *__C, vDSP_Stride __IC, vDSP_Length __N)
{
	vDSP_zrvaddD(__A, __IA, __B, __IB, __C, __IC, __N);
}

/**  32-bit-era name of vDSP_zrvmul(). */
void zrvmul(const DSPSplitComplex *__A, vDSP_Stride __IA, const float *__B, vDSP_Stride __IB, const DSPSplitComplex *__C, vDSP_Stride __IC, vDSP_Length __N)
{
	vDSP_zrvmul(__A, __IA, __B, __IB, __C, __IC, __N);
}

/**  32-bit-era name of vDSP_zrvmulD(). */
void zrvmulD(const DSPDoubleSplitComplex *__A, vDSP_Stride __IA, const double *__B, vDSP_Stride __IB, const DSPDoubleSplitComplex *__C, vDSP_Stride __IC, vDSP_Length __N)
{
	vDSP_zrvmulD(__A, __IA, __B, __IB, __C, __IC, __N);
}

/**  32-bit-era name of vDSP_zrvsub(). */
void zrvsub(const DSPSplitComplex *__A, vDSP_Stride __IA, const float *__B, vDSP_Stride __IB, const DSPSplitComplex *__C, vDSP_Stride __IC, vDSP_Length __N)
{
	vDSP_zrvsub(__A, __IA, __B, __IB, __C, __IC, __N);
}

/**  32-bit-era name of vDSP_zrvsubD(). */
void zrvsubD(const DSPDoubleSplitComplex *__A, vDSP_Stride __IA, const double *__B, vDSP_Stride __IB, const DSPDoubleSplitComplex *__C, vDSP_Stride __IC, vDSP_Length __N)
{
	vDSP_zrvsubD(__A, __IA, __B, __IB, __C, __IC, __N);
}

/**  32-bit-era name of vDSP_ztoc(); see Apple's vecLib/vDSP_translate.h. */
void ztoc(const DSPSplitComplex *__Z, vDSP_Stride __IZ, DSPComplex *__C, vDSP_Stride __IC, vDSP_Length __N)
{
	vDSP_ztoc(__Z, __IZ, __C, __IC, __N);
}

/**  32-bit-era name of vDSP_ztocD(). */
void ztocD(const DSPDoubleSplitComplex *__Z, vDSP_Stride __IZ, DSPDoubleComplex *__C, vDSP_Stride __IC, vDSP_Length __N)
{
	vDSP_ztocD(__Z, __IZ, __C, __IC, __N);
}

/**  32-bit-era name of vDSP_zvadd(). */
void zvadd(const DSPSplitComplex *__A, vDSP_Stride __IA, const DSPSplitComplex *__B, vDSP_Stride __IB, const DSPSplitComplex *__C, vDSP_Stride __IC, vDSP_Length __N)
{
	vDSP_zvadd(__A, __IA, __B, __IB, __C, __IC, __N);
}

/**  32-bit-era name of vDSP_zvaddD(). */
void zvaddD(const DSPDoubleSplitComplex *__A, vDSP_Stride __IA, const DSPDoubleSplitComplex *__B, vDSP_Stride __IB, const DSPDoubleSplitComplex *__C, vDSP_Stride __IC, vDSP_Length __N)
{
	vDSP_zvaddD(__A, __IA, __B, __IB, __C, __IC, __N);
}

/**  32-bit-era name of vDSP_zvcma(). */
void zvcma(const DSPSplitComplex *__A, vDSP_Stride __IA, const DSPSplitComplex *__B, vDSP_Stride __IB, const DSPSplitComplex *__C, vDSP_Stride __IC, const DSPSplitComplex *__D, vDSP_Stride __ID, vDSP_Length __N)
{
	vDSP_zvcma(__A, __IA, __B, __IB, __C, __IC, __D, __ID, __N);
}

/**  32-bit-era name of vDSP_zvcmaD(). */
void zvcmaD(const DSPDoubleSplitComplex *__A, vDSP_Stride __IA, const DSPDoubleSplitComplex *__B, vDSP_Stride __IB, const DSPDoubleSplitComplex *__C, vDSP_Stride __IC, const DSPDoubleSplitComplex *__D, vDSP_Stride __ID, vDSP_Length __N)
{
	vDSP_zvcmaD(__A, __IA, __B, __IB, __C, __IC, __D, __ID, __N);
}

/**  32-bit-era name of vDSP_zvmul(); see Apple's vecLib/vDSP_translate.h. */
void zvmul(const DSPSplitComplex *__A, vDSP_Stride __IA, const DSPSplitComplex *__B, vDSP_Stride __IB, const DSPSplitComplex *__C, vDSP_Stride __IC, vDSP_Length __N, int __Conjugate)
{
	vDSP_zvmul(__A, __IA, __B, __IB, __C, __IC, __N, __Conjugate);
}

/**  32-bit-era name of vDSP_zvmulD(). */
void zvmulD(const DSPDoubleSplitComplex *__A, vDSP_Stride __IA, const DSPDoubleSplitComplex *__B, vDSP_Stride __IB, const DSPDoubleSplitComplex *__C, vDSP_Stride __IC, vDSP_Length __N, int __Conjugate)
{
	vDSP_zvmulD(__A, __IA, __B, __IB, __C, __IC, __N, __Conjugate);
}

/**  32-bit-era name of vDSP_zvsub(). */
void zvsub(const DSPSplitComplex *__A, vDSP_Stride __IA, const DSPSplitComplex *__B, vDSP_Stride __IB, const DSPSplitComplex *__C, vDSP_Stride __IC, vDSP_Length __N)
{
	vDSP_zvsub(__A, __IA, __B, __IB, __C, __IC, __N);
}

/**  32-bit-era name of vDSP_zvsubD(). */
void zvsubD(const DSPDoubleSplitComplex *__A, vDSP_Stride __IA, const DSPDoubleSplitComplex *__B, vDSP_Stride __IB, const DSPDoubleSplitComplex *__C, vDSP_Stride __IC, vDSP_Length __N)
{
	vDSP_zvsubD(__A, __IA, __B, __IB, __C, __IC, __N);
}

#endif  /* __i386__; Apple exports no legacy name in any other slice. */
