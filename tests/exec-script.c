// CFLAGS: -O1
// Starts scripts by path, so that the kernel side reads their first line: with and without an argument, and through env.
#include <errno.h>
#include <fcntl.h>
#include <spawn.h>
#include <stdio.h>
#include <string.h>
#include <sys/stat.h>
#include <sys/wait.h>
#include <unistd.h>

extern char** environ;
static int bad;

static void check(const char* name, const char* script, const char* expected)
{
	char path[64], output[256] = "";
	char* argv[] = { path, "one", "two", NULL };
	int out[2], status = -1, error;
	pid_t pid;
	posix_spawn_file_actions_t actions;

	snprintf(path, sizeof(path), "/tmp/exec-script-%d", (int)getpid());
	int file = open(path, O_CREAT | O_TRUNC | O_WRONLY, 0755);
	if (file < 0 || write(file, script, strlen(script)) != (ssize_t)strlen(script) || close(file) || chmod(path, 0755) || pipe(out)) {
		printf("FAIL %s: set-up, errno %d\n", name, errno);
		bad = 1;
		return;
	}
	posix_spawn_file_actions_init(&actions);
	posix_spawn_file_actions_adddup2(&actions, out[1], 1);
	posix_spawn_file_actions_addclose(&actions, out[0]);
	error = posix_spawn(&pid, path, &actions, NULL, argv, environ);
	close(out[1]);
	if (!error) {
		size_t used = 0;
		ssize_t count;
		while (used < sizeof(output) - 1 && (count = read(out[0], output + used, sizeof(output) - 1 - used)) > 0)
			used += count;
		waitpid(pid, &status, 0);
	}
	close(out[0]);
	unlink(path);
	int ok = !error && status == 0 && !strcmp(output, expected);
	printf("%s %s: error %d, status %#x, output \"%s\"\n", ok ? "ok" : "FAIL", name, error, status, output);
	bad |= !ok;
}

int main(void)
{
	check("interpreter", "#!/bin/sh\necho \"$1 $2 $#\"\n", "one two 2\n");
	check("with an argument", "#!/bin/sh -e\necho \"$1\"\nfalse || echo \"$-\" | grep -c e\n", "one\n1\n");
	check("space before the interpreter", "#! /bin/sh\necho \"$2\"\n", "two\n");
	check("through env", "#!/usr/bin/env sh\necho \"$1\"\n", "one\n");
	printf(bad ? "FAIL\n" : "PASS\n");
	return bad;
}
