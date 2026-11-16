project(systemappservicesd)

add_darling_executable(systemappservicesd systemappservicesd.c messages.c)

install(TARGETS systemappservicesd DESTINATION libexec/darling/usr/libexec)
install(FILES com.apple.frontboard.systemappservices.plist DESTINATION libexec/darling/System/Library/LaunchDaemons)
