project(Accessibility)

remove_sdk_framework(Accessibility)

set(DYLIB_COMPAT_VERSION "1.0.0")
set(DYLIB_CURRENT_VERSION "1.0.0")

set(FRAMEWORK_VERSION "A")

generate_sdk_framework(Accessibility
    VERSION ${FRAMEWORK_VERSION}
    HEADER "include/Accessibility"
)

# Separate slices: the Swift object exists for the 64-bit ones only.
add_separated_framework(Accessibility
    CURRENT_VERSION
    VERSION ${FRAMEWORK_VERSION}

    SOURCES
        src/AXCustomContent.m
        src/AXChart.m
        src/AXRequest.m
        src/AXSettings.m

    DEPENDENCIES
        system
        objc
        Foundation
)
target_include_directories(Accessibility_obj PRIVATE include)


if (SWIFT_TOOLCHAIN_FOUND AND BUILD_TARGET_64BIT)
    set(DARLING_SWIFT_STDLIB_MODULES "${DARLING_SWIFT_SOURCE_DIR}/stdlib-modules")
    add_darling_swift_object(Accessibility
        SOURCES src/AccessibilityAttributes.swift src/AccessibilityCharts.swift src/AccessibilityNotification.swift
            src/AccessibilitySettings.swift
        MODULES Foundation
        FLAGS -enable-library-evolution -module-link-name Accessibility -import-underlying-module)
    list(GET DARLING_ARCHS_64BIT 0 first_arch)
    foreach (arch IN LISTS DARLING_ARCHS_64BIT)
        target_sources(Accessibility_${arch} PRIVATE ${Accessibility_OBJECT})
        # The slices share the object, and with Makefiles both would compile it at the same time.
        if (NOT arch STREQUAL first_arch)
            add_dependencies(Accessibility_${arch} Accessibility_${first_arch})
        endif()
        set_property(TARGET Accessibility_${arch} APPEND_STRING PROPERTY LINK_FLAGS
            " -mmacosx-version-min=${DARLING_SWIFT_DEPLOYMENT_TARGET} \"-Wl,-L,${CMAKE_BINARY_DIR}/src/external/swift\" \"-Wl,-L,${DARLING_SWIFT_SOURCE_DIR}\"")
        target_link_libraries(Accessibility_${arch} PRIVATE
            "${DARLING_SWIFT_SOURCE_DIR}/libswiftCore.dylib" swiftFoundation)
    endforeach()
endif()

# CI branch only: the test programs.
if (SWIFT_TOOLCHAIN_FOUND AND BUILD_TARGET_64BIT)
    add_darling_swift_object(acc_chart PROGRAM SOURCES tests/accessibility_chart_swift.swift MODULES Foundation Accessibility)
    add_darling_executable(accessibility_chart_swift ${acc_chart_OBJECT})
    foreach (test accessibility_chart_swift)
        set_target_properties(${test} PROPERTIES LINKER_LANGUAGE C)
        set_property(TARGET ${test} APPEND_STRING PROPERTY LINK_FLAGS
            " -mmacosx-version-min=${DARLING_SWIFT_DEPLOYMENT_TARGET} \"-Wl,-L,${CMAKE_BINARY_DIR}/src/external/swift\" \"-Wl,-L,${DARLING_SWIFT_SOURCE_DIR}\"")
        target_link_libraries(${test} Accessibility Foundation objc "${DARLING_SWIFT_SOURCE_DIR}/libswiftCore.dylib" swiftFoundation)
    endforeach ()
endif ()
add_darling_executable(accessibility_chart tests/accessibility_chart.m)
target_compile_definitions(accessibility_chart PRIVATE DARLING=1)
target_include_directories(accessibility_chart PRIVATE include)
target_link_libraries(accessibility_chart Accessibility Foundation objc)
