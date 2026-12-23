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


#ifndef _vDSP_H_
#define _vDSP_H_

#include <stdbool.h>

#ifdef __cplusplus
extern "C" {
#endif

typedef unsigned long vDSP_Length;
typedef long vDSP_Stride;

typedef struct DSPComplex {
	float real;
	float imag;
} DSPComplex;

typedef struct DSPDoubleComplex {
	double real;
	double imag;
} DSPDoubleComplex;

typedef struct DSPSplitComplex {
	float* realp;
	float* imagp;
} DSPSplitComplex;

typedef struct DSPDoubleSplitComplex {
	double* realp;
	double* imagp;
} DSPDoubleSplitComplex;

typedef int FFTDirection;
typedef int FFTRadix;

enum {
	kFFTDirection_Forward = +1,
	kFFTDirection_Inverse = -1,
};

enum {
	kFFTRadix2 = 0,
	kFFTRadix3 = 1,
	kFFTRadix5 = 2,
};

typedef struct OpaqueFFTSetup* FFTSetup;
typedef struct OpaqueFFTSetupD* FFTSetupD;
typedef struct vDSP_DFT_SetupStruct* vDSP_DFT_Setup;

typedef enum vDSP_DFT_Direction {
	vDSP_DFT_FORWARD = +1,
	vDSP_DFT_INVERSE = -1,
} vDSP_DFT_Direction;
typedef struct vDSP_biquad_SetupStruct* vDSP_biquad_Setup;
typedef struct vDSP_biquad_SetupStructD* vDSP_biquad_SetupD;
typedef struct vDSP_biquadm_SetupStruct* vDSP_biquadm_Setup;

void vDSP_vadd(const float* __A, vDSP_Stride __IA, const float* __B, vDSP_Stride __IB, float* __C, vDSP_Stride __IC, vDSP_Length __N);
void vDSP_vaddD(const double* __A, vDSP_Stride __IA, const double* __B, vDSP_Stride __IB, double* __C, vDSP_Stride __IC, vDSP_Length __N);
void vDSP_vsub(const float* __B, vDSP_Stride __IB, const float* __A, vDSP_Stride __IA, float* __C, vDSP_Stride __IC, vDSP_Length __N);
void vDSP_vsubD(const double* __B, vDSP_Stride __IB, const double* __A, vDSP_Stride __IA, double* __C, vDSP_Stride __IC, vDSP_Length __N);
void vDSP_vmul(const float* __A, vDSP_Stride __IA, const float* __B, vDSP_Stride __IB, float* __C, vDSP_Stride __IC, vDSP_Length __N);
void vDSP_vmulD(const double* __A, vDSP_Stride __IA, const double* __B, vDSP_Stride __IB, double* __C, vDSP_Stride __IC, vDSP_Length __N);
void vDSP_vsmul(const float* __A, vDSP_Stride __IA, const float* __B, float* __C, vDSP_Stride __IC, vDSP_Length __N);
void vDSP_vsmulD(const double* __A, vDSP_Stride __IA, const double* __B, double* __C, vDSP_Stride __IC, vDSP_Length __N);
void vDSP_vsadd(const float* __A, vDSP_Stride __IA, const float* __B, float* __C, vDSP_Stride __IC, vDSP_Length __N);
void vDSP_vsaddD(const double* __A, vDSP_Stride __IA, const double* __B, double* __C, vDSP_Stride __IC, vDSP_Length __N);
void vDSP_vsma(const float* __A, vDSP_Stride __IA, const float* __B, const float* __C, vDSP_Stride __IC, float* __D, vDSP_Stride __ID, vDSP_Length __N);
void vDSP_vsmaD(const double* __A, vDSP_Stride __IA, const double* __B, const double* __C, vDSP_Stride __IC, double* __D, vDSP_Stride __ID, vDSP_Length __N);
void vDSP_vsmsma(const float* __A, vDSP_Stride __IA, const float* __B, const float* __C, vDSP_Stride __IC, const float* __D, float* __E, vDSP_Stride __IE, vDSP_Length __N);
void vDSP_vsmsmaD(const double* __A, vDSP_Stride __IA, const double* __B, const double* __C, vDSP_Stride __IC, const double* __D, double* __E, vDSP_Stride __IE, vDSP_Length __N);
void vDSP_svesq(const float* __A, vDSP_Stride __IA, float* __C, vDSP_Length __N);
void vDSP_svesqD(const double* __A, vDSP_Stride __IA, double* __C, vDSP_Length __N);
void vDSP_vclip(const float* __A, vDSP_Stride __IA, const float* __B, const float* __C, float* __D, vDSP_Stride __ID, vDSP_Length __N);
void vDSP_vclipD(const double* __A, vDSP_Stride __IA, const double* __B, const double* __C, double* __D, vDSP_Stride __ID, vDSP_Length __N);
void vDSP_maxmgv(const float* __A, vDSP_Stride __IA, float* __C, vDSP_Length __N);
void vDSP_maxmgvD(const double* __A, vDSP_Stride __IA, double* __C, vDSP_Length __N);
void vDSP_conv(const float* __A, vDSP_Stride __IA, const float* __F, vDSP_Stride __IF, float* __C, vDSP_Stride __IC, vDSP_Length __N, vDSP_Length __P);
void vDSP_deq22(const float* __A, vDSP_Stride __IA, const float* __B, float* __C, vDSP_Stride __IC, vDSP_Length __N);
void vDSP_deq22D(const double* __A, vDSP_Stride __IA, const double* __B, double* __C, vDSP_Stride __IC, vDSP_Length __N);
void vDSP_vdiv(const float* __B, vDSP_Stride __IB, const float* __A, vDSP_Stride __IA, float* __C, vDSP_Stride __IC, vDSP_Length __N);
void vDSP_vdivD(const double* __B, vDSP_Stride __IB, const double* __A, vDSP_Stride __IA, double* __C, vDSP_Stride __IC, vDSP_Length __N);
void vDSP_vsdiv(const float* __A, vDSP_Stride __IA, const float* __B, float* __C, vDSP_Stride __IC, vDSP_Length __N);
void vDSP_vsdivD(const double* __A, vDSP_Stride __IA, const double* __B, double* __C, vDSP_Stride __IC, vDSP_Length __N);
void vDSP_vneg(const float* __A, vDSP_Stride __IA, float* __C, vDSP_Stride __IC, vDSP_Length __N);
void vDSP_vnegD(const double* __A, vDSP_Stride __IA, double* __C, vDSP_Stride __IC, vDSP_Length __N);
void vDSP_vabs(const float* __A, vDSP_Stride __IA, float* __C, vDSP_Stride __IC, vDSP_Length __N);
void vDSP_vabsD(const double* __A, vDSP_Stride __IA, double* __C, vDSP_Stride __IC, vDSP_Length __N);
void vDSP_vnabs(const float* __A, vDSP_Stride __IA, float* __C, vDSP_Stride __IC, vDSP_Length __N);
void vDSP_vnabsD(const double* __A, vDSP_Stride __IA, double* __C, vDSP_Stride __IC, vDSP_Length __N);
void vDSP_vsq(const float* __A, vDSP_Stride __IA, float* __C, vDSP_Stride __IC, vDSP_Length __N);
void vDSP_vsqD(const double* __A, vDSP_Stride __IA, double* __C, vDSP_Stride __IC, vDSP_Length __N);
void vDSP_vma(const float* __A, vDSP_Stride __IA, const float* __B, vDSP_Stride __IB, const float* __C, vDSP_Stride __IC, float* __D, vDSP_Stride __ID, vDSP_Length __N);
void vDSP_vmaD(const double* __A, vDSP_Stride __IA, const double* __B, vDSP_Stride __IB, const double* __C, vDSP_Stride __IC, double* __D, vDSP_Stride __ID, vDSP_Length __N);
void vDSP_vmsa(const float* __A, vDSP_Stride __IA, const float* __B, vDSP_Stride __IB, const float* __C, float* __D, vDSP_Stride __ID, vDSP_Length __N);
void vDSP_vmsaD(const double* __A, vDSP_Stride __IA, const double* __B, vDSP_Stride __IB, const double* __C, double* __D, vDSP_Stride __ID, vDSP_Length __N);
void vDSP_vmax(const float* __A, vDSP_Stride __IA, const float* __B, vDSP_Stride __IB, float* __C, vDSP_Stride __IC, vDSP_Length __N);
void vDSP_vmaxD(const double* __A, vDSP_Stride __IA, const double* __B, vDSP_Stride __IB, double* __C, vDSP_Stride __IC, vDSP_Length __N);
void vDSP_vmin(const float* __A, vDSP_Stride __IA, const float* __B, vDSP_Stride __IB, float* __C, vDSP_Stride __IC, vDSP_Length __N);
void vDSP_vminD(const double* __A, vDSP_Stride __IA, const double* __B, vDSP_Stride __IB, double* __C, vDSP_Stride __IC, vDSP_Length __N);
void vDSP_vthr(const float* __A, vDSP_Stride __IA, const float* __B, float* __C, vDSP_Stride __IC, vDSP_Length __N);
void vDSP_vthrD(const double* __A, vDSP_Stride __IA, const double* __B, double* __C, vDSP_Stride __IC, vDSP_Length __N);
void vDSP_vfill(const float* __A, float* __C, vDSP_Stride __IC, vDSP_Length __N);
void vDSP_vfillD(const double* __A, double* __C, vDSP_Stride __IC, vDSP_Length __N);
void vDSP_vclr(float* __C, vDSP_Stride __IC, vDSP_Length __N);
void vDSP_vclrD(double* __C, vDSP_Stride __IC, vDSP_Length __N);
void vDSP_vramp(const float* __A, const float* __B, float* __C, vDSP_Stride __IC, vDSP_Length __N);
void vDSP_vrampD(const double* __A, const double* __B, double* __C, vDSP_Stride __IC, vDSP_Length __N);
void vDSP_vrvrs(float* __C, vDSP_Stride __IC, vDSP_Length __N);
void vDSP_vrvrsD(double* __C, vDSP_Stride __IC, vDSP_Length __N);
void vDSP_sve(const float* __A, vDSP_Stride __I, float* __C, vDSP_Length __N);
void vDSP_sveD(const double* __A, vDSP_Stride __I, double* __C, vDSP_Length __N);
void vDSP_svemg(const float* __A, vDSP_Stride __IA, float* __C, vDSP_Length __N);
void vDSP_svemgD(const double* __A, vDSP_Stride __IA, double* __C, vDSP_Length __N);
void vDSP_svs(const float* __A, vDSP_Stride __IA, float* __C, vDSP_Length __N);
void vDSP_svsD(const double* __A, vDSP_Stride __IA, double* __C, vDSP_Length __N);
void vDSP_maxv(const float* __A, vDSP_Stride __IA, float* __C, vDSP_Length __N);
void vDSP_maxvD(const double* __A, vDSP_Stride __IA, double* __C, vDSP_Length __N);
void vDSP_minv(const float* __A, vDSP_Stride __IA, float* __C, vDSP_Length __N);
void vDSP_minvD(const double* __A, vDSP_Stride __IA, double* __C, vDSP_Length __N);
void vDSP_maxvi(const float* __A, vDSP_Stride __IA, float* __C, vDSP_Length* __I, vDSP_Length __N);
void vDSP_maxviD(const double* __A, vDSP_Stride __IA, double* __C, vDSP_Length* __I, vDSP_Length __N);
void vDSP_minvi(const float* __A, vDSP_Stride __IA, float* __C, vDSP_Length* __I, vDSP_Length __N);
void vDSP_minviD(const double* __A, vDSP_Stride __IA, double* __C, vDSP_Length* __I, vDSP_Length __N);
void vDSP_meanv(const float* __A, vDSP_Stride __IA, float* __C, vDSP_Length __N);
void vDSP_meanvD(const double* __A, vDSP_Stride __IA, double* __C, vDSP_Length __N);
void vDSP_measqv(const float* __A, vDSP_Stride __IA, float* __C, vDSP_Length __N);
void vDSP_measqvD(const double* __A, vDSP_Stride __IA, double* __C, vDSP_Length __N);
void vDSP_rmsqv(const float* __A, vDSP_Stride __IA, float* __C, vDSP_Length __N);
void vDSP_rmsqvD(const double* __A, vDSP_Stride __IA, double* __C, vDSP_Length __N);
void vDSP_mvessq(const float* __A, vDSP_Stride __IA, float* __C, vDSP_Length __N);
void vDSP_mvessqD(const double* __A, vDSP_Stride __IA, double* __C, vDSP_Length __N);
void vDSP_dotpr(const float* __A, vDSP_Stride __IA, const float* __B, vDSP_Stride __IB, float* __C, vDSP_Length __N);
void vDSP_dotprD(const double* __A, vDSP_Stride __IA, const double* __B, vDSP_Stride __IB, double* __C, vDSP_Length __N);
void vDSP_ctoz(const DSPComplex* __C, vDSP_Stride __IC, const DSPSplitComplex* __Z, vDSP_Stride __IZ, vDSP_Length __N);
void vDSP_ztoc(const DSPSplitComplex* __Z, vDSP_Stride __IZ, DSPComplex* __C, vDSP_Stride __IC, vDSP_Length __N);
void vDSP_zvmul(const DSPSplitComplex* __A, vDSP_Stride __IA, const DSPSplitComplex* __B, vDSP_Stride __IB, const DSPSplitComplex* __C, vDSP_Stride __IC, vDSP_Length __N, int __Conjugate);
FFTSetup vDSP_create_fftsetup(vDSP_Length __Log2n, FFTRadix __Radix);
void vDSP_destroy_fftsetup(FFTSetup __setup);
void vDSP_fft_zrip(FFTSetup __Setup, const DSPSplitComplex* __C, vDSP_Stride __IC, vDSP_Length __Log2N, FFTDirection __Direction);

void vDSP_DFT_DestroySetup(vDSP_DFT_Setup __Setup);
void vDSP_DFT_Execute(vDSP_DFT_Setup __Setup, const float* __Ir, const float* __Ii, float* __Or, float* __Oi);
vDSP_DFT_Setup vDSP_DFT_zop_CreateSetup(vDSP_DFT_Setup __Previous, vDSP_Length __Length, vDSP_DFT_Direction __Direction);
vDSP_DFT_Setup vDSP_DFT_zrop_CreateSetup(vDSP_DFT_Setup __Previous, vDSP_Length __Length, vDSP_DFT_Direction __Direction);
void vDSP_biquad(vDSP_biquad_Setup __Setup, float* __Delay, const float* __X, vDSP_Stride __IX, float* __Y, vDSP_Stride __IY, vDSP_Length __N);
void vDSP_biquadD(vDSP_biquad_SetupD __Setup, double* __Delay, const double* __X, vDSP_Stride __IX, double* __Y, vDSP_Stride __IY, vDSP_Length __N);
vDSP_biquad_Setup vDSP_biquad_CreateSetup(const double* __Coefficients, vDSP_Length __M);
vDSP_biquad_SetupD vDSP_biquad_CreateSetupD(const double* __Coefficients, vDSP_Length __M);
void vDSP_biquad_DestroySetup(vDSP_biquad_Setup __Setup);
void vDSP_biquad_DestroySetupD(vDSP_biquad_SetupD __Setup);
void vDSP_biquadm(vDSP_biquadm_Setup __Setup, const float* const* __X, vDSP_Stride __IX, float* const* __Y, vDSP_Stride __IY, vDSP_Length __N);
void vDSP_biquadm_CopyState(vDSP_biquadm_Setup __Dest, const struct vDSP_biquadm_SetupStruct* __Src);
vDSP_biquadm_Setup vDSP_biquadm_CreateSetup(const double* __Coeffs, vDSP_Length __M, vDSP_Length __N);
void vDSP_biquadm_DestroySetup(vDSP_biquadm_Setup __Setup);
void vDSP_biquadm_ResetState(vDSP_biquadm_Setup __Setup);
void vDSP_biquadm_SetActiveFilters(vDSP_biquadm_Setup __Setup, const bool* __FilterStates);
void vDSP_biquadm_SetCoefficientsDouble(vDSP_biquadm_Setup __Setup, const double* __Coeffs, vDSP_Length __Start_sec, vDSP_Length __Start_chn, vDSP_Length __Nsec, vDSP_Length __Nchn);
void vDSP_biquadm_SetCoefficientsSingle(vDSP_biquadm_Setup __Setup, const float* __Coeffs, vDSP_Length __Start_sec, vDSP_Length __Start_chn, vDSP_Length __Nsec, vDSP_Length __Nchn);
void vDSP_biquadm_SetTargetsDouble(vDSP_biquadm_Setup __Setup, const double* __Targets, float __Interp_rate, float __Interp_threshold, vDSP_Length __Start_sec, vDSP_Length __Start_chn, vDSP_Length __Nsec, vDSP_Length __Nchn);
void vDSP_biquadm_SetTargetsSingle(vDSP_biquadm_Setup __Setup, const float* __Targets, float __Interp_rate, float __Interp_threshold, vDSP_Length __Start_sec, vDSP_Length __Start_chn, vDSP_Length __Nsec, vDSP_Length __Nchn);
void vDSP_convD(const double* __A, vDSP_Stride __IA, const double* __F, vDSP_Stride __IF, double* __C, vDSP_Stride __IC, vDSP_Length __N, vDSP_Length __P);
void vDSP_distancesq(const float* A, vDSP_Stride IA, const float* B, vDSP_Stride IB, float* C, vDSP_Length N);
void vDSP_distancesqD(const double* A, vDSP_Stride IA, const double* B, vDSP_Stride IB, double* C, vDSP_Length N);
void vDSP_fft_zip(FFTSetup __Setup, const DSPSplitComplex* __C, vDSP_Stride __IC, vDSP_Length __Log2N, FFTDirection __Direction);
void vDSP_vdbcon(const float* __A, vDSP_Stride __IA, const float* __B, float* __C, vDSP_Stride __IC, vDSP_Length __N, unsigned int __F);
void vDSP_vdist(const float* A, vDSP_Stride IA, const float* B, vDSP_Stride IB, float* C, vDSP_Stride IC, vDSP_Length N);
void vDSP_vdistD(const double* A, vDSP_Stride IA, const double* B, vDSP_Stride IB, double* C, vDSP_Stride IC, vDSP_Length N);
void vDSP_vgen(const float* __A, const float* __B, float* __C, vDSP_Stride __IC, vDSP_Length __N);
void vDSP_vintb(const float* A, vDSP_Stride IA, const float* B, vDSP_Stride IB, const float* C, float* D, vDSP_Stride ID, vDSP_Length N);
void vDSP_vintbD(const double* A, vDSP_Stride IA, const double* B, vDSP_Stride IB, const double* C, double* D, vDSP_Stride ID, vDSP_Length N);
void vDSP_vlint(const float* A, const float* B, vDSP_Stride IB, float* C, vDSP_Stride IC, vDSP_Length N, vDSP_Length M);
void vDSP_vlintD(const double* A, const double* B, vDSP_Stride IB, double* C, vDSP_Stride IC, vDSP_Length N, vDSP_Length M);
void vDSP_vpoly(const float* __A, vDSP_Stride __IA, const float* __B, vDSP_Stride __IB, float* __C, vDSP_Stride __IC, vDSP_Length __N, vDSP_Length __P);
void vDSP_vpythg(const float* A, vDSP_Stride IA, const float* B, vDSP_Stride IB, const float* C, vDSP_Stride IC, const float* D, vDSP_Stride ID, float* E, vDSP_Stride IE, vDSP_Length N);
void vDSP_vpythgD(const double* A, vDSP_Stride IA, const double* B, vDSP_Stride IB, const double* C, vDSP_Stride IC, const double* D, vDSP_Stride ID, double* E, vDSP_Stride IE, vDSP_Length N);
void vDSP_vrampmul2(const float* __I0, const float* __I1, vDSP_Stride __IS, float* __Start, const float* __Step, float* __O0, float* __O1, vDSP_Stride __OS, vDSP_Length __N);
void vDSP_vrampmuladd2(const float* __I0, const float* __I1, vDSP_Stride __IS, float* __Start, const float* __Step, float* __O0, float* __O1, vDSP_Stride __OS, vDSP_Length __N);

void vDSP_vaam(const float* __A, vDSP_Stride __IA, const float* __B, vDSP_Stride __IB, const float* __C, vDSP_Stride __IC, const float* __D, vDSP_Stride __ID, float* __E, vDSP_Stride __IE, vDSP_Length __N);
void vDSP_vaamD(const double* __A, vDSP_Stride __IA, const double* __B, vDSP_Stride __IB, const double* __C, vDSP_Stride __IC, const double* __D, vDSP_Stride __ID, double* __E, vDSP_Stride __IE, vDSP_Length __N);
void vDSP_vam(const float* __A, vDSP_Stride __IA, const float* __B, vDSP_Stride __IB, const float* __C, vDSP_Stride __IC, float* __D, vDSP_Stride __ID, vDSP_Length __N);
void vDSP_vamD(const double* __A, vDSP_Stride __IA, const double* __B, vDSP_Stride __IB, const double* __C, vDSP_Stride __IC, double* __D, vDSP_Stride __ID, vDSP_Length __N);
void vDSP_vasm(const float* __A, vDSP_Stride __IA, const float* __B, vDSP_Stride __IB, const float* __C, float* __D, vDSP_Stride __ID, vDSP_Length __N);
void vDSP_vasmD(const double* __A, vDSP_Stride __IA, const double* __B, vDSP_Stride __IB, const double* __C, double* __D, vDSP_Stride __ID, vDSP_Length __N);
void vDSP_vmma(const float* __A, vDSP_Stride __IA, const float* __B, vDSP_Stride __IB, const float* __C, vDSP_Stride __IC, const float* __D, vDSP_Stride __ID, float* __E, vDSP_Stride __IE, vDSP_Length __N);
void vDSP_vmmaD(const double* __A, vDSP_Stride __IA, const double* __B, vDSP_Stride __IB, const double* __C, vDSP_Stride __IC, const double* __D, vDSP_Stride __ID, double* __E, vDSP_Stride __IE, vDSP_Length __N);
void vDSP_vmmsb(const float* __A, vDSP_Stride __IA, const float* __B, vDSP_Stride __IB, const float* __C, vDSP_Stride __IC, const float* __D, vDSP_Stride __ID, float* __E, vDSP_Stride __IE, vDSP_Length __N);
void vDSP_vmmsbD(const double* __A, vDSP_Stride __IA, const double* __B, vDSP_Stride __IB, const double* __C, vDSP_Stride __IC, const double* __D, vDSP_Stride __ID, double* __E, vDSP_Stride __IE, vDSP_Length __N);
void vDSP_vmsb(const float* __A, vDSP_Stride __IA, const float* __B, vDSP_Stride __IB, const float* __C, vDSP_Stride __IC, float* __D, vDSP_Stride __ID, vDSP_Length __N);
void vDSP_vmsbD(const double* __A, vDSP_Stride __IA, const double* __B, vDSP_Stride __IB, const double* __C, vDSP_Stride __IC, double* __D, vDSP_Stride __ID, vDSP_Length __N);
void vDSP_vsbm(const float* __A, vDSP_Stride __IA, const float* __B, vDSP_Stride __IB, const float* __C, vDSP_Stride __IC, float* __D, vDSP_Stride __ID, vDSP_Length __N);
void vDSP_vsbmD(const double* __A, vDSP_Stride __IA, const double* __B, vDSP_Stride __IB, const double* __C, vDSP_Stride __IC, double* __D, vDSP_Stride __ID, vDSP_Length __N);
void vDSP_vsbsm(const float* __A, vDSP_Stride __IA, const float* __B, vDSP_Stride __IB, const float* __C, float* __D, vDSP_Stride __ID, vDSP_Length __N);
void vDSP_vsbsmD(const double* __A, vDSP_Stride __IA, const double* __B, vDSP_Stride __IB, const double* __C, double* __D, vDSP_Stride __ID, vDSP_Length __N);
void vDSP_vsmsa(const float* __A, vDSP_Stride __IA, const float* __B, const float* __C, float* __D, vDSP_Stride __ID, vDSP_Length __N);
void vDSP_vsmsaD(const double* __A, vDSP_Stride __IA, const double* __B, const double* __C, double* __D, vDSP_Stride __ID, vDSP_Length __N);
void vDSP_vsmsb(const float* __A, vDSP_Stride __IA, const float* __B, const float* __C, vDSP_Stride __IC, float* __D, vDSP_Stride __ID, vDSP_Length __N);
void vDSP_vsmsbD(const double* __A, vDSP_Stride __IA, const double* __B, const double* __C, vDSP_Stride __IC, double* __D, vDSP_Stride __ID, vDSP_Length __N);

void vDSP_blkman_window(float* __C, vDSP_Length __N, int __Flag);
void vDSP_blkman_windowD(double* __C, vDSP_Length __N, int __Flag);
void vDSP_hamm_window(float* __C, vDSP_Length __N, int __Flag);
void vDSP_hamm_windowD(double* __C, vDSP_Length __N, int __Flag);
void vDSP_zvabs(const DSPSplitComplex* __A, vDSP_Stride __IA, float* __C, vDSP_Stride __IC, vDSP_Length __N);
void vDSP_zvabsD(const DSPDoubleSplitComplex* __A, vDSP_Stride __IA, double* __C, vDSP_Stride __IC, vDSP_Length __N);
void vDSP_zvmags(const DSPSplitComplex* __A, vDSP_Stride __IA, float* __C, vDSP_Stride __IC, vDSP_Length __N);
void vDSP_zvmagsD(const DSPDoubleSplitComplex* __A, vDSP_Stride __IA, double* __C, vDSP_Stride __IC, vDSP_Length __N);
void vDSP_zvphas(const DSPSplitComplex* __A, vDSP_Stride __IA, float* __C, vDSP_Stride __IC, vDSP_Length __N);
void vDSP_zvphasD(const DSPDoubleSplitComplex* __A, vDSP_Stride __IA, double* __C, vDSP_Stride __IC, vDSP_Length __N);

void vDSP_mmul(const float* __A, vDSP_Stride __IA, const float* __B, vDSP_Stride __IB, float* __C, vDSP_Stride __IC, vDSP_Length __M, vDSP_Length __N, vDSP_Length __P);
void vDSP_mtrans(const float* __A, vDSP_Stride __IA, float* __C, vDSP_Stride __IC, vDSP_Length __M, vDSP_Length __N);
void vDSP_mmulD(const double* __A, vDSP_Stride __IA, const double* __B, vDSP_Stride __IB, double* __C, vDSP_Stride __IC, vDSP_Length __M, vDSP_Length __N, vDSP_Length __P);
void vDSP_mtransD(const double* __A, vDSP_Stride __IA, double* __C, vDSP_Stride __IC, vDSP_Length __M, vDSP_Length __N);
void vDSP_ctozD(const DSPDoubleComplex* __C, vDSP_Stride __IC, const DSPDoubleSplitComplex* __Z, vDSP_Stride __IZ, vDSP_Length __N);
void vDSP_zvmulD(const DSPDoubleSplitComplex* __A, vDSP_Stride __IA, const DSPDoubleSplitComplex* __B, vDSP_Stride __IB, const DSPDoubleSplitComplex* __C, vDSP_Stride __IC, vDSP_Length __N, int __Conjugate);
void vDSP_ztocD(const DSPDoubleSplitComplex* __Z, vDSP_Stride __IZ, DSPDoubleComplex* __C, vDSP_Stride __IC, vDSP_Length __N);
void vDSP_zvadd(const DSPSplitComplex* __A, vDSP_Stride __IA, const DSPSplitComplex* __B, vDSP_Stride __IB, const DSPSplitComplex* __C, vDSP_Stride __IC, vDSP_Length __N);
void vDSP_zvaddD(const DSPDoubleSplitComplex* __A, vDSP_Stride __IA, const DSPDoubleSplitComplex* __B, vDSP_Stride __IB, const DSPDoubleSplitComplex* __C, vDSP_Stride __IC, vDSP_Length __N);
void vDSP_zvsub(const DSPSplitComplex* __A, vDSP_Stride __IA, const DSPSplitComplex* __B, vDSP_Stride __IB, const DSPSplitComplex* __C, vDSP_Stride __IC, vDSP_Length __N);
void vDSP_zvsubD(const DSPDoubleSplitComplex* __A, vDSP_Stride __IA, const DSPDoubleSplitComplex* __B, vDSP_Stride __IB, const DSPDoubleSplitComplex* __C, vDSP_Stride __IC, vDSP_Length __N);
void vDSP_zvcmul(const DSPSplitComplex* __A, vDSP_Stride __IA, const DSPSplitComplex* __B, vDSP_Stride __IB, const DSPSplitComplex* __C, vDSP_Stride __IC, vDSP_Length __N);
void vDSP_zvcmulD(const DSPDoubleSplitComplex* __A, vDSP_Stride __IA, const DSPDoubleSplitComplex* __B, vDSP_Stride __IB, const DSPDoubleSplitComplex* __C, vDSP_Stride __IC, vDSP_Length __N);
void vDSP_zvdiv(const DSPSplitComplex* __B, vDSP_Stride __IB, const DSPSplitComplex* __A, vDSP_Stride __IA, const DSPSplitComplex* __C, vDSP_Stride __IC, vDSP_Length __N);
void vDSP_zvdivD(const DSPDoubleSplitComplex* __B, vDSP_Stride __IB, const DSPDoubleSplitComplex* __A, vDSP_Stride __IA, const DSPDoubleSplitComplex* __C, vDSP_Stride __IC, vDSP_Length __N);
void vDSP_zrvadd(const DSPSplitComplex* __A, vDSP_Stride __IA, const float* __B, vDSP_Stride __IB, const DSPSplitComplex* __C, vDSP_Stride __IC, vDSP_Length __N);
void vDSP_zrvaddD(const DSPDoubleSplitComplex* __A, vDSP_Stride __IA, const double* __B, vDSP_Stride __IB, const DSPDoubleSplitComplex* __C, vDSP_Stride __IC, vDSP_Length __N);
void vDSP_zrvsub(const DSPSplitComplex* __A, vDSP_Stride __IA, const float* __B, vDSP_Stride __IB, const DSPSplitComplex* __C, vDSP_Stride __IC, vDSP_Length __N);
void vDSP_zrvsubD(const DSPDoubleSplitComplex* __A, vDSP_Stride __IA, const double* __B, vDSP_Stride __IB, const DSPDoubleSplitComplex* __C, vDSP_Stride __IC, vDSP_Length __N);
void vDSP_zrvmul(const DSPSplitComplex* __A, vDSP_Stride __IA, const float* __B, vDSP_Stride __IB, const DSPSplitComplex* __C, vDSP_Stride __IC, vDSP_Length __N);
void vDSP_zrvmulD(const DSPDoubleSplitComplex* __A, vDSP_Stride __IA, const double* __B, vDSP_Stride __IB, const DSPDoubleSplitComplex* __C, vDSP_Stride __IC, vDSP_Length __N);
void vDSP_zrvdiv(const DSPSplitComplex* __A, vDSP_Stride __IA, const float* __B, vDSP_Stride __IB, const DSPSplitComplex* __C, vDSP_Stride __IC, vDSP_Length __N);
void vDSP_zrvdivD(const DSPDoubleSplitComplex* __A, vDSP_Stride __IA, const double* __B, vDSP_Stride __IB, const DSPDoubleSplitComplex* __C, vDSP_Stride __IC, vDSP_Length __N);
void vDSP_zvconj(const DSPSplitComplex* __A, vDSP_Stride __IA, const DSPSplitComplex* __C, vDSP_Stride __IC, vDSP_Length __N);
void vDSP_zvconjD(const DSPDoubleSplitComplex* __A, vDSP_Stride __IA, const DSPDoubleSplitComplex* __C, vDSP_Stride __IC, vDSP_Length __N);
void vDSP_zvmov(const DSPSplitComplex* __A, vDSP_Stride __IA, const DSPSplitComplex* __C, vDSP_Stride __IC, vDSP_Length __N);
void vDSP_zvmovD(const DSPDoubleSplitComplex* __A, vDSP_Stride __IA, const DSPDoubleSplitComplex* __C, vDSP_Stride __IC, vDSP_Length __N);
void vDSP_zvneg(const DSPSplitComplex* __A, vDSP_Stride __IA, const DSPSplitComplex* __C, vDSP_Stride __IC, vDSP_Length __N);
void vDSP_zvnegD(const DSPDoubleSplitComplex* __A, vDSP_Stride __IA, const DSPDoubleSplitComplex* __C, vDSP_Stride __IC, vDSP_Length __N);
void vDSP_zvfill(const DSPSplitComplex* __A, const DSPSplitComplex* __C, vDSP_Stride __IC, vDSP_Length __N);
void vDSP_zvfillD(const DSPDoubleSplitComplex* __A, const DSPDoubleSplitComplex* __C, vDSP_Stride __IC, vDSP_Length __N);
void vDSP_zvma(const DSPSplitComplex* __A, vDSP_Stride __IA, const DSPSplitComplex* __B, vDSP_Stride __IB, const DSPSplitComplex* __C, vDSP_Stride __IC, const DSPSplitComplex* __D, vDSP_Stride __ID, vDSP_Length __N);
void vDSP_zvmaD(const DSPDoubleSplitComplex* __A, vDSP_Stride __IA, const DSPDoubleSplitComplex* __B, vDSP_Stride __IB, const DSPDoubleSplitComplex* __C, vDSP_Stride __IC, const DSPDoubleSplitComplex* __D, vDSP_Stride __ID, vDSP_Length __N);
void vDSP_zvcma(const DSPSplitComplex* __A, vDSP_Stride __IA, const DSPSplitComplex* __B, vDSP_Stride __IB, const DSPSplitComplex* __C, vDSP_Stride __IC, const DSPSplitComplex* __D, vDSP_Stride __ID, vDSP_Length __N);
void vDSP_zvcmaD(const DSPDoubleSplitComplex* __A, vDSP_Stride __IA, const DSPDoubleSplitComplex* __B, vDSP_Stride __IB, const DSPDoubleSplitComplex* __C, vDSP_Stride __IC, const DSPDoubleSplitComplex* __D, vDSP_Stride __ID, vDSP_Length __N);
void vDSP_zvmmaa(const DSPSplitComplex* __A, vDSP_Stride __IA, const DSPSplitComplex* __B, vDSP_Stride __IB, const DSPSplitComplex* __C, vDSP_Stride __IC, const DSPSplitComplex* __D, vDSP_Stride __ID, const DSPSplitComplex* __E, vDSP_Stride __IE, const DSPSplitComplex* __F, vDSP_Stride __IF, vDSP_Length __N);
void vDSP_zvmmaaD(const DSPDoubleSplitComplex* __A, vDSP_Stride __IA, const DSPDoubleSplitComplex* __B, vDSP_Stride __IB, const DSPDoubleSplitComplex* __C, vDSP_Stride __IC, const DSPDoubleSplitComplex* __D, vDSP_Stride __ID, const DSPDoubleSplitComplex* __E, vDSP_Stride __IE, const DSPDoubleSplitComplex* __F, vDSP_Stride __IF, vDSP_Length __N);
void vDSP_zvzsml(const DSPSplitComplex* __A, vDSP_Stride __IA, const DSPSplitComplex* __B, const DSPSplitComplex* __C, vDSP_Stride __IC, vDSP_Length __N);
void vDSP_zvzsmlD(const DSPDoubleSplitComplex* __A, vDSP_Stride __IA, const DSPDoubleSplitComplex* __B, const DSPDoubleSplitComplex* __C, vDSP_Stride __IC, vDSP_Length __N);
void vDSP_zvsma(const DSPSplitComplex* __A, vDSP_Stride __IA, const DSPSplitComplex* __B, const DSPSplitComplex* __C, vDSP_Stride __IC, const DSPSplitComplex* __D, vDSP_Stride __ID, vDSP_Length __N);
void vDSP_zvsmaD(const DSPDoubleSplitComplex* __A, vDSP_Stride __IA, const DSPDoubleSplitComplex* __B, const DSPDoubleSplitComplex* __C, vDSP_Stride __IC, const DSPDoubleSplitComplex* __D, vDSP_Stride __ID, vDSP_Length __N);
void vDSP_zvmgsa(const DSPSplitComplex* __A, vDSP_Stride __IA, const float* __B, vDSP_Stride __IB, float* __C, vDSP_Stride __IC, vDSP_Length __N);
void vDSP_zvmgsaD(const DSPDoubleSplitComplex* __A, vDSP_Stride __IA, const double* __B, vDSP_Stride __IB, double* __C, vDSP_Stride __IC, vDSP_Length __N);
void vDSP_zdotpr(const DSPSplitComplex* __A, vDSP_Stride __IA, const DSPSplitComplex* __B, vDSP_Stride __IB, const DSPSplitComplex* __C, vDSP_Length __N);
void vDSP_zdotprD(const DSPDoubleSplitComplex* __A, vDSP_Stride __IA, const DSPDoubleSplitComplex* __B, vDSP_Stride __IB, const DSPDoubleSplitComplex* __C, vDSP_Length __N);
void vDSP_zidotpr(const DSPSplitComplex* __A, vDSP_Stride __IA, const DSPSplitComplex* __B, vDSP_Stride __IB, const DSPSplitComplex* __C, vDSP_Length __N);
void vDSP_zidotprD(const DSPDoubleSplitComplex* __A, vDSP_Stride __IA, const DSPDoubleSplitComplex* __B, vDSP_Stride __IB, const DSPDoubleSplitComplex* __C, vDSP_Length __N);
void vDSP_zrdotpr(const DSPSplitComplex* __A, vDSP_Stride __IA, const float* __B, vDSP_Stride __IB, const DSPSplitComplex* __C, vDSP_Length __N);
void vDSP_zrdotprD(const DSPDoubleSplitComplex* __A, vDSP_Stride __IA, const double* __B, vDSP_Stride __IB, const DSPDoubleSplitComplex* __C, vDSP_Length __N);

// The bytes are in little-endian order.
typedef struct vDSP_int24 {
	unsigned char bytes[3];
} vDSP_int24;

typedef struct vDSP_uint24 {
	unsigned char bytes[3];
} vDSP_uint24;

void vDSP_vflt8(const char* __A, vDSP_Stride __IA, float* __C, vDSP_Stride __IC, vDSP_Length __N);
void vDSP_vflt16(const short* __A, vDSP_Stride __IA, float* __C, vDSP_Stride __IC, vDSP_Length __N);
void vDSP_vflt32(const int* __A, vDSP_Stride __IA, float* __C, vDSP_Stride __IC, vDSP_Length __N);
void vDSP_vfltu8(const unsigned char* __A, vDSP_Stride __IA, float* __C, vDSP_Stride __IC, vDSP_Length __N);
void vDSP_vfltu16(const unsigned short* __A, vDSP_Stride __IA, float* __C, vDSP_Stride __IC, vDSP_Length __N);
void vDSP_vfltu32(const unsigned int* __A, vDSP_Stride __IA, float* __C, vDSP_Stride __IC, vDSP_Length __N);
void vDSP_vflt8D(const char* __A, vDSP_Stride __IA, double* __C, vDSP_Stride __IC, vDSP_Length __N);
void vDSP_vflt16D(const short* __A, vDSP_Stride __IA, double* __C, vDSP_Stride __IC, vDSP_Length __N);
void vDSP_vflt32D(const int* __A, vDSP_Stride __IA, double* __C, vDSP_Stride __IC, vDSP_Length __N);
void vDSP_vfltu8D(const unsigned char* __A, vDSP_Stride __IA, double* __C, vDSP_Stride __IC, vDSP_Length __N);
void vDSP_vfltu16D(const unsigned short* __A, vDSP_Stride __IA, double* __C, vDSP_Stride __IC, vDSP_Length __N);
void vDSP_vfltu32D(const unsigned int* __A, vDSP_Stride __IA, double* __C, vDSP_Stride __IC, vDSP_Length __N);
void vDSP_vflt24(const vDSP_int24* __A, vDSP_Stride __IA, float* __C, vDSP_Stride __IC, vDSP_Length __N);
void vDSP_vfltsm24(const vDSP_int24* __A, vDSP_Stride __IA, const float* __B, float* __C, vDSP_Stride __IC, vDSP_Length __N);
void vDSP_vfltu24(const vDSP_uint24* __A, vDSP_Stride __IA, float* __C, vDSP_Stride __IC, vDSP_Length __N);
void vDSP_vfltsmu24(const vDSP_uint24* __A, vDSP_Stride __IA, const float* __B, float* __C, vDSP_Stride __IC, vDSP_Length __N);

void vDSP_vfix8(const float* __A, vDSP_Stride __IA, char* __C, vDSP_Stride __IC, vDSP_Length __N);
void vDSP_vfix16(const float* __A, vDSP_Stride __IA, short* __C, vDSP_Stride __IC, vDSP_Length __N);
void vDSP_vfix32(const float* __A, vDSP_Stride __IA, int* __C, vDSP_Stride __IC, vDSP_Length __N);
void vDSP_vfixu8(const float* __A, vDSP_Stride __IA, unsigned char* __C, vDSP_Stride __IC, vDSP_Length __N);
void vDSP_vfixu16(const float* __A, vDSP_Stride __IA, unsigned short* __C, vDSP_Stride __IC, vDSP_Length __N);
void vDSP_vfixu32(const float* __A, vDSP_Stride __IA, unsigned int* __C, vDSP_Stride __IC, vDSP_Length __N);
void vDSP_vfixr8(const float* __A, vDSP_Stride __IA, char* __C, vDSP_Stride __IC, vDSP_Length __N);
void vDSP_vfixr16(const float* __A, vDSP_Stride __IA, short* __C, vDSP_Stride __IC, vDSP_Length __N);
void vDSP_vfixr32(const float* __A, vDSP_Stride __IA, int* __C, vDSP_Stride __IC, vDSP_Length __N);
void vDSP_vfixru8(const float* __A, vDSP_Stride __IA, unsigned char* __C, vDSP_Stride __IC, vDSP_Length __N);
void vDSP_vfixru16(const float* __A, vDSP_Stride __IA, unsigned short* __C, vDSP_Stride __IC, vDSP_Length __N);
void vDSP_vfixru32(const float* __A, vDSP_Stride __IA, unsigned int* __C, vDSP_Stride __IC, vDSP_Length __N);
void vDSP_vfix8D(const double* __A, vDSP_Stride __IA, char* __C, vDSP_Stride __IC, vDSP_Length __N);
void vDSP_vfix16D(const double* __A, vDSP_Stride __IA, short* __C, vDSP_Stride __IC, vDSP_Length __N);
void vDSP_vfix32D(const double* __A, vDSP_Stride __IA, int* __C, vDSP_Stride __IC, vDSP_Length __N);
void vDSP_vfixu8D(const double* __A, vDSP_Stride __IA, unsigned char* __C, vDSP_Stride __IC, vDSP_Length __N);
void vDSP_vfixu16D(const double* __A, vDSP_Stride __IA, unsigned short* __C, vDSP_Stride __IC, vDSP_Length __N);
void vDSP_vfixu32D(const double* __A, vDSP_Stride __IA, unsigned int* __C, vDSP_Stride __IC, vDSP_Length __N);
void vDSP_vfixr8D(const double* __A, vDSP_Stride __IA, char* __C, vDSP_Stride __IC, vDSP_Length __N);
void vDSP_vfixr16D(const double* __A, vDSP_Stride __IA, short* __C, vDSP_Stride __IC, vDSP_Length __N);
void vDSP_vfixr32D(const double* __A, vDSP_Stride __IA, int* __C, vDSP_Stride __IC, vDSP_Length __N);
void vDSP_vfixru8D(const double* __A, vDSP_Stride __IA, unsigned char* __C, vDSP_Stride __IC, vDSP_Length __N);
void vDSP_vfixru16D(const double* __A, vDSP_Stride __IA, unsigned short* __C, vDSP_Stride __IC, vDSP_Length __N);
void vDSP_vfixru32D(const double* __A, vDSP_Stride __IA, unsigned int* __C, vDSP_Stride __IC, vDSP_Length __N);
void vDSP_vsmfix24(const float* __A, vDSP_Stride __IA, const float* __B, vDSP_int24* __C, vDSP_Stride __IC, vDSP_Length __N);
void vDSP_vsmfixu24(const float* __A, vDSP_Stride __IA, const float* __B, vDSP_uint24* __C, vDSP_Stride __IC, vDSP_Length __N);

void vDSP_desamp(const float* __A, vDSP_Stride __DF, const float* __F, float* __C, vDSP_Length __N, vDSP_Length __P);
void vDSP_desampD(const double* __A, vDSP_Stride __DF, const double* __F, double* __C, vDSP_Length __N, vDSP_Length __P);
void vDSP_zrdesamp(const DSPSplitComplex* __A, vDSP_Stride __DF, const float* __F, const DSPSplitComplex* __C, vDSP_Length __N, vDSP_Length __P);
void vDSP_zrdesampD(const DSPDoubleSplitComplex* __A, vDSP_Stride __DF, const double* __F, const DSPDoubleSplitComplex* __C, vDSP_Length __N, vDSP_Length __P);
void vDSP_vswsum(const float* __A, vDSP_Stride __IA, float* __C, vDSP_Stride __IC, vDSP_Length __N, vDSP_Length __P);
void vDSP_vswsumD(const double* __A, vDSP_Stride __IA, double* __C, vDSP_Stride __IC, vDSP_Length __N, vDSP_Length __P);
void vDSP_vswmax(const float* __A, vDSP_Stride __IA, float* __C, vDSP_Stride __IC, vDSP_Length __N, vDSP_Length __WindowLength);
void vDSP_vswmaxD(const double* __A, vDSP_Stride __IA, double* __C, vDSP_Stride __IC, vDSP_Length __N, vDSP_Length __WindowLength);
void vDSP_maxmgvi(const float* __A, vDSP_Stride __IA, float* __C, vDSP_Length* __I, vDSP_Length __N);
void vDSP_maxmgviD(const double* __A, vDSP_Stride __IA, double* __C, vDSP_Length* __I, vDSP_Length __N);
void vDSP_minmgv(const float* __A, vDSP_Stride __IA, float* __C, vDSP_Length __N);
void vDSP_minmgvD(const double* __A, vDSP_Stride __IA, double* __C, vDSP_Length __N);
void vDSP_minmgvi(const float* __A, vDSP_Stride __IA, float* __C, vDSP_Length* __I, vDSP_Length __N);
void vDSP_minmgviD(const double* __A, vDSP_Stride __IA, double* __C, vDSP_Length* __I, vDSP_Length __N);
void vDSP_meamgv(const float* __A, vDSP_Stride __IA, float* __C, vDSP_Length __N);
void vDSP_meamgvD(const double* __A, vDSP_Stride __IA, double* __C, vDSP_Length __N);
void vDSP_sve_svesq(const float* __A, vDSP_Stride __IA, float* __Sum, float* __SumOfSquares, vDSP_Length __N);
void vDSP_sve_svesqD(const double* __A, vDSP_Stride __IA, double* __Sum, double* __SumOfSquares, vDSP_Length __N);
void vDSP_normalize(const float* __A, vDSP_Stride __IA, float* __C, vDSP_Stride __IC, float* __Mean, float* __StandardDeviation, vDSP_Length __N);
void vDSP_normalizeD(const double* __A, vDSP_Stride __IA, double* __C, vDSP_Stride __IC, double* __Mean, double* __StandardDeviation, vDSP_Length __N);
void vDSP_nzcros(const float* __A, vDSP_Stride __IA, vDSP_Length __B, vDSP_Length* __C, vDSP_Length* __D, vDSP_Length __N);
void vDSP_nzcrosD(const double* __A, vDSP_Stride __IA, vDSP_Length __B, vDSP_Length* __C, vDSP_Length* __D, vDSP_Length __N);
void vDSP_vlim(const float* __A, vDSP_Stride __IA, const float* __B, const float* __C, float* __D, vDSP_Stride __ID, vDSP_Length __N);
void vDSP_vlimD(const double* __A, vDSP_Stride __IA, const double* __B, const double* __C, double* __D, vDSP_Stride __ID, vDSP_Length __N);
void vDSP_vthres(const float* __A, vDSP_Stride __IA, const float* __B, float* __C, vDSP_Stride __IC, vDSP_Length __N);
void vDSP_vthresD(const double* __A, vDSP_Stride __IA, const double* __B, double* __C, vDSP_Stride __IC, vDSP_Length __N);
void vDSP_vthrsc(const float* __A, vDSP_Stride __IA, const float* __B, const float* __C, float* __D, vDSP_Stride __ID, vDSP_Length __N);
void vDSP_vthrscD(const double* __A, vDSP_Stride __IA, const double* __B, const double* __C, double* __D, vDSP_Stride __ID, vDSP_Length __N);
void vDSP_viclip(const float* __A, vDSP_Stride __IA, const float* __B, const float* __C, float* __D, vDSP_Stride __ID, vDSP_Length __N);
void vDSP_viclipD(const double* __A, vDSP_Stride __IA, const double* __B, const double* __C, double* __D, vDSP_Stride __ID, vDSP_Length __N);
void vDSP_vclipc(const float* __A, vDSP_Stride __IA, const float* __B, const float* __C, float* __D, vDSP_Stride __ID, vDSP_Length __N, vDSP_Length* __NLow, vDSP_Length* __NHigh);
void vDSP_vclipcD(const double* __A, vDSP_Stride __IA, const double* __B, const double* __C, double* __D, vDSP_Stride __ID, vDSP_Length __N, vDSP_Length* __NLow, vDSP_Length* __NHigh);
void vDSP_vfrac(const float* __A, vDSP_Stride __IA, float* __C, vDSP_Stride __IC, vDSP_Length __N);
void vDSP_vfracD(const double* __A, vDSP_Stride __IA, double* __C, vDSP_Stride __IC, vDSP_Length __N);
void vDSP_vssq(const float* __A, vDSP_Stride __IA, float* __C, vDSP_Stride __IC, vDSP_Length __N);
void vDSP_vssqD(const double* __A, vDSP_Stride __IA, double* __C, vDSP_Stride __IC, vDSP_Length __N);
void vDSP_vgenD(const double* __A, const double* __B, double* __C, vDSP_Stride __IC, vDSP_Length __N);
void vDSP_vgenp(const float* __A, vDSP_Stride __IA, const float* __B, vDSP_Stride __IB, float* __C, vDSP_Stride __IC, vDSP_Length __N, vDSP_Length __M);
void vDSP_vgenpD(const double* __A, vDSP_Stride __IA, const double* __B, vDSP_Stride __IB, double* __C, vDSP_Stride __IC, vDSP_Length __N, vDSP_Length __M);
void vDSP_vrampmul(const float* __I, vDSP_Stride __IS, float* __Start, const float* __Step, float* __O, vDSP_Stride __OS, vDSP_Length __N);
void vDSP_vrampmulD(const double* __I, vDSP_Stride __IS, double* __Start, const double* __Step, double* __O, vDSP_Stride __OS, vDSP_Length __N);
void vDSP_vrampmuladd(const float* __I, vDSP_Stride __IS, float* __Start, const float* __Step, float* __O, vDSP_Stride __OS, vDSP_Length __N);
void vDSP_vrampmuladdD(const double* __I, vDSP_Stride __IS, double* __Start, const double* __Step, double* __O, vDSP_Stride __OS, vDSP_Length __N);
void vDSP_vrampmul2D(const double* __I0, const double* __I1, vDSP_Stride __IS, double* __Start, const double* __Step, double* __O0, double* __O1, vDSP_Stride __OS, vDSP_Length __N);
void vDSP_vrampmuladd2D(const double* __I0, const double* __I1, vDSP_Stride __IS, double* __Start, const double* __Step, double* __O0, double* __O1, vDSP_Stride __OS, vDSP_Length __N);
void vDSP_vrsum(const float* __A, vDSP_Stride __IA, const float* __S, float* __C, vDSP_Stride __IC, vDSP_Length __N);
void vDSP_vrsumD(const double* __A, vDSP_Stride __IA, const double* __S, double* __C, vDSP_Stride __IC, vDSP_Length __N);
void vDSP_vsimps(const float* __A, vDSP_Stride __IA, const float* __B, float* __C, vDSP_Stride __IC, vDSP_Length __N);
void vDSP_vsimpsD(const double* __A, vDSP_Stride __IA, const double* __B, double* __C, vDSP_Stride __IC, vDSP_Length __N);
void vDSP_vtrapz(const float* __A, vDSP_Stride __IA, const float* __B, float* __C, vDSP_Stride __IC, vDSP_Length __N);
void vDSP_vtrapzD(const double* __A, vDSP_Stride __IA, const double* __B, double* __C, vDSP_Stride __IC, vDSP_Length __N);
void vDSP_polar(const float* __A, vDSP_Stride __IA, float* __C, vDSP_Stride __IC, vDSP_Length __N);
void vDSP_polarD(const double* __A, vDSP_Stride __IA, double* __C, vDSP_Stride __IC, vDSP_Length __N);
void vDSP_rect(const float* __A, vDSP_Stride __IA, float* __C, vDSP_Stride __IC, vDSP_Length __N);
void vDSP_rectD(const double* __A, vDSP_Stride __IA, double* __C, vDSP_Stride __IC, vDSP_Length __N);
void vDSP_vpolyD(const double* __A, vDSP_Stride __IA, const double* __B, vDSP_Stride __IB, double* __C, vDSP_Stride __IC, vDSP_Length __N, vDSP_Length __P);
void vDSP_vaddsub(const float* __I0, vDSP_Stride __I0S, const float* __I1, vDSP_Stride __I1S, float* __O0, vDSP_Stride __O0S, float* __O1, vDSP_Stride __O1S, vDSP_Length __N);
void vDSP_vaddsubD(const double* __I0, vDSP_Stride __I0S, const double* __I1, vDSP_Stride __I1S, double* __O0, vDSP_Stride __O0S, double* __O1, vDSP_Stride __O1S, vDSP_Length __N);
void vDSP_vasbm(const float* __A, vDSP_Stride __IA, const float* __B, vDSP_Stride __IB, const float* __C, vDSP_Stride __IC, const float* __D, vDSP_Stride __ID, float* __E, vDSP_Stride __IE, vDSP_Length __N);
void vDSP_vasbmD(const double* __A, vDSP_Stride __IA, const double* __B, vDSP_Stride __IB, const double* __C, vDSP_Stride __IC, const double* __D, vDSP_Stride __ID, double* __E, vDSP_Stride __IE, vDSP_Length __N);
void vDSP_vsbsbm(const float* __A, vDSP_Stride __IA, const float* __B, vDSP_Stride __IB, const float* __C, vDSP_Stride __IC, const float* __D, vDSP_Stride __ID, float* __E, vDSP_Stride __IE, vDSP_Length __N);
void vDSP_vsbsbmD(const double* __A, vDSP_Stride __IA, const double* __B, vDSP_Stride __IB, const double* __C, vDSP_Stride __IC, const double* __D, vDSP_Stride __ID, double* __E, vDSP_Stride __IE, vDSP_Length __N);
void vDSP_svdiv(const float* __A, const float* __B, vDSP_Stride __IB, float* __C, vDSP_Stride __IC, vDSP_Length __N);
void vDSP_svdivD(const double* __A, const double* __B, vDSP_Stride __IB, double* __C, vDSP_Stride __IC, vDSP_Length __N);
void vDSP_vmaxmg(const float* __A, vDSP_Stride __IA, const float* __B, vDSP_Stride __IB, float* __C, vDSP_Stride __IC, vDSP_Length __N);
void vDSP_vmaxmgD(const double* __A, vDSP_Stride __IA, const double* __B, vDSP_Stride __IB, double* __C, vDSP_Stride __IC, vDSP_Length __N);
void vDSP_vminmg(const float* __A, vDSP_Stride __IA, const float* __B, vDSP_Stride __IB, float* __C, vDSP_Stride __IC, vDSP_Length __N);
void vDSP_vminmgD(const double* __A, vDSP_Stride __IA, const double* __B, vDSP_Stride __IB, double* __C, vDSP_Stride __IC, vDSP_Length __N);
void vDSP_venvlp(const float* __A, vDSP_Stride __IA, const float* __B, vDSP_Stride __IB, const float* __C, vDSP_Stride __IC, float* __D, vDSP_Stride __ID, vDSP_Length __N);
void vDSP_venvlpD(const double* __A, vDSP_Stride __IA, const double* __B, vDSP_Stride __IB, const double* __C, vDSP_Stride __IC, double* __D, vDSP_Stride __ID, vDSP_Length __N);
void vDSP_vsort(float* __C, vDSP_Length __N, int __Order);
void vDSP_vsortD(double* __C, vDSP_Length __N, int __Order);
void vDSP_vsorti(const float* __C, vDSP_Length* __I, vDSP_Length* __Temporary, vDSP_Length __N, int __Order);
void vDSP_vsortiD(const double* __C, vDSP_Length* __I, vDSP_Length* __Temporary, vDSP_Length __N, int __Order);
void vDSP_vswap(float* __A, vDSP_Stride __IA, float* __B, vDSP_Stride __IB, vDSP_Length __N);
void vDSP_vswapD(double* __A, vDSP_Stride __IA, double* __B, vDSP_Stride __IB, vDSP_Length __N);
void vDSP_vgathr(const float* __A, const vDSP_Length* __B, vDSP_Stride __IB, float* __C, vDSP_Stride __IC, vDSP_Length __N);
void vDSP_vgathrD(const double* __A, const vDSP_Length* __B, vDSP_Stride __IB, double* __C, vDSP_Stride __IC, vDSP_Length __N);
void vDSP_vgathra(const float* const* __A, vDSP_Stride __IA, float* __C, vDSP_Stride __IC, vDSP_Length __N);
void vDSP_vgathraD(const double* const* __A, vDSP_Stride __IA, double* __C, vDSP_Stride __IC, vDSP_Length __N);
void vDSP_vindex(const float* __A, const float* __B, vDSP_Stride __IB, float* __C, vDSP_Stride __IC, vDSP_Length __N);
void vDSP_vindexD(const double* __A, const double* __B, vDSP_Stride __IB, double* __C, vDSP_Stride __IC, vDSP_Length __N);
void vDSP_vcmprs(const float* __A, vDSP_Stride __IA, const float* __B, vDSP_Stride __IB, float* __C, vDSP_Stride __IC, vDSP_Length __N);
void vDSP_vcmprsD(const double* __A, vDSP_Stride __IA, const double* __B, vDSP_Stride __IB, double* __C, vDSP_Stride __IC, vDSP_Length __N);
void vDSP_vtmerg(const float* __A, vDSP_Stride __IA, const float* __B, vDSP_Stride __IB, float* __C, vDSP_Stride __IC, vDSP_Length __N);
void vDSP_vtmergD(const double* __A, vDSP_Stride __IA, const double* __B, vDSP_Stride __IB, double* __C, vDSP_Stride __IC, vDSP_Length __N);
void vDSP_mmov(const float* __A, float* __C, vDSP_Length __M, vDSP_Length __N, vDSP_Length __TA, vDSP_Length __TC);
void vDSP_mmovD(const double* __A, double* __C, vDSP_Length __M, vDSP_Length __N, vDSP_Length __TA, vDSP_Length __TC);
FFTSetupD vDSP_create_fftsetupD(vDSP_Length __Log2n, FFTRadix __Radix);
void vDSP_destroy_fftsetupD(FFTSetupD __setup);
void vDSP_fft_zipD(FFTSetupD __Setup, const DSPDoubleSplitComplex* __C, vDSP_Stride __IC, vDSP_Length __Log2N, FFTDirection __Direction);
void vDSP_fft_zripD(FFTSetupD __Setup, const DSPDoubleSplitComplex* __C, vDSP_Stride __IC, vDSP_Length __Log2N, FFTDirection __Direction);
void vDSP_fft_zop(FFTSetup __Setup, const DSPSplitComplex* __A, vDSP_Stride __IA, const DSPSplitComplex* __C, vDSP_Stride __IC, vDSP_Length __Log2N, FFTDirection __Direction);
void vDSP_fft_zopD(FFTSetupD __Setup, const DSPDoubleSplitComplex* __A, vDSP_Stride __IA, const DSPDoubleSplitComplex* __C, vDSP_Stride __IC, vDSP_Length __Log2N, FFTDirection __Direction);
void vDSP_fft_zrop(FFTSetup __Setup, const DSPSplitComplex* __A, vDSP_Stride __IA, const DSPSplitComplex* __C, vDSP_Stride __IC, vDSP_Length __Log2N, FFTDirection __Direction);
void vDSP_fft_zropD(FFTSetupD __Setup, const DSPDoubleSplitComplex* __A, vDSP_Stride __IA, const DSPDoubleSplitComplex* __C, vDSP_Stride __IC, vDSP_Length __Log2N, FFTDirection __Direction);
void vDSP_fft_zipt(FFTSetup __Setup, const DSPSplitComplex* __C, vDSP_Stride __IC, const DSPSplitComplex* __Buffer, vDSP_Length __Log2N, FFTDirection __Direction);
void vDSP_fft_ziptD(FFTSetupD __Setup, const DSPDoubleSplitComplex* __C, vDSP_Stride __IC, const DSPDoubleSplitComplex* __Buffer, vDSP_Length __Log2N, FFTDirection __Direction);
void vDSP_fft_zript(FFTSetup __Setup, const DSPSplitComplex* __C, vDSP_Stride __IC, const DSPSplitComplex* __Buffer, vDSP_Length __Log2N, FFTDirection __Direction);
void vDSP_fft_zriptD(FFTSetupD __Setup, const DSPDoubleSplitComplex* __C, vDSP_Stride __IC, const DSPDoubleSplitComplex* __Buffer, vDSP_Length __Log2N, FFTDirection __Direction);
void vDSP_fft_zopt(FFTSetup __Setup, const DSPSplitComplex* __A, vDSP_Stride __IA, const DSPSplitComplex* __C, vDSP_Stride __IC, const DSPSplitComplex* __Buffer, vDSP_Length __Log2N, FFTDirection __Direction);
void vDSP_fft_zoptD(FFTSetupD __Setup, const DSPDoubleSplitComplex* __A, vDSP_Stride __IA, const DSPDoubleSplitComplex* __C, vDSP_Stride __IC, const DSPDoubleSplitComplex* __Buffer, vDSP_Length __Log2N, FFTDirection __Direction);
void vDSP_fft_zropt(FFTSetup __Setup, const DSPSplitComplex* __A, vDSP_Stride __IA, const DSPSplitComplex* __C, vDSP_Stride __IC, const DSPSplitComplex* __Buffer, vDSP_Length __Log2N, FFTDirection __Direction);
void vDSP_fft_zroptD(FFTSetupD __Setup, const DSPDoubleSplitComplex* __A, vDSP_Stride __IA, const DSPDoubleSplitComplex* __C, vDSP_Stride __IC, const DSPDoubleSplitComplex* __Buffer, vDSP_Length __Log2N, FFTDirection __Direction);
void vDSP_fftm_zip(FFTSetup __Setup, const DSPSplitComplex* __C, vDSP_Stride __IC, vDSP_Stride __IM, vDSP_Length __Log2N, vDSP_Length __M, FFTDirection __Direction);
void vDSP_fftm_zipD(FFTSetupD __Setup, const DSPDoubleSplitComplex* __C, vDSP_Stride __IC, vDSP_Stride __IM, vDSP_Length __Log2N, vDSP_Length __M, FFTDirection __Direction);
void vDSP_fftm_zop(FFTSetup __Setup, const DSPSplitComplex* __A, vDSP_Stride __IA, vDSP_Stride __IMA, const DSPSplitComplex* __C, vDSP_Stride __IC, vDSP_Stride __IMC, vDSP_Length __Log2N, vDSP_Length __M, FFTDirection __Direction);
void vDSP_fftm_zopD(FFTSetupD __Setup, const DSPDoubleSplitComplex* __A, vDSP_Stride __IA, vDSP_Stride __IMA, const DSPDoubleSplitComplex* __C, vDSP_Stride __IC, vDSP_Stride __IMC, vDSP_Length __Log2N, vDSP_Length __M, FFTDirection __Direction);
void vDSP_fftm_zipt(FFTSetup __Setup, const DSPSplitComplex* __C, vDSP_Stride __IC, vDSP_Stride __IM, const DSPSplitComplex* __Buffer, vDSP_Length __Log2N, vDSP_Length __M, FFTDirection __Direction);
void vDSP_fftm_ziptD(FFTSetupD __Setup, const DSPDoubleSplitComplex* __C, vDSP_Stride __IC, vDSP_Stride __IM, const DSPDoubleSplitComplex* __Buffer, vDSP_Length __Log2N, vDSP_Length __M, FFTDirection __Direction);
void vDSP_fftm_zopt(FFTSetup __Setup, const DSPSplitComplex* __A, vDSP_Stride __IA, vDSP_Stride __IMA, const DSPSplitComplex* __C, vDSP_Stride __IC, vDSP_Stride __IMC, const DSPSplitComplex* __Buffer, vDSP_Length __Log2N, vDSP_Length __M, FFTDirection __Direction);
void vDSP_fftm_zoptD(FFTSetupD __Setup, const DSPDoubleSplitComplex* __A, vDSP_Stride __IA, vDSP_Stride __IMA, const DSPDoubleSplitComplex* __C, vDSP_Stride __IC, vDSP_Stride __IMC, const DSPDoubleSplitComplex* __Buffer, vDSP_Length __Log2N, vDSP_Length __M, FFTDirection __Direction);
void vDSP_fftm_zrip(FFTSetup __Setup, const DSPSplitComplex* __C, vDSP_Stride __IC, vDSP_Stride __IM, vDSP_Length __Log2N, vDSP_Length __M, FFTDirection __Direction);
void vDSP_fftm_zripD(FFTSetupD __Setup, const DSPDoubleSplitComplex* __C, vDSP_Stride __IC, vDSP_Stride __IM, vDSP_Length __Log2N, vDSP_Length __M, FFTDirection __Direction);
void vDSP_fftm_zrop(FFTSetup __Setup, const DSPSplitComplex* __A, vDSP_Stride __IA, vDSP_Stride __IMA, const DSPSplitComplex* __C, vDSP_Stride __IC, vDSP_Stride __IMC, vDSP_Length __Log2N, vDSP_Length __M, FFTDirection __Direction);
void vDSP_fftm_zropD(FFTSetupD __Setup, const DSPDoubleSplitComplex* __A, vDSP_Stride __IA, vDSP_Stride __IMA, const DSPDoubleSplitComplex* __C, vDSP_Stride __IC, vDSP_Stride __IMC, vDSP_Length __Log2N, vDSP_Length __M, FFTDirection __Direction);
void vDSP_fftm_zript(FFTSetup __Setup, const DSPSplitComplex* __C, vDSP_Stride __IC, vDSP_Stride __IM, const DSPSplitComplex* __Buffer, vDSP_Length __Log2N, vDSP_Length __M, FFTDirection __Direction);
void vDSP_fftm_zriptD(FFTSetupD __Setup, const DSPDoubleSplitComplex* __C, vDSP_Stride __IC, vDSP_Stride __IM, const DSPDoubleSplitComplex* __Buffer, vDSP_Length __Log2N, vDSP_Length __M, FFTDirection __Direction);
void vDSP_fftm_zropt(FFTSetup __Setup, const DSPSplitComplex* __A, vDSP_Stride __IA, vDSP_Stride __IMA, const DSPSplitComplex* __C, vDSP_Stride __IC, vDSP_Stride __IMC, const DSPSplitComplex* __Buffer, vDSP_Length __Log2N, vDSP_Length __M, FFTDirection __Direction);
void vDSP_fftm_zroptD(FFTSetupD __Setup, const DSPDoubleSplitComplex* __A, vDSP_Stride __IA, vDSP_Stride __IMA, const DSPDoubleSplitComplex* __C, vDSP_Stride __IC, vDSP_Stride __IMC, const DSPDoubleSplitComplex* __Buffer, vDSP_Length __Log2N, vDSP_Length __M, FFTDirection __Direction);
void vDSP_fft2d_zip(FFTSetup __Setup, const DSPSplitComplex* __C, vDSP_Stride __IC0, vDSP_Stride __IC1, vDSP_Length __Log2N0, vDSP_Length __Log2N1, FFTDirection __Direction);
void vDSP_fft2d_zipD(FFTSetupD __Setup, const DSPDoubleSplitComplex* __C, vDSP_Stride __IC0, vDSP_Stride __IC1, vDSP_Length __Log2N0, vDSP_Length __Log2N1, FFTDirection __Direction);
void vDSP_fft2d_zop(FFTSetup __Setup, const DSPSplitComplex* __A, vDSP_Stride __IA0, vDSP_Stride __IA1, const DSPSplitComplex* __C, vDSP_Stride __IC0, vDSP_Stride __IC1, vDSP_Length __Log2N0, vDSP_Length __Log2N1, FFTDirection __Direction);
void vDSP_fft2d_zopD(FFTSetupD __Setup, const DSPDoubleSplitComplex* __A, vDSP_Stride __IA0, vDSP_Stride __IA1, const DSPDoubleSplitComplex* __C, vDSP_Stride __IC0, vDSP_Stride __IC1, vDSP_Length __Log2N0, vDSP_Length __Log2N1, FFTDirection __Direction);
void vDSP_fft2d_zipt(FFTSetup __Setup, const DSPSplitComplex* __C, vDSP_Stride __IC1, vDSP_Stride __IC0, const DSPSplitComplex* __Buffer, vDSP_Length __Log2N0, vDSP_Length __Log2N1, FFTDirection __Direction);
void vDSP_fft2d_ziptD(FFTSetupD __Setup, const DSPDoubleSplitComplex* __C, vDSP_Stride __IC0, vDSP_Stride __IC1, const DSPDoubleSplitComplex* __Buffer, vDSP_Length __Log2N0, vDSP_Length __Log2N1, FFTDirection __Direction);
void vDSP_fft2d_zopt(FFTSetup __Setup, const DSPSplitComplex* __A, vDSP_Stride __IA0, vDSP_Stride __IA1, const DSPSplitComplex* __C, vDSP_Stride __IC0, vDSP_Stride __IC1, const DSPSplitComplex* __Buffer, vDSP_Length __Log2N0, vDSP_Length __Log2N1, FFTDirection __Direction);
void vDSP_fft2d_zoptD(FFTSetupD __Setup, const DSPDoubleSplitComplex* __A, vDSP_Stride __IA0, vDSP_Stride __IA1, const DSPDoubleSplitComplex* __C, vDSP_Stride __IC0, vDSP_Stride __IC1, const DSPDoubleSplitComplex* __Buffer, vDSP_Length __Log2N0, vDSP_Length __Log2N1, FFTDirection __Direction);
void vDSP_fft2d_zrip(FFTSetup __Setup, const DSPSplitComplex* __C, vDSP_Stride __IC0, vDSP_Stride __IC1, vDSP_Length __Log2N0, vDSP_Length __Log2N1, FFTDirection __Direction);
void vDSP_fft2d_zripD(FFTSetupD __Setup, const DSPDoubleSplitComplex* __C, vDSP_Stride __IC0, vDSP_Stride __IC1, vDSP_Length __Log2N0, vDSP_Length __Log2N1, FFTDirection __flag);
void vDSP_fft2d_zrop(FFTSetup __Setup, const DSPSplitComplex* __A, vDSP_Stride __IA0, vDSP_Stride __IA1, const DSPSplitComplex* __C, vDSP_Stride __IC0, vDSP_Stride __IC1, vDSP_Length __Log2N0, vDSP_Length __Log2N1, FFTDirection __Direction);
void vDSP_fft2d_zropD(FFTSetupD __Setup, const DSPDoubleSplitComplex* __A, vDSP_Stride __IA0, vDSP_Stride __IA1, const DSPDoubleSplitComplex* __C, vDSP_Stride __IC0, vDSP_Stride __IC1, vDSP_Length __Log2N0, vDSP_Length __Log2N1, FFTDirection __Direction);
void vDSP_fft2d_zript(FFTSetup __Setup, const DSPSplitComplex* __C, vDSP_Stride __IC0, vDSP_Stride __IC1, const DSPSplitComplex* __Buffer, vDSP_Length __Log2N0, vDSP_Length __Log2N1, FFTDirection __Direction);
void vDSP_fft2d_zriptD(FFTSetupD __Setup, const DSPDoubleSplitComplex* __C, vDSP_Stride __IC0, vDSP_Stride __IC1, const DSPDoubleSplitComplex* __Buffer, vDSP_Length __Log2N0, vDSP_Length __Log2N1, FFTDirection __flag);
void vDSP_fft2d_zropt(FFTSetup __Setup, const DSPSplitComplex* __A, vDSP_Stride __IA0, vDSP_Stride __IA1, const DSPSplitComplex* __C, vDSP_Stride __IC0, vDSP_Stride __IC1, const DSPSplitComplex* __Buffer, vDSP_Length __Log2N0, vDSP_Length __Log2N1, FFTDirection __Direction);
void vDSP_fft2d_zroptD(FFTSetupD __Setup, const DSPDoubleSplitComplex* __A, vDSP_Stride __IA0, vDSP_Stride __IA1, const DSPDoubleSplitComplex* __C, vDSP_Stride __IC0, vDSP_Stride __IC1, const DSPDoubleSplitComplex* __Buffer, vDSP_Length __Log2N0, vDSP_Length __Log2N1, FFTDirection __Direction);

/*  BEGIN vDSP legacy names (mirrors Apple's vecLib/vDSP_translate.h) */
/*
	The 32-bit-era names of the routines above.  In a 32-bit build, Apple's
	vecLib/vDSP.h includes <vecLib/vDSP_translate.h>, which is 122 lines of
	'#define vDSP_fft3_zop fft3_zop' and the like: the caller then imports the
	un-prefixed name.  Apple's libvDSP therefore exports these 122 names in its
	i386 slice (and only there), which is what a 32-bit macOS program binds
	against; see src/vDSP_legacy.c.
*/
#ifdef __i386__
void conv(const float *__A, vDSP_Stride __IA, const float *__F, vDSP_Stride __IF, float *__C, vDSP_Stride __IC, vDSP_Length __N, vDSP_Length __P);
void convD(const double *__A, vDSP_Stride __IA, const double *__F, vDSP_Stride __IF, double *__C, vDSP_Stride __IC, vDSP_Length __N, vDSP_Length __P);
FFTSetup create_fftsetup(vDSP_Length __Log2n, FFTRadix __Radix);
void ctoz(const DSPComplex *__C, vDSP_Stride __IC, const DSPSplitComplex *__Z, vDSP_Stride __IZ, vDSP_Length __N);
void destroy_fftsetup(FFTSetup __setup);
void dotpr(const float *__A, vDSP_Stride __IA, const float *__B, vDSP_Stride __IB, float *__C, vDSP_Length __N);
void dotprD(const double *__A, vDSP_Stride __IA, const double *__B, vDSP_Stride __IB, double *__C, vDSP_Length __N);
void fft_zip(FFTSetup __Setup, const DSPSplitComplex *__C, vDSP_Stride __IC, vDSP_Length __Log2N, FFTDirection __Direction);
void fft_zrip(FFTSetup __Setup, const DSPSplitComplex *__C, vDSP_Stride __IC, vDSP_Length __Log2N, FFTDirection __Direction);
void vadd(const float *__A, vDSP_Stride __IA, const float *__B, vDSP_Stride __IB, float *__C, vDSP_Stride __IC, vDSP_Length __N);
void vaddD(const double *__A, vDSP_Stride __IA, const double *__B, vDSP_Stride __IB, double *__C, vDSP_Stride __IC, vDSP_Length __N);
void vmul(const float *__A, vDSP_Stride __IA, const float *__B, vDSP_Stride __IB, float *__C, vDSP_Stride __IC, vDSP_Length __N);
void vmulD(const double *__A, vDSP_Stride __IA, const double *__B, vDSP_Stride __IB, double *__C, vDSP_Stride __IC, vDSP_Length __N);
void vsmul(const float *__A, vDSP_Stride __IA, const float *__B, float *__C, vDSP_Stride __IC, vDSP_Length __N);
void vsmulD(const double *__A, vDSP_Stride __IA, const double *__B, double *__C, vDSP_Stride __IC, vDSP_Length __N);
void vsq(const float *__A, vDSP_Stride __IA, float *__C, vDSP_Stride __IC, vDSP_Length __N);
void vsqD(const double *__A, vDSP_Stride __IA, double *__C, vDSP_Stride __IC, vDSP_Length __N);
void vssq(const float *__A, vDSP_Stride __IA, float *__C, vDSP_Stride __IC, vDSP_Length __N);
void vssqD(const double *__A, vDSP_Stride __IA, double *__C, vDSP_Stride __IC, vDSP_Length __N);
void vsub(const float *__B, vDSP_Stride __IB, const float *__A, vDSP_Stride __IA, float *__C, vDSP_Stride __IC, vDSP_Length __N);
void vsubD(const double *__B, vDSP_Stride __IB, const double *__A, vDSP_Stride __IA, double *__C, vDSP_Stride __IC, vDSP_Length __N);
void ztoc(const DSPSplitComplex *__Z, vDSP_Stride __IZ, DSPComplex *__C, vDSP_Stride __IC, vDSP_Length __N);
void zvmul(const DSPSplitComplex *__A, vDSP_Stride __IA, const DSPSplitComplex *__B, vDSP_Stride __IB, const DSPSplitComplex *__C, vDSP_Stride __IC, vDSP_Length __N, int __Conjugate);
void vam(const float *__A, vDSP_Stride __IA, const float *__B, vDSP_Stride __IB, const float *__C, vDSP_Stride __IC, float *__D, vDSP_Stride __ID, vDSP_Length __N);
void vamD(const double *__A, vDSP_Stride __IA, const double *__B, vDSP_Stride __IB, const double *__C, vDSP_Stride __IC, double *__D, vDSP_Stride __ID, vDSP_Length __N);
void mmul(const float *__A, vDSP_Stride __IA, const float *__B, vDSP_Stride __IB, float *__C, vDSP_Stride __IC, vDSP_Length __M, vDSP_Length __N, vDSP_Length __P);
void mtrans(const float *__A, vDSP_Stride __IA, float *__C, vDSP_Stride __IC, vDSP_Length __M, vDSP_Length __N);
void mmulD(const double *__A, vDSP_Stride __IA, const double *__B, vDSP_Stride __IB, double *__C, vDSP_Stride __IC, vDSP_Length __M, vDSP_Length __N, vDSP_Length __P);
void mtransD(const double *__A, vDSP_Stride __IA, double *__C, vDSP_Stride __IC, vDSP_Length __M, vDSP_Length __N);
void ctozD(const DSPDoubleComplex *__C, vDSP_Stride __IC, const DSPDoubleSplitComplex *__Z, vDSP_Stride __IZ, vDSP_Length __N);
void zvmulD(const DSPDoubleSplitComplex *__A, vDSP_Stride __IA, const DSPDoubleSplitComplex *__B, vDSP_Stride __IB, const DSPDoubleSplitComplex *__C, vDSP_Stride __IC, vDSP_Length __N, int __Conjugate);
void ztocD(const DSPDoubleSplitComplex *__Z, vDSP_Stride __IZ, DSPDoubleComplex *__C, vDSP_Stride __IC, vDSP_Length __N);
void zvadd(const DSPSplitComplex *__A, vDSP_Stride __IA, const DSPSplitComplex *__B, vDSP_Stride __IB, const DSPSplitComplex *__C, vDSP_Stride __IC, vDSP_Length __N);
void zvaddD(const DSPDoubleSplitComplex *__A, vDSP_Stride __IA, const DSPDoubleSplitComplex *__B, vDSP_Stride __IB, const DSPDoubleSplitComplex *__C, vDSP_Stride __IC, vDSP_Length __N);
void zvsub(const DSPSplitComplex *__A, vDSP_Stride __IA, const DSPSplitComplex *__B, vDSP_Stride __IB, const DSPSplitComplex *__C, vDSP_Stride __IC, vDSP_Length __N);
void zvsubD(const DSPDoubleSplitComplex *__A, vDSP_Stride __IA, const DSPDoubleSplitComplex *__B, vDSP_Stride __IB, const DSPDoubleSplitComplex *__C, vDSP_Stride __IC, vDSP_Length __N);
void zrvadd(const DSPSplitComplex *__A, vDSP_Stride __IA, const float *__B, vDSP_Stride __IB, const DSPSplitComplex *__C, vDSP_Stride __IC, vDSP_Length __N);
void zrvaddD(const DSPDoubleSplitComplex *__A, vDSP_Stride __IA, const double *__B, vDSP_Stride __IB, const DSPDoubleSplitComplex *__C, vDSP_Stride __IC, vDSP_Length __N);
void zrvsub(const DSPSplitComplex *__A, vDSP_Stride __IA, const float *__B, vDSP_Stride __IB, const DSPSplitComplex *__C, vDSP_Stride __IC, vDSP_Length __N);
void zrvsubD(const DSPDoubleSplitComplex *__A, vDSP_Stride __IA, const double *__B, vDSP_Stride __IB, const DSPDoubleSplitComplex *__C, vDSP_Stride __IC, vDSP_Length __N);
void zrvmul(const DSPSplitComplex *__A, vDSP_Stride __IA, const float *__B, vDSP_Stride __IB, const DSPSplitComplex *__C, vDSP_Stride __IC, vDSP_Length __N);
void zrvmulD(const DSPDoubleSplitComplex *__A, vDSP_Stride __IA, const double *__B, vDSP_Stride __IB, const DSPDoubleSplitComplex *__C, vDSP_Stride __IC, vDSP_Length __N);
void zvcma(const DSPSplitComplex *__A, vDSP_Stride __IA, const DSPSplitComplex *__B, vDSP_Stride __IB, const DSPSplitComplex *__C, vDSP_Stride __IC, const DSPSplitComplex *__D, vDSP_Stride __ID, vDSP_Length __N);
void zvcmaD(const DSPDoubleSplitComplex *__A, vDSP_Stride __IA, const DSPDoubleSplitComplex *__B, vDSP_Stride __IB, const DSPDoubleSplitComplex *__C, vDSP_Stride __IC, const DSPDoubleSplitComplex *__D, vDSP_Stride __ID, vDSP_Length __N);
void zdotpr(const DSPSplitComplex *__A, vDSP_Stride __IA, const DSPSplitComplex *__B, vDSP_Stride __IB, const DSPSplitComplex *__C, vDSP_Length __N);
void zdotprD(const DSPDoubleSplitComplex *__A, vDSP_Stride __IA, const DSPDoubleSplitComplex *__B, vDSP_Stride __IB, const DSPDoubleSplitComplex *__C, vDSP_Length __N);
void zidotpr(const DSPSplitComplex *__A, vDSP_Stride __IA, const DSPSplitComplex *__B, vDSP_Stride __IB, const DSPSplitComplex *__C, vDSP_Length __N);
void zidotprD(const DSPDoubleSplitComplex *__A, vDSP_Stride __IA, const DSPDoubleSplitComplex *__B, vDSP_Stride __IB, const DSPDoubleSplitComplex *__C, vDSP_Length __N);
void zrdotpr(const DSPSplitComplex *__A, vDSP_Stride __IA, const float *__B, vDSP_Stride __IB, const DSPSplitComplex *__C, vDSP_Length __N);
void zrdotprD(const DSPDoubleSplitComplex *__A, vDSP_Stride __IA, const double *__B, vDSP_Stride __IB, const DSPDoubleSplitComplex *__C, vDSP_Length __N);
FFTSetupD create_fftsetupD(vDSP_Length __Log2n, FFTRadix __Radix);
void destroy_fftsetupD(FFTSetupD __setup);
void fft_zipD(FFTSetupD __Setup, const DSPDoubleSplitComplex *__C, vDSP_Stride __IC, vDSP_Length __Log2N, FFTDirection __Direction);
void fft_zripD(FFTSetupD __Setup, const DSPDoubleSplitComplex *__C, vDSP_Stride __IC, vDSP_Length __Log2N, FFTDirection __Direction);
void fft_zop(FFTSetup __Setup, const DSPSplitComplex *__A, vDSP_Stride __IA, const DSPSplitComplex *__C, vDSP_Stride __IC, vDSP_Length __Log2N, FFTDirection __Direction);
void fft_zopD(FFTSetupD __Setup, const DSPDoubleSplitComplex *__A, vDSP_Stride __IA, const DSPDoubleSplitComplex *__C, vDSP_Stride __IC, vDSP_Length __Log2N, FFTDirection __Direction);
void fft_zrop(FFTSetup __Setup, const DSPSplitComplex *__A, vDSP_Stride __IA, const DSPSplitComplex *__C, vDSP_Stride __IC, vDSP_Length __Log2N, FFTDirection __Direction);
void fft_zropD(FFTSetupD __Setup, const DSPDoubleSplitComplex *__A, vDSP_Stride __IA, const DSPDoubleSplitComplex *__C, vDSP_Stride __IC, vDSP_Length __Log2N, FFTDirection __Direction);
void fft_zipt(FFTSetup __Setup, const DSPSplitComplex *__C, vDSP_Stride __IC, const DSPSplitComplex *__Buffer, vDSP_Length __Log2N, FFTDirection __Direction);
void fft_ziptD(FFTSetupD __Setup, const DSPDoubleSplitComplex *__C, vDSP_Stride __IC, const DSPDoubleSplitComplex *__Buffer, vDSP_Length __Log2N, FFTDirection __Direction);
void fft_zript(FFTSetup __Setup, const DSPSplitComplex *__C, vDSP_Stride __IC, const DSPSplitComplex *__Buffer, vDSP_Length __Log2N, FFTDirection __Direction);
void fft_zriptD(FFTSetupD __Setup, const DSPDoubleSplitComplex *__C, vDSP_Stride __IC, const DSPDoubleSplitComplex *__Buffer, vDSP_Length __Log2N, FFTDirection __Direction);
void fft_zopt(FFTSetup __Setup, const DSPSplitComplex *__A, vDSP_Stride __IA, const DSPSplitComplex *__C, vDSP_Stride __IC, const DSPSplitComplex *__Buffer, vDSP_Length __Log2N, FFTDirection __Direction);
void fft_zoptD(FFTSetupD __Setup, const DSPDoubleSplitComplex *__A, vDSP_Stride __IA, const DSPDoubleSplitComplex *__C, vDSP_Stride __IC, const DSPDoubleSplitComplex *__Buffer, vDSP_Length __Log2N, FFTDirection __Direction);
void fft_zropt(FFTSetup __Setup, const DSPSplitComplex *__A, vDSP_Stride __IA, const DSPSplitComplex *__C, vDSP_Stride __IC, const DSPSplitComplex *__Buffer, vDSP_Length __Log2N, FFTDirection __Direction);
void fft_zroptD(FFTSetupD __Setup, const DSPDoubleSplitComplex *__A, vDSP_Stride __IA, const DSPDoubleSplitComplex *__C, vDSP_Stride __IC, const DSPDoubleSplitComplex *__Buffer, vDSP_Length __Log2N, FFTDirection __Direction);
void fftm_zip(FFTSetup __Setup, const DSPSplitComplex *__C, vDSP_Stride __IC, vDSP_Stride __IM, vDSP_Length __Log2N, vDSP_Length __M, FFTDirection __Direction);
void fftm_zipD(FFTSetupD __Setup, const DSPDoubleSplitComplex *__C, vDSP_Stride __IC, vDSP_Stride __IM, vDSP_Length __Log2N, vDSP_Length __M, FFTDirection __Direction);
void fftm_zop(FFTSetup __Setup, const DSPSplitComplex *__A, vDSP_Stride __IA, vDSP_Stride __IMA, const DSPSplitComplex *__C, vDSP_Stride __IC, vDSP_Stride __IMC, vDSP_Length __Log2N, vDSP_Length __M, FFTDirection __Direction);
void fftm_zopD(FFTSetupD __Setup, const DSPDoubleSplitComplex *__A, vDSP_Stride __IA, vDSP_Stride __IMA, const DSPDoubleSplitComplex *__C, vDSP_Stride __IC, vDSP_Stride __IMC, vDSP_Length __Log2N, vDSP_Length __M, FFTDirection __Direction);
void fftm_zipt(FFTSetup __Setup, const DSPSplitComplex *__C, vDSP_Stride __IC, vDSP_Stride __IM, const DSPSplitComplex *__Buffer, vDSP_Length __Log2N, vDSP_Length __M, FFTDirection __Direction);
void fftm_ziptD(FFTSetupD __Setup, const DSPDoubleSplitComplex *__C, vDSP_Stride __IC, vDSP_Stride __IM, const DSPDoubleSplitComplex *__Buffer, vDSP_Length __Log2N, vDSP_Length __M, FFTDirection __Direction);
void fftm_zopt(FFTSetup __Setup, const DSPSplitComplex *__A, vDSP_Stride __IA, vDSP_Stride __IMA, const DSPSplitComplex *__C, vDSP_Stride __IC, vDSP_Stride __IMC, const DSPSplitComplex *__Buffer, vDSP_Length __Log2N, vDSP_Length __M, FFTDirection __Direction);
void fftm_zoptD(FFTSetupD __Setup, const DSPDoubleSplitComplex *__A, vDSP_Stride __IA, vDSP_Stride __IMA, const DSPDoubleSplitComplex *__C, vDSP_Stride __IC, vDSP_Stride __IMC, const DSPDoubleSplitComplex *__Buffer, vDSP_Length __Log2N, vDSP_Length __M, FFTDirection __Direction);
void fftm_zrip(FFTSetup __Setup, const DSPSplitComplex *__C, vDSP_Stride __IC, vDSP_Stride __IM, vDSP_Length __Log2N, vDSP_Length __M, FFTDirection __Direction);
void fftm_zripD(FFTSetupD __Setup, const DSPDoubleSplitComplex *__C, vDSP_Stride __IC, vDSP_Stride __IM, vDSP_Length __Log2N, vDSP_Length __M, FFTDirection __Direction);
void fftm_zrop(FFTSetup __Setup, const DSPSplitComplex *__A, vDSP_Stride __IA, vDSP_Stride __IMA, const DSPSplitComplex *__C, vDSP_Stride __IC, vDSP_Stride __IMC, vDSP_Length __Log2N, vDSP_Length __M, FFTDirection __Direction);
void fftm_zropD(FFTSetupD __Setup, const DSPDoubleSplitComplex *__A, vDSP_Stride __IA, vDSP_Stride __IMA, const DSPDoubleSplitComplex *__C, vDSP_Stride __IC, vDSP_Stride __IMC, vDSP_Length __Log2N, vDSP_Length __M, FFTDirection __Direction);
void fftm_zript(FFTSetup __Setup, const DSPSplitComplex *__C, vDSP_Stride __IC, vDSP_Stride __IM, const DSPSplitComplex *__Buffer, vDSP_Length __Log2N, vDSP_Length __M, FFTDirection __Direction);
void fftm_zriptD(FFTSetupD __Setup, const DSPDoubleSplitComplex *__C, vDSP_Stride __IC, vDSP_Stride __IM, const DSPDoubleSplitComplex *__Buffer, vDSP_Length __Log2N, vDSP_Length __M, FFTDirection __Direction);
void fftm_zropt(FFTSetup __Setup, const DSPSplitComplex *__A, vDSP_Stride __IA, vDSP_Stride __IMA, const DSPSplitComplex *__C, vDSP_Stride __IC, vDSP_Stride __IMC, const DSPSplitComplex *__Buffer, vDSP_Length __Log2N, vDSP_Length __M, FFTDirection __Direction);
void fftm_zroptD(FFTSetupD __Setup, const DSPDoubleSplitComplex *__A, vDSP_Stride __IA, vDSP_Stride __IMA, const DSPDoubleSplitComplex *__C, vDSP_Stride __IC, vDSP_Stride __IMC, const DSPDoubleSplitComplex *__Buffer, vDSP_Length __Log2N, vDSP_Length __M, FFTDirection __Direction);
void fft2d_zip(FFTSetup __Setup, const DSPSplitComplex *__C, vDSP_Stride __IC0, vDSP_Stride __IC1, vDSP_Length __Log2N0, vDSP_Length __Log2N1, FFTDirection __Direction);
void fft2d_zipD(FFTSetupD __Setup, const DSPDoubleSplitComplex *__C, vDSP_Stride __IC0, vDSP_Stride __IC1, vDSP_Length __Log2N0, vDSP_Length __Log2N1, FFTDirection __Direction);
void fft2d_zop(FFTSetup __Setup, const DSPSplitComplex *__A, vDSP_Stride __IA0, vDSP_Stride __IA1, const DSPSplitComplex *__C, vDSP_Stride __IC0, vDSP_Stride __IC1, vDSP_Length __Log2N0, vDSP_Length __Log2N1, FFTDirection __Direction);
void fft2d_zopD(FFTSetupD __Setup, const DSPDoubleSplitComplex *__A, vDSP_Stride __IA0, vDSP_Stride __IA1, const DSPDoubleSplitComplex *__C, vDSP_Stride __IC0, vDSP_Stride __IC1, vDSP_Length __Log2N0, vDSP_Length __Log2N1, FFTDirection __Direction);
void fft2d_zipt(FFTSetup __Setup, const DSPSplitComplex *__C, vDSP_Stride __IC1, vDSP_Stride __IC0, const DSPSplitComplex *__Buffer, vDSP_Length __Log2N0, vDSP_Length __Log2N1, FFTDirection __Direction);
void fft2d_ziptD(FFTSetupD __Setup, const DSPDoubleSplitComplex *__C, vDSP_Stride __IC0, vDSP_Stride __IC1, const DSPDoubleSplitComplex *__Buffer, vDSP_Length __Log2N0, vDSP_Length __Log2N1, FFTDirection __Direction);
void fft2d_zopt(FFTSetup __Setup, const DSPSplitComplex *__A, vDSP_Stride __IA0, vDSP_Stride __IA1, const DSPSplitComplex *__C, vDSP_Stride __IC0, vDSP_Stride __IC1, const DSPSplitComplex *__Buffer, vDSP_Length __Log2N0, vDSP_Length __Log2N1, FFTDirection __Direction);
void fft2d_zoptD(FFTSetupD __Setup, const DSPDoubleSplitComplex *__A, vDSP_Stride __IA0, vDSP_Stride __IA1, const DSPDoubleSplitComplex *__C, vDSP_Stride __IC0, vDSP_Stride __IC1, const DSPDoubleSplitComplex *__Buffer, vDSP_Length __Log2N0, vDSP_Length __Log2N1, FFTDirection __Direction);
void fft2d_zrip(FFTSetup __Setup, const DSPSplitComplex *__C, vDSP_Stride __IC0, vDSP_Stride __IC1, vDSP_Length __Log2N0, vDSP_Length __Log2N1, FFTDirection __Direction);
void fft2d_zripD(FFTSetupD __Setup, const DSPDoubleSplitComplex *__C, vDSP_Stride __IC0, vDSP_Stride __IC1, vDSP_Length __Log2N0, vDSP_Length __Log2N1, FFTDirection __flag);
void fft2d_zrop(FFTSetup __Setup, const DSPSplitComplex *__A, vDSP_Stride __IA0, vDSP_Stride __IA1, const DSPSplitComplex *__C, vDSP_Stride __IC0, vDSP_Stride __IC1, vDSP_Length __Log2N0, vDSP_Length __Log2N1, FFTDirection __Direction);
void fft2d_zropD(FFTSetupD __Setup, const DSPDoubleSplitComplex *__A, vDSP_Stride __IA0, vDSP_Stride __IA1, const DSPDoubleSplitComplex *__C, vDSP_Stride __IC0, vDSP_Stride __IC1, vDSP_Length __Log2N0, vDSP_Length __Log2N1, FFTDirection __Direction);
void fft2d_zript(FFTSetup __Setup, const DSPSplitComplex *__C, vDSP_Stride __IC0, vDSP_Stride __IC1, const DSPSplitComplex *__Buffer, vDSP_Length __Log2N0, vDSP_Length __Log2N1, FFTDirection __Direction);
void fft2d_zriptD(FFTSetupD __Setup, const DSPDoubleSplitComplex *__C, vDSP_Stride __IC0, vDSP_Stride __IC1, const DSPDoubleSplitComplex *__Buffer, vDSP_Length __Log2N0, vDSP_Length __Log2N1, FFTDirection __flag);
void fft2d_zropt(FFTSetup __Setup, const DSPSplitComplex *__A, vDSP_Stride __IA0, vDSP_Stride __IA1, const DSPSplitComplex *__C, vDSP_Stride __IC0, vDSP_Stride __IC1, const DSPSplitComplex *__Buffer, vDSP_Length __Log2N0, vDSP_Length __Log2N1, FFTDirection __Direction);
void fft2d_zroptD(FFTSetupD __Setup, const DSPDoubleSplitComplex *__A, vDSP_Stride __IA0, vDSP_Stride __IA1, const DSPDoubleSplitComplex *__C, vDSP_Stride __IC0, vDSP_Stride __IC1, const DSPDoubleSplitComplex *__Buffer, vDSP_Length __Log2N0, vDSP_Length __Log2N1, FFTDirection __Direction);
#endif /* __i386__ */
/*  END vDSP legacy names */

#ifdef __cplusplus
}
#endif

#endif
