
# CI branch only: the test program.
if (SWIFT_TOOLCHAIN_FOUND AND BUILD_TARGET_64BIT)
    add_darling_swift_object(attributed_string_markdown_object PROGRAM SOURCES "${DARLING_SWIFT_SOURCE_DIR}/overlays/tests/attributed_string_markdown.swift" MODULES Foundation)
    add_darling_executable(attributed_string_markdown ${attributed_string_markdown_object_OBJECT})
    set_target_properties(attributed_string_markdown PROPERTIES LINKER_LANGUAGE C)
    set_property(TARGET attributed_string_markdown APPEND_STRING PROPERTY LINK_FLAGS
        " -mmacosx-version-min=${DARLING_SWIFT_DEPLOYMENT_TARGET} \"-Wl,-L,${CMAKE_BINARY_DIR}/src/external/swift\" \"-Wl,-L,${DARLING_SWIFT_SOURCE_DIR}\"")
    target_link_libraries(attributed_string_markdown Foundation objc "${DARLING_SWIFT_SOURCE_DIR}/libswiftCore.dylib" swiftFoundation)
    add_darling_swift_object(morphology_object PROGRAM SOURCES "${DARLING_SWIFT_SOURCE_DIR}/overlays/tests/morphology.swift" MODULES Foundation)
    add_darling_executable(morphology ${morphology_object_OBJECT})
    set_target_properties(morphology PROPERTIES LINKER_LANGUAGE C)
    set_property(TARGET morphology APPEND_STRING PROPERTY LINK_FLAGS
        " -mmacosx-version-min=${DARLING_SWIFT_DEPLOYMENT_TARGET} \"-Wl,-L,${CMAKE_BINARY_DIR}/src/external/swift\" \"-Wl,-L,${DARLING_SWIFT_SOURCE_DIR}\"")
    target_link_libraries(morphology Foundation objc "${DARLING_SWIFT_SOURCE_DIR}/libswiftCore.dylib" swiftFoundation)
endif ()
