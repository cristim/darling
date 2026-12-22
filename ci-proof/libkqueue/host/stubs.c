// syscalls and bookkeeping behind the real close.c, dup.c and dup2.c
#define _GNU_SOURCE
#include <errno.h>
#include <stdbool.h>
#include <stdio.h>
#include <stdlib.h>
#include <sys/syscall.h>
#include <unistd.h>
long linux_syscall(long a, long b, long c, long d, long e, long f, int nr) { long r = syscall(nr, a, b, c, d, e, f); return r < 0 ? -errno : r; }
int errno_linux_to_bsd(int e) { return e; }
int guard_table_check(int fd, int flags) { return 0; }
void __simple_kprintf(const char *f, ...) {}
void __simple_abort(void) { abort(); }
void bpf_device_close(int fd) {}
void bpf_device_dup(int a, int b) {}
void nosigpipe_close(int fd) {}
void nosigpipe_dup(int a, int b) {}
void select_fd_closed(int fd) {}
void sockopt_extra_closed(int fd) {}
bool pthread_testcancel_presyscall(void) { return false; }
int nofile_limit_exceeded(int fd) { return 0; }
long nofile_limit_check_new(long fd) { return fd; }
