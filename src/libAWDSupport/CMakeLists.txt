# SPDX-License-Identifier: GPL-3.0-only
# Copyright (C) 2026 Darling Developers

project(libAWDSupport)

set(DYLIB_INSTALL_NAME "/System/Library/PrivateFrameworks/WirelessDiagnostics.framework/Versions/A/Libraries/libAWDSupport.dylib")
set(DYLIB_COMPAT_VERSION "1.0.0")
set(DYLIB_CURRENT_VERSION "1.0.0")

# The names come from 64-bit SDK stubs, and the runtime they call is 64-bit only.
set(DARLING_LIB_64BIT_ONLY TRUE)
add_darling_library(AWDSupport SHARED
	src/Functions.c
	src/Data.c
)
set(DARLING_LIB_64BIT_ONLY FALSE)

install(TARGETS AWDSupport DESTINATION libexec/darling/System/Library/PrivateFrameworks/WirelessDiagnostics.framework/Versions/A/Libraries)

target_link_libraries(AWDSupport PRIVATE system darlingstubs)
