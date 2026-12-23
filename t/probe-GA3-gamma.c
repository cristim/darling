// CFLAGS: -framework CoreGraphics -framework CoreFoundation
// Reads only: nothing is set. A valid call comes first, so that an error later is due to the one thing changed.
// Entries and counts are preset to -1 and 12345, so "untouched" shows. Run by a path: the calls with room for 0 and 1
// entries each run in a child (this program again), which makes the valid call first too.
#include <CoreGraphics/CoreGraphics.h>
#include <stdio.h>
#include <stdlib.h>
#include <sys/wait.h>
#include <unistd.h>

#define UNKNOWN 0xdeadbeefu

static CGGammaValue table[3][1024];

static void get(const char *what, CGDirectDisplayID display, uint32_t room)
{
    static const char *const names[3] = {"red", "green", "blue"};
    uint32_t count = 12345;
    for (int c = 0; c < 3; c++)
        for (int i = 0; i < 1024; i++)
            table[c][i] = -1;
    CGError error = CGGetDisplayTransferByTable(display, room, table[0], table[1], table[2], &count);
    printf("get %s room %u: %d count %u\n", what, room, error, count);
    uint32_t n = count == 12345 || count > room ? room : count;
    if (n > 1024)
        n = 1024;
    const uint32_t at[] = {0, n / 2 - 1, n / 2, n / 2 + 1, n - 1};
    for (int c = 0; c < 3; c++) {
        printf("  %s", names[c]);
        for (int k = 0; k < 5; k++)
            if (n >= 5)
                printf(" [%u]=%.6f", at[k], table[c][at[k]]);
        if (n < 5)
            printf(" first two entries %.6f %.6f", table[c][0], table[c][1]);
        printf("\n");
    }
}

static void formula(const char *what, CGDirectDisplayID display)
{
    float v[9];
    for (int i = 0; i < 9; i++)
        v[i] = -1;
    CGError error = CGGetDisplayTransferByFormula(display, &v[0], &v[1], &v[2], &v[3], &v[4], &v[5], &v[6], &v[7], &v[8]);
    printf("formula %s: %d: %f %f %f / %f %f %f / %f %f %f\n", what, error, v[0], v[1], v[2], v[3], v[4], v[5], v[6], v[7],
           v[8]);
}

int main(int argc, char **argv)
{
    alarm(30);
    setvbuf(stdout, NULL, _IONBF, 0);
    CGDirectDisplayID display = CGMainDisplayID();
    get("main", display, 256);
    if (argc > 1) {
        get("main", display, (uint32_t) atoi(argv[1]));
        return 0;
    }
    formula("main", display);
    get("unknown", UNKNOWN, 256);
    formula("unknown", UNKNOWN);
    get("main", display, 100);
    for (int room = 0; room < 2; room++) {
        char number[2] = {(char) ('0' + room), 0};
        char *arguments[] = {argv[0], number, NULL};
        pid_t child = fork();
        if (child == 0) {
            execv(argv[0], arguments);
            _exit(127);
        }
        int status = 0;
        if (child < 0 || waitpid(child, &status, 0) != child)
            printf("room %d: no child\n", room);
        else if (WIFSIGNALED(status))
            printf("room %d: signal %d\n", room, WTERMSIG(status));
        else
            printf("room %d: exit status %d\n", room, WEXITSTATUS(status));
    }
    printf("done\n");
    return 0;
}
