// SPDX-License-Identifier: GPL-3.0-only
// Copyright (C) 2026 Darling Developers

#include <stddef.h>

// Zero data and self-named strings: the .tbd lists names only, so values are guesses (see the PR body).
// C++ vtables, typeinfo, guard variables and static data: 64 zero bytes. A call through the first 6 virtual slots
// jumps to address 0 (later ones read past it), and RTTI that walks a zeroed typeinfo reads null pointers.
unsigned char stub_z0000[64] __asm__("__ZN5caulk24g_realtime_safe_resourceE") __attribute__((aligned(16))) = {0};
unsigned char stub_z0001[64] __asm__("__ZN5caulk5alloc22realtime_safe_resourceE") __attribute__((aligned(16))) = {0};
unsigned char stub_z0002[64] __asm__("__ZTIN5caulk10concurrent7messageE") __attribute__((aligned(16))) = {0};
unsigned char stub_z0003[64] __asm__("__ZTIN5caulk15memory_resourceE") __attribute__((aligned(16))) = {0};
unsigned char stub_z0004[64] __asm__("__ZTIN5caulk23rt_safe_memory_resourceE") __attribute__((aligned(16))) = {0};
unsigned char stub_z0005[64] __asm__("__ZTIN5caulk4mach12os_workgroupE") __attribute__((aligned(16))) = {0};
unsigned char stub_z0006[64] __asm__("__ZTIN5caulk4mach20os_workgroup_managedE") __attribute__((aligned(16))) = {0};
unsigned char stub_z0007[64] __asm__("__ZTIN5caulk4mach21os_workgroup_intervalE") __attribute__((aligned(16))) = {0};
unsigned char stub_z0008[64] __asm__("__ZTIN5caulk4mach29os_workgroup_interval_managedE") __attribute__((aligned(16))) = {0};
unsigned char stub_z0009[64] __asm__("__ZTIN5caulk5alloc15memory_resourceE") __attribute__((aligned(16))) = {0};
unsigned char stub_z0010[64] __asm__("__ZTIN5caulk5alloc23rt_safe_memory_resourceE") __attribute__((aligned(16))) = {0};
unsigned char stub_z0011[64] __asm__("__ZTIN5caulk7details7log_msgE") __attribute__((aligned(16))) = {0};
unsigned char stub_z0012[64] __asm__("__ZTSN5caulk10concurrent7messageE") __attribute__((aligned(16))) = {0};
unsigned char stub_z0013[64] __asm__("__ZTSN5caulk15memory_resourceE") __attribute__((aligned(16))) = {0};
unsigned char stub_z0014[64] __asm__("__ZTSN5caulk23rt_safe_memory_resourceE") __attribute__((aligned(16))) = {0};
unsigned char stub_z0015[64] __asm__("__ZTSN5caulk4mach12os_workgroupE") __attribute__((aligned(16))) = {0};
unsigned char stub_z0016[64] __asm__("__ZTSN5caulk4mach20os_workgroup_managedE") __attribute__((aligned(16))) = {0};
unsigned char stub_z0017[64] __asm__("__ZTSN5caulk4mach21os_workgroup_intervalE") __attribute__((aligned(16))) = {0};
unsigned char stub_z0018[64] __asm__("__ZTSN5caulk4mach29os_workgroup_interval_managedE") __attribute__((aligned(16))) = {0};
unsigned char stub_z0019[64] __asm__("__ZTSN5caulk5alloc15memory_resourceE") __attribute__((aligned(16))) = {0};
unsigned char stub_z0020[64] __asm__("__ZTSN5caulk5alloc23rt_safe_memory_resourceE") __attribute__((aligned(16))) = {0};
unsigned char stub_z0021[64] __asm__("__ZTSN5caulk7details7log_msgE") __attribute__((aligned(16))) = {0};
unsigned char stub_z0022[64] __asm__("__ZTVN5caulk10concurrent7messageE") __attribute__((aligned(16))) = {0};
unsigned char stub_z0023[64] __asm__("__ZTVN5caulk15memory_resourceE") __attribute__((aligned(16))) = {0};
unsigned char stub_z0024[64] __asm__("__ZTVN5caulk23rt_safe_memory_resourceE") __attribute__((aligned(16))) = {0};
unsigned char stub_z0025[64] __asm__("__ZTVN5caulk4mach12os_workgroupE") __attribute__((aligned(16))) = {0};
unsigned char stub_z0026[64] __asm__("__ZTVN5caulk4mach20os_workgroup_managedE") __attribute__((aligned(16))) = {0};
unsigned char stub_z0027[64] __asm__("__ZTVN5caulk4mach21os_workgroup_intervalE") __attribute__((aligned(16))) = {0};
unsigned char stub_z0028[64] __asm__("__ZTVN5caulk4mach29os_workgroup_interval_managedE") __attribute__((aligned(16))) = {0};
unsigned char stub_z0029[64] __asm__("__ZTVN5caulk5alloc15memory_resourceE") __attribute__((aligned(16))) = {0};
unsigned char stub_z0030[64] __asm__("__ZTVN5caulk5alloc23rt_safe_memory_resourceE") __attribute__((aligned(16))) = {0};
unsigned char stub_z0031[64] __asm__("__ZTVN5caulk7details7log_msgE") __attribute__((aligned(16))) = {0};
