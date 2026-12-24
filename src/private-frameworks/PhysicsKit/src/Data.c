// SPDX-License-Identifier: GPL-3.0-only
// Copyright (C) 2026 Darling Developers

#include <stddef.h>

// Zero data and self-named strings: the .tbd lists names only, so values are guesses (see the PR body).
// C++ vtables, typeinfo, guard variables and static data: 64 zero bytes. A call through the first 6 virtual slots
// jumps to address 0 (later ones read past it), and RTTI that walks a zeroed typeinfo reads null pointers.
unsigned char stub_z0000[64] __asm__("__ZTI12PKCFieldDrag") __attribute__((aligned(16))) = {0};
unsigned char stub_z0001[64] __asm__("__ZTI12PKCFieldUser") __attribute__((aligned(16))) = {0};
unsigned char stub_z0002[64] __asm__("__ZTI13PKCFieldNoise") __attribute__((aligned(16))) = {0};
unsigned char stub_z0003[64] __asm__("__ZTI14PKCFieldSpring") __attribute__((aligned(16))) = {0};
unsigned char stub_z0004[64] __asm__("__ZTI14PKCFieldVortex") __attribute__((aligned(16))) = {0};
unsigned char stub_z0005[64] __asm__("__ZTI16PKCFieldElectric") __attribute__((aligned(16))) = {0};
unsigned char stub_z0006[64] __asm__("__ZTI16PKCFieldMagnetic") __attribute__((aligned(16))) = {0};
unsigned char stub_z0007[64] __asm__("__ZTI16PKCFieldVelocity") __attribute__((aligned(16))) = {0};
unsigned char stub_z0008[64] __asm__("__ZTI18PKCFieldTurbulence") __attribute__((aligned(16))) = {0};
unsigned char stub_z0009[64] __asm__("__ZTI21PKCFieldLinearGravity") __attribute__((aligned(16))) = {0};
unsigned char stub_z0010[64] __asm__("__ZTI21PKCFieldRadialGravity") __attribute__((aligned(16))) = {0};
unsigned char stub_z0011[64] __asm__("__ZTI8PKCField") __attribute__((aligned(16))) = {0};
unsigned char stub_z0012[64] __asm__("__ZTS12PKCFieldDrag") __attribute__((aligned(16))) = {0};
unsigned char stub_z0013[64] __asm__("__ZTS12PKCFieldUser") __attribute__((aligned(16))) = {0};
unsigned char stub_z0014[64] __asm__("__ZTS13PKCFieldNoise") __attribute__((aligned(16))) = {0};
unsigned char stub_z0015[64] __asm__("__ZTS14PKCFieldSpring") __attribute__((aligned(16))) = {0};
unsigned char stub_z0016[64] __asm__("__ZTS14PKCFieldVortex") __attribute__((aligned(16))) = {0};
unsigned char stub_z0017[64] __asm__("__ZTS16PKCFieldElectric") __attribute__((aligned(16))) = {0};
unsigned char stub_z0018[64] __asm__("__ZTS16PKCFieldMagnetic") __attribute__((aligned(16))) = {0};
unsigned char stub_z0019[64] __asm__("__ZTS16PKCFieldVelocity") __attribute__((aligned(16))) = {0};
unsigned char stub_z0020[64] __asm__("__ZTS18PKCFieldTurbulence") __attribute__((aligned(16))) = {0};
unsigned char stub_z0021[64] __asm__("__ZTS21PKCFieldLinearGravity") __attribute__((aligned(16))) = {0};
unsigned char stub_z0022[64] __asm__("__ZTS21PKCFieldRadialGravity") __attribute__((aligned(16))) = {0};
unsigned char stub_z0023[64] __asm__("__ZTS8PKCField") __attribute__((aligned(16))) = {0};
unsigned char stub_z0024[64] __asm__("__ZTV12PKCFieldDrag") __attribute__((aligned(16))) = {0};
unsigned char stub_z0025[64] __asm__("__ZTV12PKCFieldUser") __attribute__((aligned(16))) = {0};
unsigned char stub_z0026[64] __asm__("__ZTV13PKCFieldNoise") __attribute__((aligned(16))) = {0};
unsigned char stub_z0027[64] __asm__("__ZTV14PKCFieldSpring") __attribute__((aligned(16))) = {0};
unsigned char stub_z0028[64] __asm__("__ZTV14PKCFieldVortex") __attribute__((aligned(16))) = {0};
unsigned char stub_z0029[64] __asm__("__ZTV16PKCFieldElectric") __attribute__((aligned(16))) = {0};
unsigned char stub_z0030[64] __asm__("__ZTV16PKCFieldMagnetic") __attribute__((aligned(16))) = {0};
unsigned char stub_z0031[64] __asm__("__ZTV16PKCFieldVelocity") __attribute__((aligned(16))) = {0};
unsigned char stub_z0032[64] __asm__("__ZTV18PKCFieldTurbulence") __attribute__((aligned(16))) = {0};
unsigned char stub_z0033[64] __asm__("__ZTV21PKCFieldLinearGravity") __attribute__((aligned(16))) = {0};
unsigned char stub_z0034[64] __asm__("__ZTV21PKCFieldRadialGravity") __attribute__((aligned(16))) = {0};
unsigned char stub_z0035[64] __asm__("__ZTV8PKCField") __attribute__((aligned(16))) = {0};
