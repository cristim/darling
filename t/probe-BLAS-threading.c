// cc probe-BLAS-threading.c -framework Accelerate -o probe-BLAS-threading   (macOS 15 or later)
#include <Accelerate/Accelerate.h>
#include <pthread.h>
#include <signal.h>
#include <spawn.h>
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include <sys/wait.h>
#include <unistd.h>

extern char **environ;

static const char *name_of(int value)
{
    if (value == (int)BLAS_THREADING_MULTI_THREADED) return "BLAS_THREADING_MULTI_THREADED";
    if (value == (int)BLAS_THREADING_SINGLE_THREADED) return "BLAS_THREADING_SINGLE_THREADED";
    if (value == (int)BLAS_THREADING_MAX_OPTIONS) return "BLAS_THREADING_MAX_OPTIONS";
    return "(no name)";
}

static void get(const char *when)
{
    printf("  calling BLASGetThreading, %s\n", when);
    int value = (int)BLASGetThreading();
    printf("  -> %d %s\n", value, name_of(value));
}

static void set(int value)
{
    printf("  calling BLASSetThreading(%d %s)\n", value, name_of(value));
    printf("  -> %d\n", BLASSetThreading((enum BLAS_THREADING)value));
}

static void *second_thread(void *argument)
{
    get("on the second thread, before it sets anything");
    set(*(int *)argument);
    get("on the second thread, after its own set");
    return NULL;
}

// The first thread sets one value, the second sets the other.
static void threads(int first, int second)
{
    set(first);
    pthread_t thread;
    if (pthread_create(&thread, NULL, second_thread, &second) != 0 || pthread_join(thread, NULL) != 0) {
        printf("  no second thread\n");
        return;
    }
    get("on the first thread, after the second one");
}

static void run_case(const char *name)
{
    int single = (int)BLAS_THREADING_SINGLE_THREADED, multi = (int)BLAS_THREADING_MULTI_THREADED;
    get("before anything");
    if (!strcmp(name, "single")) { set(single); get("after"); }
    else if (!strcmp(name, "multi")) { set(multi); get("after"); }
    else if (!strcmp(name, "max")) { set((int)BLAS_THREADING_MAX_OPTIONS); get("after"); }
    else if (!strcmp(name, "threads-single-first")) threads(single, multi);
    else if (!strcmp(name, "threads-multi-first")) threads(multi, single);
    else if (!strcmp(name, "invalid-99")) { set(99); get("after"); }
    else if (!strcmp(name, "single-then-99")) { set(single); set(99); get("after"); }
    else if (!strcmp(name, "multi-then-99")) { set(multi); set(99); get("after"); }
}

int main(int argc, char **argv)
{
    setvbuf(stdout, NULL, _IONBF, 0);
    alarm(30);
    if (argc > 1) {
        run_case(argv[1]);
        return 0;
    }
    printf("enum: MULTI_THREADED=%d SINGLE_THREADED=%d MAX_OPTIONS=%d sizeof=%zu\n",
        (int)BLAS_THREADING_MULTI_THREADED, (int)BLAS_THREADING_SINGLE_THREADED,
        (int)BLAS_THREADING_MAX_OPTIONS, sizeof(enum BLAS_THREADING));
    const char *cases[] = { "single", "multi", "max", "threads-single-first", "threads-multi-first",
        "invalid-99", "single-then-99", "multi-then-99" };
    for (size_t i = 0; i < sizeof(cases) / sizeof(cases[0]); i++) {
        printf("case %s\n", cases[i]);
        char *args[] = { argv[0], (char *)cases[i], NULL };
        pid_t child;
        int status = 0;
        if (posix_spawn(&child, argv[0], NULL, NULL, args, environ) != 0 || waitpid(child, &status, 0) != child)
            printf("  not run\n");
        else if (WIFSIGNALED(status))
            printf("  killed by signal %d\n", WTERMSIG(status));
    }
    return 0;
}
