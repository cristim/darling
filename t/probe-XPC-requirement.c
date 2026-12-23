// cc probe-XPC-requirement.c -o probe-XPC-requirement   (macOS 12 or later)
// No connection is ever resumed; each case is a new process.
#include <signal.h>
#include <spawn.h>
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include <sys/wait.h>
#include <unistd.h>
#include <xpc/xpc.h>

extern char **environ;

#define GOOD "identifier \"com.example.probe\""

static const struct {
    const char *name, *first, *second;
} cases[] = {
    { "well-formed", GOOD, NULL },
    { "well-formed, anchor apple", "anchor apple", NULL },
    { "malformed", "identifier \"", NULL },
    { "empty", "", NULL },
    { "second call, same string", GOOD, GOOD },
    { "second call, other string", GOOD, "anchor apple" },
    { "second call, after a malformed first", "identifier \"", GOOD },
    { "second call, malformed", GOOD, "identifier \"" },
};

static void set(xpc_connection_t connection, const char *requirement)
{
    printf("  calling xpc_connection_set_peer_code_signing_requirement(\"%s\")\n", requirement);
    int result = xpc_connection_set_peer_code_signing_requirement(connection, requirement);
    printf("  -> %d (strerror: %s)\n", result, result > 0 ? strerror(result) : "-");
}

int main(int argc, char **argv)
{
    setvbuf(stdout, NULL, _IONBF, 0);
    alarm(30);
    if (argc > 1) {
        int i = atoi(argv[1]);
        printf("  calling xpc_connection_create_mach_service (not resumed)\n");
        xpc_connection_t connection = xpc_connection_create_mach_service("com.example.probe.absent", NULL, 0);
        if (connection == NULL) {
            printf("  no connection\n");
            return 0;
        }
        set(connection, cases[i].first);
        if (cases[i].second)
            set(connection, cases[i].second);
        // Releasing a connection that was never resumed is not part of the question.
        _exit(0);
    }
    for (size_t i = 0; i < sizeof(cases) / sizeof(cases[0]); i++) {
        printf("case %s\n", cases[i].name);
        char number[8];
        snprintf(number, sizeof(number), "%zu", i);
        char *args[] = { argv[0], number, NULL };
        pid_t child;
        int status = 0;
        if (posix_spawn(&child, argv[0], NULL, NULL, args, environ) != 0 || waitpid(child, &status, 0) != child)
            printf("  not run\n");
        else if (WIFSIGNALED(status))
            printf("  killed by signal %d\n", WTERMSIG(status));
    }
    return 0;
}
