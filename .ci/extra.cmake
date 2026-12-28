
# This branch only: the programs of the Swift overlay tests, to compile and link them.
if (TARGET swiftAppKit AND TARGET swiftUniformTypeIdentifiers)
	set(swift_dir "${CMAKE_SOURCE_DIR}/src/external/swift")
	set(DARLING_SWIFT_STDLIB_MODULES "${swift_dir}/stdlib-modules")
	foreach (entry IN ITEMS "uttype_passes|UniformTypeIdentifiers,Foundation" "appkit_text_formatting|AppKit,Foundation")
		string(REPLACE "|" ";" entry "${entry}")
		list(GET entry 0 name)
		list(GET entry 1 modules)
		string(REPLACE "," ";" modules "${modules}")
		add_darling_swift_object(${name}_ci PROGRAM
			SOURCES "${swift_dir}/overlays/tests/${name}.swift"
			MODULES ${modules}
			FLAGS -Xfrontend -disable-all-autolinking -Xfrontend -disable-force-load-symbols
				-Xcc -fmodule-map-file=${swift_dir}/overlays/shims/overlay-shims.modulemap)
		foreach (arch IN ITEMS arm64 x86_64)
		set(target ${name}_${arch})
		add_darling_executable(${target} ARCHS ${arch} SOURCES ${${name}_ci_OBJECT})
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
	endforeach()
endif()

# This branch only: the arm64 program of the provider test
if (TARGET swift_AppIntents_AppKit)
	add_darling_executable(appintents_appkit_provider_arm64 ARCHS arm64 SOURCES ${appintents_appkit_provider_test_OBJECT})
	set_target_properties(appintents_appkit_provider_arm64 PROPERTIES LINKER_LANGUAGE C)
	set_property(TARGET appintents_appkit_provider_arm64 APPEND_STRING PROPERTY LINK_FLAGS
		" -mmacosx-version-min=${DARLING_SWIFT_DEPLOYMENT_TARGET} \"-Wl,-L,${CMAKE_BINARY_DIR}/src/external/swift\" \"-Wl,-L,${swift_dir}\"")
	add_dependencies(appintents_appkit_provider_arm64 swift_AppIntents_AppKit swiftAppIntents swiftAppKit swiftFoundation)
	target_link_libraries(appintents_appkit_provider_arm64 swift_AppIntents_AppKit swiftAppIntents AppKit Foundation objc
		"${swift_dir}/libswiftCore.dylib" "${swift_dir}/libswift_Concurrency.dylib" swiftAppKit swiftFoundation)
endif()
