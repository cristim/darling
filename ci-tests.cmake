
# CI branch only: the test program.
if (SWIFT_TOOLCHAIN_FOUND AND BUILD_TARGET_64BIT)
    add_darling_swift_object(attributed_string_codable_object PROGRAM SOURCES "${DARLING_SWIFT_SOURCE_DIR}/overlays/tests/attributed_string_codable.swift" MODULES Foundation)
    add_darling_executable(attributed_string_codable ${attributed_string_codable_object_OBJECT})
    set_target_properties(attributed_string_codable PROPERTIES LINKER_LANGUAGE C)
    set_property(TARGET attributed_string_codable APPEND_STRING PROPERTY LINK_FLAGS
        " -mmacosx-version-min=${DARLING_SWIFT_DEPLOYMENT_TARGET} \"-Wl,-L,${CMAKE_BINARY_DIR}/src/external/swift\" \"-Wl,-L,${DARLING_SWIFT_SOURCE_DIR}\"")
    target_link_libraries(attributed_string_codable Foundation objc "${DARLING_SWIFT_SOURCE_DIR}/libswiftCore.dylib" swiftFoundation)
endif ()
