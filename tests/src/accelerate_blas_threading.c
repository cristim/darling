// CFLAGS: -framework Accelerate
// Copyright (C) 2026 Darling developers
//
// BLASSetThreading and BLASGetThreading. Every expected value was printed by a probe on macOS 26.7.3:
// the model is per thread, starts as BLAS_THREADING_MULTI_THREADED, and a value that names no model
// gives -1 and keeps the setting.
#include <Accelerate/Accelerate.h>
#include <pthread.h>
#include <stdio.h>
#include <unistd.h>

static int failures;
#define EXPECT(c) do { if (!(c)) { printf("FAIL line %d: %s\n", __LINE__, #c); failures++; } } while (0)

// Initialised without a cast, so a declaration of another type does not compile cleanly.
static int (*const set_threading)(const enum BLAS_THREADING) = BLASSetThreading;
static enum BLAS_THREADING (*const get_threading)(void) = BLASGetThreading;

static int set(int value)
{
    return set_threading((enum BLAS_THREADING)value);
}

// A new thread starts from the default, whatever its creator has set.
static void *second_thread(void *argument)
{
    enum BLAS_THREADING model = *(enum BLAS_THREADING *)argument;
    EXPECT(get_threading() == BLAS_THREADING_MULTI_THREADED);
    EXPECT(set_threading(model) == 0);
    EXPECT(get_threading() == model);
    return NULL;
}

static void run_second_thread(enum BLAS_THREADING model)
{
    pthread_t thread;
    EXPECT(pthread_create(&thread, NULL, second_thread, &model) == 0 && pthread_join(thread, NULL) == 0);
}

int main(void)
{
    setvbuf(stdout, NULL, _IONBF, 0);
    alarm(30);

    EXPECT(BLAS_THREADING_MULTI_THREADED == 0);
    EXPECT(BLAS_THREADING_SINGLE_THREADED == 1);
    EXPECT(BLAS_THREADING_MAX_OPTIONS == 2);

    EXPECT(get_threading() == BLAS_THREADING_MULTI_THREADED);
    EXPECT(set(BLAS_THREADING_MAX_OPTIONS) == -1);
    EXPECT(set(99) == -1);
    EXPECT(get_threading() == BLAS_THREADING_MULTI_THREADED);

    EXPECT(set(BLAS_THREADING_SINGLE_THREADED) == 0);
    EXPECT(get_threading() == BLAS_THREADING_SINGLE_THREADED);
    EXPECT(set(99) == -1);
    EXPECT(get_threading() == BLAS_THREADING_SINGLE_THREADED);
    run_second_thread(BLAS_THREADING_MULTI_THREADED);
    EXPECT(get_threading() == BLAS_THREADING_SINGLE_THREADED);

    EXPECT(set(BLAS_THREADING_MULTI_THREADED) == 0);
    EXPECT(get_threading() == BLAS_THREADING_MULTI_THREADED);
    run_second_thread(BLAS_THREADING_SINGLE_THREADED);
    EXPECT(get_threading() == BLAS_THREADING_MULTI_THREADED);

    printf("%s\n", failures ? "FAILED" : "PASS");
    return failures != 0;
}
