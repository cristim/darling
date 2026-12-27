# SPDX-License-Identifier: GPL-3.0-only
# Copyright (C) 2026 Darling Developers

project(AXSafeCategoryBundle)

set(DYLIB_INSTALL_NAME "/usr/lib/libAXSafeCategoryBundle.dylib")
set(DYLIB_COMPAT_VERSION "1.0.0")
set(DYLIB_CURRENT_VERSION "1.0.0")
set(DARLING_LIB_64BIT_ONLY TRUE)

add_darling_library(AXSafeCategoryBundle SHARED
	src/AXSafeCategoryBundle.m
)
make_fat(AXSafeCategoryBundle)
target_link_libraries(AXSafeCategoryBundle PRIVATE system objc Foundation)
target_compile_options(AXSafeCategoryBundle PRIVATE -fvisibility=hidden -fno-objc-arc)

install(TARGETS AXSafeCategoryBundle DESTINATION libexec/darling/usr/lib)
