// SPDX-License-Identifier: GPL-3.0-only
// Copyright (C) 2026 Darling Developers

#include <stddef.h>

// Zero data and self-named strings: the .tbd lists names only, so values are guesses (see the PR body).
void *stub_p0000 __asm__("_cryptex_subsystem_codex") = NULL;
void *stub_p0001 __asm__("_cryptex_subsystem_daemon") = NULL;
void *stub_p0002 __asm__("_cryptex_subsystem_session") = NULL;
