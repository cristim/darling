// SPDX-License-Identifier: GPL-3.0-only
// Copyright (C) 2026 Darling Developers

#include <stddef.h>
#include <CoreFoundation/CoreFoundation.h>

// Zero data and self-named strings: the .tbd lists names only, so values are guesses (see the PR body).
void *stub_p0000 __asm__("_IFJS_ChoiceItemClassDefinition") = NULL;
const CFStringRef stub_s0000 __asm__("_PKDistributionControllerErrorDomain") = CFSTR("PKDistributionControllerErrorDomain");
const CFStringRef stub_s0001 __asm__("_PKDistributionControllerPeripheralErrorDomain") = CFSTR("PKDistributionControllerPeripheralErrorDomain");
const CFStringRef stub_s0002 __asm__("_PKDistributionEvaluatorActiveNotification") = CFSTR("PKDistributionEvaluatorActiveNotification");
const CFStringRef stub_s0003 __asm__("_PKDistributionEvaluatorQuiescentNotification") = CFSTR("PKDistributionEvaluatorQuiescentNotification");
