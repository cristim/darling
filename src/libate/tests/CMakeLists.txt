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

set(LIBATE_CORE ${LIBATE_DIR}/src/api.c ${LIBATE_DIR}/src/core/decode_astc.c ${LIBATE_DIR}/src/core/encoder.c
	${LIBATE_DIR}/src/core/formats.c ${LIBATE_DIR}/src/core/texel.c)

add_executable(test_encoder test_encoder.c ${LIBATE_CORE})
target_include_directories(test_encoder PRIVATE ${LIBATE_DIR}/include ${LIBATE_DIR}/src)
target_compile_options(test_encoder PRIVATE -std=c11 -Wall -Wextra -Wpedantic)
target_link_libraries(test_encoder dtc_host m)
add_test(NAME libate_encoder COMMAND test_encoder)

add_executable(test_texel test_texel.c ${LIBATE_DIR}/src/core/texel.c ${LIBATE_DIR}/src/core/encoder.c ${LIBATE_DIR}/src/core/formats.c)
target_include_directories(test_texel PRIVATE ${LIBATE_DIR}/include ${LIBATE_DIR}/src)
target_compile_options(test_texel PRIVATE -std=c11 -Wall -Wextra -Wpedantic)
target_link_libraries(test_texel m)
add_test(NAME libate_texel COMMAND test_texel)

add_executable(test_decode_astc test_decode_astc.c ${LIBATE_CORE})
target_include_directories(test_decode_astc PRIVATE ${LIBATE_DIR}/include ${LIBATE_DIR}/src)
target_compile_options(test_decode_astc PRIVATE -std=c11 -Wall -Wextra -Wpedantic)
target_link_libraries(test_decode_astc dtc_host m)
add_test(NAME libate_decode_astc COMMAND test_decode_astc ${LIBATE_DIR}/../libtexturecodec/tests)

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

# The BC decoders over the bc7enc_rdo submodule (or -DLIBATE_BC7ENC_DIR=<a checkout of it>). The
# second build leaves SSE2 out, so that an x86_64 host also runs the code of bc7decomp that arm64
# runs.
set(LIBATE_BC7ENC_DIR ${LIBATE_DIR}/../external/darling-bc7enc_rdo
	CACHE PATH "checkout of bc7enc_rdo for the BC decoder tests")
if (EXISTS ${LIBATE_BC7ENC_DIR}/rgbcx.cpp)
	find_package(Threads REQUIRED)
	foreach(name test_decode_bc_vendor test_decode_bc_vendor_portable)
		add_executable(${name} test_decode_bc_vendor.c ${LIBATE_DIR}/src/core/decode_bc_vendor.cpp
			${LIBATE_DIR}/src/core/texel.c ${LIBATE_DIR}/src/core/formats.c
			${LIBATE_BC7ENC_DIR}/bc7decomp.cpp ${LIBATE_BC7ENC_DIR}/rgbcx.cpp)
		target_include_directories(${name} PRIVATE ${LIBATE_DIR}/include ${LIBATE_DIR}/src
			${LIBATE_BC7ENC_DIR})
		target_compile_options(${name} PRIVATE -Wall -Wextra)
		# count the calls of rgbcx::init
		target_link_libraries(${name} Threads::Threads m
			-Wl,--wrap=_ZN5rgbcx4initENS_15bc1_approx_modeE)
	endforeach()
	target_compile_options(test_decode_bc_vendor_portable PRIVATE -U__SSE2__)
	add_test(NAME libate_decode_bc_vendor COMMAND test_decode_bc_vendor)
	add_test(NAME libate_decode_bc_vendor_portable COMMAND test_decode_bc_vendor_portable)
else()
	# fail in ctest rather than stop the configure of everything else
	add_test(NAME libate_decode_bc_vendor
		COMMAND ${CMAKE_COMMAND} -E cat ${LIBATE_BC7ENC_DIR}/rgbcx.cpp)
endif()
