// Copyright (C) 2026 Lubos Dolezel
//
// The residual RemoteServiceDiscovery names are exported and behave: the TLS queries report no TLS, the
// loopback-style control functions fail with ENOTSUP, a connected IPv6 pair carries data, the connect poll reports
// a refused connect, and the device and service getters accept NULL. The signatures are marked "probe:" in the
// source; this program uses the same ones.
#include <arpa/inet.h>
#include <dlfcn.h>
#include <errno.h>
#include <fcntl.h>
#include <netinet/in.h>
#include <stdbool.h>
#include <stdint.h>
#include <stdio.h>
#include <string.h>
#include <sys/socket.h>
#include <unistd.h>

static int failures;
static void check(int condition, const char *what)
{
    printf("%s: %s\n", condition ? "PASS" : "FAIL", what);
    if (!condition)
        failures++;
}

int main(void)
{
    void *rsd = dlopen("/System/Library/PrivateFrameworks/RemoteServiceDiscovery.framework/RemoteServiceDiscovery", RTLD_NOW);
    if (!rsd) {
        fprintf(stderr, "FAIL: %s\n", dlerror());
        return 1;
    }
    static const char *const names[] = {"remote_device_get_type", "remote_device_get_alias", "remote_device_set_alias",
        "remote_device_copy_properties", "remote_device_copy_build_version",
        "remote_device_get_messaging_protocol_version", "remote_device_get_xpc_remote_connection_mode_flags",
        "remote_device_get_connectable", "remote_device_check_service", "remote_device_cancel",
        "remote_device_disconnect", "remote_device_copy_device_with_uuid", "remote_device_state_get_description",
        "remote_device_type_parse", "remote_device_xpc_remote_connection_tls_enabled",
        "remote_service_xpc_remote_connection_tls_enabled", "remote_service_should_encrypt_socket_data",
        "remote_service_copy_device", "remote_service_copy_property",
        "remote_service_get_xpc_remote_connection_version_flags", "remote_service_supports_feature",
        "remote_service_set_connect_timeout", "remote_service_set_keepalive", "remote_service_set_keepalive_time",
        "remote_service_set_keepinterval", "remote_service_set_keepcount", "remote_socket_poll_connect_sync",
        "remote_socket_create_connected_ipv6_pair", "remote_control_connect_network_peer",
        "remote_control_enable_network_peer", "remote_control_disable_network_peer", "remote_control_enable_bonjour",
        "remote_control_disable_bonjour", "remote_control_enable_bonjour_loopback", "remote_control_reset_loopback",
        "remote_control_resume_loopback", "remote_control_suspend_loopback", NULL};
    for (int i = 0; names[i]; i++)
        check(dlsym(rsd, names[i]) != NULL, names[i]);

    bool (*tls)(void *) = dlsym(rsd, "remote_device_xpc_remote_connection_tls_enabled");
    check(tls && !tls(NULL), "a device reports no TLS");
    uint32_t (*get_type)(void *) = dlsym(rsd, "remote_device_get_type");
    check(get_type && get_type(NULL) == 0, "the type of no device is 0");
    uint32_t (*parse)(const char *) = dlsym(rsd, "remote_device_type_parse");
    check(parse && parse("any") == 65535, "the wildcard type parses");
    const char *(*state)(uint32_t) = dlsym(rsd, "remote_device_state_get_description");
    check(state && !strcmp(state(2), "connected") && !strcmp(state(3), "disconnected"), "states are described");
    int (*enable_bonjour)(void) = dlsym(rsd, "remote_control_enable_bonjour");
    check(enable_bonjour && enable_bonjour() == -1 && errno == ENOTSUP, "enabling Bonjour fails with ENOTSUP");

    int (*pair)(int *) = dlsym(rsd, "remote_socket_create_connected_ipv6_pair");
    int fds[2] = {-1, -1};
    check(pair && pair(fds) == 0, "a connected IPv6 pair is created");
    if (fds[0] >= 0) {
        char buffer[4] = {0};
        check(write(fds[0], "ping", 4) == 4 && read(fds[1], buffer, 4) == 4 && !memcmp(buffer, "ping", 4),
            "data crosses the pair");
        close(fds[0]);
        close(fds[1]);
    }

    int (*poll_connect)(int, int) = dlsym(rsd, "remote_socket_poll_connect_sync");
    int fd = socket(AF_INET6, SOCK_STREAM, 0);
    struct sockaddr_in6 address = {.sin6_family = AF_INET6, .sin6_addr = IN6ADDR_LOOPBACK_INIT};
    int refused_port = 0;
    if (fd >= 0) {
        // Bind to take a free port, then close it: connecting there is refused.
        socklen_t length = sizeof(address);
        bind(fd, (struct sockaddr *)&address, length);
        getsockname(fd, (struct sockaddr *)&address, &length);
        refused_port = ntohs(address.sin6_port);
        close(fd);
    }
    fd = socket(AF_INET6, SOCK_STREAM, 0);
    fcntl(fd, F_SETFL, fcntl(fd, F_GETFL) | O_NONBLOCK);
    connect(fd, (struct sockaddr *)&address, sizeof(address));
    check(refused_port && poll_connect && poll_connect(fd, 2000) == -1 && errno == ECONNREFUSED,
        "a refused connect is reported by the poll");
    close(fd);

    printf(failures ? "FAIL: %d\n" : "PASS: residual names\n", failures);
    return failures != 0;
}
