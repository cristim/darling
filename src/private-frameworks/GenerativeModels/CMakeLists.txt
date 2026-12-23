# SPDX-License-Identifier: GPL-3.0-only
# Copyright (C) 2026 Darling Developers

project(GenerativeModels)

set(DYLIB_COMPAT_VERSION "1.0.0")
set(DYLIB_CURRENT_VERSION "209.29.0")

set(FRAMEWORK_VERSION "A")

# The names come from 64-bit SDK stubs, and the runtime they call is 64-bit only.
set(DARLING_LIB_64BIT_ONLY TRUE)

add_framework(GenerativeModels
	CURRENT_VERSION
	PRIVATE
	VERSION ${FRAMEWORK_VERSION}

	SOURCES
		src/Functions1.c
		src/Functions2.c
		src/Data.c
		src/Classes.m

	DEPENDENCIES
		system
		darlingstubs
		objc
		Foundation
)
reexport(GenerativeModels GenerativeModelsFoundation ${CMAKE_CURRENT_BINARY_DIR}/../GenerativeModelsFoundation/GenerativeModelsFoundation)
reexport(GenerativeModels TokenGeneration ${CMAKE_CURRENT_BINARY_DIR}/../TokenGeneration/TokenGeneration)
set_property(TARGET GenerativeModels APPEND_STRING PROPERTY LINK_FLAGS " \"-Wl,-dylib_file,/System/Library/PrivateFrameworks/PromptKit.framework/Versions/A/PromptKit:${CMAKE_BINARY_DIR}/src/private-frameworks/PromptKit/PromptKit\" ")
set_property(TARGET GenerativeModels APPEND_STRING PROPERTY LINK_FLAGS " \"-Wl,-dylib_file,/System/Library/PrivateFrameworks/TokenGenerationCore.framework/Versions/A/TokenGenerationCore:${CMAKE_BINARY_DIR}/src/private-frameworks/TokenGenerationCore/TokenGenerationCore\" ")
