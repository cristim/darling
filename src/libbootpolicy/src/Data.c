// SPDX-License-Identifier: GPL-3.0-only
// Copyright (C) 2026 Darling Developers

#include <stddef.h>

// Zero data and self-named strings: the .tbd lists names only, so values are guesses (see the PR body).
void *stub_p0000 __asm__("_bootpolicy_default_policy_volume_path_value") = NULL;
void *stub_p0001 __asm__("_bootpolicy_default_sfr_manifest_path_value") = NULL;
void *stub_p0002 __asm__("_bootpolicy_fallback_system_recovery_os_volume_uuid_value") = NULL;
void *stub_p0003 __asm__("_bootpolicy_primary_system_recovery_os_volume_uuid_value") = NULL;
void *stub_p0004 __asm__("_bootpolicy_root_volume_uuid_value") = NULL;
