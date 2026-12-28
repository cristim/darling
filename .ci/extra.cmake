
# This branch only: the programs of the Swift overlay tests, to compile and link them.
if (TARGET swiftAppKit AND TARGET swiftUniformTypeIdentifiers)
	set(swift_dir "${CMAKE_SOURCE_DIR}/src/external/swift")
	set(DARLING_SWIFT_STDLIB_MODULES "${swift_dir}/stdlib-modules")
	foreach (entry IN ITEMS "uttype_passes|UniformTypeIdentifiers,Foundation" "appkit_text_formatting|AppKit,Foundation")
		string(REPLACE "|" ";" entry "${entry}")
		list(GET entry 0 name)
		list(GET entry 1 modules)
		string(REPLACE "," ";" modules "${modules}")
		set(target ${name}_x86_64)
		add_darling_swift_object(${name}_ci PROGRAM
			SOURCES "${swift_dir}/overlays/tests/${name}.swift"
			MODULES ${modules}
			FLAGS -Xfrontend -disable-all-autolinking -Xfrontend -disable-force-load-symbols
				-Xcc -fmodule-map-file=${swift_dir}/overlays/shims/overlay-shims.modulemap)
		add_darling_executable(${target} ARCHS x86_64 SOURCES ${${name}_ci_OBJECT})
		set_target_properties(${target} PROPERTIES LINKER_LANGUAGE C)
		set_property(TARGET ${target} APPEND_STRING PROPERTY LINK_FLAGS
			" -mmacosx-version-min=${DARLING_SWIFT_DEPLOYMENT_TARGET} \"-Wl,-L,${CMAKE_BINARY_DIR}/src/external/swift\" \"-Wl,-L,${swift_dir}\"")
		set(libraries Foundation objc "${swift_dir}/libswiftCore.dylib" "${swift_dir}/libswift_Concurrency.dylib")
		foreach (module IN LISTS modules)
			list(APPEND libraries ${module} swift${module})
			add_dependencies(${target} swift${module})
		endforeach()
		list(REMOVE_DUPLICATES libraries)
		target_link_libraries(${target} ${libraries})
	endforeach()
endif()
