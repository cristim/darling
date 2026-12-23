project(textutil)

add_darling_executable(textutil textutil.m)
target_link_libraries(textutil AppKit CoreGraphics Foundation)

install(TARGETS textutil DESTINATION libexec/darling/usr/bin)
