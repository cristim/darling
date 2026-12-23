// SPDX-License-Identifier: GPL-3.0-only
// Copyright (C) 2026 Darling Developers

#include <stddef.h>
#include <CoreFoundation/CoreFoundation.h>

// Zero data and self-named strings: the .tbd lists names only, so values are guesses (see the PR body).
void *stub_p0000 __asm__("_TRIPBCodedInputStreamException") = NULL;
void *stub_p0001 __asm__("_TRIPBCodedOutputStreamException_OutOfSpace") = NULL;
void *stub_p0002 __asm__("_TRIPBCodedOutputStreamException_WriteFailed") = NULL;
const CFStringRef stub_s0000 __asm__("_TRIPBCodedInputStreamErrorDomain") = CFSTR("TRIPBCodedInputStreamErrorDomain");
const CFStringRef stub_s0001 __asm__("_TRIPBCodedInputStreamUnderlyingErrorKey") = CFSTR("TRIPBCodedInputStreamUnderlyingErrorKey");
const CFStringRef stub_s0002 __asm__("_TRIPBErrorReasonKey") = CFSTR("TRIPBErrorReasonKey");
const CFStringRef stub_s0003 __asm__("_TRIPBMessageErrorDomain") = CFSTR("TRIPBMessageErrorDomain");
const CFStringRef stub_s0004 __asm__("_TRIPBWellKnownTypesErrorDomain") = CFSTR("TRIPBWellKnownTypesErrorDomain");
const double stub_n0000 __asm__("_TrialProtoVersionNumber") = 0;
const unsigned char stub_v0000[] __asm__("_TrialProtoVersionString") = "";
