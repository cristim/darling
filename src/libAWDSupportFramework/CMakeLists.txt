# SPDX-License-Identifier: GPL-3.0-only
# Copyright (C) 2026 Darling Developers

project(libAWDSupportFramework)

set(DYLIB_INSTALL_NAME "/System/Library/PrivateFrameworks/WirelessDiagnostics.framework/Versions/A/Libraries/libAWDSupportFramework.dylib")
set(DYLIB_COMPAT_VERSION "1.0.0")
set(DYLIB_CURRENT_VERSION "1.0.0")

# The names come from 64-bit SDK stubs, and the runtime they call is 64-bit only.
set(DARLING_LIB_64BIT_ONLY TRUE)
add_darling_library(AWDSupportFramework SHARED
	src/Functions1.c
	src/Functions2.c
	src/Classes.m
)
set(DARLING_LIB_64BIT_ONLY FALSE)

install(TARGETS AWDSupportFramework DESTINATION libexec/darling/System/Library/PrivateFrameworks/WirelessDiagnostics.framework/Versions/A/Libraries)

target_link_libraries(AWDSupportFramework PRIVATE system darlingstubs objc Foundation)
