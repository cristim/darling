// SPDX-License-Identifier: GPL-3.0-only
// Copyright (C) 2026 Darling Developers

#include <stddef.h>

// Zero data and self-named strings: the .tbd lists names only, so values are guesses (see the PR body).
void *stub_p0000 __asm__("__PASDomainSelectionErrorDomain") = NULL;
void *stub_p0001 __asm__("__PASEmptyData") = NULL;
void *stub_p0002 __asm__("__PASLazyPlistCorruptExceptionName") = NULL;
void *stub_p0003 __asm__("__PASLazyPlistErrorDomain") = NULL;
void *stub_p0004 __asm__("__PASSqliteDatabaseErrorDomain") = NULL;
void *stub_p0005 __asm__("__PASSqliteDatabaseErrorKeyCode") = NULL;
void *stub_p0006 __asm__("__PASSqliteDatabaseErrorKeyQuery") = NULL;
void *stub_p0007 __asm__("__PASSqliteDatabaseErrorKeyReason") = NULL;
const double stub_n0000 __asm__("_ProactiveSupportVersionNumber") = 0;
const unsigned char stub_v0000[] __asm__("_ProactiveSupportVersionString") = "";
// C tables, sizes and certificates: 64 zero bytes, so a size reads as 0. A client that expects a fixed length may
// read past the end.
// Swift data other than async function pointers: 64 zero bytes, so a reader of a small metadata header stays
// inside the object. A real use of a Swift type still fails.
unsigned char stub_z0000[64] __asm__("_$s16ProactiveSupport14AsyncFIFOQueueC15unownedExecutorScevpMV") __attribute__((aligned(16))) = {0};
unsigned char stub_z0001[64] __asm__("_$s16ProactiveSupport14AsyncFIFOQueueC5asyncyyyyYaYbcFTq") __attribute__((aligned(16))) = {0};
unsigned char stub_z0002[64] __asm__("_$s16ProactiveSupport14AsyncFIFOQueueC6cancelyyFTq") __attribute__((aligned(16))) = {0};
unsigned char stub_z0003[64] __asm__("_$s16ProactiveSupport14AsyncFIFOQueueC8priorityACScPSg_tcfCTq") __attribute__((aligned(16))) = {0};
unsigned char stub_z0004[64] __asm__("_$s16ProactiveSupport14AsyncFIFOQueueCMm") __attribute__((aligned(16))) = {0};
unsigned char stub_z0005[64] __asm__("_$s16ProactiveSupport14AsyncFIFOQueueCMn") __attribute__((aligned(16))) = {0};
unsigned char stub_z0006[64] __asm__("_$s16ProactiveSupport14AsyncFIFOQueueCMo") __attribute__((aligned(16))) = {0};
unsigned char stub_z0007[64] __asm__("_$s16ProactiveSupport14AsyncFIFOQueueCN") __attribute__((aligned(16))) = {0};
unsigned char stub_z0008[64] __asm__("_$s16ProactiveSupport14AsyncFIFOQueueCScAAAMc") __attribute__((aligned(16))) = {0};
unsigned char stub_z0009[64] __asm__("_$s16ProactiveSupport4TrieVMn") __attribute__((aligned(16))) = {0};
unsigned char stub_z0010[64] __asm__("_$s16ProactiveSupport4TrieVyq_SgSayxGcipMV") __attribute__((aligned(16))) = {0};
unsigned char stub_z0011[64] __asm__("_$s16ProactiveSupport4TrieVyxq_GSEAAMc") __attribute__((aligned(16))) = {0};
unsigned char stub_z0012[64] __asm__("_$s16ProactiveSupport4TrieVyxq_GSQAAMc") __attribute__((aligned(16))) = {0};
unsigned char stub_z0013[64] __asm__("_$s16ProactiveSupport4TrieVyxq_GSeAAMc") __attribute__((aligned(16))) = {0};
unsigned char stub_z0014[64] __asm__("_kPASDatabaseMigratorLatestVersion") __attribute__((aligned(16))) = {0};
