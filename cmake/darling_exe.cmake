if(COMMAND cmake_policy)
	cmake_policy(SET CMP0003 NEW)
	cmake_policy(SET CMP0011 NEW)
endif(COMMAND cmake_policy)

include(use_ld64)

FUNCTION(add_darling_executable exe)
	foreach(f IN LISTS ARGN)
		set(files ${files} ${f})
	endforeach(f)

	add_executable(${exe} ${files})
	set_property(TARGET ${exe} APPEND_STRING PROPERTY
		LINK_FLAGS " ${CMAKE_EXE_LINKER_FLAGS} -nostdlib ${CMAKE_BINARY_DIR}/src/external/csu/CMakeFiles/crt1.10.6.dir/start.S.o ")

	# An executable is built for the 64-bit slices; only a 32-bit-only build gets an i386 one.
	darling_target_archs(exe_archs ONLY_64BIT)
	if (NOT exe_archs)
		set(exe_archs ${DARLING_ARCHS})
	endif (NOT exe_archs)
	if (exe_archs)
		# Compile options, not COMPILE_FLAGS: callers that set the COMPILE_FLAGS property afterwards
		# (for example to add a definition) would otherwise drop the architectures, and the sources
		# would be built for the primary slice only.
		target_compile_options(${exe} PRIVATE "SHELL:-B ${CMAKE_BINARY_DIR}/src/external/cctools-port/cctools/misc/")
		foreach (arch IN LISTS exe_archs)
			target_compile_options(${exe} PRIVATE "SHELL:-arch ${arch}")
		endforeach (arch)
		darling_arch_flags(exe_arch_flags ${exe_archs})
		set_property(TARGET ${exe} APPEND_STRING PROPERTY
			LINK_FLAGS " ${exe_arch_flags}")
		add_dependencies(${exe} lipo)
	endif (exe_archs)

	use_ld64(${exe})
	target_link_libraries(${exe} system)
	add_dependencies(${exe} crt1.10.6)

	if ((NOT NO_DSYM) AND (NOT ${exe}_NO_DSYM))
		dsym(${exe})
	endif ((NOT NO_DSYM) AND (NOT ${exe}_NO_DSYM))
ENDFUNCTION(add_darling_executable)

