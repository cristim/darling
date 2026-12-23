project(vmmap)

add_darling_executable(vmmap vmmap.c)

install(TARGETS vmmap DESTINATION libexec/darling/usr/bin)
