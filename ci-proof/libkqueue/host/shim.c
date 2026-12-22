#define _GNU_SOURCE
#include <fcntl.h>
#include <pthread.h>
#include <stdarg.h>
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include <sys/syscall.h>
#include <unistd.h>
#include "private.h"
#undef syscall
long syscall(long, ...);
#undef malloc
#undef calloc
#undef realloc
#undef free

void kqueue_closed_fd(int fd);
void kqueue_dup(int oldfd, int newfd);
int kqueue_close(int fd);
int _dup_4libkqueue(int fd) { return dup(fd); }
int __thread_selfid(void) { return syscall(SYS_gettid); }

int shim_fcntl(int fd, int cmd, ...)
{
    va_list ap;
    void *arg;
    va_start(ap, cmd);
    arg = va_arg(ap, void *);
    va_end(ap);
    if (cmd == 0x7f50) {
        char link[64];
        ssize_t n;
        snprintf(link, sizeof(link), "/proc/self/fd/%d", fd);
        n = readlink(link, arg, 4095);
        if (n < 0)
            return -1;
        ((char *) arg)[n] = 0;
        return 0;
    }
    return fcntl(fd, cmd, arg);
}

void *__darling_kqueue_malloc(size_t n) { return malloc(n); }
void *__darling_kqueue_calloc(size_t n, size_t m) { return calloc(n, m); }
void *__darling_kqueue_realloc(void *p, size_t n) { return realloc(p, n); }
void __darling_kqueue_free(void *p) { free(p); }
void __darling_kqueue_alloc_atfork(void) {}
bool __darling_kqueue_get_listen_status(int fd) { return false; }
void __darling_kqueue_register_listen(int fd) {}
void __darling_kqueue_unregister_listen(int fd) {}
void __darling_kqueue_listenregistry_atfork(void) {}
void libkqueue_init(void);
static void __attribute__((constructor)) init(void) { libkqueue_init(); }

/* filters and hooks that are not under test */
const struct filter evfilt_signal = EVFILT_NOTIMPL, evfilt_proc = EVFILT_NOTIMPL,
    evfilt_timer = EVFILT_NOTIMPL, evfilt_user = EVFILT_NOTIMPL,
    evfilt_machport = EVFILT_NOTIMPL, evfilt_fs = EVFILT_NOTIMPL;
int linux_machport_wait_enter(struct kqueue *k) { return 0; }
int linux_machport_wait_exit(struct kqueue *k, int ready, int n) { return ready; }
int linux_machport_copyout_qos(struct kevent64_s *e, struct knote *k, void *p,
        struct kevent_qos_s *q, struct kevent_data_area *d) { abort(); }
int linux_machport_deliverable(struct knote *k) { return 0; }
void linux_machport_delivered(struct knote *k) {}
void linux_machport_after_copyout(struct kqueue *k) {}
