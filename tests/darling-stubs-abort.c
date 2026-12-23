// SPDX-License-Identifier: GPL-3.0-only
// Copyright (C) 2026 Darling Developers
// CFLAGS: -I src/libdarlingstubs/include -L/usr/lib/darling -ldarlingstubs
//
// A stub made with DARLING_STUB_ABORT_FUNCTION names itself on stderr and aborts, even with DARLING_STUBS=0.
// Guest: clang with the CFLAGS above, from the source root. Host: add src/libdarlingstubs/stubs.c instead of the library.
#include <darling-stubs.h>
#include <signal.h>
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include <sys/wait.h>
#include <unistd.h>

DARLING_STUB_ABORT_FUNCTION(stub_abort, "_darling_test_abort")

int main(void)
{
	char err[1024] = "";
	int fds[2], status = 0;

	setenv("DARLING_STUBS", "0", 1);
	if (pipe(fds) != 0)
		return 1;
	pid_t pid = fork();
	if (pid == 0) {
		dup2(fds[1], 2);
		stub_abort();
		_exit(0);
	}
	close(fds[1]);
	for (ssize_t n, at = 0; (n = read(fds[0], err + at, sizeof(err) - 1 - at)) > 0; at += n)
		;
	waitpid(pid, &status, 0);
	int ok = WIFSIGNALED(status) && WTERMSIG(status) == SIGABRT && !strncmp(err, "darling-stubs: _darling_test_abort is not implemented", 53);
	printf("%s\n", ok ? "PASS" : "FAIL");
	return !ok;
}
