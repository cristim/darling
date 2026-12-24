# SPDX-License-Identifier: GPL-3.0-only
# Host tests of libate, run with ctest. They are built with the build machine's compiler and need no
# Darling build. The format table test reads Metal/MTLPixelFormat.h as text.
project(libate-tests C CXX)

set(LIBATE_DIR ${CMAKE_CURRENT_SOURCE_DIR}/..)
set(LIBATE_METAL_HEADER ${LIBATE_DIR}/../external/metal/include/Metal/MTLPixelFormat.h
	CACHE FILEPATH "Metal/MTLPixelFormat.h the format tables are checked against")

add_executable(test_formats test_formats.c ${LIBATE_DIR}/src/core/formats.c)
target_include_directories(test_formats PRIVATE ${LIBATE_DIR}/include)
target_compile_options(test_formats PRIVATE -std=c11 -Wall -Wextra -Wpedantic)
add_test(NAME libate_formats COMMAND test_formats ${LIBATE_METAL_HEADER})

add_executable(test_texel test_texel.c ${LIBATE_DIR}/src/core/texel.c ${LIBATE_DIR}/src/core/encoder.c ${LIBATE_DIR}/src/core/formats.c)
target_include_directories(test_texel PRIVATE ${LIBATE_DIR}/include ${LIBATE_DIR}/src)
target_compile_options(test_texel PRIVATE -std=c11 -Wall -Wextra -Wpedantic)
target_link_libraries(test_texel m)
add_test(NAME libate_texel COMMAND test_texel)

add_executable(test_decode_bc_extra test_decode_bc_extra.c ${LIBATE_DIR}/src/core/decode_bc_extra.c)
target_include_directories(test_decode_bc_extra PRIVATE ${LIBATE_DIR}/include ${LIBATE_DIR}/src)
target_compile_options(test_decode_bc_extra PRIVATE -std=c11 -Wall -Wextra -Wpedantic)
add_test(NAME libate_decode_bc_extra COMMAND test_decode_bc_extra)

add_executable(test_decode_bc6a test_decode_bc6a.c ${LIBATE_DIR}/src/core/decode_bc6.c)
target_include_directories(test_decode_bc6a PRIVATE ${LIBATE_DIR}/include ${LIBATE_DIR}/src)
target_compile_options(test_decode_bc6a PRIVATE -std=c11 -Wall -Wextra -Wpedantic)
add_test(NAME libate_decode_bc6a COMMAND test_decode_bc6a)

add_executable(test_decode_bc6b test_decode_bc6b.c ${LIBATE_DIR}/src/core/decode_bc6.c)
target_include_directories(test_decode_bc6b PRIVATE ${LIBATE_DIR}/include ${LIBATE_DIR}/src)
target_compile_options(test_decode_bc6b PRIVATE -std=c11 -Wall -Wextra -Wpedantic)
add_test(NAME libate_decode_bc6b COMMAND test_decode_bc6b)

add_executable(test_features test_features.c ${LIBATE_DIR}/src/core/features.c ${LIBATE_DIR}/src/core/decode_bc6.c
	${LIBATE_DIR}/src/core/encoder.c ${LIBATE_DIR}/src/core/formats.c)
target_include_directories(test_features PRIVATE ${LIBATE_DIR}/include ${LIBATE_DIR}/src)
target_compile_options(test_features PRIVATE -std=c11 -Wall -Wextra -Wpedantic)
target_link_libraries(test_features dtc_host)
add_test(NAME libate_features COMMAND test_features)

# The tests that need the bc7enc_rdo submodule (or -DLIBATE_BC7ENC_DIR=<a checkout of it>) and,
# for the API, the astc-encoder one (LIBATE_ASTCENC_DIR): the
# encoder API, ASTC and BC through that API, BC encoding, and the BC1 to BC5 and BC7
# decoders alone. The second build of the last leaves SSE2 out, so that an x86_64 host also runs the
# code of bc7decomp that arm64 runs.
set(LIBATE_BC7ENC_DIR ${LIBATE_DIR}/../external/darling-bc7enc_rdo
	CACHE PATH "checkout of bc7enc_rdo for the BC decoder tests")
include(${LIBATE_DIR}/astcenc.cmake)
if (EXISTS ${LIBATE_BC7ENC_DIR}/bc7decomp.cpp AND EXISTS ${LIBATE_ASTCENC_DIR}/Source/astcenc.h)
	# everything behind at_encoder_compress_texels and at_encoder_decompress_texels
	set(LIBATE_CORE ${LIBATE_DIR}/src/api.c ${LIBATE_DIR}/src/core/decode.c
		${LIBATE_DIR}/src/core/decode_astc.c ${LIBATE_DIR}/src/core/decode_bc6.c
		${LIBATE_DIR}/src/core/decode_bc_extra.c ${LIBATE_DIR}/src/core/decode_bc_vendor.cpp
		${LIBATE_DIR}/src/core/encode.c ${LIBATE_DIR}/src/core/encode_bc_vendor.cpp
		${LIBATE_DIR}/src/core/encode_astc.cpp ${LIBATE_ASTCENC_SOURCES}
		${LIBATE_BC7ENC_DIR}/bc7enc.cpp ${LIBATE_BC7ENC_DIR}/rgbcx.cpp
		${LIBATE_DIR}/src/core/encoder.c ${LIBATE_DIR}/src/core/formats.c
		${LIBATE_DIR}/src/core/texel.c ${LIBATE_BC7ENC_DIR}/bc7decomp.cpp)
	foreach(name encoder decode_astc decode_bc encode_bc encode_astc)
		add_executable(test_${name} test_${name}.c ${LIBATE_CORE})
		target_include_directories(test_${name} PRIVATE ${LIBATE_DIR}/include ${LIBATE_DIR}/src
			${LIBATE_BC7ENC_DIR} ${LIBATE_ASTCENC_DIR}/Source)
		target_compile_options(test_${name} PRIVATE $<$<COMPILE_LANGUAGE:C>:-std=c11 -Wall -Wextra -Wpedantic>)
		target_link_libraries(test_${name} dtc_host m)
	endforeach()
	# the test injects failures of context creation
	target_link_options(test_encode_astc PRIVATE -Wl,--wrap=astcenc_context_alloc)
	add_test(NAME libate_encoder COMMAND test_encoder)
	add_test(NAME libate_encode_bc COMMAND test_encode_bc ${CMAKE_CURRENT_SOURCE_DIR}/floors.tsv)
	add_test(NAME libate_encode_astc COMMAND test_encode_astc ${CMAKE_CURRENT_SOURCE_DIR}/floors.tsv)
	add_test(NAME libate_decode_astc COMMAND test_decode_astc ${LIBATE_DIR}/../libtexturecodec/tests)
	add_test(NAME libate_decode_bc COMMAND test_decode_bc)

	foreach(name test_decode_bc_vendor test_decode_bc_vendor_portable)
		add_executable(${name} test_decode_bc_vendor.c ${LIBATE_DIR}/src/core/decode_bc_vendor.cpp
			${LIBATE_DIR}/src/core/decode_bc_extra.c
			${LIBATE_DIR}/src/core/texel.c ${LIBATE_DIR}/src/core/formats.c
			${LIBATE_BC7ENC_DIR}/bc7decomp.cpp)
		target_include_directories(${name} PRIVATE ${LIBATE_DIR}/include ${LIBATE_DIR}/src
			${LIBATE_BC7ENC_DIR})
		target_compile_options(${name} PRIVATE -Wall -Wextra)
		target_link_libraries(${name} m)
	endforeach()
	target_compile_options(test_decode_bc_vendor_portable PRIVATE -U__SSE2__)
	add_test(NAME libate_decode_bc_vendor COMMAND test_decode_bc_vendor)
	add_test(NAME libate_decode_bc_vendor_portable COMMAND test_decode_bc_vendor_portable)
else()
	# fail in ctest rather than stop the configure of everything else
	foreach(name encoder decode_astc decode_bc encode_bc encode_astc decode_bc_vendor)
		add_test(NAME libate_${name}
			COMMAND ${CMAKE_COMMAND} -E cat ${LIBATE_BC7ENC_DIR}/bc7decomp.cpp
				${LIBATE_ASTCENC_DIR}/Source/astcenc.h)
	endforeach()
endif()
