# The 68k engine of the classic Mac OS layer: Moira (MIT, https://github.com/dirkwhoffmann/Moira), a 68000 to 68040
# interpreter, from the submodule src/external/moira (darlinghq/darling-moira, upstream's Moira/ directory), built as a
# static library. Without the submodule checked out the 68k parts are skipped.
# Paths are from this file, not from CMAKE_SOURCE_DIR, so that a small project can build the engine and its tests alone.
get_filename_component(M68K_ROOT ${CMAKE_CURRENT_LIST_DIR}/../../../../.. ABSOLUTE)
set(MOIRA_DIR ${M68K_ROOT}/src/external/moira/Moira)
if (NOT EXISTS ${MOIRA_DIR}/Moira.h)
	message(STATUS "src/external/moira is not checked out (git submodule update --init src/external/moira): "
		"the 68k engine is not built")
	return()
endif()

if (CMAKE_VERSION VERSION_GREATER_EQUAL "3.19")
	add_custom_target(mldr_m68k_tests)
	function(_m68k_collect_tests)
		get_property(_targets DIRECTORY PROPERTY BUILDSYSTEM_TARGETS)
		foreach(_t IN LISTS _targets)
			get_target_property(_type ${_t} TYPE)
			if (_type MATCHES "^(EXECUTABLE|SHARED_LIBRARY|STATIC_LIBRARY)$")
				add_dependencies(mldr_m68k_tests ${_t})
			endif()
		endforeach()
	endfunction()
	cmake_language(DEFER CALL _m68k_collect_tests)
endif()

add_subdirectory(${MOIRA_DIR} ${CMAKE_BINARY_DIR}/src/external/moira EXCLUDE_FROM_ALL)
# Moira needs C++20. It ends up in a shared library, whose users must not see its symbols.
set_target_properties(moira PROPERTIES
	CXX_STANDARD 20
	CXX_STANDARD_REQUIRED ON
	POSITION_INDEPENDENT_CODE ON
	CXX_VISIBILITY_PRESET hidden
	VISIBILITY_INLINES_HIDDEN ON
)
# The guest's memory changes behind the CPU (the host side stores results into it), so Moira's emulation of the 68020 and
# 68030 instruction and data caches, which would serve stale words, is off. The library and the engine share the setting.
# Nothing in the engine disassembles, which saves about 1 MB of tables.
target_compile_definitions(moira PUBLIC MOIRA_EMULATE_ICACHE=false MOIRA_EMULATE_DCACHE=false MOIRA_ENABLE_DASM=false)

# libdarling-m68k.so: the C interface of emu_m68k.h. Only that interface is exported (emu_m68k.map), so that the
# engine's operator new, whose blocks are above 4 GiB, never replaces the process's own. The CMake target is
# darling-m68k-elf because wrap_elf(darling-m68k ...) in src/native names its Mach-O wrapper target darling-m68k.
add_library(darling-m68k-elf SHARED emu_m68k.cpp emu_m68k_alloc.cpp emu_m68k_trace.cpp emu_m68k_sane.cpp emu_m68k_sane_dec.cpp emu_m68k_sane_elems.cpp)
set_target_properties(darling-m68k-elf PROPERTIES
	OUTPUT_NAME "darling-m68k"
	CXX_STANDARD 20
	CXX_STANDARD_REQUIRED ON
	CXX_VISIBILITY_PRESET hidden
	VISIBILITY_INLINES_HIDDEN ON
	LINK_DEPENDS ${CMAKE_CURRENT_SOURCE_DIR}/emu_m68k.map
)
# the decimal arithmetic and the financial functions that CarbonCore's fp.h shares (SaneDecimal.h, SaneFinancial.h)
target_include_directories(darling-m68k-elf PRIVATE ${M68K_ROOT}/src/frameworks/CoreServices/src/CarbonCore)
target_link_libraries(darling-m68k-elf PRIVATE moira)
target_link_options(darling-m68k-elf PRIVATE -Wl,--no-undefined -Wl,--version-script=${CMAKE_CURRENT_SOURCE_DIR}/emu_m68k.map)
# next to libdarling-ppc.so. A PowerPC program reaches it through libdarling-m68k.dylib (src/native), whose dlopen of the
# soname finds it there through dlopen_host (src/startup/mldr/elfcalls/dlopen_host.c).
install(TARGETS darling-m68k-elf DESTINATION libexec/darling/lib)
install(FILES ${MOIRA_DIR}/LICENSE ${CMAKE_CURRENT_SOURCE_DIR}/LICENSE-SoftFloat
	DESTINATION libexec/darling/usr/share/licenses/darling-moira)

# The code generator of the 68k JIT: SLJIT (BSD-2-Clause) from the submodule src/external/sljit, built into the library with
# hidden symbols and configured by sljitConfigPre.h. Without the submodule the engine is built without the JIT.
set(SLJIT_DIR ${M68K_ROOT}/src/external/sljit)
# the JIT's instruction families: emu_m68k_jit_<family>.cpp and tests/mldr/m68k_jit_diff_<family>.c
set(M68K_JIT_FAMILIES
	arith
	bitfield
	bits
	branch
	extended
	flow
	logic
	move
	muldiv
	multi
	shift
	sr
)
if (EXISTS ${SLJIT_DIR}/sljit_src/sljitLir.c)
	target_sources(darling-m68k-elf PRIVATE ${SLJIT_DIR}/sljit_src/sljitLir.c emu_m68k_jit.cpp emu_m68k_jit_emit.cpp)
	foreach(family ${M68K_JIT_FAMILIES})
		target_sources(darling-m68k-elf PRIVATE emu_m68k_jit_${family}.cpp)
	endforeach()
	set_target_properties(darling-m68k-elf PROPERTIES C_VISIBILITY_PRESET hidden)
	target_include_directories(darling-m68k-elf PRIVATE ${CMAKE_CURRENT_SOURCE_DIR} ${SLJIT_DIR}/sljit_src)
	target_compile_definitions(darling-m68k-elf PRIVATE SLJIT_HAVE_CONFIG_PRE=1 M68K_JIT=1)
	install(FILES ${SLJIT_DIR}/LICENSE DESTINATION libexec/darling/usr/share/licenses/darling-sljit)
else()
	message(STATUS "src/external/sljit is not checked out (git submodule update --init src/external/sljit): "
		"the 68k engine is built without the JIT")
endif()

# The same test twice more: compiling each block at its first visit, and with the JIT off, so that the interpreter alone
# stays tested. The first fails on a JIT that cannot start; one never made or never compiling is for
# mldr_m68k_jit_diff_* and CI's random blocks to catch.
function(m68k_add_jit_variants test)
	if (NOT EXISTS ${SLJIT_DIR}/sljit_src/sljitLir.c)
		return()
	endif()
	foreach(variant eager off)
		add_test(NAME ${test}_${variant} COMMAND ${ARGN})
		foreach(prop ENVIRONMENT SKIP_RETURN_CODE TIMEOUT PASS_REGULAR_EXPRESSION)
			get_test_property(${test} ${prop} value)
			if (NOT value STREQUAL "NOTFOUND")
				set_property(TEST ${test}_${variant} PROPERTY ${prop} "${value}")
			endif()
		endforeach()
	endforeach()
	set_property(TEST ${test}_eager APPEND PROPERTY ENVIRONMENT DARLING_M68K_JIT=eager)
	set_property(TEST ${test}_off APPEND PROPERTY ENVIRONMENT DARLING_M68K_JIT=0)
	set_property(TEST ${test}_eager PROPERTY FAIL_REGULAR_EXPRESSION "the JIT is off")
endfunction()

add_executable(mldr_m68k_engine_test ${M68K_ROOT}/tests/mldr/m68k_engine.c)
target_include_directories(mldr_m68k_engine_test PRIVATE ${CMAKE_CURRENT_SOURCE_DIR})
# -pthread, not find_package(Threads): see src/libpef/tests/CMakeLists.txt (FindThreads fails under the Darwin target flags).
target_compile_options(mldr_m68k_engine_test PRIVATE -pthread)
target_link_options(mldr_m68k_engine_test PRIVATE -pthread)
target_link_libraries(mldr_m68k_engine_test PRIVATE darling-m68k-elf)
add_test(NAME mldr_m68k_engine COMMAND mldr_m68k_engine_test)
set_tests_properties(mldr_m68k_engine PROPERTIES ENVIRONMENT "LD_LIBRARY_PATH=$<TARGET_FILE_DIR:darling-m68k-elf>"
	SKIP_RETURN_CODE 77)
m68k_add_jit_variants(mldr_m68k_engine mldr_m68k_engine_test)

add_executable(mldr_m68k_sane_test ${M68K_ROOT}/tests/mldr/m68k_sane.c)
target_include_directories(mldr_m68k_sane_test PRIVATE ${CMAKE_CURRENT_SOURCE_DIR})
target_link_libraries(mldr_m68k_sane_test PRIVATE darling-m68k-elf)
add_test(NAME mldr_m68k_sane COMMAND mldr_m68k_sane_test)
set_tests_properties(mldr_m68k_sane PROPERTIES ENVIRONMENT "LD_LIBRARY_PATH=$<TARGET_FILE_DIR:darling-m68k-elf>")
m68k_add_jit_variants(mldr_m68k_sane mldr_m68k_sane_test)

# FP68K's conversions, class, environment and halts, Elems68K and DecStr68K
add_executable(mldr_m68k_sane_pack_test ${M68K_ROOT}/tests/mldr/m68k_sane_pack.c)
target_include_directories(mldr_m68k_sane_pack_test PRIVATE ${CMAKE_CURRENT_SOURCE_DIR})
target_link_libraries(mldr_m68k_sane_pack_test PRIVATE darling-m68k-elf)
add_test(NAME mldr_m68k_sane_pack COMMAND mldr_m68k_sane_pack_test)
set_tests_properties(mldr_m68k_sane_pack PROPERTIES ENVIRONMENT "LD_LIBRARY_PATH=$<TARGET_FILE_DIR:darling-m68k-elf>")
m68k_add_jit_variants(mldr_m68k_sane_pack mldr_m68k_sane_pack_test)

# The JIT against the interpreter, on the same guest memory; one entry per mode, so that they run in parallel. Without the
# JIT in the build they are skipped.
add_executable(mldr_m68k_jit_diff_test ${M68K_ROOT}/tests/mldr/m68k_jit_diff.c ${M68K_ROOT}/tests/mldr/m68k_jit_diff_chain.c)
foreach(family ${M68K_JIT_FAMILIES})
	target_sources(mldr_m68k_jit_diff_test PRIVATE ${M68K_ROOT}/tests/mldr/m68k_jit_diff_${family}.c)
endforeach()
target_include_directories(mldr_m68k_jit_diff_test PRIVATE ${CMAKE_CURRENT_SOURCE_DIR})
target_link_libraries(mldr_m68k_jit_diff_test PRIVATE darling-m68k-elf)
# a JIT that is built and then not there is a failure, not a skip
if (EXISTS ${SLJIT_DIR}/sljit_src/sljitLir.c)
	target_compile_definitions(mldr_m68k_jit_diff_test PRIVATE M68K_JIT=1)
endif()
foreach(mode sweep blocks directed chain)
	add_test(NAME mldr_m68k_jit_diff_${mode} COMMAND mldr_m68k_jit_diff_test ${mode})
	set_tests_properties(mldr_m68k_jit_diff_${mode} PROPERTIES ENVIRONMENT "LD_LIBRARY_PATH=$<TARGET_FILE_DIR:darling-m68k-elf>"
		SKIP_RETURN_CODE 77 TIMEOUT 300)
endforeach()

