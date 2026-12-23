# SPDX-License-Identifier: GPL-3.0-only
# Copyright (C) 2026 Darling Developers

project(LearnedFeatures)

set(DYLIB_COMPAT_VERSION "8.25.6")
set(DYLIB_CURRENT_VERSION "8.25.6")

set(FRAMEWORK_VERSION "A")

# The names come from 64-bit SDK stubs, and the runtime they call is 64-bit only.
set(DARLING_LIB_64BIT_ONLY TRUE)

add_framework(LearnedFeatures
	CURRENT_VERSION
	PRIVATE
	VERSION ${FRAMEWORK_VERSION}

	SOURCES
		src/Functions.c

	DEPENDENCIES
		system
		darlingstubs
)
