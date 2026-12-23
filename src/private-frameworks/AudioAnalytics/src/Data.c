// SPDX-License-Identifier: GPL-3.0-only
// Copyright (C) 2026 Darling Developers

#include <stddef.h>

// Zero data and self-named strings: the .tbd lists names only, so values are guesses (see the PR body).
// C tables, sizes and certificates: 64 zero bytes, so a size reads as 0. A client that expects a fixed length may
// read past the end.
// Swift data other than async function pointers: 64 zero bytes, so a reader of a small metadata header stays
// inside the object. A real use of a Swift type still fails.
unsigned char stub_z0000[64] __asm__("_$s14AudioAnalytics0aB12TestReporterCMn") __attribute__((aligned(16))) = {0};
unsigned char stub_z0001[64] __asm__("_$s14AudioAnalytics0aB12TestReporterCMo") __attribute__((aligned(16))) = {0};
unsigned char stub_z0002[64] __asm__("_$s14AudioAnalytics0aB12TestReporterCN") __attribute__((aligned(16))) = {0};
unsigned char stub_z0003[64] __asm__("_$sSo14AudioEventTypeV0A9AnalyticsE11descriptionSSvpMV") __attribute__((aligned(16))) = {0};
unsigned char stub_z0004[64] __asm__("_$sSo14AudioEventTypeVs23CustomStringConvertible0A9AnalyticsMc") __attribute__((aligned(16))) = {0};
unsigned char stub_z0005[64] __asm__("_$sSo16AudioServiceTypeV0A9AnalyticsE11descriptionSSvpMV") __attribute__((aligned(16))) = {0};
unsigned char stub_z0006[64] __asm__("_$sSo16AudioServiceTypeVs23CustomStringConvertible0A9AnalyticsMc") __attribute__((aligned(16))) = {0};
unsigned char stub_z0007[64] __asm__("_$sSo18AudioEventCategoryV0A9AnalyticsE11descriptionSSvpMV") __attribute__((aligned(16))) = {0};
unsigned char stub_z0008[64] __asm__("_$sSo18AudioEventCategoryVs23CustomStringConvertible0A9AnalyticsMc") __attribute__((aligned(16))) = {0};
unsigned char stub_z0009[64] __asm__("_$sSo22AudioAnalyticsReporterC0aB0E10reporterIDs5Int64VvpMV") __attribute__((aligned(16))) = {0};
unsigned char stub_z0010[64] __asm__("_$sSo22AudioAnalyticsReporterC0aB0E10reporterIDs5Int64VvpWvd") __attribute__((aligned(16))) = {0};
unsigned char stub_z0011[64] __asm__("_$sSo22AudioAnalyticsReporterC0aB0E11serviceTypeSo0a7ServiceE0VvpMV") __attribute__((aligned(16))) = {0};
unsigned char stub_z0012[64] __asm__("_$sSo22AudioAnalyticsReporterC0aB0E13configurationSDys11AnyHashableVypGvpMV") __attribute__((aligned(16))) = {0};
unsigned char stub_z0013[64] __asm__("_kAAPCMetricDirtyMemPeakDeltaID") __attribute__((aligned(16))) = {0};
unsigned char stub_z0014[64] __asm__("_kAAPCMetricDirtyMemRecentPeakID") __attribute__((aligned(16))) = {0};
