// CFLAGS: -DDARLING=1 -framework IOKit
// Copyright (C) 2026 Lubos Dolezel
//
// IOHIDRequestAccess() returns, with the same answer IOHIDCheckAccess() gives. On macOS the answer
// depends on the permissions of the process and a request may show a dialog, so there the test only
// checks that asking is repeatable; it never calls IOHIDRequestAccess(). In Darling nothing is
// refused. A watchdog reports a call that never returns.
#include <IOKit/hidsystem/IOHIDLib.h>
#include <signal.h>
#include <stdio.h>
#include <unistd.h>

static int failures;
#define CHECK(c) do { if (!(c)) { printf("FAIL line %d: %s\n", __LINE__, #c); failures++; } } while (0)

static void watchdog(int sig)
{
    (void)sig;
    static const char msg[] = "FAIL: IOHIDRequestAccess did not return\n";
    write(1, msg, sizeof(msg) - 1);
    _exit(1);
}

int main(void)
{
    signal(SIGALRM, watchdog);
    alarm(30);
    setvbuf(stdout, NULL, _IONBF, 0);

    const IOHIDRequestType types[] = { kIOHIDRequestTypePostEvent, kIOHIDRequestTypeListenEvent };
    for (int i = 0; i < 2; i++) {
        IOHIDAccessType access = IOHIDCheckAccess(types[i]);
        CHECK(IOHIDCheckAccess(types[i]) == access);
#ifdef DARLING
        CHECK(access == kIOHIDAccessTypeGranted);
        // Twice: the second request returns as well.
        CHECK(IOHIDRequestAccess(types[i]));
        CHECK(IOHIDRequestAccess(types[i]));
        CHECK(IOHIDCheckAccess(types[i]) == kIOHIDAccessTypeGranted);
#endif
    }

    printf(failures ? "FAILED\n" : "PASSED\n");
    return failures != 0;
}
