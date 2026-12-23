// SPDX-License-Identifier: GPL-3.0-only
// Copyright (C) 2026 Darling Developers

#include <stddef.h>

// Zero data and self-named strings: the .tbd lists names only, so values are guesses (see the PR body).
void *stub_p0000 __asm__("_mrc_cached_local_record_key_first_label") = NULL;
void *stub_p0001 __asm__("_mrc_cached_local_record_key_name") = NULL;
void *stub_p0002 __asm__("_mrc_cached_local_record_key_rdata") = NULL;
void *stub_p0003 __asm__("_mrc_cached_local_record_key_source_address") = NULL;
